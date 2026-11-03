"""Generate the VisualizationIntelligence README from calls that actually run.

The example strings in this file are the source. The builder executes them
against the installed package, writes the screenshots, the manifest, and README.md.
"""
from __future__ import annotations

import argparse
import inspect
import json
import os
import re
import shutil
import subprocess
import textwrap
import traceback
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
FIG = ROOT / "man" / "figures" / "readme-m6"
MANIFEST_PATH = ROOT / "inst" / "examples" / "readme" / "MANIFEST.json"
EXAMPLES_R = ROOT / "inst" / "examples" / "readme" / "examples.R"
README = ROOT / "README.md"
PY = os.environ.get("VI_PYTHON", r"C:\Python312\python.exe")
RSCRIPT = os.environ.get("VI_RSCRIPT", r"C:\Program Files\R\R-4.5.2\bin\Rscript.exe")
RLIB = os.environ.get("VI_RLIB", r"C:/Users/Bizon/AppData/Local/Temp/vi-dist-lib")

NAV = (
    "[Chart gallery](#chart-gallery) · [Start here](#start-here) · "
    "[Three levels](#three-levels) · "
    "[Foundational](#foundational) · "
    "[Statistical](#statistical) · "
    "[Scientific](#scientific) · "
    "[Relationships](#relationships) · "
    "[Temporal](#temporal) · "
    "[Composition](#composition) · "
    "[Customization](#advanced) · "
    "[Parameters](#parameter-discovery) · "
    "[Themes](#themes) · "
    "[Lifecycle](#lifecycle) · "
    "[Save and reopen](#save-reopen) · "
    "[Languages](#language-differences) · "
    "[API index](#public-api-index)"
)

PY_FIXTURES = r'''
import polars as pl
sales = pl.DataFrame({
    "month": ["Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"],
    "amount": [42.0, 39.0, 48.0, 55.0, 61.0, 68.0, 74.0, 71.0, 63.0, 58.0, 52.0, 70.0],
    "plan": [44.0, 44.0, 50.0, 54.0, 60.0, 66.0, 70.0, 70.0, 64.0, 58.0, 54.0, 66.0],
})
pie = pl.DataFrame({"name": ["Espresso", "Tea", "Pastry", "Lunch", "Retail", "Other"], "n": [86.0, 54.0, 41.0, 63.0, 22.0, 14.0]})
sales_region = pl.DataFrame({
    "month": ["Jan", "Jan", "Jan", "Feb", "Feb", "Feb", "Mar", "Mar", "Mar", "Apr", "Apr", "Apr", "May", "May", "May", "Jun", "Jun", "Jun", "Jul", "Jul", "Jul", "Aug", "Aug", "Aug", "Sep", "Sep", "Sep", "Oct", "Oct", "Oct", "Nov", "Nov", "Nov", "Dec", "Dec", "Dec"],
    "region": ["Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden"],
    "amount": [18.0, 24.0, 12.0, 16.0, 22.0, 14.0, 22.0, 26.0, 18.0, 28.0, 30.0, 21.0, 34.0, 33.0, 24.0, 40.0, 36.0, 27.0, 46.0, 39.0, 30.0, 44.0, 38.0, 28.0, 36.0, 34.0, 22.0, 30.0, 31.0, 18.0, 24.0, 28.0, 15.0, 38.0, 35.0, 26.0],
})
orders = pl.DataFrame({
    "region": ["Harbor", "Harbor", "Harbor", "Harbor", "Harbor", "Harbor", "Harbor", "Harbor", "Harbor", "Harbor", "Market", "Market", "Market", "Market", "Market", "Market", "Market", "Market", "Market", "Market", "Garden", "Garden", "Garden", "Garden", "Garden", "Garden", "Garden", "Garden", "Garden", "Garden"],
    "amount": [22.0, 28.0, 31.0, 35.0, 18.0, 40.0, 26.0, 33.0, 29.0, 37.0, 30.0, 34.0, 27.0, 41.0, 25.0, 36.0, 32.0, 38.0, 23.0, 45.0, 14.0, 19.0, 16.0, 22.0, 12.0, 25.0, 18.0, 21.0, 15.0, 27.0],
    "plan": [24.0, 26.0, 30.0, 33.0, 22.0, 36.0, 28.0, 31.0, 27.0, 34.0, 32.0, 33.0, 29.0, 37.0, 28.0, 35.0, 30.0, 36.0, 26.0, 40.0, 18.0, 20.0, 17.0, 21.0, 15.0, 23.0, 19.0, 22.0, 16.0, 24.0],
})
pie_desk = pl.DataFrame({
    "name": ["Espresso", "Tea", "Pastry", "Lunch", "Retail", "Other", "Espresso", "Tea", "Pastry", "Lunch", "Retail", "Other"],
    "n": [40.0, 28.0, 18.0, 32.0, 10.0, 6.0, 46.0, 26.0, 23.0, 31.0, 12.0, 8.0],
    "desk": ["Front", "Front", "Front", "Front", "Front", "Front", "Patio", "Patio", "Patio", "Patio", "Patio", "Patio"],
})
funnel_a = pl.DataFrame({"stage": ["Visit", "Inquire", "Propose", "Revise", "Commit"], "n": [120.0, 74.0, 41.0, 28.0, 16.0]})
funnel_b = pl.DataFrame({"stage": ["Visit", "Inquire", "Propose", "Revise", "Commit"], "n": [90.0, 60.0, 33.0, 20.0, 11.0]})
gauge = pl.DataFrame({"name": ["Roaster"], "reading": [72.0]})
gauges = pl.DataFrame({"name": ["Roaster", "Bar"], "reading": [72.0, 64.0]})
hist = pl.DataFrame({"lower": [0.0, 10.0, 20.0, 30.0, 40.0, 50.0, 60.0, 70.0], "upper": [10.0, 20.0, 30.0, 40.0, 50.0, 60.0, 70.0, 80.0], "count": [6.0, 14.0, 28.0, 36.0, 31.0, 18.0, 9.0, 4.0]})
hist_site = pl.DataFrame({
    "lower": [0.0, 10.0, 20.0, 30.0, 40.0, 50.0, 60.0, 70.0, 0.0, 10.0, 20.0, 30.0, 40.0, 50.0, 60.0, 70.0],
    "upper": [10.0, 20.0, 30.0, 40.0, 50.0, 60.0, 70.0, 80.0, 10.0, 20.0, 30.0, 40.0, 50.0, 60.0, 70.0, 80.0],
    "count": [4.0, 11.0, 22.0, 30.0, 24.0, 14.0, 7.0, 3.0, 8.0, 16.0, 26.0, 28.0, 22.0, 12.0, 6.0, 2.0],
    "site": ["North", "North", "North", "North", "North", "North", "North", "North", "South", "South", "South", "South", "South", "South", "South", "South"],
})
boxes = pl.DataFrame({
    "label": ["Espresso", "Tea", "Pastry", "Lunch", "Retail", "Other"],
    "lower": [2.0, 2.0, 3.0, 8.0, 4.0, 1.0],
    "q1": [3.5, 3.0, 4.0, 11.0, 9.0, 2.0],
    "median": [4.5, 3.5, 5.5, 13.0, 14.0, 3.0],
    "q3": [6.0, 4.5, 7.0, 16.0, 21.0, 5.0],
    "upper": [9.0, 7.0, 11.0, 22.0, 36.0, 8.0],
})
boxes_lab = pl.DataFrame({
    "label": ["Espresso", "Tea", "Pastry", "Lunch", "Espresso", "Tea", "Pastry", "Lunch"],
    "lower": [2.0, 2.0, 3.0, 8.0, 2.2, 1.8, 3.4, 7.5],
    "q1": [3.5, 3.0, 4.0, 11.0, 3.8, 2.8, 4.4, 10.5],
    "median": [4.5, 3.5, 5.5, 13.0, 4.8, 3.6, 5.8, 12.4],
    "q3": [6.0, 4.5, 7.0, 16.0, 6.4, 4.6, 7.4, 15.2],
    "upper": [9.0, 7.0, 11.0, 22.0, 9.2, 6.8, 11.5, 21.0],
    "lab": ["Morning", "Morning", "Morning", "Morning", "Evening", "Evening", "Evening", "Evening"],
})
dens = pl.DataFrame({"x": [0.0, 1.0, 2.0, 3.0, 4.0, 5.0, 6.0, 7.0, 8.0, 9.0, 10.0, 11.0, 12.0], "y": [0.04, 0.08, 0.16, 0.28, 0.42, 0.55, 0.62, 0.58, 0.44, 0.28, 0.16, 0.08, 0.04]})
outliers = pl.DataFrame({"label": ["Espresso", "Retail"], "value": [12.0, 40.0]})
radar = pl.DataFrame({"profile": ["Harbor", "Market"], "clarity": [8.0, 6.0], "coverage": [7.0, 9.0], "stability": [6.0, 7.0], "speed": [9.0, 5.0]})
calendar_days = pl.DataFrame({"day": ["2026-01-02", "2026-01-05", "2026-01-09", "2026-01-14", "2026-01-20", "2026-01-27"], "n": [12.0, 18.0, 9.0, 22.0, 15.0, 11.0]})
bars3d = pl.DataFrame({"x": [0.0, 1.0, 2.0, 0.0, 1.0, 2.0], "y": [0.0, 0.0, 0.0, 1.0, 1.0, 1.0], "z": [2.0, 5.0, 3.0, 4.0, 1.0, 6.0], "name": ["a", "b", "c", "d", "e", "f"]})
path_course = pl.DataFrame({"x": [0.0, 1.0, 2.0, 3.0, 0.0, 1.0, 2.0], "y": [0.0, 1.0, 1.0, 0.0, 2.0, 2.0, 3.0], "z": [0.0, 2.0, 1.0, 0.5, 1.0, 2.5, 1.5], "path": ["east", "east", "east", "east", "west", "west", "west"], "step": [3, 1, 2, 4, 2, 1, 3]})
scene_nodes = pl.DataFrame({"id": ["dock", "storage", "roaster", "kitchen", "bar", "counter", "retail"], "label": ["Dock", "Storage", "Roaster", "Kitchen", "Bar", "Counter", "Retail"], "x": [0.0, 1.0, 2.0, 2.0, 3.0, 4.0, 4.0], "y": [0.0, 0.0, 1.0, -1.0, 1.0, -1.0, 0.0]})
dens_series = pl.DataFrame({
    "x": [0.0, 1.0, 2.0, 3.0, 4.0, 5.0, 6.0, 7.0, 8.0, 9.0, 10.0, 11.0, 12.0, 0.0, 1.0, 2.0, 3.0, 4.0, 5.0, 6.0, 7.0, 8.0, 9.0, 10.0, 11.0, 12.0],
    "y": [0.04, 0.08, 0.16, 0.28, 0.42, 0.55, 0.62, 0.58, 0.44, 0.28, 0.16, 0.08, 0.04, 0.08, 0.18, 0.32, 0.48, 0.58, 0.52, 0.36, 0.22, 0.12, 0.08, 0.06, 0.04, 0.03],
    "series": ["Morning", "Morning", "Morning", "Morning", "Morning", "Morning", "Morning", "Morning", "Morning", "Morning", "Morning", "Morning", "Morning", "Evening", "Evening", "Evening", "Evening", "Evening", "Evening", "Evening", "Evening", "Evening", "Evening", "Evening", "Evening", "Evening"],
})
heat = pl.DataFrame({
    "x": ["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"],
    "y": ["Open", "Open", "Open", "Open", "Open", "Open", "Open", "Midday", "Midday", "Midday", "Midday", "Midday", "Midday", "Midday", "Afternoon", "Afternoon", "Afternoon", "Afternoon", "Afternoon", "Afternoon", "Afternoon", "Close", "Close", "Close", "Close", "Close", "Close", "Close"],
    "value": [22.0, 24.0, 26.0, 25.0, 28.0, 18.0, 12.0, 41.0, 44.0, 48.0, 46.0, 52.0, 49.0, 33.0, 36.0, 38.0, 40.0, 42.0, 55.0, 58.0, 36.0, 18.0, 19.0, 21.0, 23.0, 34.0, 40.0, 22.0],
})
heat_block = pl.DataFrame({
    "x": ["Mon", "Tue", "Wed", "Thu", "Fri", "Mon", "Tue", "Wed", "Thu", "Fri", "Mon", "Tue", "Wed", "Thu", "Fri", "Mon", "Tue", "Wed", "Thu", "Fri"],
    "y": ["Open", "Open", "Open", "Open", "Open", "Midday", "Midday", "Midday", "Midday", "Midday", "Open", "Open", "Open", "Open", "Open", "Midday", "Midday", "Midday", "Midday", "Midday"],
    "value": [22.0, 24.0, 26.0, 25.0, 28.0, 41.0, 44.0, 48.0, 46.0, 52.0, 14.0, 16.0, 18.0, 17.0, 30.0, 28.0, 31.0, 33.0, 36.0, 44.0],
    "block": ["Floor", "Floor", "Floor", "Floor", "Floor", "Floor", "Floor", "Floor", "Floor", "Floor", "Patio", "Patio", "Patio", "Patio", "Patio", "Patio", "Patio", "Patio", "Patio", "Patio"],
})
candles = pl.DataFrame({
    "day": ["d01", "d02", "d03", "d04", "d05", "d06", "d07", "d08", "d09", "d10", "d11", "d12"],
    "open": [10.0, 11.0, 10.5, 12.0, 11.2, 12.8, 12.2, 13.5, 13.0, 14.2, 13.6, 15.0],
    "close": [11.0, 10.5, 12.0, 11.2, 12.8, 12.2, 13.5, 13.0, 14.2, 13.6, 15.0, 14.4],
    "low": [9.0, 10.0, 10.2, 10.8, 11.0, 11.6, 12.0, 12.4, 12.8, 13.1, 13.4, 14.0],
    "high": [12.0, 12.0, 12.4, 12.6, 13.2, 13.4, 14.0, 14.2, 14.6, 14.8, 15.4, 15.6],
})
candles_book = pl.DataFrame({
    "day": ["d01", "d02", "d03", "d04", "d05", "d06", "d07", "d08", "d09", "d10", "d11", "d12", "d13", "d14", "d15", "d16"],
    "open": [10.0, 11.0, 10.5, 12.0, 11.2, 12.8, 12.2, 13.5, 13.0, 14.2, 13.6, 15.0, 14.4, 14.8, 15.2, 14.6],
    "close": [11.0, 10.5, 12.0, 11.2, 12.8, 12.2, 13.5, 13.0, 14.2, 13.6, 15.0, 14.4, 14.8, 15.2, 14.6, 15.4],
    "low": [9.0, 10.0, 10.2, 10.8, 11.0, 11.6, 12.0, 12.4, 12.8, 13.1, 13.4, 14.0, 14.1, 14.4, 14.2, 14.3],
    "high": [12.0, 12.0, 12.4, 12.6, 13.2, 13.4, 14.0, 14.2, 14.6, 14.8, 15.4, 15.6, 15.2, 15.8, 15.6, 16.0],
    "book": ["House", "House", "House", "House", "House", "House", "House", "House", "Guest", "Guest", "Guest", "Guest", "Guest", "Guest", "Guest", "Guest"],
})
forest = pl.DataFrame({
    "label": ["Adams 2019", "Berg 2020", "Chen 2021", "Diaz 2021", "Ellis 2022", "Ford 2023"],
    "estimate": [1.4, 0.8, 0.3, -0.2, 1.1, 0.5],
    "lower": [0.6, 0.1, -0.4, -0.9, 0.4, -0.1],
    "upper": [2.2, 1.5, 1.0, 0.5, 1.8, 1.1],
})
forest_study = pl.DataFrame({
    "label": ["Adams 2019", "Berg 2020", "Chen 2021", "Diaz 2021", "Adams 2019", "Berg 2020", "Chen 2021", "Diaz 2021"],
    "estimate": [1.4, 0.8, 0.3, -0.2, 1.1, 0.5, 0.2, -0.4],
    "lower": [0.6, 0.1, -0.4, -0.9, 0.3, -0.1, -0.5, -1.1],
    "upper": [2.2, 1.5, 1.0, 0.5, 1.9, 1.1, 0.9, 0.3],
    "set": ["One", "One", "One", "One", "Two", "Two", "Two", "Two"],
})
tree = pl.DataFrame({
    "id": ["root", "drinks", "food", "espresso", "tea", "pastry", "lunch"],
    "parent": [None, "root", "root", "drinks", "drinks", "food", "food"],
    "value": [240.0, 90.0, 80.0, 40.0, 28.0, 32.0, 36.0],
    "label": ["Menu", "Drinks", "Food", "Espresso", "Tea", "Pastry", "Lunch"],
})
org = pl.DataFrame({
    "id": ["owner", "drinks", "food", "espresso", "tea", "pastry", "lunch"],
    "parent": [None, "owner", "owner", "drinks", "drinks", "food", "food"],
    "label": ["Owner", "Drinks lead", "Food lead", "Espresso bar", "Tea station", "Pastry bench", "Lunch line"],
    "value": [1.0, 1.0, 1.0, 4.0, 2.0, 3.0, 5.0],
})
par = pl.DataFrame({
    "id": ["r1", "r2", "r3", "r4", "r5", "r6", "r7", "r8"],
    "ticket": [12.0, 28.0, 18.0, 36.0, 22.0, 40.0, 16.0, 30.0],
    "wait": [48.0, 22.0, 36.0, 18.0, 44.0, 26.0, 40.0, 20.0],
    "remake": [8.0, 16.0, 24.0, 14.0, 30.0, 12.0, 22.0, 28.0],
    "score": [30.0, 42.0, 18.0, 36.0, 14.0, 38.0, 26.0, 16.0],
})
par_group = pl.DataFrame({
    "id": ["r1", "r2", "r3", "r4", "r5", "r6", "r7", "r8"],
    "ticket": [12.0, 28.0, 18.0, 36.0, 22.0, 40.0, 16.0, 30.0],
    "wait": [48.0, 22.0, 36.0, 18.0, 44.0, 26.0, 40.0, 20.0],
    "remake": [8.0, 16.0, 24.0, 14.0, 30.0, 12.0, 22.0, 28.0],
    "score": [30.0, 42.0, 18.0, 36.0, 14.0, 38.0, 26.0, 16.0],
    "cohort": ["Weekday", "Weekday", "Weekday", "Weekday", "Weekend", "Weekend", "Weekend", "Weekend"],
})
par_dense = pl.DataFrame({
    "id": ["r01", "r02", "r03", "r04", "r05", "r06", "r07", "r08", "r09", "r10", "r11", "r12", "r13", "r14", "r15", "r16", "r17", "r18", "r19", "r20", "r21", "r22", "r23", "r24"],
    "density": [14, 18, 22, 28, 16, 24, 31, 19, 26, 21, 35, 17, 15, 20, 27, 23, 18, 33, 29, 16, 25, 22, 30, 19],
    "roast": [11, 9, 13, 16, 10, 12, 15, 8, 14, 11, 17, 10, 12, 10, 14, 15, 9, 16, 13, 8, 11, 12, 15, 10],
    "crema": [4, 6, 3, 7, 5, 8, 2, 6, 4, 5, 9, 3, 5, 4, 7, 6, 3, 8, 5, 2, 6, 4, 7, 3],
    "acidity": [6, 4, 7, 3, 5, 8, 2, 6, 4, 5, 3, 7, 5, 6, 3, 4, 8, 2, 6, 7, 4, 5, 3, 6],
    "soluble": [19.0, 21.0, 18.0, 22.0, 20.0, 23.0, 17.0, 21.0, 19.0, 24.0, 16.0, 22.0, 20.0, 18.0, 23.0, 21.0, 19.0, 22.0, 0.004, 24.0, 18.0, 21.0, 14000.0, 20.0],
    "cohort": ["Weekday", "Weekday", "Weekday", "Weekday", "Weekday", "Weekday", "Weekday", "Weekday", "Weekday", "Weekday", "Weekday", "Weekday", "Weekend", "Weekend", "Weekend", "Weekend", "Weekend", "Weekend", "Weekend", "Weekend", "Weekend", "Weekend", "Weekend", "Weekend"],
})
diag = pl.DataFrame({
    "fitted": [8.0, 14.0, 18.0, 22.0, 27.0, 31.0, 36.0, 40.0, 45.0, 49.0, 54.0, 58.0, 63.0, 68.0, 72.0, 78.0],
    "residual": [1.2, -0.8, 2.1, -1.4, 0.6, -2.2, 1.8, -0.4, 2.6, -1.1, 0.3, -2.5, 1.5, -0.7, 2.0, -1.6],
})
surf = pl.DataFrame({
    "x": [0.0, 1.0, 2.0, 3.0, 0.0, 1.0, 2.0, 3.0, 0.0, 1.0, 2.0, 3.0, 0.0, 1.0, 2.0, 3.0],
    "y": [0.0, 0.0, 0.0, 0.0, 1.0, 1.0, 1.0, 1.0, 2.0, 2.0, 2.0, 2.0, 3.0, 3.0, 3.0, 3.0],
    "z": [0.0, 2.0, 2.0, 0.0, 2.0, 4.0, 4.0, 2.0, 2.0, 4.0, 4.0, 2.0, 0.0, 2.0, 2.0, 0.0],
})
vecs = pl.DataFrame({"x": [0.0, 0.0, 0.0], "y": [0.0, 0.0, 0.0], "z": [0.0, 0.0, 0.0], "xend": [2.0, 1.0, 1.2], "yend": [1.0, 2.0, 0.4], "zend": [0.4, 0.2, 1.5]})
plane = pl.DataFrame({"x": [0.0, 0.0, 1.0, 1.0], "y": [0.0, 1.0, 0.0, 1.0], "xend": [1.4, 0.8, 2.2, 1.6], "yend": [0.6, 2.0, 0.4, 1.8]})
nodes = pl.DataFrame({"id": ["dock", "storage", "roaster", "kitchen", "bar", "counter", "retail"], "label": ["Dock", "Storage", "Roaster", "Kitchen", "Bar", "Counter", "Retail"]})
links = pl.DataFrame({"source": ["dock", "storage", "storage", "storage", "roaster", "kitchen", "bar"], "target": ["storage", "roaster", "kitchen", "retail", "bar", "bar", "counter"], "value": [12.0, 8.0, 6.0, 3.0, 7.0, 5.0, 9.0]})
chord_nodes = pl.DataFrame({"id": ["Harbor", "Market", "Garden"], "label": ["Harbor", "Market", "Garden"]})
chord_edges = pl.DataFrame({"edge": ["hm-a", "hm-b", "mg", "gh"], "source": ["Harbor", "Harbor", "Market", "Garden"], "target": ["Market", "Market", "Garden", "Harbor"], "value": [12.0, 4.0, 9.0, 7.0]})
states = pl.DataFrame({"id": ["a", "b", "c", "d"], "label": ["Arrive", "Queue", "Serve", "Leave"]})
trans = pl.DataFrame({"source": ["a", "b", "c", "b", "c"], "target": ["b", "c", "d", "b", "b"], "value": [8.0, 6.0, 5.0, 2.0, 1.0]})
evo = pl.DataFrame({
    "t": [0, 0, 0, 1, 1, 1, 2, 2, 2, 3, 3, 3],
    "id": ["Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden"],
    "x": [1.0, 2.0, 3.0, 1.4, 2.2, 3.1, 1.8, 2.5, 3.4, 2.2, 2.8, 3.6],
    "y": [12.0, 18.0, 9.0, 20.0, 16.0, 14.0, 28.0, 22.0, 18.0, 24.0, 30.0, 21.0],
})
panel = pl.DataFrame({
    "month": ["Jan", "Jan", "Jan", "Feb", "Feb", "Feb", "Mar", "Mar", "Mar", "Apr", "Apr", "Apr", "May", "May", "May", "Jun", "Jun", "Jun", "Jan", "Jan", "Jan", "Feb", "Feb", "Feb", "Mar", "Mar", "Mar", "Apr", "Apr", "Apr", "May", "May", "May", "Jun", "Jun", "Jun"],
    "region": ["Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden"],
    "amount": [18.0, 24.0, 12.0, 22.0, 26.0, 16.0, 28.0, 30.0, 20.0, 34.0, 33.0, 24.0, 40.0, 36.0, 27.0, 36.0, 34.0, 22.0, 21.0, 27.0, 15.0, 26.0, 29.0, 19.0, 33.0, 34.0, 23.0, 39.0, 37.0, 28.0, 46.0, 40.0, 31.0, 41.0, 38.0, 26.0],
    "plan": [20.0, 25.0, 14.0, 23.0, 27.0, 17.0, 27.0, 29.0, 19.0, 32.0, 32.0, 23.0, 38.0, 35.0, 26.0, 37.0, 35.0, 24.0, 22.0, 26.0, 16.0, 25.0, 28.0, 18.0, 31.0, 33.0, 22.0, 36.0, 35.0, 26.0, 42.0, 38.0, 29.0, 40.0, 37.0, 27.0],
    "scenario": ["base", "base", "base", "base", "base", "base", "base", "base", "base", "base", "base", "base", "base", "base", "base", "base", "base", "base", "alt", "alt", "alt", "alt", "alt", "alt", "alt", "alt", "alt", "alt", "alt", "alt", "alt", "alt", "alt", "alt", "alt", "alt"],
})
guide_frame = pl.DataFrame({
    "t": [1, 2, 3],
    "id": ["a", "a", "a"],
    "x": [0.0, 1.0, 2.0],
    "y": [3.0, 5.0, 4.0],
    "heading": ["Open", "Next", "Later"],
    "note": ["Start", "Middle", "Close"],
    "xmin": [0.0, 0.0, 0.0],
    "xmax": [3.0, 3.0, 3.0],
    "ymin": [0.0, 0.0, 0.0],
    "ymax": [8.0, 8.0, 8.0],
    "px": [0.0, 1.0, 2.0],
    "py": [3.0, 5.0, 4.0],
    "plabel": ["A", "A", "A"],
})
tern = pl.DataFrame({"a": [0.2, 0.5, 0.1, 0.4, 0.3, 0.15], "b": [0.3, 0.2, 0.6, 0.4, 0.1, 0.25], "c": [0.5, 0.3, 0.3, 0.2, 0.6, 0.6], "name": ["Espresso", "Cortado", "Tea", "Latte", "Mocha", "Cappuccino"]})
'''

R_FIXTURES = r'''
sales <- data.table(month=c("Jan","Feb","Mar","Apr","May","Jun","Jul","Aug","Sep","Oct","Nov","Dec"), amount=c(42,39,48,55,61,68,74,71,63,58,52,70), plan=c(44,44,50,54,60,66,70,70,64,58,54,66))
pie <- data.table(name=c("Espresso","Tea","Pastry","Lunch","Retail","Other"), n=c(86,54,41,63,22,14))
sales_region <- data.table(month=c("Jan","Jan","Jan","Feb","Feb","Feb","Mar","Mar","Mar","Apr","Apr","Apr","May","May","May","Jun","Jun","Jun","Jul","Jul","Jul","Aug","Aug","Aug","Sep","Sep","Sep","Oct","Oct","Oct","Nov","Nov","Nov","Dec","Dec","Dec"), region=c("Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden"), amount=c(18,24,12,16,22,14,22,26,18,28,30,21,34,33,24,40,36,27,46,39,30,44,38,28,36,34,22,30,31,18,24,28,15,38,35,26))
orders <- data.table(region=c("Harbor","Harbor","Harbor","Harbor","Harbor","Harbor","Harbor","Harbor","Harbor","Harbor","Market","Market","Market","Market","Market","Market","Market","Market","Market","Market","Garden","Garden","Garden","Garden","Garden","Garden","Garden","Garden","Garden","Garden"), amount=c(22,28,31,35,18,40,26,33,29,37,30,34,27,41,25,36,32,38,23,45,14,19,16,22,12,25,18,21,15,27), plan=c(24,26,30,33,22,36,28,31,27,34,32,33,29,37,28,35,30,36,26,40,18,20,17,21,15,23,19,22,16,24))
pie_desk <- data.table(name=c("Espresso","Tea","Pastry","Lunch","Retail","Other","Espresso","Tea","Pastry","Lunch","Retail","Other"), n=c(40,28,18,32,10,6,46,26,23,31,12,8), desk=c("Front","Front","Front","Front","Front","Front","Patio","Patio","Patio","Patio","Patio","Patio"))
funnel_a <- data.table(stage=c("Visit","Inquire","Propose","Revise","Commit"), n=c(120,74,41,28,16))
funnel_b <- data.table(stage=c("Visit","Inquire","Propose","Revise","Commit"), n=c(90,60,33,20,11))
gauge <- data.table(name="Roaster", reading=72)
gauges <- data.table(name=c("Roaster","Bar"), reading=c(72,64))
hist <- data.table(lower=c(0,10,20,30,40,50,60,70), upper=c(10,20,30,40,50,60,70,80), count=c(6,14,28,36,31,18,9,4))
hist_site <- data.table(lower=c(0,10,20,30,40,50,60,70,0,10,20,30,40,50,60,70), upper=c(10,20,30,40,50,60,70,80,10,20,30,40,50,60,70,80), count=c(4,11,22,30,24,14,7,3,8,16,26,28,22,12,6,2), site=c("North","North","North","North","North","North","North","North","South","South","South","South","South","South","South","South"))
boxes <- data.table(label=c("Espresso","Tea","Pastry","Lunch","Retail","Other"), lower=c(2,2,3,8,4,1), q1=c(3.5,3,4,11,9,2), median=c(4.5,3.5,5.5,13,14,3), q3=c(6,4.5,7,16,21,5), upper=c(9,7,11,22,36,8))
boxes_lab <- data.table(label=c("Espresso","Tea","Pastry","Lunch","Espresso","Tea","Pastry","Lunch"), lower=c(2,2,3,8,2.2,1.8,3.4,7.5), q1=c(3.5,3,4,11,3.8,2.8,4.4,10.5), median=c(4.5,3.5,5.5,13,4.8,3.6,5.8,12.4), q3=c(6,4.5,7,16,6.4,4.6,7.4,15.2), upper=c(9,7,11,22,9.2,6.8,11.5,21), lab=c("Morning","Morning","Morning","Morning","Evening","Evening","Evening","Evening"))
dens <- data.table(x=c(0,1,2,3,4,5,6,7,8,9,10,11,12), y=c(0.04,0.08,0.16,0.28,0.42,0.55,0.62,0.58,0.44,0.28,0.16,0.08,0.04))
dens_series <- data.table(x=c(0,1,2,3,4,5,6,7,8,9,10,11,12,0,1,2,3,4,5,6,7,8,9,10,11,12), y=c(0.04,0.08,0.16,0.28,0.42,0.55,0.62,0.58,0.44,0.28,0.16,0.08,0.04,0.08,0.18,0.32,0.48,0.58,0.52,0.36,0.22,0.12,0.08,0.06,0.04,0.03), series=c("Morning","Morning","Morning","Morning","Morning","Morning","Morning","Morning","Morning","Morning","Morning","Morning","Morning","Evening","Evening","Evening","Evening","Evening","Evening","Evening","Evening","Evening","Evening","Evening","Evening","Evening"))
outliers <- data.table(label=c("Espresso","Retail"), value=c(12,40))
radar <- data.table(profile=c("Harbor","Market"), clarity=c(8,6), coverage=c(7,9), stability=c(6,7), speed=c(9,5))
calendar_days <- data.table(day=c("2026-01-02","2026-01-05","2026-01-09","2026-01-14","2026-01-20","2026-01-27"), n=c(12,18,9,22,15,11))
bars3d <- data.table(x=c(0,1,2,0,1,2), y=c(0,0,0,1,1,1), z=c(2,5,3,4,1,6), name=c("a","b","c","d","e","f"))
path_course <- data.table(x=c(0,1,2,3,0,1,2), y=c(0,1,1,0,2,2,3), z=c(0,2,1,0.5,1,2.5,1.5), path=c("east","east","east","east","west","west","west"), step=c(3,1,2,4,2,1,3))
scene_nodes <- data.table(id=c("dock","storage","roaster","kitchen","bar","counter","retail"), label=c("Dock","Storage","Roaster","Kitchen","Bar","Counter","Retail"), x=c(0,1,2,2,3,4,4), y=c(0,0,1,-1,1,-1,0))
heat <- data.table(x=c("Mon","Tue","Wed","Thu","Fri","Sat","Sun","Mon","Tue","Wed","Thu","Fri","Sat","Sun","Mon","Tue","Wed","Thu","Fri","Sat","Sun","Mon","Tue","Wed","Thu","Fri","Sat","Sun"), y=c("Open","Open","Open","Open","Open","Open","Open","Midday","Midday","Midday","Midday","Midday","Midday","Midday","Afternoon","Afternoon","Afternoon","Afternoon","Afternoon","Afternoon","Afternoon","Close","Close","Close","Close","Close","Close","Close"), value=c(22,24,26,25,28,18,12,41,44,48,46,52,49,33,36,38,40,42,55,58,36,18,19,21,23,34,40,22))
heat_block <- data.table(x=c("Mon","Tue","Wed","Thu","Fri","Mon","Tue","Wed","Thu","Fri","Mon","Tue","Wed","Thu","Fri","Mon","Tue","Wed","Thu","Fri"), y=c("Open","Open","Open","Open","Open","Midday","Midday","Midday","Midday","Midday","Open","Open","Open","Open","Open","Midday","Midday","Midday","Midday","Midday"), value=c(22,24,26,25,28,41,44,48,46,52,14,16,18,17,30,28,31,33,36,44), block=c("Floor","Floor","Floor","Floor","Floor","Floor","Floor","Floor","Floor","Floor","Patio","Patio","Patio","Patio","Patio","Patio","Patio","Patio","Patio","Patio"))
candles <- data.table(day=c("d01","d02","d03","d04","d05","d06","d07","d08","d09","d10","d11","d12"), open=c(10,11,10.5,12,11.2,12.8,12.2,13.5,13,14.2,13.6,15), close=c(11,10.5,12,11.2,12.8,12.2,13.5,13,14.2,13.6,15,14.4), low=c(9,10,10.2,10.8,11,11.6,12,12.4,12.8,13.1,13.4,14), high=c(12,12,12.4,12.6,13.2,13.4,14,14.2,14.6,14.8,15.4,15.6))
candles_book <- data.table(day=c("d01","d02","d03","d04","d05","d06","d07","d08","d09","d10","d11","d12","d13","d14","d15","d16"), open=c(10,11,10.5,12,11.2,12.8,12.2,13.5,13,14.2,13.6,15,14.4,14.8,15.2,14.6), close=c(11,10.5,12,11.2,12.8,12.2,13.5,13,14.2,13.6,15,14.4,14.8,15.2,14.6,15.4), low=c(9,10,10.2,10.8,11,11.6,12,12.4,12.8,13.1,13.4,14,14.1,14.4,14.2,14.3), high=c(12,12,12.4,12.6,13.2,13.4,14,14.2,14.6,14.8,15.4,15.6,15.2,15.8,15.6,16), book=c("House","House","House","House","House","House","House","House","Guest","Guest","Guest","Guest","Guest","Guest","Guest","Guest"))
forest <- data.table(label=c("Adams 2019","Berg 2020","Chen 2021","Diaz 2021","Ellis 2022","Ford 2023"), estimate=c(1.4,0.8,0.3,-0.2,1.1,0.5), lower=c(0.6,0.1,-0.4,-0.9,0.4,-0.1), upper=c(2.2,1.5,1.0,0.5,1.8,1.1))
forest_study <- data.table(label=c("Adams 2019","Berg 2020","Chen 2021","Diaz 2021","Adams 2019","Berg 2020","Chen 2021","Diaz 2021"), estimate=c(1.4,0.8,0.3,-0.2,1.1,0.5,0.2,-0.4), lower=c(0.6,0.1,-0.4,-0.9,0.3,-0.1,-0.5,-1.1), upper=c(2.2,1.5,1.0,0.5,1.9,1.1,0.9,0.3), set=c("One","One","One","One","Two","Two","Two","Two"))
tree <- data.table(id=c("root","drinks","food","espresso","tea","pastry","lunch"), parent=c(NA,"root","root","drinks","drinks","food","food"), value=c(240,90,80,40,28,32,36), label=c("Menu","Drinks","Food","Espresso","Tea","Pastry","Lunch"))
org <- data.table(id=c("owner","drinks","food","espresso","tea","pastry","lunch"), parent=c(NA,"owner","owner","drinks","drinks","food","food"), label=c("Owner","Drinks lead","Food lead","Espresso bar","Tea station","Pastry bench","Lunch line"), value=c(1,1,1,4,2,3,5))
par <- data.table(id=c("r1","r2","r3","r4","r5","r6","r7","r8"), ticket=c(12,28,18,36,22,40,16,30), wait=c(48,22,36,18,44,26,40,20), remake=c(8,16,24,14,30,12,22,28), score=c(30,42,18,36,14,38,26,16))
par_group <- data.table(id=c("r1","r2","r3","r4","r5","r6","r7","r8"), ticket=c(12,28,18,36,22,40,16,30), wait=c(48,22,36,18,44,26,40,20), remake=c(8,16,24,14,30,12,22,28), score=c(30,42,18,36,14,38,26,16), cohort=c("Weekday","Weekday","Weekday","Weekday","Weekend","Weekend","Weekend","Weekend"))
par_dense <- data.table(id=c("r01","r02","r03","r04","r05","r06","r07","r08","r09","r10","r11","r12","r13","r14","r15","r16","r17","r18","r19","r20","r21","r22","r23","r24"), density=c(14,18,22,28,16,24,31,19,26,21,35,17,15,20,27,23,18,33,29,16,25,22,30,19), roast=c(11,9,13,16,10,12,15,8,14,11,17,10,12,10,14,15,9,16,13,8,11,12,15,10), crema=c(4,6,3,7,5,8,2,6,4,5,9,3,5,4,7,6,3,8,5,2,6,4,7,3), acidity=c(6,4,7,3,5,8,2,6,4,5,3,7,5,6,3,4,8,2,6,7,4,5,3,6), soluble=c(19,21,18,22,20,23,17,21,19,24,16,22,20,18,23,21,19,22,0.004,24,18,21,14000,20), cohort=c(rep("Weekday",12), rep("Weekend",12)))
diag <- data.table(fitted=c(8,14,18,22,27,31,36,40,45,49,54,58,63,68,72,78), residual=c(1.2,-0.8,2.1,-1.4,0.6,-2.2,1.8,-0.4,2.6,-1.1,0.3,-2.5,1.5,-0.7,2.0,-1.6))
surf <- data.table(x=c(0,1,2,3,0,1,2,3,0,1,2,3,0,1,2,3), y=c(0,0,0,0,1,1,1,1,2,2,2,2,3,3,3,3), z=c(0,2,2,0,2,4,4,2,2,4,4,2,0,2,2,0))
surf_path <- data.table(x=c(0,1,2,3,0,1,2,3,0,1,2,3,0,1,2,3), y=c(0,0,0,0,1,1,1,1,2,2,2,2,3,3,3,3), z=c(0,2,2,0,2,4,4,2,2,4,4,2,0,2,2,0), path="one")
vecs <- data.table(x=c(0,0,0), y=c(0,0,0), z=c(0,0,0), xend=c(2,1,1.2), yend=c(1,2,0.4), zend=c(0.4,0.2,1.5))
plane <- data.table(x=c(0,0,1,1), y=c(0,1,0,1), xend=c(1.4,0.8,2.2,1.6), yend=c(0.6,2,0.4,1.8))
nodes <- data.table(id=c("dock","storage","roaster","kitchen","bar","counter","retail"), label=c("Dock","Storage","Roaster","Kitchen","Bar","Counter","Retail"))
links <- data.table(source=c("dock","storage","storage","storage","roaster","kitchen","bar"), target=c("storage","roaster","kitchen","retail","bar","bar","counter"), value=c(12,8,6,3,7,5,9))
chord_nodes <- data.table(id=c("Harbor","Market","Garden"), label=c("Harbor","Market","Garden"))
chord_edges <- data.table(edge=c("hm-a","hm-b","mg","gh"), source=c("Harbor","Harbor","Market","Garden"), target=c("Market","Market","Garden","Harbor"), value=c(12,4,9,7))
states <- data.table(id=c("a","b","c","d"), label=c("Arrive","Queue","Serve","Leave"))
trans <- data.table(source=c("a","b","c","b","c"), target=c("b","c","d","b","b"), value=c(8,6,5,2,1))
trans_r <- data.table(from=c("a","b","c","b","c"), to=c("b","c","d","b","b"), value=c(8,6,5,2,1))
evo <- data.table(t=c(0,0,0,1,1,1,2,2,2,3,3,3), id=c("Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden"), x=c(1,2,3,1.4,2.2,3.1,1.8,2.5,3.4,2.2,2.8,3.6), y=c(12,18,9,20,16,14,28,22,18,24,30,21))
panel <- data.table(month=c("Jan","Jan","Jan","Feb","Feb","Feb","Mar","Mar","Mar","Apr","Apr","Apr","May","May","May","Jun","Jun","Jun","Jan","Jan","Jan","Feb","Feb","Feb","Mar","Mar","Mar","Apr","Apr","Apr","May","May","May","Jun","Jun","Jun"), region=c("Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden"), amount=c(18,24,12,22,26,16,28,30,20,34,33,24,40,36,27,36,34,22,21,27,15,26,29,19,33,34,23,39,37,28,46,40,31,41,38,26), plan=c(20,25,14,23,27,17,27,29,19,32,32,23,38,35,26,37,35,24,22,26,16,25,28,18,31,33,22,36,35,26,42,38,29,40,37,27), scenario=c("base","base","base","base","base","base","base","base","base","base","base","base","base","base","base","base","base","base","alt","alt","alt","alt","alt","alt","alt","alt","alt","alt","alt","alt","alt","alt","alt","alt","alt","alt"))
guide_frame <- data.table(t=c(1,2,3), id=c("a","a","a"), x=c(0,1,2), y=c(3,5,4), heading=c("Open","Next","Later"), note=c("Start","Middle","Close"), xmin=c(0,0,0), xmax=c(3,3,3), ymin=c(0,0,0), ymax=c(8,8,8), px=c(0,1,2), py=c(3,5,4), plabel=c("A","A","A"))
tern <- data.table(a=c(0.2,0.5,0.1,0.4,0.3,0.15), b=c(0.3,0.2,0.6,0.4,0.1,0.25), c=c(0.5,0.3,0.3,0.2,0.6,0.6), name=c("Espresso","Cortado","Tea","Latte","Mocha","Cappuccino"))
invisible(vi_config(trust=TRUE))
'''


def ex(id, family, title, level, shape, capability, fixture, api, py, r, shot=True, note=""):
    return dict(id=id, family=family, title=title, level=level, shape=shape, capability=capability,
                fixture=fixture, api=api, python=None if py is None else py.strip("\n"), r=None if r is None else r.strip("\n"),
                shot=shot, note=note)


def cartesian():
    out = []
    specs = [
        ("lines", "Lines", "Lines", "month", "amount", "A line keeps every supplied point. A missing y stays missing."),
        ("bars", "Bars", "Bars", "month", "amount", "Bars keep the supplied category order. Nothing is ranked unless you order the rows."),
        ("areas", "Areas", "Areas", "month", "amount", "An area is a line with a fill. The y values stay the values you supplied."),
        ("points", "Points", "Points", "amount", "plan", "Points plot supplied coordinates. Color and size are columns, not computed scores."),
    ]
    for fam, ctor, rctor, x, y, blurb in specs:
        point = fam == "points"
        table = "orders" if point else "sales"
        grouped = "orders" if point else "sales_region"
        series_title = "Tickets and plan" if point else "Counter takings"
        axis_x = "Ticket" if point else "Month"
        axis_y = "Plan" if point else "Takings"
        py_xy = f'data={table}, x="{x}", y="{y}"'
        r_xy = f'{table}, x="{x}", y="{y}"'
        out.append(dict(family=fam, title=ctor, blurb=blurb, hero=f"{fam}-single-minimal"))
        out_examples = []
        out_examples.append(ex(
            f"{fam}-single-minimal", fam, "Single series, minimal", "minimal", "single", fam, table, [ctor],
            f'chart = vi.{ctor}({py_xy}, title="{series_title}")',
            f'chart <- {rctor}({r_xy}, title="{series_title}")'))
        if point:
            py_common = 'chart = vi.Points(data=orders, x="amount", y="plan", color_by="region", size_by="amount", title="Tickets and plan", x_label="Ticket", y_label="Plan")'
            r_common = 'chart <- Points(orders, x="amount", y="plan", color_by="region", size_by="amount", title="Tickets and plan", x_label="Ticket", y_label="Plan")'
        else:
            py_common = f'chart = vi.{ctor}({py_xy}, title="{series_title}", x_label="{axis_x}", y_label="{axis_y}", labels=True)'
            r_common = f'chart <- {rctor}({r_xy}, title="{series_title}", x_label="{axis_x}", y_label="{axis_y}", labels=TRUE)'
        out_examples.append(ex(f"{fam}-single-common", fam, "Single series, labeled", "common", "single", fam, table, [ctor], py_common, r_common))
        py_adv = (
            f'chart = vi.{ctor}({py_xy}, title="{series_title}", theme="editorial", x_label="{axis_x}", y_label="{axis_y}", zoom=True,\n'
            '    native={"legend": {"itemGap": 28}, "tooltip": {"confine": True}})\n'
            'chart = chart.customize(legend="bottom")'
        )
        r_adv = (
            f'chart <- {rctor}({r_xy}, title="{series_title}", theme="editorial", x_label="{axis_x}", y_label="{axis_y}", zoom=TRUE,\n'
            '  native=list(legend=list(itemGap=28), tooltip=list(confine=TRUE)))\n'
            'chart <- vi_customize(chart, legend="bottom")'
        )
        out_examples.append(ex(f"{fam}-single-advanced", fam, "Theme, zoom, and a native legend gap", "advanced", "single", fam, table, [ctor, "customize"], py_adv, r_adv,
                                note="legend.itemGap and tooltip.confine are ECharts fields. customize then moves the legend on the retained chart. An omitted theme is already nocturne; editorial is an explicit registry theme."))
        if point:
            py_gmin = 'chart = vi.Points(data=orders, x="amount", y="plan", group="region", title="By counter")'
            r_gmin = 'chart <- Points(orders, x="amount", y="plan", group="region", title="By counter")'
            py_gcom = 'chart = vi.Points(data=orders, x="amount", y="plan", group="region", title="By counter", legend="right", symbol_size=16)'
            r_gcom = 'chart <- Points(orders, x="amount", y="plan", group="region", title="By counter", legend="right", symbol_size=16)'
            py_gadv = 'chart = vi.Points(data=orders, x="amount", y="plan", group="region", title="By counter", theme="editorial", zoom=True)'
            r_gadv = 'chart <- Points(orders, x="amount", y="plan", group="region", title="By counter", theme="editorial", zoom=TRUE)'
            g_fixture = "orders"
        else:
            py_gmin = f'chart = vi.{ctor}(data=sales_region, x="month", y="amount", group="region", title="By counter")'
            r_gmin = f'chart <- {rctor}(sales_region, x="month", y="amount", group="region", title="By counter")'
            py_gcom = f'chart = vi.{ctor}(data=sales, x="month", y=["amount", "plan"], title="Takings and plan", legend="bottom")'
            r_gcom = f'chart <- {rctor}(sales, x="month", y=c("amount", "plan"), title="Takings and plan", legend="bottom")'
            g_fixture = "sales_region"
            if fam == "bars":
                py_gadv = 'chart = vi.Bars(data=sales_region, x="month", y="amount", group="region", stacked=True, title="Stacked counters", theme="ink")'
                r_gadv = 'chart <- Bars(sales_region, x="month", y="amount", group="region", stack="total", title="Stacked counters", theme="ink")'
            elif fam == "areas":
                py_gadv = 'chart = vi.Areas(data=sales_region, x="month", y="amount", group="region", stacked=True, fill_opacity=0.45, title="Stacked counters", theme="ink")'
                r_gadv = 'chart <- Areas(sales_region, x="month", y="amount", group="region", stack="total", fill_opacity=0.45, title="Stacked counters", theme="ink")'
            else:
                py_gadv = 'chart = vi.Lines(data=sales_region, x="month", y="amount", group="region", smooth=True, line_width=4, theme="editorial", title="By counter")'
                r_gadv = 'chart <- Lines(sales_region, x="month", y="amount", group="region", smooth=TRUE, line_width=4, theme="editorial", title="By counter")'
        out_examples.append(ex(f"{fam}-grouped-minimal", fam, "Grouped series, minimal", "minimal", "grouped", fam, g_fixture, [ctor], py_gmin, r_gmin))
        common_fixture = "orders" if point else "sales"
        out_examples.append(ex(f"{fam}-grouped-common", fam, "Several measures, or a grouped legend", "common", "grouped", fam, common_fixture, [ctor], py_gcom, r_gcom,
                                note="Python accepts several y columns in one argument. The R call uses the same y vector when the constructor does."))
        out_examples.append(ex(f"{fam}-grouped-advanced", fam, "Grouped series, stacked or layered", "advanced", "grouped", fam, g_fixture, [ctor, "layer"], py_gadv, r_gadv))
        facet_table = grouped
        py_facet = f'data={facet_table}, x="{x}", y="{y}"'
        r_facet = f'{facet_table}, x="{x}", y="{y}"'
        columns = 3 if fam == "lines" else 2
        column_title = "Three columns of independent charts" if fam == "lines" else "Two columns of independent charts"
        out_examples.append(ex(
            f"{fam}-facet-minimal", fam, "One chart per counter", "minimal", "facet", fam, facet_table, [ctor],
            f'chart = vi.{ctor}({py_facet}, group="region", display="grid", title="{series_title}")',
            f'chart <- {rctor}({r_facet}, group="region", display="grid", title="{series_title}")',
            note="group names the column. display=\"grid\" builds one independent chart per observed level. It does not aggregate."))
        out_examples.append(ex(
            f"{fam}-facet-common", fam, column_title, "common", "facet", fam, facet_table, [ctor],
            f'chart = vi.{ctor}({py_facet}, group="region", display={{"type": "grid", "columns": {columns}}}, title="{series_title}", y_label="{axis_y}")',
            f'chart <- {rctor}({r_facet}, group="region", display=list(type="grid", columns={columns}), title="{series_title}", y_label="{axis_y}")'))
        out_examples.append(ex(
            f"{fam}-facet-advanced", fam, "Independent charts, one column", "advanced", "facet", fam, facet_table, [ctor],
            f'chart = vi.{ctor}({py_facet}, group="region", display={{"type": "grid", "columns": 1, "gap": 12}}, title="{series_title}", theme="aurora", zoom=True)',
            f'chart <- {rctor}({r_facet}, group="region", display=list(type="grid", columns=1, gap=12), title="{series_title}", theme="aurora", zoom=TRUE)'))
        if fam == "lines":
            out_examples.append(ex(
                "lines-display-tabs", fam, "Independent charts in tabs", "common", "facet", fam, facet_table, [ctor],
                f'chart = vi.Lines({py_facet}, group="region", display="tabs", title="{series_title}")',
                f'chart <- Lines({r_facet}, group="region", display="tabs", title="{series_title}")',
                note="Each tab is its own chart, with its own zoom, legend, and toolbox."))
            out_examples.append(ex(
                "lines-display-sections", fam, "Independent charts in sections", "common", "facet", fam, facet_table, [ctor],
                f'chart = vi.Lines({py_facet}, group="region", display="sections", title="{series_title}")',
                f'chart <- Lines({r_facet}, group="region", display="sections", title="{series_title}")'))
            out_examples.append(ex(
                "lines-display-layout", fam, "Asymmetric responsive layout", "advanced", "facet", fam, facet_table, [ctor],
                'chart = vi.Lines(data=sales_region, x="month", y="amount", group="region", title="Counter takings",\n'
                '    display={"type": "grid", "layout": ["Harbor Harbor", "Market Garden"], "widths": [2, 1], "breakpoints": {700: ["Harbor", "Market", "Garden"]}})',
                'chart <- Lines(sales_region, x="month", y="amount", group="region", title="Counter takings",\n'
                '  display=list(type="grid", layout=c("Harbor Harbor", "Market Garden"), widths=c(2, 1), breakpoints=list("700"=c("Harbor", "Market", "Garden"))))',
                note="The layout names are the group levels. At 700px the span clears and the three charts stack."))
        if fam == "lines":
            out_examples.append(ex(
                "lines-layer", fam, "A second measure as a layer", "advanced", "grouped", fam, "sales", ["Lines", "layer", "vi_layer"],
                'chart = vi.Lines(data=sales, x="month", y="amount", layers=[vi.layer("plan", type="line", line_type="dashed", name="Plan")], title="Takings and plan")',
                'chart <- Lines(sales, x="month", y="amount", layers=list(vi_layer("plan", type="line", line_type="dashed", name="Plan")), title="Takings and plan")',
                note="A layer adds a measure. R refuses layers on a long grouped chart. Group the counters in the grouped example, or add the layer on one series as shown here."))
        out[-1]["examples"] = out_examples
    return out


def other_families():
    families = []

    def add(meta, examples):
        meta = dict(meta)
        meta["examples"] = examples
        families.append(meta)

    add(dict(family="pie", title="Pie", blurb="Slice size is the supplied value. A hole makes a donut. A rose keeps one outer radius. No share is computed for you.", hero="pie-minimal"), [
        ex("pie-minimal", "pie", "Slices", "minimal", "single", "pie", "pie", ["Pie"],
           'chart = vi.Pie(data=pie, label="name", value="n", title="Counter mix")',
           'chart <- Pie(pie, label="name", value="n", title="Counter mix")'),
        ex("pie-common", "pie", "Donut", "common", "single", "pie", "pie", ["Pie"],
           'chart = vi.Pie(data=pie, label="name", value="n", hole=0.55, title="Counter mix")',
           'chart <- Pie(pie, label="name", value="n", hole=0.55, title="Counter mix")'),
        ex("pie-advanced", "pie", "Rose, one chart per desk", "advanced", "facet", "pie", "pie_desk", ["Pie"],
           'chart = vi.Pie(data=pie_desk, label="name", value="n", rose="area", title="Counter mix", group="desk", display="grid")',
           'chart <- Pie(pie_desk, label="name", value="n", rose="area", title="Counter mix", group="desk", display="grid")',
           note="A pie keeps each group in its own chart. rose is area or radius. Slice names stay unique inside a desk."),
    ])
    add(dict(family="funnel", title="Funnel", blurb="Stage names are unique inside one funnel and the order stays as supplied unless you set sort. group and display build one funnel per group when the stages in that group are unique. Two separate stage lists still compose with Display.", hero="funnel-minimal"), [
        ex("funnel-minimal", "funnel", "Supplied stage order", "minimal", "single", "funnel", "funnel_a", ["Funnel"],
           'chart = vi.Funnel(data=funnel_a, label="stage", value="n", title="Visits to commits")',
           'chart <- Funnel(funnel_a, label="stage", value="n", title="Visits to commits")'),
        ex("funnel-common", "funnel", "Sort descending", "common", "single", "funnel", "funnel_a", ["Funnel"],
           'chart = vi.Funnel(data=funnel_a, label="stage", value="n", sort="descending", title="Visits to commits")',
           'chart <- Funnel(funnel_a, label="stage", value="n", sort="descending", title="Visits to commits")'),
        ex("funnel-advanced", "funnel", "Two funnels in one display", "advanced", "composition", "funnel", "funnel_a", ["Funnel", "Display"],
           'chart = vi.Display(vi.Funnel(data=funnel_a, label="stage", value="n", title="Front"), vi.Funnel(data=funnel_b, label="stage", value="n", title="Patio"), columns=2, titles=["Front", "Patio"])',
           'chart <- Display(Funnel(funnel_a, label="stage", value="n", title="Front"), Funnel(funnel_b, label="stage", value="n", title="Patio"), columns=2)'),
    ])
    add(dict(family="gauge", title="Gauge", blurb="One row is one gauge. min and max are the scale you supply. The value is not clipped into that scale, and it is not turned into a percent.", hero="gauge-minimal"), [
        ex("gauge-minimal", "gauge", "One reading", "minimal", "single", "gauge", "gauge", ["Gauge"],
           'chart = vi.Gauge(data=gauge, value="reading", label="name", min=0, max=100, title="Roaster")',
           'chart <- Gauge(gauge, value="reading", label="name", min=0, max=100, title="Roaster")'),
        ex("gauge-common", "gauge", "Two readings become two gauges", "common", "grouped", "gauge", "gauges", ["Gauge"],
           'chart = vi.Gauge(data=gauges, value="reading", label="name", min=0, max=100, title="Stations")',
           'chart <- Gauge(gauges, value="reading", label="name", min=0, max=100, title="Stations")',
           note="Several rows return a display of one gauge each."),
        ex("gauge-advanced", "gauge", "Native axis detail on one gauge", "advanced", "single", "gauge", "gauge", ["Gauge"],
           'chart = vi.Gauge(data=gauge, value="reading", label="name", min=0, max=100, title="Roaster", native={"series": [{"axisLine": {"lineStyle": {"width": 14}}}]})',
           'chart <- Gauge(gauge, value="reading", label="name", min=0, max=100, title="Roaster", native=list(series=list(list(axisLine=list(lineStyle=list(width=14))))))'),
    ])
    add(dict(family="histogram", title="Histogram", blurb="Bins are the lower, upper, and count you supply. The chart does not bin raw observations.", hero="histogram-minimal"), [
        ex("histogram-minimal", "histogram", "Supplied bins", "minimal", "single", "histogram", "hist", ["Histogram"],
           'chart = vi.Histogram(data=hist, lower="lower", upper="upper", count="count", title="Counts")',
           'chart <- Histogram(hist, lower="lower", upper="upper", count="count", title="Counts")'),
        ex("histogram-common", "histogram", "Title and axis names", "common", "single", "histogram", "hist", ["Histogram"],
           'chart = vi.Histogram(data=hist, lower="lower", upper="upper", count="count", title="Counts").customize(x_label="Bin", y_label="Count")',
           'chart <- vi_customize(Histogram(hist, lower="lower", upper="upper", count="count", title="Counts"), x_label="Bin", y_label="Count")'),
        ex("histogram-facet", "histogram", "One histogram per site", "advanced", "facet", "histogram", "hist_site", ["Histogram"],
           'chart = vi.Histogram(data=hist_site, lower="lower", upper="upper", count="count", title="Counts", group="site", display="grid")',
           'chart <- Histogram(hist_site, lower="lower", upper="upper", count="count", title="Counts", group="site", display="grid")',
           note="Bins stay the supplied edges and counts. Each site is its own chart."),
    ])
    add(dict(family="boxes", title="Boxes", blurb="Each row is one five-number summary you already computed. Outliers are a second supplied table, matched on the box label. They are not estimated. A grouped box chart does not take that outlier table; build one chart per group, or compose charts that already have their own outliers.", hero="boxes-minimal"), [
        ex("boxes-minimal", "boxes", "Five supplied numbers", "minimal", "single", "boxes", "boxes", ["Boxes"],
           'chart = vi.Boxes(data=boxes, label="label", lower="lower", q1="q1", median="median", q3="q3", upper="upper", title="Summaries")',
           'chart <- Boxes(boxes, label="label", lower="lower", q1="q1", median="median", q3="q3", upper="upper", title="Summaries")'),
        ex("boxes-common", "boxes", "Supplied outliers", "common", "single", "boxes", "boxes", ["Boxes"],
           'chart = vi.Boxes(data=boxes, label="label", lower="lower", q1="q1", median="median", q3="q3", upper="upper", outliers=outliers, title="Summaries")',
           'chart <- Boxes(boxes, label="label", lower="lower", q1="q1", median="median", q3="q3", upper="upper", outliers=outliers, title="Summaries")',
           note="Each outlier row names a box label and a supplied value. Unmatched labels are refused."),
        ex("boxes-facet", "boxes", "One panel per lab", "advanced", "facet", "boxes", "boxes_lab", ["Boxes"],
           'chart = vi.Boxes(data=boxes_lab, label="label", lower="lower", q1="q1", median="median", q3="q3", upper="upper", title="Summaries", group="lab", display="grid")',
           'chart <- Boxes(boxes_lab, label="label", lower="lower", q1="q1", median="median", q3="q3", upper="upper", title="Summaries", group="lab", display="grid")',
           note="Each lab keeps the five numbers supplied for that lab. group and an outlier table together are refused."),
    ])
    add(dict(family="distribution", title="Distribution", blurb="A density here is a supplied curve, not a density estimated from raw points. kind selects density, histogram, or qq and draws it with Lines, Bars, or Points. group overlays series. display=\"grid\" builds one chart per series.", hero="distribution-minimal"), [
        ex("distribution-minimal", "distribution", "One supplied curve", "minimal", "single", "distribution", "dens", ["Distribution"],
           'chart = vi.Distribution(data=dens, x="x", y="y", kind="density", title="Curve")',
           'chart <- Distribution(dens, x="x", y="y", kind="density", title="Curve")'),
        ex("distribution-group", "distribution", "Overlaid curves", "common", "grouped", "distribution", "dens_series", ["Distribution"],
           'chart = vi.Distribution(data=dens_series, x="x", y="y", group="series", kind="density", title="Curves")',
           'chart <- Distribution(dens_series, x="x", y="y", group="series", kind="density", title="Curves")',
           note="Both languages overlay the supplied series. Nothing is smoothed or estimated."),
        ex("distribution-facet", "distribution", "One curve per series", "advanced", "facet", "distribution", "dens_series", ["Distribution"],
           'chart = vi.Distribution(data=dens_series, x="x", y="y", kind="density", title="Curve", group="series", display="grid")',
           'chart <- Distribution(dens_series, x="x", y="y", kind="density", title="Curve", group="series", display="grid")',
           note="display=\"grid\" builds one independent chart per series. A second measure on one curve uses layers on Lines, shown in the Lines section."),
    ])
    add(dict(family="heatmap", title="Heatmap", blurb="Each cell is a supplied x, y, and value. The color scale is display, not a normalization of the numbers.", hero="heatmap-minimal"), [
        ex("heatmap-minimal", "heatmap", "Supplied cells", "minimal", "single", "heatmap", "heat", ["Heatmap"],
           'chart = vi.Heatmap(data=heat, x="x", y="y", value="value", title="Grid")',
           'chart <- Heatmap(heat, x="x", y="y", value="value", title="Grid")'),
        ex("heatmap-common", "heatmap", "Axis names", "common", "single", "heatmap", "heat", ["Heatmap"],
           'chart = vi.Heatmap(data=heat, x="x", y="y", value="value", title="Grid").customize(x_label="Column", y_label="Row")',
           'chart <- vi_customize(Heatmap(heat, x="x", y="y", value="value", title="Grid"), x_label="Column", y_label="Row")'),
        ex("heatmap-facet", "heatmap", "One grid per block", "advanced", "facet", "heatmap", "heat_block", ["Heatmap"],
           'chart = vi.Heatmap(data=heat_block, x="x", y="y", value="value", title="Grid", group="block", display="grid")',
           'chart <- Heatmap(heat_block, x="x", y="y", value="value", title="Grid", group="block", display="grid")',
           note="Each block is its own heatmap. Cell values are not rescaled across blocks."),
    ])
    add(dict(family="candles", title="Candles", blurb="Each category has one open, close, low, and high. The chart does not repair an incomplete session.", hero="candles-minimal"), [
        ex("candles-minimal", "candles", "Supplied sessions", "minimal", "single", "candles", "candles", ["Candles"],
           'chart = vi.Candles(data=candles, x="day", title="Sessions")',
           'chart <- Candles(candles, x="day", title="Sessions")'),
        ex("candles-common", "candles", "Named axis", "common", "single", "candles", "candles", ["Candles"],
           'chart = vi.Candles(data=candles, x="day", title="Sessions").customize(y_label="Price")',
           'chart <- vi_customize(Candles(candles, x="day", title="Sessions"), y_label="Price")'),
        ex("candles-facet", "candles", "One panel per book", "advanced", "facet", "candles", "candles_book", ["Candles"],
           'chart = vi.Candles(data=candles_book, x="day", title="Sessions", group="book", display="grid")',
           'chart <- Candles(candles_book, x="day", title="Sessions", group="book", display="grid")',
           note="Each book keeps its own open, close, low, and high. A repeated day inside one book is still refused."),
    ])
    add(dict(family="forest", title="Forest", blurb="Each row is one named study, a supplied estimate, and a supplied interval. label is the name. estimate, lower, and upper are preserved. The interval is not pooled or recalculated.", hero="forest-minimal"), [
        ex("forest-minimal", "forest", "Supplied intervals", "minimal", "single", "forest", "forest", ["Forest"],
           'chart = vi.Forest(data=forest, label="label", estimate="estimate", lower="lower", upper="upper", title="Supplied effects")',
           'chart <- Forest(forest, label="label", estimate="estimate", lower="lower", upper="upper", title="Supplied effects")',
           note="label names the study. estimate, lower, and upper are the supplied interval. Nothing is pooled."),
        ex("forest-common", "forest", "A supplied reference", "common", "single", "forest", "forest", ["Forest"],
           'chart = vi.Forest(data=forest, label="label", estimate="estimate", lower="lower", upper="upper", reference=0, title="Intervals")',
           'chart <- Forest(forest, label="label", estimate="estimate", lower="lower", upper="upper", reference=0, title="Intervals")'),
        ex("forest-facet", "forest", "One forest per set", "advanced", "facet", "forest", "forest_study", ["Forest"],
           'chart = vi.Forest(data=forest_study, label="label", estimate="estimate", lower="lower", upper="upper", title="Intervals", group="set", display="grid")',
           'chart <- Forest(forest_study, label="label", estimate="estimate", lower="lower", upper="upper", title="Intervals", group="set", display="grid")',
           note="Each set keeps the estimates and intervals supplied for that set."),
    ])
    add(dict(family="hierarchy", title="Treemap and sunburst", blurb="id and parent are the structure. value is supplied shelf area, and the chart keeps that number. roots must name every parentless id. A child total above its parent is refused. The parent is not replaced by the sum of its children. These charts are not partitioned by group: splitting the table would drop parents.", hero="treemap-minimal"), [
        ex("treemap-minimal", "hierarchy", "Treemap", "minimal", "single", "treemap", "tree", ["Treemap"],
           'chart = vi.Treemap(data=tree, roots=["root"], label="label", title="Shelf area")',
           'chart <- Treemap(tree, roots="root", label="label", title="Shelf area")',
           note="Menu is 240. Drinks and Food are 90 and 80. Those children sum to 170, which is below the parent, and the chart still draws 240. Espresso and Tea are 40 and 28 under Drinks. Pastry and Lunch are 32 and 36 under Food."),
        ex("sunburst-common", "hierarchy", "Sunburst", "common", "single", "sunburst", "tree", ["Sunburst"],
           'chart = vi.Sunburst(data=tree, roots=["root"], label="label", title="Rings")',
           'chart <- Sunburst(tree, roots="root", label="label", title="Rings")'),
        ex("treemap-advanced", "hierarchy", "Treemap with a native tooltip", "advanced", "single", "treemap", "tree", ["Treemap"],
           'chart = vi.Treemap(data=tree, roots=["root"], label="label", title="Tree", native={"tooltip": {"formatter": "{b}: {c}"}})',
           'chart <- Treemap(tree, roots="root", label="label", title="Tree", native=list(tooltip=list(formatter="{b}: {c}")))'),
    ])
    add(dict(family="parallel", title="Parallel coordinates", blurb="Each column is one supplied measurement and keeps its own range. ticket, wait, remake, and score are not rescaled onto one axis. Five or more axes keep that rule and use the dense axis treatment on a narrower page.", hero="parallel-minimal"), [
        ex("parallel-minimal", "parallel", "Four axes", "minimal", "single", "parallel", "par", ["Parallel"],
           'chart = vi.Parallel(data=par, variables=["ticket", "wait", "remake", "score"], id="id", title="Service measures")',
           'chart <- Parallel(par, variables=c("ticket", "wait", "remake", "score"), id="id", title="Service measures")',
           note="id names the observation. ticket, wait, remake, and score are supplied. A wait of 48 and a score of 30 stay on different scales."),
        ex("parallel-group", "parallel", "One series per cohort", "common", "grouped", "parallel", "par_group", ["Parallel"],
           'chart = vi.Parallel(data=par_group, variables=["ticket", "wait", "remake", "score"], id="id", group="cohort", title="Service measures")',
           'chart <- Parallel(par_group, variables=c("ticket", "wait", "remake", "score"), id="id", group="cohort", title="Service measures")'),
        ex("parallel-dense", "parallel", "Five axes, two cohorts", "advanced", "grouped", "parallel", "par_dense", ["Parallel"],
           'chart = vi.Parallel(data=par_dense, variables=["density", "roast", "crema", "acidity", "soluble"], id="id", group="cohort", title="Cup profiles", labels=["Bean density", "Roast minutes", "Crema depth", "Cup acidity", "Soluble yield percent"])',
           'chart <- Parallel(par_dense, variables=c("density", "roast", "crema", "acidity", "soluble"), id="id", group="cohort", title="Cup profiles", labels=c("Bean density", "Roast minutes", "Crema depth", "Cup acidity", "Soluble yield percent"))',
           note="Twelve observations in each cohort stay two series. Each axis keeps its own range, including the 0.004 and 14000 soluble values. On a narrower page, five or more axes alternate the axis titles, wrap long names, scroll the legend, and print an extreme value in scientific notation. Dragging an axis selects the observations in that range."),
        ex("parallel-facet", "parallel", "One panel per cohort", "advanced", "facet", "parallel", "par_group", ["Parallel"],
           'chart = vi.Parallel(data=par_group, variables=["ticket", "wait", "remake", "score"], id="id", title="Service measures", group="cohort", display="grid")',
           'chart <- Parallel(par_group, variables=c("ticket", "wait", "remake", "score"), id="id", title="Service measures", group="cohort", display="grid")',
           note="display=\"grid\" builds one chart per cohort. group without display keeps those cohorts as series on one chart."),
    ])
    add(dict(family="diagnostics", title="Diagnostics", blurb="Residuals, calibration, and ROC views plot the coordinates you supply. The kind selects the presentation, not a model.", hero="diagnostics-minimal"), [
        ex("diagnostics-minimal", "diagnostics", "Residuals", "minimal", "single", "diagnostics", "diag", ["Diagnostics"],
           'chart = vi.Diagnostics(data=diag, x="fitted", y="residual", title="Residuals")',
           'chart <- Diagnostics(diag, x="fitted", y="residual", title="Residuals")'),
        ex("diagnostics-common", "diagnostics", "Named residual axis", "common", "single", "diagnostics", "diag", ["Diagnostics"],
           'chart = vi.Diagnostics(data=diag, x="fitted", y="residual", kind="residuals", title="Residuals").customize(x_label="Fitted", y_label="Residual")',
           'chart <- vi_customize(Diagnostics(diag, x="fitted", y="residual", kind="residuals", title="Residuals"), x_label="Fitted", y_label="Residual")'),
        ex("diagnostics-advanced", "diagnostics", "Native point size", "advanced", "single", "diagnostics", "diag", ["Diagnostics"],
           'chart = vi.Diagnostics(data=diag, x="fitted", y="residual", title="Residuals", native={"series": [{"symbolSize": 16}]})',
           'chart <- Diagnostics(diag, x="fitted", y="residual", title="Residuals", native=list(series=list(list(symbolSize=16))))'),
    ])
    add(dict(family="surface", title="Surface, points, and paths", blurb="Scientific geometry uses the coordinates you supply. Path identity and order are explicit. Omitting them in Python keeps one trajectory in row order. R vi_path_3d always names a path column. SurfaceViews composes the grid and two supplied sections in both languages.", hero="surface-minimal"), [
        ex("surface-minimal", "surface", "Surface", "minimal", "analytical", "surface3d", "surf", ["Surface3D"],
           'chart = vi.Surface3D(data=surf, x="x", y="y", z="z", title="Brew temperature")',
           'chart <- Surface3D(surf, x="x", y="y", z="z", title="Brew temperature")',
           note="x is the minute, y is the station, and z is the supplied temperature. The ridge in the middle is in the table. A missing cell would stay a gap."),
        ex("points3d-common", "surface", "Points in three dimensions", "common", "analytical", "points3d", "surf", ["Points3D"],
           'chart = vi.Points3D(data=surf, x="x", y="y", z="z", title="Points")',
           'chart <- vi_points_3d(surf, x="x", y="y", z="z", title="Points")',
           note="Python Points3D applies nocturne when theme is omitted. R vi_points_3d applies studio when design is omitted. Pass design=\"nocturne\" on the R call for the same paper."),
        ex("path3d-advanced", "surface", "Named paths in a supplied order", "advanced", "analytical", "path3d", "path_course", ["Path3D"],
           'chart = vi.Path3D(data=path_course, x="x", y="y", z="z", path="path", order="step", title="Paths")',
           'chart <- vi_path_3d(path_course, x="x", y="y", z="z", path="path", order="step", title="Paths")',
           note="path names each trajectory. order sorts vertices inside that trajectory. The row order of the table is not the path order. Each path needs at least two vertices. Python Path3D applies nocturne when theme is omitted. R vi_path_3d applies studio when design is omitted."),
        ex("vectors3d", "surface", "3D vectors", "advanced", "analytical", "vectors3d", "vecs", ["Vectors3D"],
           'chart = vi.Vectors3D(data=vecs, x="x", y="y", z="z", xend="xend", yend="yend", zend="zend", title="Vectors")',
           'chart <- vi_vectors_3d(vecs, x="x", y="y", z="z", xend="xend", yend="yend", zend="zend", title="Vectors")',
           note="Python Vectors3D applies nocturne when theme is omitted. R vi_vectors_3d applies studio when design is omitted. Pass design=\"nocturne\" on the R call for the same paper."),
        ex("surface-views", "surface", "Surface and two sections", "advanced", "analytical", "surface-views", "surf", ["SurfaceViews"],
           'chart = vi.SurfaceViews(data=surf, x="x", y="y", z="z")',
           'chart <- SurfaceViews(surf, x="x", y="y", z="z")',
           note="The board is the supplied grid plus the cuts at the first x and the first y. Absent cells stay gaps."),
    ])
    add(dict(family="vectors", title="Planar vectors", blurb="Each row is a supplied origin and endpoint on a plane. The segment is the two points. Nothing is integrated.", hero="vectors-planar"), [
        ex("vectors-planar", "vectors", "Supplied endpoints", "minimal", "analytical", "vectors", "plane", ["Vectors"],
           'chart = vi.Vectors(data=plane, x="x", y="y", xend="xend", yend="yend", title="Vectors")',
           'chart <- Vectors(plane, x="x", y="y", xend="xend", yend="yend", title="Vectors")'),
        ex("vectors-common", "vectors", "Named vectors", "common", "analytical", "vectors", "plane", ["Vectors"],
           'chart = vi.Vectors(data=plane.with_columns(id=pl.Series(["a", "b", "c", "d"])), x="x", y="y", xend="xend", yend="yend", id="id", title="Vectors")',
           'chart <- Vectors(copy(plane)[, id := c("a", "b", "c", "d")], x="x", y="y", xend="xend", yend="yend", id="id", title="Vectors")',
           note="id is a supplied name. It is not computed from the endpoints."),
        ex("vectors-theme", "vectors", "An explicit theme", "advanced", "analytical", "vectors", "plane", ["Vectors"],
           'chart = vi.Vectors(data=plane, x="x", y="y", xend="xend", yend="yend", title="Vectors", theme="editorial")',
           'chart <- Vectors(plane, x="x", y="y", xend="xend", yend="yend", title="Vectors", design="editorial")',
           note="Python names the installed design with theme=. R Vectors takes design= for that same name. Omitting either one applies nocturne."),
    ])
    add(dict(family="ternary", title="Ternary", blurb="a, b, and c are supplied fractional components. The chart does not check that they sum to one, and it does not normalize them.", hero="ternary"), [
        ex("ternary", "ternary", "Supplied components", "minimal", "analytical", "ternary", "tern", ["Ternary"],
           'chart = vi.Ternary(data=tern, a="a", b="b", c="c", title="Cup compositions")',
           'chart <- Ternary(tern, a="a", b="b", c="c", title="Cup compositions")',
           note="a, b, and c are roast, water, and milk as supplied fractions. Each of these six rows sums to 1. The chart does not check or normalize that sum."),
        ex("ternary-common", "ternary", "Named compositions", "common", "analytical", "ternary", "tern", ["Ternary"],
           'chart = vi.Ternary(data=tern, a="a", b="b", c="c", id="name", title="Compositions")',
           'chart <- Ternary(tern, a="a", b="b", c="c", id="name", title="Compositions")'),
        ex("ternary-advanced", "ternary", "Corner labels you choose", "advanced", "analytical", "ternary", "tern", ["Ternary"],
           'chart = vi.Ternary(data=tern, a="a", b="b", c="c", labels=["Roast", "Water", "Milk"], title="Compositions", theme="editorial")',
           'chart <- Ternary(tern, a="a", b="b", c="c", labels=c("Roast", "Water", "Milk"), title="Compositions", design="editorial")',
           note="labels names the three corners. Python theme= and R design= select the same installed design."),
    ])
    add(dict(family="radar", title="Radar", blurb="One row is one profile. Every variable needs an explicit min and max, and every value must sit inside those bounds. Values are not normalized.", hero="radar-minimal"), [
        ex("radar-minimal", "radar", "Two profiles", "minimal", "single", "radar", "radar", ["Radar"],
           'chart = vi.Radar(data=radar, variables=["clarity", "coverage", "stability", "speed"], bounds={"clarity": [0, 10], "coverage": [0, 10], "stability": [0, 10], "speed": [0, 10]}, label="profile", title="Profiles")',
           'chart <- Radar(radar, variables=c("clarity", "coverage", "stability", "speed"), bounds=list(clarity=c(0, 10), coverage=c(0, 10), stability=c(0, 10), speed=c(0, 10)), label="profile", title="Profiles")'),
        ex("radar-common", "radar", "A named theme", "common", "single", "radar", "radar", ["Radar"],
           'chart = vi.Radar(data=radar, variables=["clarity", "coverage", "stability", "speed"], bounds={"clarity": [0, 10], "coverage": [0, 10], "stability": [0, 10], "speed": [0, 10]}, label="profile", title="Profiles", theme="editorial")',
           'chart <- Radar(radar, variables=c("clarity", "coverage", "stability", "speed"), bounds=list(clarity=c(0, 10), coverage=c(0, 10), stability=c(0, 10), speed=c(0, 10)), label="profile", title="Profiles", theme="editorial")'),
        ex("radar-advanced", "radar", "A wider native radius", "advanced", "single", "radar", "radar", ["Radar"],
           'chart = vi.Radar(data=radar, variables=["clarity", "coverage", "stability", "speed"], bounds={"clarity": [0, 10], "coverage": [0, 10], "stability": [0, 10], "speed": [0, 10]}, label="profile", title="Profiles", native={"radar": {"radius": "68%"}})',
           'chart <- Radar(radar, variables=c("clarity", "coverage", "stability", "speed"), bounds=list(clarity=c(0, 10), coverage=c(0, 10), stability=c(0, 10), speed=c(0, 10)), label="profile", title="Profiles", native=list(radar=list(radius="68%")))',
           note="At least three distinct variables are required. group without display is refused, because a radar is not a series split. Use display=\"grid\" when each group should be its own chart."),
    ])
    add(dict(family="bar3d", title="Bar3D", blurb="Each bar is a supplied x, y, and signed height. Duplicate positions are refused. Nothing is binned.", hero="bar3d-minimal"), [
        ex("bar3d-minimal", "bar3d", "Supplied heights", "minimal", "analytical", "bar3d", "bars3d", ["Bar3D"],
           'chart = vi.Bar3D(data=bars3d, x="x", y="y", z="z", title="Heights")',
           'chart <- Bar3D(bars3d, x="x", y="y", z="z", title="Heights")'),
        ex("bar3d-common", "bar3d", "Named bars", "common", "analytical", "bar3d", "bars3d", ["Bar3D"],
           'chart = vi.Bar3D(data=bars3d, x="x", y="y", z="z", id="name", title="Heights")',
           'chart <- Bar3D(bars3d, x="x", y="y", z="z", id="name", title="Heights")'),
        ex("bar3d-advanced", "bar3d", "An explicit theme", "advanced", "analytical", "bar3d", "bars3d", ["Bar3D"],
           'chart = vi.Bar3D(data=bars3d, x="x", y="y", z="z", title="Heights", theme="editorial")',
           'chart <- Bar3D(bars3d, x="x", y="y", z="z", title="Heights", theme="editorial")',
           note="The picture is a WebGL view. A static image export of the GL layer can be blank in some browsers; the page itself is the chart."),
    ])
    add(dict(family="network", title="Network and Sankey", blurb="Nodes and links are the rows you supply. A zero weight stays zero. Nothing is balanced or aggregated.", hero="network-minimal"), [
        ex("network-minimal", "network", "Supplied routes", "minimal", "single", "network", "nodes", ["Network"],
           'chart = vi.Network(nodes, links, title="Cafe routes")',
           'chart <- Network(nodes, links, title="Cafe routes")',
           note="The node id is the structural identity. source and target on a link must be those ids. value is the supplied crate count on that route."),
        ex("network-common", "network", "Weights on a circle", "common", "single", "network", "nodes", ["Network"],
           'chart = vi.Network(nodes, links, value="value", layout="circular", title="Links")',
           'chart <- Network(nodes, links, weight="value", layout="circular", title="Links")'),
        ex("sankey-advanced", "network", "Sankey", "advanced", "single", "sankey", "links", ["Sankey"],
           'chart = vi.Sankey(data=links, source="source", target="target", value="value", title="Crate flow")',
           'chart <- Sankey(links, source="source", target="target", value="value", title="Crate flow")',
           note="source, target, and value are the supplied flow. Dock sends 12 to Storage. Storage sends 8, 6, and 3 onward, which is 17. The chart draws each link and does not balance the node."),
    ])
    add(dict(family="chord", title="Chord", blurb="Each ribbon is a supplied nonnegative mass. The angles are the chord layout. The chart does not add those masses into a node total.", hero="chord-minimal"), [
        ex("chord-minimal", "chord", "Supplied exchanges", "minimal", "single", "chord", "nodes", ["Chord"],
           'chart = vi.Chord(nodes, links, title="Route mass")',
           'chart <- Chord(nodes, links, title="Route mass")',
           note="Each ribbon is one supplied link value. The chart does not add those values into a node total. Every endpoint has to be a node id. A negative mass is refused."),
        ex("chord-common", "chord", "Two masses between the same desks", "common", "single", "chord", "chord_edges", ["Chord"],
           'chart = vi.Chord(chord_nodes, chord_edges, relationship_id="edge", title="Exchanges")',
           'chart <- Chord(chord_nodes, chord_edges, relationship_id="edge", title="Exchanges")',
           note="hm-a and hm-b are both Harbor to Market. Distinct edge ids keep them as two ribbons. The chart does not add 12 and 4."),
        ex("chord-advanced", "chord", "An explicit theme", "advanced", "single", "chord", "nodes", ["Chord"],
           'chart = vi.Chord(nodes, links, title="Exchanges", theme="editorial")',
           'chart <- Chord(nodes, links, title="Exchanges", design="editorial")',
           note="Python names the installed design with theme=. R Chord takes design= for that same name. group and display are refused. Build each chord, then compose with Display."),
    ])
    add(dict(family="calendar", title="Calendar", blurb="Each row is one supplied day and one supplied value. Missing days stay missing. They are not filled with zero. The range must contain every supplied day.", hero="calendar-minimal"), [
        ex("calendar-minimal", "calendar", "Supplied days", "minimal", "single", "calendar", "calendar_days", ["Calendar"],
           'chart = vi.Calendar(data=calendar_days, date="day", value="n", title="January")',
           'chart <- Calendar(calendar_days, date="day", value="n", title="January")'),
        ex("calendar-common", "calendar", "An explicit month", "common", "single", "calendar", "calendar_days", ["Calendar"],
           'chart = vi.Calendar(data=calendar_days, date="day", value="n", date_range=["2026-01-01", "2026-01-31"], title="January", theme="editorial")',
           'chart <- Calendar(calendar_days, date="day", value="n", date_range=c("2026-01-01", "2026-01-31"), title="January", theme="editorial")',
           note="date_range is the display window. Days outside it are refused. Days inside it that have no row stay empty."),
        ex("calendar-advanced", "calendar", "A native cell size", "advanced", "single", "calendar", "calendar_days", ["Calendar"],
           'chart = vi.Calendar(data=calendar_days, date="day", value="n", title="January", native={"calendar": {"cellSize": [18, 18]}})',
           'chart <- Calendar(calendar_days, date="day", value="n", title="January", native=list(calendar=list(cellSize=list(18, 18))))'),
    ])
    add(dict(family="tree", title="Tree", blurb="id and parent are the reporting lines. A missing parent is a root. value is the people in that role, not a subtree total. The layout is orthogonal or radial.", hero="tree-minimal"), [
        ex("tree-minimal", "tree", "Parent links", "minimal", "single", "tree", "org", ["Tree"],
           'chart = vi.Tree(data=org, id="id", parent="parent", label="label", value="value", title="Cafe roles")',
           'chart <- Tree(org, id="id", parent="parent", label="label", value="value", title="Cafe roles")',
           note="Owner is 1. The espresso bar is 4 and the lunch line is 5. Those annotations are not added into the owner. A cycle or a parent that is not in the table is refused."),
        ex("tree-common", "tree", "Top to bottom", "common", "single", "tree", "org", ["Tree"],
           'chart = vi.Tree(data=org, id="id", parent="parent", label="label", value="value", orient="TB", title="Cafe roles")',
           'chart <- Tree(org, id="id", parent="parent", label="label", value="value", orient="TB", title="Cafe roles")'),
        ex("tree-advanced", "tree", "Radial layout", "advanced", "single", "tree", "org", ["Tree"],
           'chart = vi.Tree(data=org, id="id", parent="parent", label="label", value="value", layout="radial", title="Cafe roles", theme="editorial")',
           'chart <- Tree(org, id="id", parent="parent", label="label", value="value", layout="radial", title="Cafe roles", theme="editorial")',
           note="orient is LR, RL, TB, or BT. layout is orthogonal or radial."),
    ])
    add(dict(family="scene", title="Scene", blurb="A scene places the supplied process. Relationship endpoints must exist on the node table. Layout is supplied coordinates, layered ranks, circular, or force. R force and circular accept plain nodes and relationships. Groups, annotations, and custom node dimensions stay on supplied and layered scenes.", hero="scene-minimal"), [
        ex("scene-minimal", "scene", "Layered ranks", "minimal", "analytical", "scene", "nodes", ["Scene"],
           'chart = vi.Scene(nodes, links, layout="layered", title="Scene")',
           'chart <- Scene(nodes, links, layout="layered", title="Scene")',
           note="Layered placement is display geometry from the links. It is not a supplied coordinate."),
        ex("scene-common", "scene", "Circular layout", "common", "analytical", "scene", "nodes", ["Scene"],
           'chart = vi.Scene(nodes, links, value="value", layout="circular", title="Scene")',
           'chart <- Scene(nodes, links, layout="circular", title="Scene")'),
        ex("scene-force", "scene", "Force layout", "common", "analytical", "scene", "nodes", ["Scene"],
           'chart = vi.Scene(nodes, links, value="value", layout="force", title="Scene")',
           'chart <- Scene(nodes, links, layout="force", title="Scene")',
           note="Python's omitted layout is force when x and y are omitted. R's omitted layout uses supplied centers when every node has them, and layers otherwise."),
        ex("scene-supplied", "scene", "Supplied coordinates", "advanced", "analytical", "scene", "scene_nodes", ["Scene"],
           'chart = vi.Scene(scene_nodes, links, x="x", y="y", layout="supplied", title="Scene")',
           'chart <- Scene(scene_nodes, links, layout="supplied", title="Scene")',
           note="Supplied layout keeps the x and y on the node table. R reads those columns. Python names them with x and y."),
    ])
    add(dict(family="transitions", title="Transitions", blurb="The single display is one directed graph, including a self-loop. The board display adds the matrix and the other supplied views. Holding and population tables belong on the board, not on the single graph. Save and reopen use the same archive as any other chart.", hero="transitions-minimal"), [
        ex("transitions-minimal", "transitions", "One directed graph", "minimal", "analytical", "transitions", "states", ["Transitions", "TransitionGraph"],
           'chart = vi.Transitions(states, trans, value="value", title="States")',
           'chart <- Transitions(states, trans_r, display="single")',
           note="Python column names are source and target. R's single graph reads from and to. The R default display is the board, so this call passes display=\"single\"."),
        ex("transitions-common", "transitions", "Board", "common", "analytical", "transitions", "states", ["TransitionBoard", "Transitions"],
           'chart = vi.Transitions(states, trans, value="value", display="board", title="States")',
           'chart <- Transitions(states, trans_r, display="board")',
           note="display is single, board, grid, tabs, or sections. board and grid are the matrix-and-graph board. tabs and sections place those same views."),
        ex("transitions-focus", "transitions", "Focus one state", "advanced", "analytical", "transitions", "states", ["Transitions"],
           'chart = vi.Transitions(states, trans, value="value", focus="a", title="States")',
           'chart <- Transitions(states, trans_r, display="single", focus="a")',
           note="focus must be a supplied state id. On a board, the same argument highlights that state in the views."),
        ex("transitions-reopen", "transitions", "Save the graph and reopen it", "advanced", "analytical", "transitions", "states", ["Transitions", "open_chart", "vi_open"],
           '''
import tempfile
from pathlib import Path
chart = vi.Transitions(states, trans, value="value", title="States")
folder = Path(tempfile.mkdtemp())
chart.save(folder / "states.vi")
chart = vi.open_chart(folder / "states.vi")
''',
           '''
chart <- Transitions(states, trans_r, display="single")
folder <- tempfile()
dir.create(folder)
archive <- file.path(folder, "states.rds")
vi_save(chart, archive)
chart <- vi_open(archive)
''',
           note="The reopened object is the same directed graph. The archive is editable. HTML remains a snapshot."),
    ])
    add(dict(family="evolution", title="Evolution", blurb="Playback walks supplied states. time and keys are required. The player does not interpolate a new observation.", hero="evolution-minimal"), [
        ex("evolution-minimal", "evolution", "Supplied states", "minimal", "analytical", "evolution", "evo", ["Evolution"],
           'chart = vi.Evolution(data=evo, x="x", y="y", time="t", keys="id", title="Counter positions")',
           'chart <- Evolution(evo, x="x", y="y", time="t", keys="id", title="Counter positions")',
           note="t is the supplied state, 0 through 3. id is Harbor, Market, or Garden. x and y are the supplied position in that state. The player does not insert a state between them."),
        ex("evolution-common", "evolution", "A bar player with a slower interval", "common", "analytical", "evolution", "evo", ["Evolution"],
           'chart = vi.Evolution(data=evo, x="x", y="y", time="t", keys="id", type="bar", interval=1500, title="States")',
           'chart <- Evolution(evo, x="x", y="y", time="t", keys="id", type="bar", interval=1500, title="States")'),
        ex("evolution-advanced", "evolution", "Emphasize values that differ from the previous state", "advanced", "analytical", "evolution", "panel", ["Evolution"],
           'chart = vi.Evolution(data=panel, x="region", y="amount", time="month", keys="region", scenario="scenario", emphasize="change", title="Takings")',
           'chart <- Evolution(panel, x="region", y="amount", time="month", keys="region", scenario="scenario", emphasize="change", title="Takings")',
           note="emphasize='change' rings a point whose supplied value differs from the previous state in that scenario. The ring is display-only."),
    ])
    add(dict(family="world", title="World", blurb="A world binds one supplied table to ordinary chart templates and returns a display. Templates must be retained charts, not displays.", hero="world-minimal"), [
        ex("world-minimal", "world", "Two views, one table", "minimal", "analytical", "world", "panel", ["World"],
           'base = panel.filter(pl.col("scenario") == "base")\nchart = vi.World(base, vi.Lines(data=base, x="region", y="amount", title="Takings"), vi.Bars(data=base, x="region", y="plan", title="Plan"), time="month", keys="region")',
           'base <- panel[scenario == "base"]\nchart <- vi_world(base, Lines(base, x="region", y="amount", title="Takings"), Bars(base, x="region", y="plan", title="Plan"), time="month", keys="region")',
           note="This call keeps one scenario, so each counter is a single row in a month. The next example keeps both scenarios."),
        ex("world-common", "world", "Two scenarios", "common", "analytical", "world", "panel", ["World"],
           'chart = vi.World(panel, vi.Lines(data=panel, x="region", y="amount", title="Takings"), vi.Bars(data=panel, x="region", y="plan", title="Plan"), time="month", keys="region", scenario="scenario", columns=2)',
           'chart <- vi_world(panel, Lines(panel, x="region", y="amount", title="Takings"), Bars(panel, x="region", y="plan", title="Plan"), time="month", keys="region", scenario="scenario", columns=2)'),
        ex("world-advanced", "world", "A guide on a numeric view", "advanced", "analytical", "world", "guide_frame", ["World"],
           'chart = vi.World(guide_frame, vi.Points(data=guide_frame, x="x", y="y", title="Position"), time="t", keys="id", guide={"heading": "heading", "text": "note", "xlim": ["xmin", "xmax"], "ylim": ["ymin", "ymax"], "point": ["px", "py", "plabel"]})',
           'chart <- vi_world(guide_frame, Points(guide_frame, x="x", y="y", title="Position"), time="t", keys="id", guide=list(heading="heading", text="note", xlim=c("xmin", "xmax"), ylim=c("ymin", "ymax"), point=c("px", "py", "plabel")))',
           note="The guide reads the first supplied observation of each state. It does not add a state."),
    ])
    add(dict(family="composition", title="Display, tabs, and sections", blurb="Display places charts you already built. Tabs and sections keep those same charts. relayout and vi_relayout change placement on the retained object. A running session can apply that placement without rebuilding the charts.", hero="display-minimal"), [
        ex("display-minimal", "composition", "Two charts", "minimal", "composition", "display", "sales", ["Display"],
           'chart = vi.Display(vi.Lines(data=sales, x="month", y="amount", title="Takings"), vi.Bars(data=sales, x="month", y="plan", title="Plan"), columns=2, titles=["Takings", "Plan"])',
           'chart <- Display(Lines(sales, x="month", y="amount", title="Takings"), Bars(sales, x="month", y="plan", title="Plan"), columns=2)'),
        ex("display-common", "composition", "A named layout", "common", "composition", "display", "sales", ["Display"],
           'chart = vi.Display(main=vi.Lines(data=sales, x="month", y="amount", title="Takings"), side=vi.Bars(data=sales, x="month", y="plan", title="Plan"), layout=["main main side"], widths=[1, 1, 1])',
           'chart <- Display(main=Lines(sales, x="month", y="amount", title="Takings"), side=Bars(sales, x="month", y="plan", title="Plan"), layout=c("main main side"), widths=c(1, 1, 1))'),
        ex("display-relayout", "composition", "Stack the same two charts", "advanced", "composition", "display", "sales", ["Display", "relayout", "vi_relayout"],
           'board = vi.Display(main=vi.Lines(data=sales, x="month", y="amount", title="Takings"), side=vi.Bars(data=sales, x="month", y="plan", title="Plan"), layout=["main main side"], widths=[1, 1, 1])\nchart = board.relayout(layout=["main", "side"], widths=None)',
           'board <- Display(main=Lines(sales, x="month", y="amount", title="Takings"), side=Bars(sales, x="month", y="plan", title="Plan"), layout=c("main main side"), widths=c(1, 1, 1))\nchart <- vi_relayout(board, layout=c("main", "side"), widths=NULL)',
           note="This edits placement on the retained display. The charts stay the same objects. A page that is already open changes through live.relayout or vi_relayout(..., session=), which needs that session."),
        ex("tabs-advanced", "composition", "Tabs, then edit one view", "advanced", "composition", "display", "sales", ["Tabs", "Sections"],
           'chart = vi.Tabs(vi.Lines(data=sales, x="month", y="amount", title="Takings"), vi.Bars(data=sales, x="month", y="plan", title="Plan"), titles=["Takings", "Plan"])\nchart = chart.edit_view("Takings", y_label="Takings")',
           'chart <- vi_tabs(list(Lines(sales, x="month", y="amount", title="Takings"), Bars(sales, x="month", y="plan", title="Plan")), titles=c("Takings", "Plan"))\nchart <- vi_edit_view(chart, list("Takings"), y_label="Takings")',
           note="Python edit_view also accepts a zero-based index. R vi_edit_view accepts a one-based index or a title path."),
    ])
    return families


def lifecycle_and_reference():
    items = []
    items.append(ex(
        "lifecycle", "lifecycle", "Create, customize, navigate, select, save, reopen, export", "advanced", "workflow", "lifecycle", "sales",
        ["Lines", "customize", "navigate", "selection_keys", "save", "open_chart", "export", "vi_save", "vi_open", "vi_navigate", "vi_selection"],
        '''
import tempfile
from pathlib import Path
chart = vi.Lines(data=sales, x="month", y="amount", title="Counter takings", keys="month")
chart = chart.customize(title="Revised takings", x_label="Month", y_label="Takings", zoom=True)
chart = chart.navigate(x=(0, 60))
window = chart.viewport()
tokens = chart.selection_keys()
folder = Path(tempfile.mkdtemp())
chart.save(folder / "amounts.vi")
chart = vi.open_chart(folder / "amounts.vi")
chart = chart.customize(title="After reopen")
chart.export(folder / "amounts.html")
''',
        '''
chart <- Lines(sales, x="month", y="amount", title="Counter takings")
chart <- vi_customize(chart, title="Revised takings", x_label="Month", y_label="Takings", zoom=TRUE)
chart <- vi_navigate(chart, x=c(0, 60))
chart <- vi_selection(chart, keys="month")
folder <- tempfile()
dir.create(folder)
archive <- file.path(folder, "amounts.rds")
vi_save(chart, archive)
chart <- vi_open(archive)
chart <- vi_customize(chart, title="After reopen")
vi_save(chart, file.path(folder, "amounts.html"))
''',
        note="Python LiveSession.select uses the tokens from selection_keys. R vi_select sends the supplied key, such as a month name, through a live proxy. The archive is the editable file. The HTML file is a snapshot."))
    items.append(ex(
        "agent-discover", "discovery", "Ask what the library can draw", "common", "workflow", "discovery", None,
        ["discover", "capabilities", "vi_discover", "vi_capabilities"],
        '''
guide = vi.discover()
cards = vi.discover("compare amounts across regions", limit=3)
print(cards)
catalog = vi.capabilities("line")
''',
        '''
guide <- vi_discover()
cards <- vi_discover("compare amounts across regions", limit=3, executable=TRUE, compact=TRUE)
print(cards)
catalog <- vi_capabilities(search="line")
''',
        shot=False))
    items.append(ex(
        "parameters", "parameters", "Read a parameter, then keep an unknown native property", "common", "workflow", "config", "sales",
        ["config_parameters", "config_parameter", "config_diagnose", "vi_config_parameters", "vi_config_parameter"],
        '''
lines = vi.config_parameters("lines")
title = vi.config_parameter("vi:title")
chart = vi.Lines(data=sales, x="month", y="amount", title="Counter takings", native={"viReadmeProbe": True})
kept = chart.option["viReadmeProbe"]
diagnosis = vi.config_diagnose(chart.option)
''',
        '''
lines <- vi_config_parameters("lines")
title <- vi_config_parameter("vi:title")
chart <- Lines(sales, x="month", y="amount", title="Counter takings", native=list(viReadmeProbe=TRUE))
diagnosis <- vi_config_diagnose(vi_plot_option(chart))
''',
        shot=False,
        note="This is the pass-through for a name the basis tables do not list. Ordinary titles, labels, legends, and zoom use customize. Known ECharts fields use native with their real names, as in the chart examples."))
    items.append(ex(
        "theme-installed", "themes", "Use an installed theme by name", "common", "single", "theme", "sales",
        ["theme", "designs", "Lines", "vi_theme", "vi_designs"],
        '''
installed = list(vi.designs().inspect())
chart = vi.Lines(data=sales, x="month", y="amount", title="Counter takings", theme="nocturne")
''',
        '''
installed <- names(vi_designs()$entries)
chart <- Lines(sales, x="month", y="amount", title="Counter takings", theme="nocturne")
''',
        note="Omitting theme and design applies nocturne. Naming theme=\"nocturne\" is the same installed design. R also accepts the older presets report, midnight, paper, and presentation when you pass them. Python raises VI_DESIGN for those four names. studio is one registry theme, not the default."))
    items.append(ex(
        "update-continue", "lifecycle", "Replace the table and keep editing", "common", "workflow", "update", "sales",
        ["update", "vi_update"],
        '''
chart = vi.Lines(data=sales, x="month", y="amount", title="Counter takings")
revised = sales.with_columns(pl.col("amount") + 1)
chart = chart.update(revised, title="Revised takings")
''',
        '''
revised <- copy(sales)[, amount := amount + 1]
chart <- Lines(revised, x="month", y="amount", title="Revised takings")
''',
        note="Python chart.update replaces the retained table and keeps the recipe. R vi_update does that through a live proxy. Without a session, build the chart again from the revised table. Adding 1 is part of this example. The chart does not add it."))
    items.append(ex(
        "data-only-interval", "lifecycle", "Data-only interval option", "common", "workflow", "data_only", None,
        ["data_only_option"],
        '''
forest = pl.DataFrame({
    "label": ["Adams 2019", "Berg 2020"],
    "estimate": [1.4, 0.8],
    "lower": [0.6, 0.1],
    "upper": [2.2, 1.5],
})
print(forest)
option = vi.data_only_option(forest, kind="interval", label="label", estimate="estimate", lower="lower", upper="upper", title="Intervals")
''',
        '''
forest <- data.table(label=c("Adams 2019","Berg 2020"), estimate=c(1.4,0.8), lower=c(0.6,0.1), upper=c(2.2,1.5))
print(forest)
option <- data_only_option(forest, kind="interval", label="label", estimate="estimate", lower="lower", upper="upper", title="Intervals")
''',
        shot=False,
        note="The option keeps the supplied estimates and endpoints. It does not add a tooltip formatter or a renderItem. R data_only_option requires a data.frame. The interactive Forest chart is a different object."))
    return [dict(family="lifecycle", title="Lifecycle, discovery, parameters, and themes", blurb="The same chart object is what you customize, save, and reopen.", hero="lifecycle", examples=items)]


def api_levels():
    return [dict(
        family="levels", title="Three levels of control", gallery=False, hero="api-level-customize",
        blurb="The same counter ledger, with more control each time.",
        examples=[
            ex("api-level-customize", "levels", "Retained labels, legend, zoom, and theme", "common", "workflow", "customize", "sales",
               ["Lines", "customize", "vi_customize"],
               '''
chart = vi.Lines(data=sales, x="month", y="amount", title="Counter takings")
chart = chart.customize(x_label="Month", y_label="Takings", legend="bottom", zoom=True, theme="editorial")
''',
               '''
chart <- Lines(sales, x="month", y="amount", title="Counter takings")
chart <- vi_customize(chart, x_label="Month", y_label="Takings", legend="bottom", zoom=TRUE, theme="editorial")
''',
               note="customize and vi_customize edit the retained chart. The series are not rebuilt from the table."),
            ex("api-level-spec", "levels", "The same chart as a specification", "common", "workflow", "spec", "sales",
               ["spec", "from_spec", "vi_spec", "vi_spec_render", "customize"],
               '''
recipe = vi.spec("Lines", data="sales", mapping={"x": "month", "y": "amount"}, args={"title": "Counter takings"}, design="nocturne")
chart = vi.from_spec(recipe, {"sales": sales})
chart = chart.customize(y_label="Takings")
''',
               '''
recipe <- vi_spec("Lines", data="sales", mapping=list(x="month", y="amount"), args=list(title="Counter takings"), design="nocturne")
chart <- vi_spec_render(recipe, data=list(sales=sales), designs=vi_designs(), render=FALSE)
chart <- vi_customize(chart, y_label="Takings")
''',
               note="spec and vi_spec record the construction. from_spec and vi_spec_render build the chart. Python uses the installed registry when designs is omitted. R passes designs=vi_designs() when the specification names a registry theme. The following customize is the same retained edit as the previous example."),
            ex("api-level-native", "levels", "Native legend gap, then a retained legend move", "advanced", "workflow", "native", "sales",
               ["Lines", "customize", "vi_customize"],
               '''
chart = vi.Lines(data=sales, x="month", y="amount", title="Counter takings", native={"legend": {"itemGap": 28}, "tooltip": {"confine": True}})
chart = chart.customize(y_label="Takings", legend="bottom")
''',
               '''
chart <- Lines(sales, x="month", y="amount", title="Counter takings", native=list(legend=list(itemGap=28), tooltip=list(confine=TRUE)))
chart <- vi_customize(chart, y_label="Takings", legend="bottom")
''',
               note="legend.itemGap and tooltip.confine are ECharts fields. The legend move afterwards does not rebuild the line."),
        ],
    )]


CATEGORIES = [
    ("foundational", "Foundational visualizations",
     "Lines, bars, areas, points, pies, funnels, and gauges. These are the ordinary first calls: a table, the columns, and a title.",
     ["lines", "bars", "areas", "points", "pie", "funnel", "gauge"]),
    ("statistical", "Statistical and distribution visualizations",
     "Histograms, supplied curves, boxes, forests, and diagnostics. The numbers are the ones you supply. The chart does not bin, estimate, or recalculate an interval.",
     ["histogram", "distribution", "boxes", "forest", "diagnostics"]),
    ("scientific", "Multivariate and scientific visualizations",
     "Heatmaps, parallel axes, candles, radar profiles, ternary components, planar and spatial vectors, surfaces, and 3D bars. Geometry stays on the supplied coordinates.",
     ["heatmap", "parallel", "candles", "radar", "ternary", "vectors", "surface", "bar3d"]),
    ("relationships", "Relationships and hierarchies",
     "Networks, chords, Sankey flows, trees, treemaps, sunbursts, and process scenes. Parents, endpoints, and values come from the tables.",
     ["network", "chord", "hierarchy", "tree", "scene"]),
    ("temporal", "Temporal and dynamic visualization",
     "Calendars, transition graphs and boards, evolution players, and worlds. Playback walks supplied states. It does not invent a new observation.",
     ["calendar", "transitions", "evolution", "world"]),
    ("composition", "Composition and display",
     "group and display on a constructor build series or one chart per group. Display, tabs, and sections place charts you already built, including different families.",
     ["composition"]),
    ("advanced", "Customization and advanced APIs",
     "Themes, parameter discovery, the editable archive, and replacing the table on a chart you already hold.",
     ["lifecycle"]),
]


def all_families():
    return cartesian() + other_families() + lifecycle_and_reference() + api_levels()


def split_statements(src):
    statements = []
    buf = []
    depth = 0
    quote = None
    escape = False
    for line in src.splitlines():
        buf.append(line)
        for char in line:
            if quote:
                if escape:
                    escape = False
                elif char == "\\":
                    escape = True
                elif char == quote:
                    quote = None
                continue
            if char in "\"'":
                quote = char
            elif char in "([{":
                depth += 1
            elif char in ")]}":
                depth -= 1
        if depth == 0 and quote is None:
            text = "\n".join(buf).strip()
            if text:
                statements.append(text)
            buf = []
    if buf:
        text = "\n".join(buf).strip()
        if text:
            statements.append(text)
    if depth != 0 or quote is not None:
        raise RuntimeError("unbalanced fixture statement")
    return statements


def assignments(src):
    rows = []
    for statement in split_statements(src):
        match = re.match(r"^(\w+)\s*(?:=|<-)", statement)
        if match:
            rows.append((match.group(1), statement))
    return rows


def referenced(code, rows):
    own = {name for name, _statement in assignments(code)}
    found = []
    for name, statement in rows:
        if name in own:
            continue
        if re.search(r"\b" + re.escape(name) + r"\b", code):
            found.append((name, statement))
    return found


def standalone_python(code):
    code = code.strip()
    header = []
    if "import polars" not in code:
        header.append("import polars as pl")
    if "import visualization_intelligence" not in code:
        header.append("import visualization_intelligence as vi")
    if re.search(r"\btempfile\b", code) and "import tempfile" not in code:
        header.append("import tempfile")
    if "Path(" in code and "from pathlib import Path" not in code:
        header.append("from pathlib import Path")
    refs = referenced(code, assignments(PY_FIXTURES))
    parts = list(header)
    parts.extend(statement for _, statement in refs)
    if refs:
        parts.extend(f"print({name})" for name, _ in refs)
    parts.append(code)
    return "\n".join(parts).strip()


def standalone_r(code):
    code = code.strip()
    header = [
        "library(VisualizationIntelligence)",
        "library(data.table)",
        "invisible(vi_config(trust=TRUE))",
    ]
    refs = referenced(code, assignments(R_FIXTURES))
    parts = list(header)
    parts.extend(statement for _, statement in refs)
    if refs:
        parts.extend(f"print({name})" for name, _ in refs)
    parts.append(code)
    return "\n".join(parts).strip()


def expand_examples(examples):
    for example in examples:
        if example["python"]:
            example["python"] = standalone_python(example["python"])
        if example["r"]:
            example["r"] = standalone_r(example["r"])


def fence(lang, code):
    return f"```{lang}\n{code.strip()}\n```\n"


def shot_name(example, lang):
    if not example["shot"]:
        return None
    if lang == "py" and not example["python"]:
        return None
    if lang == "r" and not example["r"]:
        return None
    return f"man/figures/readme-m6/{example['id']}-{lang}.png"


def emit_example(a, example, fam):
    a("<details>")
    a(f"<summary>{example['title']}</summary>")
    a("")
    if example["note"]:
        a(example["note"])
        a("")
    a(
        "Capability `" + example["capability"] + "`. API: "
        + ", ".join(f"`{name}`" for name in example["api"]) + "."
    )
    a("")
    for lang, label, shot in (("python", "Python / Polars", "py"), ("r", "R / data.table", "r")):
        code = example["python"] if lang == "python" else example["r"]
        if not code:
            continue
        a("<details>")
        a(f"<summary>{label}</summary>")
        a("")
        a(fence(lang if lang == "python" else "r", code))
        img = shot_name(example, shot)
        if img:
            a(f"![{example['title']}, {label}]({img})")
            a("")
        a("</details>")
        a("")
    if example["python"] and not example["r"]:
        a("R does not offer this call. The note above is the difference.")
        a("")
    if example["r"] and not example["python"]:
        a("Python does not offer this call. The note above is the difference.")
        a("")
    a(f"[Chart gallery](#chart-gallery) · [{fam['title']}](#{fam['family']}) · [API index](#public-api-index)")
    a("")
    a("</details>")
    a("")


def emit_family(a, fam, anchor=True):
    if anchor:
        a(f"<a id=\"{fam['family']}\"></a>")
        a("")
    a("<details>")
    a(f"<summary>{fam['title']}</summary>")
    a("")
    a(fam["blurb"])
    a("")
    for example in fam["examples"]:
        emit_example(a, example, fam)
    a("</details>")
    a("")


def render_readme(families, themes, api_md, theme_md="", matrix_md=""):
    lines = []
    a = lines.append
    a("# VisualizationIntelligence")
    a("")
    a("VisualizationIntelligence draws a chart from a table you have already prepared. It is for R and Python analysts who want the scientific numbers to stay the numbers they supplied, and who still want a chart they can title, zoom, group, save, and reopen.")
    a("")
    a("Ordinary chart wrappers often choose the statistic, the aggregation, or the theme for you. This library does not estimate, bin, smooth, or roll a hierarchy up. A forest interval, a histogram count, a survival curve, and a node annotation are columns in the table. The chart preserves them. The work of computing those values stays with you, or with the analytical package that produced the table.")
    a("")
    a("The same idea is available from R with data.table and from Python with Polars. A short constructor names the table and the columns. `customize` / `vi_customize` edits the chart you already hold. `native` merges a real ECharts field when the short argument does not cover it, and `Chart` / `vi_chart` accepts an option you already built. `group` and `display` build series or one chart per group. `Display`, tabs, and sections place charts you already built. `save` / `vi_save` writes an editable archive, and opening that archive returns the chart.")
    a("")
    a("Thirty-two installed themes change the paper, the type, and the palette. They do not change the data. A name that is not in that registry is refused in Python. R still accepts the older presets `report`, `midnight`, `paper`, and `presentation` when you pass them.")
    a("")
    a("This README is the interface for learning the library. Every example in the family sections was executed against the installed package, in its own session, with the data constructed in that example. The picture beside a rendered block is the render of that block. Copy one example. You do not need another example, a hidden table, or a file from this repository. One later snippet opens a live browser session. It contains its own table and chart, and the README build does not start that session.")
    a("")
    a(NAV)
    a("")
    a("Regenerate this file with `python tools/build_readme_m6.py` after an API change. The example source is that script. The machine-readable record is [inst/examples/readme/MANIFEST.json](inst/examples/readme/MANIFEST.json).")
    a("")
    start = next(e for e in families[0]["examples"] if e["id"] == "lines-single-minimal")
    a("## Chart gallery")
    a("")
    a('<a id="chart-gallery"></a>')
    a("")
    a("Each picture is the lead installed render for that family, at the width of this page. Lines, Bars, Areas, Points, and Pie lead with the minimal constructor. The matching R and Python source is in the family section.")
    a("")
    by_id = {fam["family"]: fam for fam in families}
    for fam in families:
        if fam.get("gallery") is False:
            continue
        hero = next(e for e in fam["examples"] if e["id"] == fam["hero"])
        image = shot_name(hero, "py") or shot_name(hero, "r")
        a(f"### {fam['title']}")
        a("")
        if image:
            a(f"![{fam['title']}]({image})")
            a("")
        a(fam["blurb"])
        a("")
        a(f"[Open {fam['title']}](#{fam['family']})")
        a("")
    a(NAV)
    a("")
    a("## Start here")
    a("")
    a('<a id="start-here"></a>')
    a("")
    a("A line needs a table, an x column, and a y column. The block below builds one year of counter takings, prints that table, and draws it. The title is yours. Omit theme and the installed design is nocturne.")
    a("")
    a("**Python / Polars**")
    a("")
    a(fence("python", start["python"]))
    img = shot_name(start, "py")
    if img:
        a(f"![Lines, one series, Python]({img})")
        a("")
    a("**R / data.table**")
    a("")
    a(fence("r", start["r"]))
    img = shot_name(start, "r")
    if img:
        a(f"![Lines, one series, R]({img})")
        a("")
    a("## Three levels of control")
    a("")
    a('<a id="three-levels"></a>')
    a('<a id="levels"></a>')
    a("")
    a("The first call above is the whole of level one: name the table and the columns. Omit `theme` and both languages apply the installed design `nocturne`. Pass `theme=\"studio\"`, `theme=\"editorial\"`, or another registry name when you want that design instead. The legacy presets `report`, `midnight`, `paper`, and `presentation` apply in R only when you pass them. Python raises `VI_DESIGN` for those names.")
    a("")
    a("Level two is a retained edit. `customize` / `vi_customize` changes the title, axis names, legend, zoom, labels, font, or theme on the chart you already hold. `spec` / `vi_spec` records the same construction. `from_spec` / `vi_spec_render` builds it again from that record, and the chart can still be customized.")
    a("")
    a("Level three is the native ECharts option. `native` merges real fields such as `legend.itemGap` and `tooltip.confine`. A later `customize` still edits the retained chart. A name that is not an ECharts field is documented under [Parameter discovery](#parameter-discovery). It is not the way to set a legend or a tooltip. `Chart` / `vi_chart` is the escape hatch when you already hold an option.")
    a("")
    a("`group` and `display` belong to level one. They choose series in one chart, or one independent chart per group, when the chart is built. `customize` does not repartition it. `Display`, `Tabs`, and `Sections` place charts you already built. `chart.update` / `vi_update` replaces the retained table. A browser session can push that chart. Those calls are in [Composition and display](#composition) and [Customization and advanced APIs](#advanced).")
    a("")
    levels = by_id["levels"]
    for example in levels["examples"]:
        emit_example(a, example, levels)
    a(NAV)
    a("")
    for slug, title, blurb, members in CATEGORIES:
        a(f"## {title}")
        a("")
        a(f'<a id="{slug}"></a>')
        a("")
        a(blurb)
        a("")
        a(" ".join(f"[{by_id[name]['title']}](#{name})" for name in members))
        a("")
        for name in members:
            emit_family(a, by_id[name], anchor=(name != slug))
        a(NAV)
        a("")
    a("## Parameter discovery")
    a("")
    a("<a id=\"parameter-discovery\"></a>")
    a("")
    a("Shared basis tables list the parameter, the accepted type, the constraints, the default source, and where it applies. They are the same files in R and Python.")
    a("")
    a("- [Basis overview](inst/config/basis/1.0.0/README.md)")
    a("- [High-level arguments](inst/config/basis/1.0.0/vi/parameters.csv) such as title, labels, legend, and zoom")
    a("- [Common ECharts surface](inst/config/basis/1.0.0/common/parameters.csv)")
    a("- Family tables: " + ", ".join(f"[{name}](inst/config/basis/1.0.0/{name}/parameters.csv)" for name in ("lines", "bars", "areas", "points", "heatmap", "candles", "forest")) )
    a("")
    a("Ordinary customization is `customize` / `vi_customize`: title, axis names, legend, zoom, labels, font, background, and theme. You do not need a native ECharts object for those.")
    a("")
    a("Native customization is the `native` argument. Use a real ECharts field, such as `legend.itemGap` or `tooltip.confine`. Known properties are checked when you ask for a diagnosis. A property the tables do not list stays on the option. The parameter example keeps `viReadmeProbe` for that case only.")
    a("")
    a("The shared basis lists the legacy presets `report`, `midnight`, `paper`, and `presentation`. R accepts those names on `theme=`. Python resolves a theme string through the design registry, which does not include those four names, and raises `VI_DESIGN`. Omitting `theme` on a short constructor applies `nocturne` in both languages. A design-registry name is an argument of that constructor. The installed names are listed in [Themes](#themes).")
    a("")
    a(NAV)
    a("")
    a("## Themes")
    a("")
    a("<a id=\"themes\"></a>")
    a("")
    a("Installed design-registry themes: " + ", ".join(f"`{name}`" for name in themes) + ".")
    a("")
    a('Omit `theme` and both languages apply `nocturne`. Pass `theme="nocturne"`, `theme="studio"`, or any other name from the catalog to select it. The same call in R is `theme="studio"` on a short constructor that has that argument. `Ternary`, `Vectors`, and `Chord` take `design=` in R and `theme=` in Python for that same name.')
    a("")
    a('Derive a theme with `vi.theme("research", extends="nocturne", colors=["#FFB454", "#67D4BF"], font_size=15)` or `vi_theme("research", extends="nocturne", colors=c("#FFB454", "#67D4BF"), font_size=15)`, then pass that object as `theme=`. `chart.customize(theme="editorial")` and `vi_customize(chart, theme="editorial")` change the theme on a retained chart that accepts it. Explicit `native` fields are merged after that paint, so a field you set stays.')
    a("")
    a("R `vi_theme()` without `extends` or `colors` still builds one of `report`, `midnight`, `paper`, or `presentation`. Those four names are not registry entries. Lower-level R builders such as `vi_treemap()`, `vi_heatmap()`, `vi_sankey()`, `vi_funnel()`, and `vi_gauge()` default to that `vi_theme()` preset. The short constructors apply nocturne when you omit the design. Public `Surface3D()` applies nocturne in both languages. R `vi_points_3d()`, `vi_path_3d()`, and `vi_vectors_3d()` apply studio when `design` is omitted. Python `Points3D`, `Path3D`, and `Vectors3D` apply nocturne.")
    a("")
    a("The pictures below are one `Bars` chart of the same counter takings and plan, exported from the installed Python package with `theme=` set to each registry name. Mode, style, fill, type, palette, and background are the values on that installed design. R applies the same registry entry. An R short constructor also adds the source subtitle described under language differences, so the toolbox sits lower on that page.")
    a("")
    a(theme_md.rstrip())
    a("")
    a("Derivation, registration, save, and reopen are written out in [THEMES.md](THEMES.md). The pictures there are these same renders.")
    a("")
    a(NAV)
    a("")
    a("## Save, reopen, and live updates")
    a("")
    a("<a id=\"save-reopen\"></a>")
    a("")
    a("The lifecycle example above is the whole loop: create, customize, navigate, record selection identity, save the editable archive, reopen it, export HTML, and keep editing.")
    a("")
    a("Python selection tokens come from `chart.selection_keys()` after you pass `keys=` to Lines, Bars, Areas, or Points. A running session applies them with `live.select`:")
    a("")
    a(fence("python", "\n".join([
        "import polars as pl",
        "import visualization_intelligence as vi",
        "sales = pl.DataFrame({",
        '    "month": ["Jan", "Feb", "Mar"],',
        '    "amount": [42.0, 39.0, 48.0],',
        "})",
        'chart = vi.Lines(data=sales, x="month", y="amount", title="Counter takings", keys="month")',
        "tokens = chart.selection_keys()",
        "live = chart.serve()",
        "live.wait_ready()",
        "live.select([tokens[0]], replace=True)",
        "live.close()",
    ])))
    a("")
    a("That live call needs a browser session, so it is not part of the batch that renders this README. The tokens themselves are produced by the lifecycle example.")
    a("")
    a("R records the identity columns with `vi_selection(chart, keys=\"month\")`. `vi_select` on a live proxy takes the supplied value, such as `\"Jan\"`, rather than the internal token.")
    a("")
    a("`chart.update` / `vi_update` replaces the retained table. `group` and `display` on a constructor build one chart, or one independent chart per group. `Display`, `Tabs`, `Sections`, and `World` / `vi_world` compose charts you already built, including different families. Retained `relayout` / `vi_relayout` returns new placement; export or mount that object. On a board that is already open, `live.relayout(layout=[...])` and `vi_relayout(display, layout=, session=session)` update placement without replacing the charts. Those session calls are not in the rendered batch.")
    a("")
    a(NAV)
    a("")
    a("## Language differences")
    a("")
    a("<a id=\"language-differences\"></a>")
    a("")
    a("### Equivalent capabilities, different syntax")
    a("")
    a("- `Ternary`, `Vectors`, and `Chord` select an installed design with `design=` in R and `theme=` in Python. Omitting either argument applies nocturne. `SurfaceViews` is the same composition in both languages.")
    a("- Python `Points3D`, `Path3D`, and `Vectors3D` are R `vi_points_3d`, `vi_path_3d`, and `vi_vectors_3d`.")
    a("- Python `Path3D` may omit `path` and follow row order as one trajectory. Naming `path` and `order` matches R `vi_path_3d`. R requires the path column.")
    a("- Python transition columns are `source` and `target`. R's single graph reads `from` and `to`. Pass `display=\"single\"` in R when you want the graph rather than the board.")
    a("- Python `edit_view` indexes from zero. R `vi_edit_view` indexes from one. Both also accept the view title.")
    a("- Python `World` is R `vi_world`. Discovery lists `vi_world` for R and `World` for Python.")
    a("- A column list in Python is a vector in R. The parallel and radar examples show `variables=[...]` and `variables=c(...)`.")
    a("- The editable archive is `.vi` in Python and RDS in R. HTML is a snapshot either way. R writes a `lib/` directory beside the HTML.")
    a("- `group` names one column. `display` is `single`, `grid`, `tabs`, or `sections`, or a grid layout list. Lines, bars, areas, points, parallel coordinates, and `Distribution` keep `single` as several series in one chart. Pies, histograms, boxes, heatmaps, candles, forests, funnels, radar, calendars, trees, 3D bars, ternary charts, and planar vectors keep each group in its own chart, so use `grid`, `tabs`, or `sections`.")
    a("")
    a("### Intentional host behavior")
    a("")
    a("- R short constructors attach the subtitle `Source: unspecified; currentness: unknown` when the table has no source metadata. That line moves the toolbox from the nocturne position 74 to 81. Python does not attach that subtitle, so the toolbox stays at 74. An explicit `native` toolbox `top` replaces either number.")
    a("- R `vi_points_3d`, `vi_path_3d`, and `vi_vectors_3d` apply studio when `design` is omitted. The Python constructors apply nocturne. Public `Surface3D` applies nocturne in both languages.")
    a("- Scene layout is `supplied`, `layered`, `circular`, or `force` in both languages. Python's omitted layout is force when `x` and `y` are omitted. R's omitted layout uses supplied centers when every node has them, and layers otherwise. R `force` and `circular` accept plain nodes and relationships. Groups, annotations, and custom node dimensions stay on supplied and layered scenes.")
    a("- Python's default transition display is the single graph. R's default display is the board. Both accept `focus`. Holding and population tables require a board.")
    a("- R refuses extra layers on a long grouped line. Add the layer to one series, or pass several y columns.")
    a("- R `vi_theme()` without `extends` or `colors` builds `report`, `midnight`, `paper`, or `presentation`, and `.vi_public_theme` accepts those four names. Python's registry `get` raises `VI_DESIGN` for a name that is not one of the 32 installed designs. `vi-dark` is the native ECharts token for a dark canvas, not a registry name. Passing it leaves the nocturne background `#100C2A`.")
    a("- `vi_controls(theme=)` stores a widget theme token. A short constructor that applies a design replaces that token.")
    a("- Retained relayout returns a new display. Python `live.relayout` and R `vi_relayout(..., session=)` apply that placement on a mounted board.")
    a("")
    a("### Genuine remaining differences")
    a("")
    a("- R `Forest` selects a design with `design=`. Its formals do not include `theme=`. Python `Forest` accepts `theme=` and `chart.customize`.")
    a("- R `data_only_option` requires a data.frame. Python also accepts a retained `Bars`, `Lines`, `Areas`, `Points`, `Surface3D`, `Sankey`, or `Forest`, drops library tooltip formatters and a Forest library `renderItem`, and refuses a caller callback.")
    a("- R `Display` `link` is one non-empty group id, or it is omitted. `link=TRUE` is refused. `link_mode` is `all` or `selection`. Python `Display` has no `link` parameter. `Display(..., link=True)` raises `VI_LINK` and does not infer which observations match. Charts that accept `selection_group` share that group id.")
    a("- `vi_event_time_views` is the R constructor for a supplied event-time curve. Python has no event-time constructor. `Lines` can draw a supplied curve. Neither call estimates a Kaplan-Meier curve.")
    a("- Chord refuses a repeated endpoint pair unless `relationship_id` makes the relationship ids distinct. Network draws those endpoint pairs when the relationship table has no id column, because Scene checks relationship ids only when that column is present.")
    a("- R `Heatmap` refuses numeric x and y with `CATEGORY_IDENTITY`. Python `Heatmap` accepts numeric coordinates.")
    a("")
    a("### The same rule in both languages")
    a("")
    a("- A flat native array is valid when every member is a kind that property accepts. `magicType.type`, brush `type`, and dataZoom `type` accept strings. A number inside one of those arrays is refused, and so is a scalar number or an object. `title.padding` accepts numbers. `brush.yAxisName` accepts strings and numbers. An empty array stays valid. The rendered line, bar, and stack icons use `line`, `bar`, and `stack`. An explicit native `magicType.type` replaces the default list.")
    a("- R `Bars` legend values are `auto`, `top`, `bottom`, `left`, `right`, and `none`. `legend=FALSE` is position `none`, and the legend `show` flag is false. Python `Bars(..., legend=False)` also hides the legend.")
    a("- `y_formatter=\"currency\"` is refused with `VI_FORMATTER`. An explicit template such as `{value} USD` is stored. The tokens `usd`, `eur`, `gbp`, `jpy`, `cny`, `dollar`, `dollars`, `euro`, and `euros` are stored as that text. They are not currency formats.")
    a("- A forest with one endpoint and a missing endpoint is refused. Both endpoints missing, a missing estimate, or endpoints supplied out of numeric order stay as supplied. The interval is not estimated or reordered.")
    a("- Timezone-aware Python datetimes and R `POSIXct` values on `Lines` set `useUTC` to true unless native `useUTC` is false. The prepared instants stay the supplied values. A naive Python datetime stays on a category axis.")
    a("- Both languages accept a supplied box-outlier table. That table cannot be combined with `group`. Build the chart, then compose it.")
    a("- A funnel refuses repeated stage names inside one chart. Use `group` and `display` when each group has unique stages, or compose separate funnels with `Display`. Hierarchies, gauges, networks, chords, and transitions are not partitioned by `group`, because a split would drop parents or misread the table. Build those charts, then compose them with `Display`.")
    a("- A chord keeps each supplied mass. It does not publish a node total.")
    a("")
    a("## What is exported, and what is not a chart")
    a("")
    a("The public index below is every export. Lower-level `vi_*` builders remain public. The short constructors above are the ordinary way in.")
    a("")
    a("Radar, Tree, Calendar, Bar3D, and Chord are public constructors in both languages. These catalog rows still have no chart constructor: map, pictorialBar, themeRiver, matrix, globe, graphGL, map3D, scatterGL, linesGL, flowGL. `data_only_option` on a table returns a native option and does not add a formatter or a renderItem. Python also accepts a retained `Bars`, `Lines`, `Areas`, `Points`, `Surface3D`, `Sankey`, or `Forest`. That export drops library tooltip formatters and a Forest library `renderItem`, and it refuses a caller callback. The interactive chart is unchanged. R `data_only_option` still requires a data.frame. Rendering a chart does not establish that a data-only consumer accepts it. The acceptance ledger records the ReportIntelligence result for the interactive option and for this Python export. `Forest` is the retained interval chart.")
    a("")
    data_only = next(e for fam in families for e in fam["examples"] if e["id"] == "data-only-interval")
    a(fence("python", data_only["python"]))
    a("")
    a("## Public API index")
    a("")
    a("<a id=\"public-api-index\"></a>")
    a("")
    a("The matrix is the map between the two languages. The signature lists under it are the exact formals of this installed package. Ordinary constructors are separated from lower-level builders.")
    a("")
    a(matrix_md.rstrip())
    a("")
    a(api_md)
    a("")
    a(NAV)
    a("")
    a("## Limits worth knowing")
    a("")
    a("- Default plain Cartesian headers fit the full title, scientific caption, and generated toolbar to the current panel. Explicit/rich/multiple-title/custom layouts remain caller-owned; this is not general collision avoidance.")
    a("- R full-chart delivery remains synchronous. The final source-specific original 200-update witness was 7.617 seconds median (7.5012–7.9168 across three runs), with genuine final native completion and exact supplied values. The under-five-second target remains unmet; this is not a general frame-rate guarantee.")
    a("- Windows R verification uses a consistently built and loaded UTF-8 package. Switching a C-built installed namespace to UTF-8 in-process is not qualified.")
    a("")
    a("- A static HTML file does not receive a later relayout. Export the retained object again, or call `live.relayout` / `vi_relayout(..., session=)` on the mounted board.")
    a("- A display does not add a merged legend or a single playback control for every cell. Each Evolution or world cell keeps its own player. Cells that contain those controls leave the controls clickable.")
    a("- A browser selection made after a static save is not in the HTML file. The editable archive keeps the selection recorded on the object.")
    a("- Independent charts are one chart per observed group level. A later edit of the table can change which levels appear. Panel ids follow those levels.")
    a("- Map, pictorialBar, themeRiver, matrix, globe, and the WebGL-only series graphGL, map3D, scatterGL, linesGL, and flowGL have no constructor. Radar, Tree, Calendar, Bar3D, and Chord do. A static image of a WebGL chart can omit the GL layer; the HTML page is the chart.")
    a("- Additional installed atlases live under [GALLERY.md](GALLERY.md). Where an older sentence disagrees with a call on this page, this page is the one that was executed.")
    a("- A rendered example or a catalog row is not an exhaustive release qualification. Current witnesses, historical results, and open owners are in [the acceptance register](inst/ACCEPTANCE_LEDGER_6_0.md). The 4.0 and 5.0 witnesses stay at [inst/ACCEPTANCE_LEDGER_4_0.md](inst/ACCEPTANCE_LEDGER_4_0.md). The 3.0 record stays at [inst/ACCEPTANCE_LEDGER_3_0.md](inst/ACCEPTANCE_LEDGER_3_0.md).")
    a("")
    return "\n".join(lines) + "\n"


def python_api():
    import visualization_intelligence as vi
    chunks = ["### Python"]
    names = list(vi.__all__)
    groups = {
        "Ordinary public constructors": [n for n in names if n[:1].isupper() or n in ("layer",)],
        "Themes and designs": [n for n in names if n in ("theme", "Theme", "design", "DesignRegistry", "designs", "options", "option_keys")],
        "Specifications": [n for n in names if "spec" in n.lower() or n in ("from_spec",)],
        "Discovery and parameters": [n for n in names if n in ("capabilities", "shared_assets", "discover", "config_parameters", "config_parameter", "config_diagnose", "config_inspect", "representation_policy", "data_checks", "data_only_option")],
        "Sessions and values": [n for n in names if n in ("Chart", "JS", "open_chart", "configure", "LiveSession", "VIError", "materialize")],
    }
    seen = set()
    for title, members in groups.items():
        chunks.append(f"\n<details>\n<summary>{title}</summary>\n")
        for name in members:
            seen.add(name)
            obj = getattr(vi, name)
            chunks.append(signature_block(name, obj))
        chunks.append("\n</details>\n")
    leftovers = [n for n in names if n not in seen]
    if leftovers:
        chunks.append("\n<details>\n<summary>Other exports</summary>\n")
        for name in leftovers:
            chunks.append(signature_block(name, getattr(vi, name)))
        chunks.append("\n</details>\n")
    chunks.append("\n<details>\n<summary>Chart methods</summary>\n")
    chunks.append("`option`, `metadata`, and `data_refs` are properties. `option` is the native dictionary. It is not a method call.\n")
    for name, obj in inspect.getmembers(vi.Chart, predicate=inspect.isfunction):
        if name.startswith("_"):
            continue
        chunks.append(signature_block(f"Chart.{name}", obj))
    chunks.append("\n</details>\n")
    from visualization_intelligence.experience import Composition
    chunks.append("\n<details>\n<summary>Display, tabs, sections, and world methods</summary>\n")
    chunks.append("These methods are on the object those constructors return.\n")
    for name, obj in own_methods(Composition):
        chunks.append(signature_block(f"Composition.{name}", obj))
    chunks.append("\n</details>\n")
    chunks.append("\n<details>\n<summary>LiveSession methods</summary>\n")
    for name, obj in own_methods(vi.LiveSession):
        chunks.append(signature_block(f"LiveSession.{name}", obj))
    chunks.append("\n</details>\n")
    return "\n".join(chunks)


def own_methods(cls):
    rows = []
    for name, obj in cls.__dict__.items():
        if name.startswith("_") or not inspect.isfunction(obj):
            continue
        rows.append((name, obj))
    return rows


def signature_block(name, obj):
    try:
        sig = str(inspect.signature(obj))
    except (TypeError, ValueError):
        sig = "(...)"
    sig = re.sub(r"<object object at 0x[0-9A-Fa-f]+>", "unset", sig)
    doc = inspect.getdoc(obj) or ""
    first = doc.split("\n", 1)[0].strip()
    body = f"`{name}{sig}`"
    if first:
        body += f"\n\n{first}"
    return body + "\n"


def r_api():
    exports = []
    for line in (ROOT / "NAMESPACE").read_text(encoding="utf-8").splitlines():
        line = line.strip()
        if line.startswith("export(") and line.endswith(")"):
            exports.append(line[len("export("):-1])
    program = ROOT / "inst" / "examples" / "readme" / "_formals.R"
    program.parent.mkdir(parents=True, exist_ok=True)
    names = ", ".join(json.dumps(n) for n in exports)
    program.write_text(
        "lib_dir <- " + json.dumps(RLIB) + "\n"
        ".libPaths(c(lib_dir, .libPaths()))\n"
        "library(VisualizationIntelligence)\n"
        f"names <- c({names})\n"
        "ns <- asNamespace('VisualizationIntelligence')\n"
        "con <- stdout()\n"
        "for (n in names) {\n"
        "  f <- get(n, envir=ns)\n"
        "  sig <- tryCatch(paste(deparse(args(f)), collapse=' '), error=function(e) '')\n"
        "  cat(n, '\\t', gsub('\\\\s+', ' ', sig), '\\n', sep='')\n"
        "}\n",
        encoding="utf-8",
    )
    proc = subprocess.run([RSCRIPT, str(program)], capture_output=True, text=True, encoding="utf-8", errors="replace")
    program.unlink(missing_ok=True)
    if proc.returncode != 0:
        raise RuntimeError(proc.stderr[-2000:])
    rows = {}
    for line in proc.stdout.splitlines():
        if "\t" not in line:
            continue
        name, sig = line.split("\t", 1)
        rows[name] = sig.strip()
    groups = [
        ("Ordinary public constructors", lambda n: n[:1].isupper()),
        ("Composition and experience", lambda n: n in ("vi_world", "vi_board", "vi_tabs", "vi_sections", "vi_layout", "vi_relayout", "vi_edit_view", "vi_panel", "vi_evolution", "vi_seek", "vi_play", "vi_pause", "vi_step", "vi_rewind", "vi_bind_frames") or n.startswith("vi_layout")),
        ("Save, selection, and live update", lambda n: n in ("vi_save", "vi_open", "vi_export", "vi_snapshot", "vi_selection", "vi_select", "vi_state", "vi_update", "vi_customize", "vi_navigate", "vi_viewport", "vi_proxy", "vi_live", "vi_patch")),
        ("Discovery, spec, and themes", lambda n: n.startswith("vi_config") or n.startswith("vi_design") or n.startswith("vi_spec") or n in ("vi_discover", "vi_capabilities", "vi_capability_catalog", "vi_theme", "vi_style", "vi_palette", "vi_representation_policy", "vi_data_checks", "data_only_option")),
    ]
    used = set()
    chunks = ["### R"]
    for title, pred in groups:
        members = [n for n in exports if pred(n)]
        used.update(members)
        chunks.append(f"\n<details>\n<summary>{title}</summary>\n")
        for name in members:
            sig = rows.get(name, "")
            chunks.append(f"`{name}` {sig}\n")
        chunks.append("\n</details>\n")
    rest = [n for n in exports if n not in used]
    chunks.append("\n<details>\n<summary>Lower-level compatibility builders</summary>\n")
    for name in rest:
        chunks.append(f"`{name}` {rows.get(name, '')}\n")
    chunks.append("\n</details>\n")
    return "\n".join(chunks)


def capability_matrix():
    import visualization_intelligence as vi
    exports = []
    for line in (ROOT / "NAMESPACE").read_text(encoding="utf-8").splitlines():
        line = line.strip()
        if line.startswith("export(") and line.endswith(")"):
            exports.append(line[len("export("):-1])
    export_set = set(exports)
    py_names = set(vi.__all__)
    rows = [
        ("Chart family", "Line", "Lines", "Lines", "Supplied x and y."),
        ("Chart family", "Bars", "Bars", "Bars", "Supplied x and y."),
        ("Chart family", "Areas", "Areas", "Areas", "Supplied x and y."),
        ("Chart family", "Points", "Points", "Points", "Supplied pairs."),
        ("Chart family", "Pie and donut", "Pie", "Pie", "hole= is the donut. Slice size is supplied."),
        ("Chart family", "Funnel", "Funnel", "Funnel", "Stage order stays as supplied unless sort is set."),
        ("Chart family", "Gauge", "Gauge", "Gauge", "One row is one gauge."),
        ("Chart family", "Histogram", "Histogram", "Histogram", "Bins are supplied."),
        ("Chart family", "Boxes", "Boxes", "Boxes", "Five supplied numbers."),
        ("Chart family", "Distribution", "Distribution", "Distribution", "The curve is supplied."),
        ("Chart family", "Heatmap", "Heatmap", "Heatmap", "Each cell is supplied."),
        ("Chart family", "Candles", "Candles", "Candles", "Open, close, low, and high are supplied."),
        ("Chart family", "Forest", "Forest", "Forest", "R uses design=. Python uses theme= and customize."),
        ("Chart family", "Treemap", "Treemap", "Treemap", "Child values may not exceed the supplied parent."),
        ("Chart family", "Sunburst", "Sunburst", "Sunburst", "The same supplied hierarchy as treemap."),
        ("Chart family", "Parallel", "Parallel", "Parallel", "Each variable keeps its own range."),
        ("Chart family", "Radar", "Radar", "Radar", "Bounds are supplied."),
        ("Chart family", "Calendar", "Calendar", "Calendar", "Missing days stay missing."),
        ("Chart family", "Tree", "Tree", "Tree", "Values are annotations, not subtree totals."),
        ("Chart family", "Bar3D", "Bar3D", "Bar3D", "Signed heights are supplied."),
        ("Chart family", "Network", "Network", "Network", "Nodes and links are supplied."),
        ("Chart family", "Sankey", "Sankey", "Sankey", "Flows are supplied and are not balanced."),
        ("Chart family", "Chord", "Chord", "Chord", "R uses design=. Python uses theme=."),
        ("Scientific geometry", "Surface", "Surface3D", "Surface3D", "Coordinates and height are supplied."),
        ("Scientific geometry", "Points in 3D", "vi_points_3d", "Points3D", "Omitted design: R studio, Python nocturne."),
        ("Scientific geometry", "Path in 3D", "vi_path_3d", "Path3D", "R requires the path column."),
        ("Scientific geometry", "Vectors in 3D", "vi_vectors_3d", "Vectors3D", "Omitted design: R studio, Python nocturne."),
        ("Scientific geometry", "Planar vectors", "Vectors", "Vectors", "R uses design=. Python uses theme=."),
        ("Scientific geometry", "Ternary", "Ternary", "Ternary", "Components are not normalized."),
        ("Scientific geometry", "Diagnostics", "Diagnostics", "Diagnostics", "Coordinates are supplied."),
        ("Scientific geometry", "Scene", "Scene", "Scene", "Layout is supplied, layered, circular, or force."),
        ("Scientific geometry", "Transitions", "Transitions", "Transitions", "R reads from and to. Python reads source and target."),
        ("Scientific geometry", "Evolution", "Evolution", "Evolution", "States are supplied. Nothing is interpolated."),
        ("Scientific geometry", "Event-time curve", "vi_event_time_views", "Lines", "Python has no event-time constructor. Neither estimates a curve."),
        ("Composition", "World", "vi_world", "World", "One supplied table bound to chart templates."),
        ("Composition", "Display", "Display", "Display", "Python has no link argument."),
        ("Composition", "Tabs", "vi_tabs", "Tabs", ""),
        ("Composition", "Sections", "vi_sections", "Sections", ""),
        ("Composition", "Relayout", "vi_relayout", "Composition.relayout", "Python method on the display object."),
        ("Customization", "Customize", "vi_customize", "Chart.customize", "Edits the retained chart."),
        ("Customization", "Derive a theme", "vi_theme", "theme", "extends= copies a registry parent."),
        ("Customization", "List themes", "vi_designs", "designs", "The 32 installed names."),
        ("Lifecycle", "Save", "vi_save", "Chart.save", "RDS in R, .vi in Python."),
        ("Lifecycle", "Reopen", "vi_open", "open_chart", ""),
        ("Lifecycle", "Replace the table", "vi_update", "Chart.update", "R vi_update goes through a live proxy. Without a session, build the chart again."),
        ("Lifecycle", "Navigate", "vi_navigate", "Chart.navigate", ""),
        ("Lifecycle", "Discover", "vi_discover", "discover", "Ranks catalog cards. It does not choose a statistical method."),
        ("Native control", "Option you already hold", "vi_chart", "Chart", ""),
        ("Native control", "Native path helper", "vi_options", "options", "Zero-based component indexes."),
        ("Native control", "Parameter tables", "vi_config_parameters", "config_parameters", "Shared basis files."),
        ("Native control", "Data-only option", "data_only_option", "data_only_option", "R requires a data.frame. Python also accepts the retained charts named in the language section."),
    ]
    missing = []
    for _group, _cap, r_name, py_name, _note in rows:
        if r_name not in export_set:
            missing.append("R " + r_name)
        if py_name.startswith("Chart.") or py_name.startswith("Composition."):
            cls = vi.Chart if py_name.startswith("Chart.") else __import__("visualization_intelligence.experience", fromlist=["Composition"]).Composition
            method = py_name.split(".", 1)[1]
            if not hasattr(cls, method):
                missing.append("Python " + py_name)
        elif py_name not in py_names:
            missing.append("Python " + py_name)
    if missing:
        raise SystemExit("capability matrix names missing: " + ", ".join(missing))
    lines = ["| Capability | R API | Python API | Notes |", "|---|---|---|---|"]
    current = None
    for group, cap, r_name, py_name, note in rows:
        if group != current:
            lines.append(f"| **{group}** | | | |")
            current = group
        lines.append(f"| {cap} | `{r_name}` | `{py_name}` | {note} |")
    return "\n".join(lines) + "\n"


def theme_catalog():
    import polars as pl
    import visualization_intelligence as vi
    records = vi.designs().inspect()
    sales = pl.DataFrame({
        "month": ["Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"],
        "amount": [42.0, 39.0, 48.0, 55.0, 61.0, 68.0, 74.0, 71.0, 63.0, 58.0, 52.0, 70.0],
        "plan": [44.0, 44.0, 50.0, 54.0, 60.0, 66.0, 70.0, 70.0, 64.0, 58.0, 54.0, 66.0],
    })
    html_root = Path(os.environ.get("TEMP", ".")) / "vi-m6-themes"
    if html_root.exists():
        shutil.rmtree(html_root)
    html_root.mkdir(parents=True)
    pages = []
    cards = []
    for name, record in records.items():
        chart = vi.Bars(
            data=sales, x="month", y="amount",
            layers=[vi.layer(y="plan", name="Plan")],
            title="Counter takings", theme=name, height=480,
        )
        dest = html_root / f"{name}.html"
        chart.export(dest, overwrite=True)
        pages.append((dest, FIG / f"theme-{name}.png"))
        settings = record.get("settings") or {}
        native = settings.get("native") or {}
        text = (native.get("textStyle") or {})
        colors = settings.get("colors") or []
        cards.append({
            "name": name,
            "mode": settings.get("mode") or "",
            "style": settings.get("style") or "",
            "fill": settings.get("fill") or "",
            "font": text.get("fontFamily") or settings.get("font_family") or "",
            "size": text.get("fontSize") or settings.get("font_size") or "",
            "background": native.get("backgroundColor") or "",
            "colors": colors,
        })
    order = []
    bucket = {}
    for card in cards:
        key = (card["mode"], card["style"])
        if key not in bucket:
            order.append(key)
            bucket[key] = []
        bucket[key].append(card)
    lines = []
    for mode, style in order:
        members = bucket[(mode, style)]
        lines.append(f"### {mode.title()} {style}")
        lines.append("")
        for card in members:
            palette = ", ".join(f"`{color}`" for color in card["colors"])
            lines.append(f"#### `{card['name']}`")
            lines.append("")
            lines.append(
                f"{card['mode']} {card['style']}. Fill `{card['fill']}`. "
                f"Type `{card['font']}` at {card['size']}. "
                f"Background `{card['background']}`."
            )
            lines.append("")
            lines.append("Palette: " + palette + ".")
            lines.append("")
            lines.append(f"Python `theme=\"{card['name']}\"`. R `theme=\"{card['name']}\"` on a short constructor that takes `theme=`. R `Ternary`, `Vectors`, and `Chord` use `design=\"{card['name']}\"`.")
            lines.append("")
            lines.append(f"![{card['name']}](man/figures/readme-m6/theme-{card['name']}.png)")
            lines.append("")
    if len(cards) != 32:
        raise SystemExit(f"expected 32 themes, found {len(cards)}")
    return pages, "\n".join(lines)


def run_python(examples):
    html_root = Path(os.environ.get("TEMP", ".")) / "vi-m6-html" / "py"
    if html_root.exists():
        shutil.rmtree(html_root)
    html_root.mkdir(parents=True)
    failures = []
    built = {}
    for example in examples:
        if not example["python"]:
            continue
        ns = {"__name__": "__main__"}
        try:
            exec(example["python"], ns)
        except Exception:
            failures.append((example["id"], "python", traceback.format_exc(limit=8)))
            continue
        chart = ns.get("chart")
        if example["shot"]:
            if chart is None:
                failures.append((example["id"], "python", "no chart"))
                continue
            dest = html_root / f"{example['id']}.html"
            chart.export(dest, overwrite=True)
            built[example["id"]] = dest
        print("PY", example["id"], "OK", flush=True)
    return failures, built


def run_r(examples):
    shots = [e["id"] for e in examples if e["shot"] and e["r"]]
    payload = {
        "fixtures": R_FIXTURES,
        "examples": [{"id": e["id"], "code": e["r"]} for e in examples if e["r"]],
        "shots": shots,
    }
    work = Path(os.environ.get("TEMP", ".")) / "vi-m6-r"
    if work.exists():
        shutil.rmtree(work)
    work.mkdir(parents=True)
    (work / "job.json").write_text(json.dumps(payload), encoding="utf-8")
    out = work / "html"
    out.mkdir()
    script = work / "run.R"
    script.write_text(textwrap.dedent(f'''
        lib_dir <- {json.dumps(RLIB)}
        .libPaths(c(lib_dir, .libPaths()))
        library(VisualizationIntelligence)
        library(data.table)
        library(jsonlite)
        job <- jsonlite::fromJSON({json.dumps(str(work / "job.json"))}, simplifyVector=FALSE)
        out <- {json.dumps(str(out).replace("\\\\", "/"))}
        for (item in job$examples) {{
          id <- item$id
          result <- tryCatch({{
            env <- new.env(parent = globalenv())
            eval(parse(text=item$code), envir=env)
            if (id %in% unlist(job$shots)) {{
              if (!exists("chart", envir=env)) stop("example did not assign chart")
              dest <- file.path(out, id)
              dir.create(dest, recursive=TRUE, showWarnings=FALSE)
              vi_save(get("chart", envir=env), file.path(dest, "index.html"), overwrite=TRUE)
            }}
            "OK"
          }}, error=function(e) conditionMessage(e))
          cat("R", id, result, "\\n")
        }}
    ''').lstrip(), encoding="utf-8")
    proc = subprocess.run([RSCRIPT, str(script)], capture_output=True, text=True, encoding="utf-8", errors="replace")
    print(proc.stdout)
    if proc.returncode != 0:
        print(proc.stderr[-4000:])
        raise RuntimeError("R example runner failed")
    failures = []
    built = {}
    for line in proc.stdout.splitlines():
        if not line.startswith("R "):
            continue
        parts = line.split(" ", 2)
        if len(parts) < 3:
            continue
        _, id_, status = parts
        if status.strip() != "OK":
            failures.append((id_, "r", status.strip()))
        elif (out / id_ / "index.html").exists():
            built[id_] = out / id_ / "index.html"
    return failures, built


def screenshots(py_html, r_html, extra=None):
    from playwright.sync_api import sync_playwright
    if FIG.exists():
        shutil.rmtree(FIG)
    FIG.mkdir(parents=True, exist_ok=True)
    jobs = [(path, FIG / f"{id_}-py.png") for id_, path in py_html.items()]
    jobs += [(path, FIG / f"{id_}-r.png") for id_, path in r_html.items()]
    jobs += list(extra or [])
    measure = """() => {
      const nodes = [...document.querySelectorAll('.visualizationintelligence, canvas, svg, .vi-frame-controls')];
      const rects = nodes.map((node) => node.getBoundingClientRect()).filter((rect) => rect.width > 2 && rect.height > 2);
      if (!rects.length) return 640;
      return Math.ceil(Math.max(...rects.map((rect) => rect.bottom)) + 16);
    }"""
    with sync_playwright() as p:
        browser = p.chromium.launch(channel="msedge", args=["--disable-gpu", "--use-angle=swiftshader", "--enable-webgl"])
        page = browser.new_page(viewport={"width": 1280, "height": 800})
        for html, png in jobs:
            page.set_viewport_size({"width": 1280, "height": 800})
            page.goto(html.resolve().as_uri(), wait_until="load", timeout=30000)
            try:
                page.wait_for_selector("canvas, .visualizationintelligence, svg", timeout=8000)
            except Exception:
                pass
            slow = any(token in html.name for token in ("surface", "points3d", "path3d", "vectors", "network", "scene", "ternary", "sankey", "world", "evolution", "radar", "calendar", "bar3d", "tree", "chord"))
            page.wait_for_timeout(2200 if slow else 1200)
            height = page.evaluate(measure)
            page.set_viewport_size({"width": 1280, "height": max(320, min(int(height), 2400))})
            page.wait_for_timeout(700)
            page.screenshot(path=str(png), full_page=False)
            print("SHOT", png.name, flush=True)
        browser.close()


def write_manifest(examples):
    records = []
    for example in examples:
        for lang, code, artifact_lang in (("python", example["python"], "py"), ("r", example["r"], "r")):
            if not code:
                continue
            artifact = shot_name(example, artifact_lang)
            records.append({
                "id": example["id"],
                "api": example["api"],
                "language": lang,
                "fixture": example["fixture"],
                "artifact": artifact,
                "capability": example["capability"],
                "level": example["level"],
                "shape": example["shape"],
                "family": example["family"],
                "code": code,
            })
    MANIFEST_PATH.parent.mkdir(parents=True, exist_ok=True)
    MANIFEST_PATH.write_text(json.dumps({
        "package": {"r": "0.3.0", "python": "0.1.0"},
        "python_fixtures": PY_FIXTURES.strip() + "\n",
        "r_fixtures": R_FIXTURES.strip() + "\n",
        "examples": records,
    }, indent=2) + "\n", encoding="utf-8", newline="\n")
    r_lines = [
        "# Generated by tools/build_readme_m6.py. Executed by tests/testthat/test-readme-m6.R.",
        "readme_r_fixtures <- " + json.dumps(R_FIXTURES.strip()),
        "readme_r_examples <- list(",
    ]
    r_entries = [
        f"  {json.dumps(example['id'])} = {json.dumps(example['r'])}"
        for example in examples if example["r"]
    ]
    r_lines.append(",\n".join(r_entries))
    r_lines.append(")")
    r_lines.append("NULL")
    EXAMPLES_R.write_text("\n".join(r_lines) + "\n", encoding="utf-8", newline="\n")


def write_theme_page(theme_md):
    path = ROOT / "THEMES.md"
    text = path.read_text(encoding="utf-8")
    start = "<!-- generated-theme-catalog:start -->"
    end = "<!-- generated-theme-catalog:end -->"
    block = start + "\n\n" + theme_md.strip() + "\n\n" + end
    if start not in text or end not in text or text.index(start) > text.index(end):
        raise SystemExit("THEMES.md is missing the generated theme catalog markers")
    text = text[:text.index(start)] + block + text[text.index(end) + len(end):]
    path.write_text(text, encoding="utf-8", newline="\n")


def flat_examples(families):
    return [example for fam in families for example in fam["examples"]]


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--skip-shots", action="store_true")
    parser.add_argument("--shots-only", action="store_true")
    args = parser.parse_args()
    families = all_families()
    examples = flat_examples(families)
    expand_examples(examples)
    py_failures, py_html = run_python(examples)
    r_failures, r_html = run_r(examples)
    failures = py_failures + r_failures
    if failures:
        for item in failures:
            print("FAIL", *item)
        raise SystemExit(1)
    theme_pages, theme_md = theme_catalog()
    if not args.skip_shots:
        screenshots(py_html, r_html, theme_pages)
    import visualization_intelligence as vi
    themes = list(vi.designs().inspect())
    api = python_api() + "\n" + r_api()
    matrix = capability_matrix()
    text = render_readme(families, themes, api, theme_md=theme_md, matrix_md=matrix)
    if text.count("<details>") != text.count("</details>"):
        raise SystemExit("unbalanced details tags")
    README.write_text(text, encoding="utf-8", newline="\n")
    write_theme_page(theme_md)
    write_manifest(examples)
    print("WROTE", README, "examples", len(examples), "themes", len(themes))


if __name__ == "__main__":
    main()
