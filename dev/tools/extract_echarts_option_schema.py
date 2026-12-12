# Extract option-key metadata from the Apache ECharts 6.1.0 TypeScript types.
# The pinned renderer is echarts.min.js 6.1.0. This script does not vendor the
# declaration file. Regenerate with the matching shared.d.ts:
#   python dev/tools/extract_echarts_option_schema.py shared.d.ts inst/schema/echarts-option-6.1.0.json
# Source used for 0.3.0:
#   https://cdn.jsdelivr.net/npm/echarts@6.1.0/types/dist/shared.d.ts
# Apache ECharts is Apache-2.0. The output is key and type metadata, not the declaration text.

import json
import re
import sys

ECHARTS_VERSION = "6.1.0"
ROOTS_CLOSED = ("EChartsOption", "ECBasicOption", "ECUnitOption")
# declare const NAME: readonly ["a", "b"] collected before declaration parsing.
STRING_TUPLE_CONSTS = set()


def collect_string_tuple_consts(text):
    """Names of `declare const NAME: readonly ["a", "b"]` string tuples."""
    found = set()
    pattern = re.compile(
        r"declare\s+const\s+([A-Za-z_$][A-Za-z0-9_$]*)\s*:\s*readonly\s*\[(.*?)\]\s*;",
        re.S,
    )
    for match in pattern.finditer(text):
        body = match.group(2)
        if "[" in body or "]" in body:
            continue
        elements = [part.strip() for part in body.split(",") if part.strip()]
        if elements and all(re.fullmatch(r"""['"][^'"]*['"]""", part) for part in elements):
            found.add(match.group(1))
    return found


def strip_comments(text):
    out = []
    i = 0
    n = len(text)
    while i < n:
        if text.startswith("/*", i):
            j = text.find("*/", i + 2)
            if j < 0:
                break
            out.append(" ")
            i = j + 2
            continue
        if text.startswith("//", i):
            j = text.find("\n", i)
            out.append("\n" if j >= 0 else "")
            i = n if j < 0 else j + 1
            continue
        out.append(text[i])
        i += 1
    return "".join(out)


class Parser:
    def __init__(self, text):
        self.text = text
        self.n = len(text)
        self.pos = 0

    def peek(self, k=0):
        i = self.pos + k
        return self.text[i] if i < self.n else ""

    def startswith(self, s):
        return self.text.startswith(s, self.pos)

    def skip_ws(self):
        while self.pos < self.n and self.text[self.pos].isspace():
            self.pos += 1

    def skip_string(self):
        q = self.text[self.pos]
        self.pos += 1
        while self.pos < self.n:
            c = self.text[self.pos]
            if c == "\\":
                self.pos += 2
                continue
            self.pos += 1
            if c == q:
                return

    def read_balanced(self, open_ch, close_ch):
        if self.peek() != open_ch:
            raise RuntimeError("expected %s at %s" % (open_ch, self.pos))
        start = self.pos
        depth = 0
        while self.pos < self.n:
            c = self.text[self.pos]
            if c in "\"'`":
                self.skip_string()
                continue
            if self.startswith("=>"):
                self.pos += 2
                continue
            if c == open_ch:
                depth += 1
            elif c == close_ch:
                depth -= 1
                if depth == 0:
                    self.pos += 1
                    return self.text[start:self.pos]
            self.pos += 1
        raise RuntimeError("unbalanced %s at %s" % (open_ch, start))


def split_top(text, sep):
    parts = []
    buf = []
    angle = brace = paren = bracket = 0
    i = 0
    n = len(text)
    while i < n:
        c = text[i]
        if c in "\"'`":
            q = c
            buf.append(c)
            i += 1
            while i < n:
                buf.append(text[i])
                if text[i] == "\\":
                    i += 1
                    if i < n:
                        buf.append(text[i])
                    i += 1
                    continue
                if text[i] == q:
                    i += 1
                    break
                i += 1
            continue
        if text.startswith("=>", i):
            buf.append("=>")
            i += 2
            continue
        if c == "<":
            angle += 1
        elif c == ">":
            angle = max(0, angle - 1)
        elif c == "{":
            brace += 1
        elif c == "}":
            brace = max(0, brace - 1)
        elif c == "(":
            paren += 1
        elif c == ")":
            paren = max(0, paren - 1)
        elif c == "[":
            bracket += 1
        elif c == "]":
            bracket = max(0, bracket - 1)
        elif c == sep and angle == brace == paren == bracket == 0:
            parts.append("".join(buf).strip())
            buf = []
            i += 1
            continue
        buf.append(c)
        i += 1
    tail = "".join(buf).strip()
    if tail:
        parts.append(tail)
    return [p for p in parts if p]


def strip_generics(name):
    name = name.strip()
    if "<" in name:
        name = name[:name.find("<")].strip()
    return name


def base_name(expr):
    expr = expr.strip()
    expr = re.sub(r"^typeof\s+", "", expr)
    m = re.match(r"^(?:Partial|Required|Readonly|Omit|Pick|Extract|Exclude|NonNullable|Array|ReadonlyArray)\s*<\s*([A-Za-z0-9_$.]+)", expr)
    if m:
        return m.group(1).split(".")[-1]
    expr = strip_generics(expr)
    if re.fullmatch(r"[A-Za-z_$][A-Za-z0-9_$.]*", expr):
        return expr.split(".")[-1]
    return None


PRIMITIVES = {
    "string": "string",
    "String": "string",
    "number": "number",
    "Number": "number",
    "boolean": "boolean",
    "Boolean": "boolean",
    "true": "boolean",
    "false": "boolean",
    "null": "null",
    "undefined": "null",
    "void": "null",
    "never": "null",
    "any": "any",
    "unknown": "any",
    "object": "any",
    "Object": "any",
}


def fresh_spec():
    return {
        "kinds": [],
        "refs": [],
        "array": False,
        "any": False,
        "node": None,
        "array_kinds": [],
        "array_refs": [],
        "nested": False,
        "nested_kinds": [],
        "nested_refs": [],
    }


def add_kind(spec, kind, array_element=False):
    if kind and kind not in spec["kinds"]:
        spec["kinds"].append(kind)
    if array_element and kind and kind not in spec["array_kinds"]:
        spec["array_kinds"].append(kind)


def add_ref(spec, ref, array_element=False):
    if ref and ref not in spec["refs"]:
        spec["refs"].append(ref)
    if array_element and ref and ref not in spec["array_refs"]:
        spec["array_refs"].append(ref)


def unwrap_parens(part):
    part = part.strip()
    while part.startswith("(") and part.endswith(")"):
        depth = 0
        wraps = True
        for i, c in enumerate(part):
            if c == "(":
                depth += 1
            elif c == ")":
                depth -= 1
                if depth == 0 and i != len(part) - 1:
                    wraps = False
                    break
        if not wraps or depth != 0:
            break
        part = part[1:-1].strip()
    return part


def classify_type(type_src, anon_nodes, owner):
    spec = fresh_spec()
    text = type_src.strip().rstrip(";").strip()
    if not text or text == "never":
        spec["any"] = True
        return spec
    parts = split_top(text, "|")
    unresolved = False
    for part in parts:
        part = unwrap_parens(part.strip())
        if not part:
            continue
        depth = 0
        while part.endswith("[]"):
            spec["array"] = True
            depth += 1
            part = unwrap_parens(part[:-2].strip())
        match = re.fullmatch(r"(?:Array|ReadonlyArray)\s*<(.+)>", part, flags=re.S)
        if match:
            spec["array"] = True
            depth += 1
            part = match.group(1).strip()
            while part.endswith("[]"):
                depth += 1
                part = unwrap_parens(part[:-2].strip())
        # number[][] is an array of arrays. A depth-1 number[] stays a flat
        # array. Unions the historical parser could not name stay unchecked.
        if depth >= 2 and part in PRIMITIVES:
            spec["nested"] = True
            kind = PRIMITIVES[part]
            if kind not in spec["nested_kinds"]:
                spec["nested_kinds"].append(kind)
            continue
        if depth >= 2 and re.fullmatch(r"-?\d+(\.\d+)?", part):
            spec["nested"] = True
            if "number" not in spec["nested_kinds"]:
                spec["nested_kinds"].append("number")
            continue
        if depth >= 2:
            ref = base_name(part)
            if ref and ref not in PRIMITIVES:
                # ZRColor[][] is not a ZRColor. The element type stays on
                # nested_refs so a flat color is not a scalar alternative.
                spec["nested"] = True
                if ref not in spec["nested_refs"]:
                    spec["nested_refs"].append(ref)
                continue
        array_element = depth == 1
        if part.startswith("{") and part.endswith("}"):
            node_id = unique_node(anon_nodes, owner)
            anon_nodes[node_id] = parse_object_body(part[1:-1], anon_nodes, node_id)
            spec["node"] = node_id
            continue
        if part.startswith("(") and "=>" in part:
            add_kind(spec, "function", array_element)
            continue
        if "keyof " in part:
            add_kind(spec, "string", array_element)
            continue
        # DimensionDefinition['name'] is a real alternative. Other brackets stay unresolved.
        indexed_match = re.fullmatch(
            r"([A-Za-z_$][A-Za-z0-9_$]*)\s*\[\s*(['\"])([A-Za-z_][A-Za-z0-9_]*)\2\s*\]",
            part,
        )
        if indexed_match:
            # Brackets mark the union unresolved. This record is the primitive arm's only copy.
            spec.setdefault("indexed", []).append({
                "type": indexed_match.group(1),
                "key": indexed_match.group(3),
            })
            unresolved = True
            continue
        # typeof ICON_TYPES$2[number] is "line" | "bar" | "stack". A readonly
        # string tuple is a string, the same contract as 'png' | 'jpeg'.
        # Nested tuples such as dimPermutations stay unresolved.
        tuple_member = re.fullmatch(
            r"typeof\s+([A-Za-z_$][A-Za-z0-9_$]*)\s*\[\s*number\s*\]",
            part,
        )
        if tuple_member and tuple_member.group(1) in STRING_TUPLE_CONSTS:
            add_kind(spec, "string", array_element)
            continue
        if "=>" in part or "[" in part or "&" in part or "<" in part and base_name(part) is None:
            # Indexed access, intersections, and unresolved generics accept the value.
            unresolved = True
            continue
        mapped = re.fullmatch(r"['\"](.*)['\"]", part)
        if mapped:
            add_kind(spec, "string", array_element)
            continue
        if part in PRIMITIVES:
            add_kind(spec, PRIMITIVES[part], array_element)
            continue
        if re.fullmatch(r"-?\d+(\.\d+)?", part):
            add_kind(spec, "number", array_element)
            continue
        ref = base_name(part)
        if ref and ref in PRIMITIVES:
            add_kind(spec, PRIMITIVES[ref], array_element)
            continue
        if ref:
            add_ref(spec, ref, array_element)
            continue
        unresolved = True
    if unresolved:
        spec["any"] = True
        spec["node"] = None
    if "any" in spec["kinds"]:
        spec["any"] = True
    return spec


def unique_node(nodes, owner):
    base = owner or "Inline"
    if base not in nodes:
        return base
    i = 2
    while "%s$%d" % (base, i) in nodes:
        i += 1
    return "%s$%d" % (base, i)


def parse_object_body(body, anon_nodes, owner):
    signatures = [part.strip() for part in split_top(body,";") if part.strip()]
    if signatures and all(part.startswith("(") for part in signatures):
        return {
            "open": False,
            "keys": {},
            "extends": [],
            "union": [],
            "alias": None,
            "alias_spec": {"kinds": ["function"], "refs": [], "array": False, "any": False, "node": None},
        }
    method_parameters = {}
    normalized = []
    for statement in split_top(body,";"):
        match = re.match(r"\s*(?:readonly\s+)?([A-Za-z_$][A-Za-z0-9_$]*)\s*(\?)?\s*(\()",statement)
        if match:
            reader = Parser(statement);reader.pos=match.start(3)
            parameters=reader.read_balanced("(",")");reader.skip_ws()
            if reader.peek()==":":
                result=statement[reader.pos+1:].strip()
                names=[m.group(1) for part in split_top(parameters[1:-1],",") if (m:=re.match(r"\s*([A-Za-z_$][A-Za-z0-9_$]*)\s*\??\s*:",part))]
                method_parameters.setdefault(match.group(1),[]).extend(names)
                normalized.append(match.group(1)+(match.group(2) or "")+": "+parameters+" => "+result)
                continue
        normalized.append(statement)
    body=";".join(normalized)+";"
    node = {"open": False, "keys": {}, "extends": [], "union": [], "alias": None,"method_parameters":method_parameters}
    i = 0
    n = len(body)
    while i < n:
        while i < n and body[i].isspace():
            i += 1
        if i >= n:
            break
        if body[i] == ";":
            i += 1
            continue
        if body.startswith("[", i):
            node["open"] = True
            depth = 0
            while i < n:
                if body[i] in "\"'`":
                    q = body[i]
                    i += 1
                    while i < n:
                        if body[i] == "\\":
                            i += 2
                            continue
                        if body[i] == q:
                            i += 1
                            break
                        i += 1
                    continue
                if body[i] == "[":
                    depth += 1
                elif body[i] == "]":
                    depth -= 1
                elif body[i] == ";" and depth == 0:
                    i += 1
                    break
                i += 1
            continue
        if body[i] in "\"'`":
            q = body[i]
            i += 1
            start = i
            while i < n and body[i] != q:
                if body[i] == "\\":
                    i += 2
                    continue
                i += 1
            name = body[start:i]
            if i < n and body[i] == q:
                i += 1
        else:
            m = re.match(r"[A-Za-z_$][A-Za-z0-9_$]*", body[i:])
            if not m:
                i += 1
                continue
            name = m.group(0)
            i += len(name)
        while i < n and body[i].isspace():
            i += 1
        if i < n and body[i] == "?":
            i += 1
            while i < n and body[i].isspace():
                i += 1
        if i >= n or body[i] != ":":
            continue
        i += 1
        start = i
        angle = brace = paren = bracket = 0
        while i < n:
            c = body[i]
            if c in "\"'`":
                q = c
                i += 1
                while i < n:
                    if body[i] == "\\":
                        i += 2
                        continue
                    if body[i] == q:
                        i += 1
                        break
                    i += 1
                continue
            if body.startswith("=>", i):
                i += 2
                continue
            if c == "<":
                angle += 1
            elif c == ">":
                angle = max(0, angle - 1)
            elif c == "{":
                brace += 1
            elif c == "}":
                brace = max(0, brace - 1)
            elif c == "(":
                paren += 1
            elif c == ")":
                paren = max(0, paren - 1)
            elif c == "[":
                bracket += 1
            elif c == "]":
                bracket = max(0, bracket - 1)
            elif c in ";," and angle == brace == paren == bracket == 0:
                break
            i += 1
        type_src = body[start:i].strip()
        if i < n and body[i] in ";,":
            i += 1
        spec = classify_type(type_src, anon_nodes, "%s.%s" % (owner, name))
        node["keys"][name] = spec
    return node


def parse_declarations(text):
    nodes = {}
    pattern = re.compile(r"(?:export\s+)?(?:declare\s+)?(interface|type)\s+([A-Za-z_$][A-Za-z0-9_$]*)")
    for match in pattern.finditer(text):
        kind, name = match.group(1), match.group(2)
        parser = Parser(text)
        parser.pos = match.end()
        parser.skip_ws()
        type_parameters=[]
        if parser.startswith("<"):
            type_parameters=[p.strip() for p in split_top(parser.read_balanced("<", ">")[1:-1],",")]
            parser.skip_ws()
        extends = []
        extends_expressions=[]
        if kind == "interface" and parser.startswith("extends"):
            parser.pos += len("extends")
            start = parser.pos
            angle = brace = 0
            while parser.pos < parser.n:
                c = parser.peek()
                if c in "\"'`":
                    parser.skip_string()
                    continue
                if parser.startswith("=>"):
                    parser.pos += 2
                    continue
                if c == "<":
                    angle += 1
                elif c == ">":
                    angle = max(0, angle - 1)
                elif c == "{":
                    if angle == 0:
                        break
                    brace += 1
                elif c == "}":
                    brace = max(0, brace - 1)
                parser.pos += 1
            clause = text[start:parser.pos]
            for part in split_top(clause, ","):
                extends_expressions.append(part.strip())
                ref = base_name(part)
                if ref:
                    extends.append(ref)
        parser.skip_ws()
        if parser.startswith("{"):
            body = parser.read_balanced("{", "}")
            parsed = parse_object_body(body[1:-1], nodes, name)
            parsed["extends"] = extends
            parsed["extends_expressions"] = extends_expressions
            parsed["type_parameters"] = type_parameters
            if name in nodes and nodes[name].get("keys"):
                nodes[name]["keys"].update(parsed["keys"])
                nodes[name]["extends"].extend(extends)
                nodes[name]["open"] = nodes[name]["open"] or parsed["open"]
            else:
                nodes[name] = parsed
            continue
        if kind == "type":
            parser.skip_ws()
            if parser.startswith("="):
                parser.pos += 1
            start = parser.pos
            angle = brace = paren = bracket = 0
            while parser.pos < parser.n:
                c = parser.peek()
                if c in "\"'`":
                    parser.skip_string()
                    continue
                if parser.startswith("=>"):
                    parser.pos += 2
                    continue
                if c == "<":
                    angle += 1
                elif c == ">":
                    angle = max(0, angle - 1)
                elif c == "{":
                    brace += 1
                elif c == "}":
                    brace = max(0, brace - 1)
                elif c == "(":
                    paren += 1
                elif c == ")":
                    paren = max(0, paren - 1)
                elif c == "[":
                    bracket += 1
                elif c == "]":
                    bracket = max(0, bracket - 1)
                elif c == ";" and angle == brace == paren == bracket == 0:
                    break
                parser.pos += 1
            rhs = text[start:parser.pos].strip()
            node = {"open": False, "keys": {}, "extends": [], "union": [], "alias": None, "rhs": rhs, "type_parameters": type_parameters}
            if "&" in rhs or rhs.startswith("{"):
                members = split_top(rhs, "&")
                for member in members:
                    member = member.strip()
                    if member.startswith("{") and member.endswith("}"):
                        inner = parse_object_body(member[1:-1], nodes, name)
                        node["keys"].update(inner["keys"])
                        node["open"] = node["open"] or inner["open"]
                    else:
                        ref = base_name(member)
                        if ref:
                            node["extends"].append(ref)
                        else:
                            node["open"] = True
            elif "|" in rhs:
                refs = []
                spec = classify_type(rhs, nodes, name)
                for part in split_top(rhs, "|"):
                    ref = base_name(part.strip())
                    if ref and ref not in PRIMITIVES:
                        refs.append(ref)
                if refs and not spec["kinds"] and spec["node"] is None:
                    node["union"] = refs
                    # Brackets mark the union unresolved, so the primitive indexed arm is copied here.
                    if spec.get("indexed"):
                        node["loose_indexed"] = list(spec["indexed"])
                    # OptionId | OptionId[] has no primitive kinds of its own.
                    # Keep the array alternative on the alias instead of dropping it.
                    if spec.get("array"):
                        node["alias_spec"] = {
                            "kinds": [],
                            "refs": [],
                            "array": True,
                            "any": False,
                            "node": None,
                            "array_kinds": list(spec.get("array_kinds") or []),
                            "array_refs": list(spec.get("array_refs") or []),
                            "nested": bool(spec.get("nested")),
                            "nested_kinds": list(spec.get("nested_kinds") or []),
                            "nested_refs": list(spec.get("nested_refs") or []),
                        }
                else:
                    node["alias_spec"] = spec
            else:
                ref = base_name(rhs)
                if ref in PRIMITIVES:
                    kind = PRIMITIVES[ref]
                    node["alias_spec"] = {
                        "kinds": [] if kind == "any" else [kind],
                        "refs": [],
                        "array": False,
                        "any": kind == "any",
                        "node": None,
                    }
                elif ref:
                    node["alias"] = ref
                else:
                    node["alias_spec"] = classify_type(rhs, nodes, name)
            if name not in nodes:
                nodes[name] = node
    return nodes


def _primitive_alias(nodes, ref, depth=0):
    if depth > 6:
        return False
    target = nodes.get(ref)
    if not target:
        return False
    if target.get("keys") or target.get("union") or target.get("open") or target.get("loose_indexed"):
        return False
    if target.get("alias") and not target.get("alias_spec"):
        return _primitive_alias(nodes, target["alias"], depth + 1)
    spec = target.get("alias_spec") or {}
    if spec.get("any") or spec.get("array") or spec.get("nested") or spec.get("node") or spec.get("refs"):
        return False
    kinds = spec.get("kinds") or []
    return bool(kinds) and all(k in ("string", "number", "boolean", "null") for k in kinds)


def expand_loose_indexed(nodes):
    """Copy a primitive indexed-access arm onto its alias. Brackets leave that union unresolved."""
    for node in nodes.values():
        indexed = node.pop("loose_indexed", None)
        if not indexed:
            continue
        kinds = []
        refs = []
        ok = True
        for item in indexed:
            prop = ((nodes.get(item["type"]) or {}).get("keys") or {}).get(item["key"])
            if not prop or prop.get("any") or prop.get("array") or prop.get("nested") or prop.get("node"):
                ok = False
                break
            prop_kinds = [k for k in (prop.get("kinds") or []) if k != "any"]
            prop_refs = list(prop.get("refs") or [])
            if prop_refs:
                if not all(_primitive_alias(nodes, ref) for ref in prop_refs):
                    ok = False
                    break
            elif not prop_kinds or any(k not in ("string", "number", "boolean", "null") for k in prop_kinds):
                ok = False
                break
            kinds.extend(prop_kinds)
            refs.extend(prop_refs)
        if not ok or (not kinds and not refs):
            continue
        fresh = {
            "kinds": list(dict.fromkeys(kinds)),
            "refs": list(dict.fromkeys(refs)),
            "array": False,
            "any": False,
            "node": None,
            "array_kinds": [],
            "array_refs": [],
            "nested": False,
            "nested_kinds": [],
            "nested_refs": [],
        }
        existing = node.get("alias_spec")
        if existing:
            existing["kinds"] = list(dict.fromkeys(list(existing.get("kinds") or []) + fresh["kinds"]))
            existing["refs"] = list(dict.fromkeys(list(existing.get("refs") or []) + fresh["refs"]))
        else:
            node["alias_spec"] = fresh


_VALUE_KINDS = ["null", "number", "string"]


def _call_name_args(expr):
    expr = unwrap_parens(expr.strip())
    match = re.fullmatch(r"([A-Za-z_$][A-Za-z0-9_$]*)\s*<(.+)>", expr, flags=re.S)
    if not match:
        return None
    return match.group(1), [part.strip() for part in split_top(match.group(2), ",")]


def _value_kinds(nodes, expr):
    expr = unwrap_parens(expr.strip())
    if expr in ("number", "Number"):
        return ["number"]
    if expr in ("string", "String"):
        return ["string"]
    if expr in ("null", "undefined"):
        return ["null"]
    if expr in ("VAL", "OptionDataValue"):
        return list(_VALUE_KINDS)
    name = base_name(expr)
    rhs = (nodes.get(name) or {}).get("rhs") if name else None
    if not rhs:
        return None
    spec = classify_type(rhs, {}, name or "Value")
    kinds = [k for k in (spec.get("kinds") or []) if k in ("null", "number", "string", "boolean")]
    if not kinds:
        return None
    # Date is a host type. Keep the primitive arms and do not open the cell.
    if spec.get("refs") and not any(k in kinds for k in ("string", "number")):
        return None
    return sorted(set(kinds))


def _item_object_keys():
    scalar = {"kinds": ["number", "string"], "refs": [], "array": False, "any": False}
    return {
        "id": dict(scalar),
        "name": dict(scalar),
        "groupId": dict(scalar),
        "childGroupId": dict(scalar),
        "selected": {"kinds": ["boolean"], "refs": [], "array": False, "any": False},
        "value": {
            "kinds": list(_VALUE_KINDS),
            "refs": [],
            "array": True,
            "any": False,
            "array_kinds": list(_VALUE_KINDS),
        },
    }


def _alt_original(nodes, rhs):
    called = _call_name_args(rhs)
    if not called or called[0] not in ("ArrayLike", "Array", "ReadonlyArray") or len(called[1]) != 1:
        return None
    item_name = base_name(called[1][0])
    if item_name not in ("ORIITEM", "OptionDataItemOriginal"):
        return None
    item_rhs = (nodes.get("OptionDataItemOriginal") or {}).get("rhs") or ""
    parts = [unwrap_parens(part.strip()) for part in split_top(item_rhs, "|")]
    if not any((base_name(part) or "").startswith("OptionDataItemObject") for part in parts):
        return None
    return {
        "name": "original",
        "container": "array",
        "element": {
            "kinds": list(_VALUE_KINDS),
            "array": True,
            "array_kinds": list(_VALUE_KINDS),
            "object_keys": _item_object_keys(),
        },
    }


def _alt_object_rows(nodes, rhs):
    called = _call_name_args(rhs)
    if not called or called[0] not in ("Array", "ReadonlyArray") or len(called[1]) != 1:
        return None
    inner = _call_name_args(called[1][0])
    if not inner or inner[0] != "Dictionary" or len(inner[1]) != 1:
        return None
    kinds = _value_kinds(nodes, inner[1][0])
    if not kinds:
        return None
    return {
        "name": "objectRows",
        "container": "list",
        "element": {"container": "dictionary", "value_kinds": kinds},
    }


def _alt_array_rows(nodes, rhs):
    called = _call_name_args(rhs)
    if not called or called[0] not in ("Array", "ReadonlyArray") or len(called[1]) != 1:
        return None
    inner = _call_name_args(called[1][0])
    if not inner or inner[0] not in ("Array", "ReadonlyArray") or len(inner[1]) != 1:
        return None
    kinds = _value_kinds(nodes, inner[1][0])
    if not kinds:
        return None
    return {
        "name": "arrayRows",
        "container": "list",
        "element": {"container": "array", "kinds": kinds},
    }


def _alt_keyed(nodes, rhs):
    called = _call_name_args(rhs)
    if not called or called[0] != "Dictionary" or len(called[1]) != 1:
        return None
    inner = _call_name_args(called[1][0])
    if not inner or inner[0] not in ("ArrayLike", "Array", "ReadonlyArray") or len(inner[1]) != 1:
        return None
    kinds = _value_kinds(nodes, inner[1][0])
    if not kinds:
        return None
    return {
        "name": "keyedColumns",
        "container": "dictionary",
        "value": {"container": "array", "kinds": kinds, "scalar_atomic": False},
    }


def _alt_typed(nodes, rhs):
    called = _call_name_args(rhs)
    if not called or called[0] not in ("ArrayLike", "Array", "ReadonlyArray") or len(called[1]) != 1:
        return None
    if _value_kinds(nodes, called[1][0]) != ["number"]:
        return None
    return {"name": "typedArray", "container": "array", "kinds": ["number"]}


_SOURCE_BUILDERS = {
    "OptionSourceDataOriginal": _alt_original,
    "OptionSourceDataObjectRows": _alt_object_rows,
    "OptionSourceDataArrayRows": _alt_array_rows,
    "OptionSourceDataKeyedColumns": _alt_keyed,
    "OptionSourceDataTypedArray": _alt_typed,
}


def recognize_option_source_data(nodes):
    """Describe OptionSourceData as its five declared shapes.

    The generic alias chain otherwise collapses to an open object, which rejects
    a list of row objects. Recognition follows those aliases. A mismatch leaves
    the parsed node unchanged.
    """
    root = nodes.get("OptionSourceData")
    rhs = (root or {}).get("rhs")
    if not rhs:
        return
    names = []
    for part in split_top(rhs, "|"):
        name = base_name(part)
        if not name:
            return
        names.append(name)
    alternatives = []
    for name in names:
        builder = _SOURCE_BUILDERS.get(name)
        child_rhs = (nodes.get(name) or {}).get("rhs")
        if builder is None or not child_rhs:
            return
        alt = builder(nodes, child_rhs)
        if alt is None:
            return
        alternatives.append(alt)
    required = {"original", "objectRows", "arrayRows", "keyedColumns", "typedArray"}
    if {alt["name"] for alt in alternatives} != required:
        return
    root["union"] = []
    root["alias"] = None
    root["alias_spec"] = None
    root["open"] = False
    root["alternatives"] = alternatives


def resolve(nodes, name, stack):
    node = nodes.get(name)
    if node is None:
        return None
    if node.get("_resolved"):
        return node
    if name in stack:
        node["_resolved"] = True
        return node
    stack.append(name)
    keys = {}
    open_ = False
    prims = set()
    parents = list(node.get("extends") or [])
    if node.get("alias"):
        parents.append(node["alias"])
    for parent in node.get("union") or []:
        parents.append(parent)
    if node.get("alias_spec"):
        prims.update(k for k in (node["alias_spec"].get("kinds") or []) if k != "any")
        for ref in node["alias_spec"].get("refs") or []:
            parents.append(ref)
        if node["alias_spec"].get("any"):
            open_ = True
    # number | number[] is one alias. The array alternative belongs to that
    # alias, not to every property whose own type is a scalar number.
    alias_spec = node.get("alias_spec") or {}
    value_array = bool(alias_spec.get("array"))
    array_kinds = set(alias_spec.get("array_kinds") or [])
    nested = bool(alias_spec.get("nested"))
    nested_kinds = set(alias_spec.get("nested_kinds") or [])
    for ref in alias_spec.get("array_refs") or []:
        resolved_element = resolve(nodes, ref, stack)
        if resolved_element is None:
            continue
        array_kinds.update(resolved_element.get("primitives") or [])
    for ref in alias_spec.get("nested_refs") or []:
        resolved_element = resolve(nodes, ref, stack)
        if resolved_element is None:
            continue
        nested_kinds.update(resolved_element.get("primitives") or [])
    alias_name = node.get("alias")
    specs_for = {}
    for parent in parents:
        resolved = resolve(nodes, parent, stack)
        if resolved is None:
            open_ = True
            continue
        if alias_name and parent == alias_name:
            value_array = value_array or bool(resolved.get("array"))
            array_kinds.update(resolved.get("array_kinds") or [])
            nested = nested or bool(resolved.get("nested"))
            nested_kinds.update(resolved.get("nested_kinds") or [])
        open_ = open_ or resolved.get("open", False)
        prims.update(resolved.get("primitives") or [])
        for key, spec in resolved.get("keys", {}).items():
            specs_for.setdefault(key, []).append(spec)
            keys[key] = spec
    for key, spec in node.get("keys", {}).items():
        specs_for.setdefault(key, []).append(spec)
        keys[key] = spec
    if node.get("union"):
        for key, group in specs_for.items():
            if len(group) > 1 and any(g != group[0] for g in group[1:]):
                keys[key] = {"kinds": [], "refs": [], "array": True, "any": True, "node": None}
    node["keys"] = keys
    node["primitives"] = sorted(prims)
    node["open"] = open_ or node.get("open", False)
    node["array"] = bool(value_array)
    node["array_kinds"] = sorted(array_kinds)
    node["nested"] = bool(nested)
    node["nested_kinds"] = sorted(k for k in nested_kinds if k and k != "any")
    node["_resolved"] = True
    stack.pop()
    return node


def expand_nested_specs(nodes):
    def expand(spec):
        refs = list(spec.get("nested_refs") or [])
        if not refs:
            return
        kinds = set(spec.get("nested_kinds") or [])
        for ref in refs:
            node = nodes.get(ref)
            if node is None:
                continue
            kinds.update(k for k in (node.get("primitives") or []) if k and k != "any")
        spec["nested_kinds"] = sorted(kinds)

    for node in nodes.values():
        expand(node)
        for spec in (node.get("keys") or {}).values():
            expand(spec)


def component_array(spec):
    if spec.get("any") or not spec.get("array"):
        return False
    refs = spec.get("refs") or []
    if spec.get("node") and not refs:
        return False
    if not refs:
        return False
    return all(ref.endswith("Option") or ref.endswith("Unit") or ref.startswith("Series") or ref.endswith("ComponentOption") for ref in refs)


def reachable(nodes, roots):
    seen = set()
    stack = list(roots)
    while stack:
        name = stack.pop()
        if name in seen or name not in nodes:
            continue
        seen.add(name)
        node = nodes[name]
        for parent in (node.get("extends") or []) + (node.get("union") or []):
            stack.append(parent)
        if node.get("alias"):
            stack.append(node["alias"])
        for spec in node.get("keys", {}).values():
            for ref in spec.get("refs") or []:
                stack.append(ref)
            for ref in spec.get("array_refs") or []:
                stack.append(ref)
            for ref in spec.get("nested_refs") or []:
                stack.append(ref)
            if spec.get("node"):
                stack.append(spec["node"])
    return seen


def series_map(nodes):
    registered = nodes.get("RegisteredSeriesOption")
    out = {}
    if not registered:
        return out
    for key, spec in registered.get("keys", {}).items():
        refs = spec.get("refs") or []
        if refs:
            out[key] = refs[0]
    return out


def main():
    if len(sys.argv) != 3:
        raise SystemExit("usage: extract_echarts_option_schema.py shared.d.ts out.json")
    text = strip_comments(open(sys.argv[1], encoding="utf-8").read())
    global STRING_TUPLE_CONSTS
    STRING_TUPLE_CONSTS = collect_string_tuple_consts(text)
    expected_tuples = {"ICON_TYPES", "ICON_TYPES$1", "ICON_TYPES$2", "TITLE_TYPES"}
    if not expected_tuples <= STRING_TUPLE_CONSTS or "dimPermutations" in STRING_TUPLE_CONSTS:
        raise SystemExit("string tuple consts: %s" % sorted(STRING_TUPLE_CONSTS))
    nodes = parse_declarations(text)
    expand_loose_indexed(nodes)
    recognize_option_source_data(nodes)
    for name in list(nodes):
        resolve(nodes, name, [])
    # ECharts 6.1 runtime accepts registered custom-series painter names.
    # The pinned declaration omits this native string form; do not evaluate it.
    for name in ("CustomSeriesOption", "CustomSeriesOption$1"):
        spec = nodes.get(name, {}).get("keys", {}).get("renderItem")
        if spec is not None:
            spec["kinds"] = sorted(set(spec.get("kinds", [])) | {"string"})
    expand_nested_specs(nodes)
    for name in ROOTS_CLOSED:
        if name in nodes:
            nodes[name]["open"] = False
            nodes[name]["extension_index"] = True
    smap = series_map(nodes)
    any_keys = {}
    for type_name in smap.values():
        node = nodes.get(type_name)
        if not node:
            continue
        for key in node.get("keys", {}):
            any_keys[key] = {"kinds": [], "refs": [], "array": False, "any": True, "node": None}
    nodes["SeriesAny"] = {"open": False, "keys": any_keys, "extends": [], "union": [], "alias": None}
    if "EChartsOption" in nodes:
        for spec in nodes["EChartsOption"]["keys"].values():
            spec["component_array"] = component_array(spec)
    keep = reachable(nodes, ["EChartsOption", "SeriesAny"] + list(smap.values()))
    slim = {}
    for name in sorted(keep):
        node = nodes[name]
        keys = {}
        for key in sorted(node.get("keys", {})):
            spec = node["keys"][key]
            item = {
                "kinds": spec.get("kinds") or [],
                "refs": spec.get("refs") or [],
                "array": bool(spec.get("array")),
                "any": bool(spec.get("any")),
            }
            if spec.get("node"):
                item["node"] = spec["node"]
            if spec.get("component_array"):
                item["component_array"] = True
            if spec.get("nested"):
                item["nested"] = True
            if spec.get("nested_kinds"):
                item["nested_kinds"] = spec["nested_kinds"]
            if spec.get("nested_refs"):
                item["nested_refs"] = spec["nested_refs"]
            keys[key] = item
        slim_node = {"open": bool(node.get("open")), "keys": keys}
        if node.get("array"):
            slim_node["array"] = True
        if node.get("array_kinds"):
            slim_node["array_kinds"] = node["array_kinds"]
        if node.get("nested"):
            slim_node["nested"] = True
        if node.get("nested_kinds"):
            slim_node["nested_kinds"] = node["nested_kinds"]
        if node.get("primitives"):
            slim_node["primitives"] = node["primitives"]
        if node.get("alternatives"):
            slim_node["alternatives"] = node["alternatives"]
        slim[name] = slim_node
    payload = {
        "echarts": ECHARTS_VERSION,
        "source": "echarts@6.1.0/types/dist/shared.d.ts",
        "license": "Apache-2.0",
        "generated_by": "dev/tools/extract_echarts_option_schema.py",
        "root": "EChartsOption",
        "series_any": "SeriesAny",
        "series_types": smap,
        "axis_components": ["xAxis", "yAxis", "radiusAxis", "angleAxis", "singleAxis", "parallelAxis"],
        "nodes": slim,
    }
    root_keys = set(slim["EChartsOption"]["keys"])
    required = {"series", "xAxis", "yAxis", "title", "legend", "tooltip", "grid", "aria", "dataZoom", "visualMap", "toolbox", "backgroundColor", "color", "textStyle", "media", "dataset"}
    missing = required - root_keys
    if missing:
        raise SystemExit("root missing %s" % sorted(missing))
    if "legned" in root_keys:
        raise SystemExit("typo key present")
    line = slim[smap["line"]]["keys"]
    bar = slim[smap["bar"]]["keys"]
    for key in ("smooth", "step", "lineStyle", "markLine", "name", "type", "data", "emphasis"):
        if key not in line:
            raise SystemExit("line missing %s" % key)
    if "barWidth" in line:
        raise SystemExit("line should not contain barWidth")
    for key in ("barWidth", "barGap", "markLine"):
        if key not in bar:
            raise SystemExit("bar missing %s" % key)
    title = slim["TitleOption"]["keys"]
    if "text" not in title or "left" not in title:
        raise SystemExit("title keys incomplete: %s" % sorted(title)[:20])
    tooltip = slim["TooltipOption"]["keys"]
    if "trigger" not in tooltip or "formatter" not in tooltip:
        raise SystemExit("tooltip keys incomplete")
    grid = slim["GridOption"]["keys"]
    if "containLabel" not in grid:
        raise SystemExit("grid keys incomplete")
    aria = slim["AriaOption"]["keys"]
    if "decal" not in aria or "enabled" not in aria:
        raise SystemExit("aria keys incomplete")
    decal_node = aria["decal"].get("node")
    if not decal_node or "show" not in slim[decal_node]["keys"]:
        raise SystemExit("aria.decal.show missing")
    if "maxWidth" not in slim.get("MediaQuery", {}).get("keys", {}):
        raise SystemExit("MediaQuery.maxWidth missing")
    if "color" not in slim.get("ItemStyleOption", {}).get("keys", {}):
        raise SystemExit("ItemStyleOption.color missing")
    if not slim["EChartsOption"]["keys"]["series"].get("component_array"):
        raise SystemExit("series is not a component array")
    if slim["EChartsOption"]["keys"]["color"].get("component_array"):
        raise SystemExit("color must stay a value array")
    for alias in ("ModelFinderIndexQuery", "ModelFinderIdQuery", "ModelFinderNameQuery"):
        if alias not in slim or not slim[alias].get("array"):
            raise SystemExit("%s lost its array alternative" % alias)
        if "number" not in (slim[alias].get("primitives") or []):
            raise SystemExit("%s lost number" % alias)
    series_index = line.get("xAxisIndex")
    if series_index != {"kinds": ["number"], "refs": [], "array": False, "any": False}:
        raise SystemExit("series xAxisIndex must stay a scalar number: %s" % series_index)
    if line.get("yAxisIndex") != series_index:
        raise SystemExit("series yAxisIndex must stay a scalar number")
    zoom_index = None
    for candidate in ("InsideDataZoomOption", "SliderDataZoomOption", "DataZoomOption"):
        spec = slim.get(candidate, {}).get("keys", {}).get("xAxisIndex")
        if spec:
            zoom_index = spec
            break
    if zoom_index is None or "ModelFinderIndexQuery" not in (zoom_index.get("refs") or []):
        raise SystemExit("dataZoom xAxisIndex is not a ModelFinderIndexQuery")
    if zoom_index.get("array"):
        raise SystemExit("dataZoom xAxisIndex must keep the array alternative on the alias")
    if slim["ModelFinderIndexQuery"].get("array_kinds") != ["number"]:
        raise SystemExit("index queries must restrict arrays to numbers")
    if slim["ZRLineType"].get("array_kinds") != ["number"]:
        raise SystemExit("line dash arrays must restrict arrays to numbers")
    id_elements = slim["ModelFinderIdQuery"].get("array_kinds")
    if id_elements != ["number", "string"]:
        raise SystemExit("id queries lost array element kinds: %s" % id_elements)
    lines_coords = slim.get("LinesCoords") or {}
    if lines_coords.get("nested_kinds") != ["number"] or not lines_coords.get("nested"):
        raise SystemExit("LinesCoords must stay number[][]: %s" % lines_coords)
    if lines_coords.get("array_kinds") or lines_coords.get("primitives"):
        raise SystemExit("LinesCoords must not accept a flat or scalar number")
    bounds = slim.get("GeoOption", {}).get("keys", {}).get("boundingCoords")
    if not bounds or not bounds.get("nested") or bounds.get("nested_kinds") != ["number"] or bounds.get("kinds"):
        raise SystemExit("boundingCoords must stay number[][]: %s" % bounds)
    points = slim.get("LabelLayoutOption", {}).get("keys", {}).get("labelLinePoints")
    if not points or not points.get("nested") or points.get("kinds"):
        raise SystemExit("labelLinePoints must stay number[][]: %s" % points)
    piped = slim.get("PipedDataTransformOption") or {}
    if not piped.get("array") or piped.get("array_kinds") or piped.get("nested") or "type" not in (piped.get("keys") or {}):
        raise SystemExit("dataset transform pipes must stay an array of option objects")
    layer = slim.get("EChartsOption", {}).get("keys", {}).get("colorLayer")
    if (
        not layer
        or not layer.get("nested")
        or layer.get("refs")
        or layer.get("kinds")
        or layer.get("nested_refs") != ["ZRColor"]
        or "string" not in (layer.get("nested_kinds") or [])
        or "ZRColor" not in slim
    ):
        raise SystemExit("colorLayer must stay ZRColor[][] without a scalar color: %s" % layer)
    loose = slim.get("DimensionDefinitionLoose") or {}
    if "string" not in (loose.get("primitives") or []):
        raise SystemExit("DimensionDefinitionLoose lost the dimension name: %s" % loose.get("primitives"))
    for key in ("name", "type", "displayName"):
        if key not in (loose.get("keys") or {}):
            raise SystemExit("DimensionDefinitionLoose lost %s" % key)
    if loose.get("open"):
        raise SystemExit("DimensionDefinitionLoose must stay closed")
    source = slim.get("OptionSourceData") or {}
    alt_names = [alt.get("name") for alt in (source.get("alternatives") or [])]
    if alt_names != ["original", "objectRows", "arrayRows", "keyedColumns", "typedArray"]:
        raise SystemExit("OptionSourceData alternatives: %s" % alt_names)
    if source.get("open") or source.get("keys") or source.get("primitives"):
        raise SystemExit("OptionSourceData must stay a closed source union")
    dims = (slim.get("DatasetOption") or {}).get("keys", {}).get("dimensions") or {}
    if not dims.get("array") or "DimensionDefinitionLoose" not in (dims.get("refs") or []):
        raise SystemExit("dataset.dimensions must stay an array of DimensionDefinitionLoose: %s" % dims)
    src = (slim.get("DatasetOption") or {}).get("keys", {}).get("source") or {}
    if src.get("array") or src.get("any") or "OptionSourceData" not in (src.get("refs") or []):
        raise SystemExit("dataset.source must reference OptionSourceData: %s" % src)
    for name in ("IconType", "IconType$1", "IconType$2"):
        node = slim.get(name) or {}
        if node.get("open") or node.get("keys") or node.get("primitives") != ["string"]:
            raise SystemExit("%s must be a closed string union: %s" % (name, node))
    for feature, ref in (
        ("ToolboxBrushFeatureOption", "IconType"),
        ("ToolboxDataZoomFeatureOption", "IconType$1"),
        ("ToolboxMagicTypeFeatureOption", "IconType$2"),
    ):
        spec = (slim.get(feature) or {}).get("keys", {}).get("type") or {}
        if spec.get("any") or not spec.get("array") or ref not in (spec.get("refs") or []):
            raise SystemExit("%s.type must reference %s as a string array: %s" % (feature, ref, spec))
    with open(sys.argv[2], "w", encoding="utf-8", newline="\n") as handle:
        json.dump(payload, handle, separators=(",", ":"), sort_keys=True)
        handle.write("\n")
    print("nodes", len(slim), "root", len(root_keys), "series", len(smap))


if __name__ == "__main__":
    main()
