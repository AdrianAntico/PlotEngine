"""Painted data labels keep signed zero and binary64 text.

LibreOffice 24.2 is evidence that the label string survives a convert to PDF.
It is not Microsoft Office and it is not Windows. The axis tick 0 may remain.
"""
import subprocess
import tempfile
import zipfile
from pathlib import Path

import polars as pl
from lxml import etree

import plotengine as pe
from plotengine.documents import AddToDocument, DocumentParams
from plotengine.pdfwrite import PDFParams, SavePDF
from plotengine.slides import AddToSlide, PptxFrameParams, SlideTargetParams
from pptx import Presentation

A = '{http://schemas.openxmlformats.org/drawingml/2006/main}'
C = '{http://schemas.openxmlformats.org/drawingml/2006/chart}'
EMU_W = 5486400
EMU_H = 3200400


def office_binary():
    import os
    import shutil
    return shutil.which('soffice.com' if os.name == 'nt' else 'soffice') or 'soffice'


def _bars():
    chart = pe.Bars(
        pl.DataFrame({'q': ['Q1', 'Q4', 'Q2'], 'tonnes': [12.5, -0.0, 0.30000000000000004]}),
        x='q',
        y='tonnes',
    )
    assert chart._option['series'][0]['label']['show'] is True
    return chart


def _label_texts(xml):
    root = etree.fromstring(xml)
    return [node.text for node in root.findall('.//' + C + 'dLbl//' + A + 't')]


def _show_val(xml):
    root = etree.fromstring(xml)
    return [node.get('val') for node in root.findall('.//' + C + 'showVal')]


def test_office_labels_are_the_supplied_text(tmp_path):
    chart = _bars()
    docx = tmp_path / 'bars.docx'
    AddToDocument(chart, DocumentParams=DocumentParams(str(docx), 0, EMU_W, EMU_H))
    xml = zipfile.ZipFile(docx).read('word/charts/chart1.xml')
    assert _label_texts(xml) == ['12.5', '-0.0', '0.30000000000000004']
    assert _show_val(xml)
    assert set(_show_val(xml)) == {'0'}
    deck = tmp_path / 'bars.pptx'
    presentation = Presentation()
    presentation.slides.add_slide(presentation.slide_layouts[6])
    presentation.save(deck)
    AddToSlide(chart, SlideTargetParams(str(deck), 0), PptxFrameParams=PptxFrameParams(0, 0, EMU_W, EMU_H))
    slide_xml = zipfile.ZipFile(deck).read('ppt/charts/chart1.xml')
    assert _label_texts(slide_xml) == ['12.5', '-0.0', '0.30000000000000004']
    assert set(_show_val(slide_xml)) == {'0'}


def test_pdf_and_vector_fallback_paint_the_supplied_text(tmp_path):
    chart = _bars()
    pdf = tmp_path / 'bars.pdf'
    SavePDF(chart, PDFParams=PDFParams(str(pdf), 612, 396))
    data = pdf.read_bytes()
    assert b'-0.0' in data
    assert b'0.30000000000000004' in data
    assert b'12.5' in data
    heat = pe.Heatmap(
        pl.DataFrame({'x': ['Mon', 'Tue'], 'y': ['A', 'A'], 'v': [-0.0, 0.30000000000000004]}),
        x='x', y='y', value='v',
    )
    docx = tmp_path / 'heat.docx'
    manifest = AddToDocument(heat, DocumentParams=DocumentParams(str(docx), 0, EMU_W, EMU_H))
    assert manifest['editability'] == 'native'
    assert manifest['objects'][0]['editability_class'] == 'native-table'
    document = zipfile.ZipFile(docx).read('word/document.xml').decode('utf-8')
    assert '<w:tbl' in document
    assert '-0.0' in document
    assert '0.30000000000000004' in document


def test_libreoffice_paints_the_signed_zero_label(tmp_path):
    """LibreOffice evidence only. The axis tick 0 may remain."""
    chart = _bars()
    docx = tmp_path / 'bars.docx'
    AddToDocument(chart, DocumentParams=DocumentParams(str(docx), 0, EMU_W, EMU_H))
    out = tmp_path / 'lo'
    out.mkdir()
    profile = Path(tempfile.mkdtemp(prefix='lo-profile-'))
    completed = subprocess.run(
        [
            office_binary(), '--headless', '--norestore', '--nolockcheck',
            '-env:UserInstallation=' + profile.resolve().as_uri(),
            '--convert-to', 'pdf', '--outdir', str(out), str(docx),
        ],
        check=False, capture_output=True, text=True, timeout=180,
    )
    assert completed.returncode == 0, completed.stderr
    rendered = out / 'bars.pdf'
    assert rendered.is_file() and rendered.stat().st_size > 1000
    text = subprocess.run(['pdftotext', '-layout', str(rendered), '-'], check=True, capture_output=True, text=True).stdout
    assert '-0.0' in text
    # pdftotext wraps the long binary64 label onto several lines.
    assert '0.300000' in text and '00000000' in text and '004' in text
    version = subprocess.run([office_binary(), '--version'], check=True, capture_output=True, text=True).stdout.strip()
    Path('/tmp/plotengine-signed-zero-label.txt').write_text(
        version + '\n' + text + '\nLibreOffice evidence only. Not Microsoft Office or Windows acceptance.\n',
        encoding='utf-8',
    )
