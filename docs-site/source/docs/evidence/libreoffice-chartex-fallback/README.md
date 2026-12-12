# LibreOffice evidence: chartex fallback pictures

LibreOffice 24.2.7.2 420(Build:2) exported these PDFs from PlotEngine slides and the pages were rasterized with `pdftoppm`. This is LibreOffice evidence. It is not a Microsoft PowerPoint open. LibreOffice does not draw the chartex choice. It draws the `mc:Fallback` picture.

The commit before this record is the shape drawing. These images were not used to change that drawing.

- `treemap-1.png` is rectangles from the supplied hierarchy. At `14ccf324` a treemap slide had no static geometry: without a caller-supplied picture the slide was refused, and Word and PDF drew a value table.
- `sunburst-1.png` is a center disk and an outer ring. Sunburst had the same limit at `14ccf324`.
- `funnel-1.png` is trapezoids whose widths follow the supplied stage values, the geometry the slide drew at `14ccf324`.

Each page keeps the supplied `-0.0`.
