# Extract option-key metadata from the Apache ECharts 6.1.0 TypeScript types.
# The pinned renderer is echarts.min.js 6.1.0. This script does not vendor the
# declaration file. Regenerate with the matching shared.d.ts:
#   python tools/extract_echarts_option_schema.py shared.d.ts inst/schema/echarts-option-6.1.0.json
# Source used for 0.3.0:
#   https://cdn.jsdelivr.net/npm/echarts@6.1.0/types/dist/shared.d.ts
# Apache ECharts is Apache-2.0. The output is key and type metadata, not the declaration text.

import json
import re
import sys

ECHARTS_VERSION = "6.1.0"
ROOTS_CLOSED = ("EChartsOption", "ECBasicOption", "ECUnitOption")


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
    return {"kinds": [], "refs": [], "array": False, "any": False, "node": None}


def add_kind(spec, kind):
    if kind and kind not in spec["kinds"]:
        spec["kinds"].append(kind)


def add_ref(spec, ref):
    if ref and ref not in spec["refs"]:
        spec["refs"].append(ref)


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
        while part.endswith("[]"):
            spec["array"] = True
            part = unwrap_parens(part[:-2].strip())
        m = re.fullmatch(r"(?:Array|ReadonlyArray)\s*<(.+)>", part, flags=re.S)
        if m:
            spec["array"] = True
            part = m.group(1).strip()
        if part.startswith("{") and part.endswith("}"):
            node_id = unique_node(anon_nodes, owner)
            anon_nodes[node_id] = parse_object_body(part[1:-1], anon_nodes, node_id)
            spec["node"] = node_id
            continue
        if part.startswith("(") and "=>" in part:
            add_kind(spec, "function")
            continue
        if "keyof " in part:
            add_kind(spec, "string")
            continue
        if "=>" in part or "[" in part or "&" in part or "<" in part and base_name(part) is None:
            # Indexed access, intersections, and unresolved generics accept the value.
            unresolved = True
            continue
        mapped = re.fullmatch(r"['\"](.*)['\"]", part)
        if mapped:
            add_kind(spec, "string")
            continue
        if part in PRIMITIVES:
            add_kind(spec, PRIMITIVES[part])
            continue
        if re.fullmatch(r"-?\d+(\.\d+)?", part):
            add_kind(spec, "number")
            continue
        ref = base_name(part)
        if ref and ref in PRIMITIVES:
            add_kind(spec, PRIMITIVES[ref])
            continue
        if ref:
            add_ref(spec, ref)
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
    signatures = [part.strip() for part in body.split(";") if part.strip()]
    if signatures and all(part.startswith("(") for part in signatures):
        return {
            "open": False,
            "keys": {},
            "extends": [],
            "union": [],
            "alias": None,
            "alias_spec": {"kinds": ["function"], "refs": [], "array": False, "any": False, "node": None},
        }
    node = {"open": False, "keys": {}, "extends": [], "union": [], "alias": None}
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
        if parser.startswith("<"):
            parser.read_balanced("<", ">")
            parser.skip_ws()
        extends = []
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
                ref = base_name(part)
                if ref:
                    extends.append(ref)
        parser.skip_ws()
        if parser.startswith("{"):
            body = parser.read_balanced("{", "}")
            parsed = parse_object_body(body[1:-1], nodes, name)
            parsed["extends"] = extends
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
            node = {"open": False, "keys": {}, "extends": [], "union": [], "alias": None}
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
    specs_for = {}
    for parent in parents:
        resolved = resolve(nodes, parent, stack)
        if resolved is None:
            open_ = True
            continue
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
    node["_resolved"] = True
    stack.pop()
    return node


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
    nodes = parse_declarations(text)
    for name in list(nodes):
        resolve(nodes, name, [])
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
            keys[key] = item
        slim_node = {"open": bool(node.get("open")), "keys": keys}
        if node.get("primitives"):
            slim_node["primitives"] = node["primitives"]
        slim[name] = slim_node
    payload = {
        "echarts": ECHARTS_VERSION,
        "source": "echarts@6.1.0/types/dist/shared.d.ts",
        "license": "Apache-2.0",
        "generated_by": "tools/extract_echarts_option_schema.py",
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
    with open(sys.argv[2], "w", encoding="utf-8", newline="\n") as handle:
        json.dump(payload, handle, separators=(",", ":"), sort_keys=True)
        handle.write("\n")
    print("nodes", len(slim), "root", len(root_keys), "series", len(smap))


if __name__ == "__main__":
    main()
