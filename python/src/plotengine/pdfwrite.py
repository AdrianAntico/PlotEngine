"""Direct vector PDF for one PlotEngine chart.

The page is PDF path and text operators. It does not embed a raster image.
Signed-zero and binary64 values are stored as text in the document information
dictionary, using the same Python repr the chart cache uses.
"""
from __future__ import annotations

import math
import os
import tempfile
from dataclasses import dataclass
from pathlib import Path

from .slides import SlidesError, _count_numbers, _signed
from .vector_scene import vector_scene


class PDFError(Exception):
    """A pdf/1 refusal. The message starts with the contract code."""

    def __init__(self, code: str, message: str):
        self.code = code
        super().__init__(code + ': ' + message)


def _points(value, name):
    if isinstance(value, bool) or not isinstance(value, int) or value <= 0:
        raise PDFError('PDF_FRAME', name + ' requires a positive integer point size')
    return value


def _flag(value, name):
    if type(value) is not bool:
        raise PDFError('PDF_UNSUPPORTED', name + ' requires a boolean')
    return value


@dataclass(frozen=True)
class PDFParams:
    """A vector PDF page.

    ``width`` and ``height`` are positive integers in PDF points (1/72 inch).
    ``title`` draws the chart title inside the page when the chart has one.
    Floats, booleans and None are refused for the page size.
    """

    path: str
    width: int
    height: int
    title: bool = False

    def __post_init__(self):
        if not isinstance(self.path, str) or not self.path:
            raise PDFError('PDF_TARGET', 'PDFParams.path requires a file path')
        object.__setattr__(self, 'width', _points(self.width, 'PDFParams.width'))
        object.__setattr__(self, 'height', _points(self.height, 'PDFParams.height'))
        object.__setattr__(self, 'title', _flag(self.title, 'PDFParams.title'))


_ACCEPTANCE = (
    'LibreOffice evidence only. This writer does not claim Microsoft Office or Windows acceptance.'
)


def SavePDF(component, PDFParams):
    """Write one chart to a vector PDF.

    The page is drawn from the chart's retained values. There is no raster
    screenshot and no embedded bitmap.
    """
    params = PDFParams
    if not isinstance(params, globals()['PDFParams']):
        ident = 'chart'
        raise PDFError('PDF_FRAME', ident + ': PDFParams requires PDFParams(...)')
    try:
        scene, info = vector_scene(component, params.width, params.height, title=params.title)
    except SlidesError as error:
        detail = str(error).split(': ', 1)[1] if ': ' in str(error) else str(error)
        raise PDFError(error.code, detail) from error
    if not scene.ops:
        raise PDFError('PDF_UNSUPPORTED', info['component_id'] + ': chart produced no vector marks')
    payload = _pdf(scene, info)
    path = Path(params.path)
    path.parent.mkdir(parents=True, exist_ok=True)
    fd, tmp = tempfile.mkstemp(dir=path.parent, suffix='.pdf.tmp')
    os.close(fd)
    try:
        Path(tmp).write_bytes(payload)
        os.replace(tmp, path)
    finally:
        if Path(tmp).exists():
            Path(tmp).unlink()
    plan = info.get('plan')
    exact = _count_numbers(plan) if plan and plan.get('mode') else list(scene.values)
    return {
        'contract': 'pdf/1',
        'engine': 'PlotEngine',
        'executor': 'python',
        'component_id': info['component_id'],
        'component_kind': info['family'],
        'placement': 'vector',
        'office_chart': info.get('office_chart'),
        'representation': info.get('representation'),
        'fallback_reason': info.get('reason'),
        'page': {'width': params.width, 'height': params.height},
        'path': str(path),
        'vector': True,
        'raster': False,
        'numeric': {
            'exact_values': len(exact),
            'signed_zero': sum(1 for value in exact if _signed(value)),
            'missing': 0 if not plan else int(plan.get('missing') or 0),
        },
        'not_represented': list(info.get('not_represented') or []),
        'acceptance': {'claim': 'none', 'evidence': 'LibreOffice', 'note': _ACCEPTANCE},
    }


def _pdf(scene, info):
    commands = []
    height = scene.height

    def y_of(value):
        return height - value

    def color(channels, stroke):
        rgb = channels or (0, 0, 0)
        red, green, blue = [max(0, min(255, int(channel))) / 255 for channel in rgb[:3]]
        commands.append('%.4f %.4f %.4f %s' % (red, green, blue, 'RG' if stroke else 'rg'))

    def paint(op, close=False):
        if op.get('fill') is not None:
            color(op['fill'], False)
        if op.get('stroke') is not None:
            color(op['stroke'], True)
            commands.append('%.3f w' % float(op.get('sw') or 1))
        if close:
            commands.append('h')
        filled = op.get('fill') is not None
        stroked = op.get('stroke') is not None
        if filled and stroked:
            commands.append('B')
        elif filled:
            commands.append('f')
        elif stroked:
            commands.append('S')
        else:
            commands.append('n')

    for op in scene.ops:
        kind = op['op']
        if kind == 'rect':
            commands.append('%.3f %.3f %.3f %.3f re' % (
                op['x'], y_of(op['y'] + max(op['h'], 0)), max(op['w'], 0), max(op['h'], 0),
            ))
            paint(op)
        elif kind in ('line', 'polygon'):
            points = op['points']
            commands.append('%.3f %.3f m' % (points[0][0], y_of(points[0][1])))
            for x_pos, y_pos in points[1:]:
                commands.append('%.3f %.3f l' % (x_pos, y_of(y_pos)))
            paint(op, close=kind == 'polygon')
        elif kind == 'circle':
            steps = 24
            ring = []
            for step in range(steps):
                theta = 2 * math.pi * step / steps
                ring.append((op['x'] + op['r'] * math.cos(theta), op['y'] + op['r'] * math.sin(theta)))
            commands.append('%.3f %.3f m' % (ring[0][0], y_of(ring[0][1])))
            for x_pos, y_pos in ring[1:]:
                commands.append('%.3f %.3f l' % (x_pos, y_of(y_pos)))
            paint(op, close=True)
        elif kind == 'text':
            size = float(op['size'])
            width = len(op['text']) * size * 0.5
            x_pos = op['x']
            if op.get('anchor') == 'middle':
                x_pos -= width / 2
            elif op.get('anchor') == 'end':
                x_pos -= width
            color(op.get('fill'), False)
            commands.append('BT /F1 %.2f Tf 1 0 0 1 %.3f %.3f Tm %s Tj ET' % (
                size, x_pos, y_of(op['y'] + size * 0.85), _literal(op['text']),
            ))
    stream = ('\n'.join(commands) + '\n').encode('ascii')
    values = ' '.join(repr(value) if isinstance(value, float) else repr(float(value)) for value in scene.values)
    objects = []
    objects.append(b'<< /Type /Catalog /Pages 2 0 R >>')
    objects.append(b'<< /Type /Pages /Count 1 /Kids [3 0 R] >>')
    objects.append(
        (b'<< /Type /Page /Parent 2 0 R /MediaBox [0 0 %.3f %.3f] /Contents 4 0 R /Resources << /Font << /F1 5 0 R >> >> >>' % (
            scene.width, scene.height,
        ))
    )
    objects.append(b'<< /Length %d >>\nstream\n' % len(stream) + stream + b'endstream')
    objects.append(b'<< /Type /Font /Subtype /Type1 /BaseFont /Helvetica >>')
    objects.append(
        (
            '<< /Title ' + _literal(info.get('family') or 'PlotEngine')
            + ' /Creator (PlotEngine) /PlotEngineValues ' + _literal(values)
            + ' /PlotEngineEvidence ' + _literal(_ACCEPTANCE) + ' >>'
        ).encode('ascii')
    )
    chunks = [b'%PDF-1.4\n%\xe2\xe3\xcf\xd3\n']
    offsets = [0]
    for index, body in enumerate(objects, start=1):
        offsets.append(sum(len(chunk) for chunk in chunks))
        chunks.append(b'%d 0 obj\n' % index + body + b'\nendobj\n')
    xref = sum(len(chunk) for chunk in chunks)
    xref_lines = [b'xref\n0 %d\n' % (len(objects) + 1), b'0000000000 65535 f \n']
    for offset in offsets[1:]:
        xref_lines.append(b'%010d 00000 n \n' % offset)
    trailer = (
        b'trailer\n<< /Size %d /Root 1 0 R /Info 6 0 R >>\nstartxref\n%d\n%%%%EOF\n' % (
            len(objects) + 1, xref,
        )
    )
    return b''.join(chunks + xref_lines + [trailer])


def _literal(value):
    raw = str(value).encode('cp1252', errors='replace')
    chars = ['(']
    for byte in raw:
        if byte in (ord('\\'), ord('('), ord(')')):
            chars.append('\\' + chr(byte))
        elif byte < 32 or byte > 126:
            chars.append('\\%03o' % byte)
        else:
            chars.append(chr(byte))
    chars.append(')')
    return ''.join(chars)
