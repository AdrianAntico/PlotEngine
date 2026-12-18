"""Reopen the PlotEngine Gallery illustrations as actual, interactive charts.

From a checkout with PlotEngine installed:
    python docs-site/live_showcase.py surface3d my-surface
Then open my-surface/index.html. Data-backed charts use the bundled snapshots.
"""
import argparse

import plotengine as pe

import showcase
import showcase_data

SYNTHETIC = {
    fn.__name__: fn for fn in showcase.FIGURES if fn is not showcase.hero
}
OBSERVED = {
    "planets": showcase_data.planets,
    "yields": showcase_data.yields,
}
DESIGNS = SYNTHETIC | OBSERVED


def chart_for(slug):
    # Keep the exact authored palette and marks that made the thumbnails.
    # In particular, don't reskin these with the generic theme picker.
    size = {"width": "100%", "height": 360} if slug == "surface3d" else {"width": "100%"}
    return pe.Update(
        DESIGNS[slug](), **size,
        TooltipParams=pe.TooltipParams(trigger="item", confine=True),
    )


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("design", choices=DESIGNS)
    parser.add_argument("output")
    args = parser.parse_args()
    pe.Export(chart_for(args.design), args.output)
