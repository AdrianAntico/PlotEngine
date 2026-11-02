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
    "[API index](#public-api-index) · [Parameters](#parameter-discovery) · "
    "[Themes](#themes) · [Lifecycle](#lifecycle) · [Language differences](#language-differences)"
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
    "label": ["North", "South", "East", "West", "Central", "Island"],
    "estimate": [1.4, 0.8, 0.3, -0.2, 1.1, 0.5],
    "lower": [0.6, 0.1, -0.4, -0.9, 0.4, -0.1],
    "upper": [2.2, 1.5, 1.0, 0.5, 1.8, 1.1],
})
forest_study = pl.DataFrame({
    "label": ["North", "South", "East", "West", "North", "South", "East", "West"],
    "estimate": [1.4, 0.8, 0.3, -0.2, 1.1, 0.5, 0.2, -0.4],
    "lower": [0.6, 0.1, -0.4, -0.9, 0.3, -0.1, -0.5, -1.1],
    "upper": [2.2, 1.5, 1.0, 0.5, 1.9, 1.1, 0.9, 0.3],
    "set": ["One", "One", "One", "One", "Two", "Two", "Two", "Two"],
})
tree = pl.DataFrame({
    "id": ["root", "drinks", "food", "espresso", "tea", "pastry", "lunch"],
    "parent": [None, "root", "root", "drinks", "drinks", "food", "food"],
    "value": [100.0, 60.0, 40.0, 36.0, 24.0, 18.0, 22.0],
    "label": ["Menu", "Drinks", "Food", "Espresso", "Tea", "Pastry", "Lunch"],
})
par = pl.DataFrame({
    "id": ["r1", "r2", "r3", "r4", "r5", "r6", "r7", "r8"],
    "alpha": [12.0, 28.0, 18.0, 36.0, 22.0, 40.0, 16.0, 30.0],
    "beta": [48.0, 22.0, 36.0, 18.0, 44.0, 26.0, 40.0, 20.0],
    "gamma": [8.0, 16.0, 24.0, 14.0, 30.0, 12.0, 22.0, 28.0],
    "delta": [30.0, 42.0, 18.0, 36.0, 14.0, 38.0, 26.0, 16.0],
})
par_group = pl.DataFrame({
    "id": ["r1", "r2", "r3", "r4", "r5", "r6", "r7", "r8"],
    "alpha": [12.0, 28.0, 18.0, 36.0, 22.0, 40.0, 16.0, 30.0],
    "beta": [48.0, 22.0, 36.0, 18.0, 44.0, 26.0, 40.0, 20.0],
    "gamma": [8.0, 16.0, 24.0, 14.0, 30.0, 12.0, 22.0, 28.0],
    "delta": [30.0, 42.0, 18.0, 36.0, 14.0, 38.0, 26.0, 16.0],
    "cohort": ["Weekday", "Weekday", "Weekday", "Weekday", "Weekend", "Weekend", "Weekend", "Weekend"],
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
states = pl.DataFrame({"id": ["a", "b", "c", "d"], "label": ["Arrive", "Queue", "Serve", "Leave"]})
trans = pl.DataFrame({"source": ["a", "b", "c", "b", "c"], "target": ["b", "c", "d", "b", "b"], "value": [8.0, 6.0, 5.0, 2.0, 1.0]})
evo = pl.DataFrame({
    "t": [0, 0, 0, 1, 1, 1, 2, 2, 2, 3, 3, 3],
    "id": ["a", "b", "c", "a", "b", "c", "a", "b", "c", "a", "b", "c"],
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
tern = pl.DataFrame({"a": [0.2, 0.5, 0.1, 0.4, 0.3, 0.15], "b": [0.3, 0.2, 0.6, 0.4, 0.1, 0.25], "c": [0.5, 0.3, 0.3, 0.2, 0.6, 0.6], "name": ["P", "Q", "R", "S", "T", "U"]})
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
heat <- data.table(x=c("Mon","Tue","Wed","Thu","Fri","Sat","Sun","Mon","Tue","Wed","Thu","Fri","Sat","Sun","Mon","Tue","Wed","Thu","Fri","Sat","Sun","Mon","Tue","Wed","Thu","Fri","Sat","Sun"), y=c("Open","Open","Open","Open","Open","Open","Open","Midday","Midday","Midday","Midday","Midday","Midday","Midday","Afternoon","Afternoon","Afternoon","Afternoon","Afternoon","Afternoon","Afternoon","Close","Close","Close","Close","Close","Close","Close"), value=c(22,24,26,25,28,18,12,41,44,48,46,52,49,33,36,38,40,42,55,58,36,18,19,21,23,34,40,22))
heat_block <- data.table(x=c("Mon","Tue","Wed","Thu","Fri","Mon","Tue","Wed","Thu","Fri","Mon","Tue","Wed","Thu","Fri","Mon","Tue","Wed","Thu","Fri"), y=c("Open","Open","Open","Open","Open","Midday","Midday","Midday","Midday","Midday","Open","Open","Open","Open","Open","Midday","Midday","Midday","Midday","Midday"), value=c(22,24,26,25,28,41,44,48,46,52,14,16,18,17,30,28,31,33,36,44), block=c("Floor","Floor","Floor","Floor","Floor","Floor","Floor","Floor","Floor","Floor","Patio","Patio","Patio","Patio","Patio","Patio","Patio","Patio","Patio","Patio"))
candles <- data.table(day=c("d01","d02","d03","d04","d05","d06","d07","d08","d09","d10","d11","d12"), open=c(10,11,10.5,12,11.2,12.8,12.2,13.5,13,14.2,13.6,15), close=c(11,10.5,12,11.2,12.8,12.2,13.5,13,14.2,13.6,15,14.4), low=c(9,10,10.2,10.8,11,11.6,12,12.4,12.8,13.1,13.4,14), high=c(12,12,12.4,12.6,13.2,13.4,14,14.2,14.6,14.8,15.4,15.6))
candles_book <- data.table(day=c("d01","d02","d03","d04","d05","d06","d07","d08","d09","d10","d11","d12","d13","d14","d15","d16"), open=c(10,11,10.5,12,11.2,12.8,12.2,13.5,13,14.2,13.6,15,14.4,14.8,15.2,14.6), close=c(11,10.5,12,11.2,12.8,12.2,13.5,13,14.2,13.6,15,14.4,14.8,15.2,14.6,15.4), low=c(9,10,10.2,10.8,11,11.6,12,12.4,12.8,13.1,13.4,14,14.1,14.4,14.2,14.3), high=c(12,12,12.4,12.6,13.2,13.4,14,14.2,14.6,14.8,15.4,15.6,15.2,15.8,15.6,16), book=c("House","House","House","House","House","House","House","House","Guest","Guest","Guest","Guest","Guest","Guest","Guest","Guest"))
forest <- data.table(label=c("North","South","East","West","Central","Island"), estimate=c(1.4,0.8,0.3,-0.2,1.1,0.5), lower=c(0.6,0.1,-0.4,-0.9,0.4,-0.1), upper=c(2.2,1.5,1.0,0.5,1.8,1.1))
forest_study <- data.table(label=c("North","South","East","West","North","South","East","West"), estimate=c(1.4,0.8,0.3,-0.2,1.1,0.5,0.2,-0.4), lower=c(0.6,0.1,-0.4,-0.9,0.3,-0.1,-0.5,-1.1), upper=c(2.2,1.5,1.0,0.5,1.9,1.1,0.9,0.3), set=c("One","One","One","One","Two","Two","Two","Two"))
tree <- data.table(id=c("root","drinks","food","espresso","tea","pastry","lunch"), parent=c(NA,"root","root","drinks","drinks","food","food"), value=c(100,60,40,36,24,18,22), label=c("Menu","Drinks","Food","Espresso","Tea","Pastry","Lunch"))
par <- data.table(id=c("r1","r2","r3","r4","r5","r6","r7","r8"), alpha=c(12,28,18,36,22,40,16,30), beta=c(48,22,36,18,44,26,40,20), gamma=c(8,16,24,14,30,12,22,28), delta=c(30,42,18,36,14,38,26,16))
par_group <- data.table(id=c("r1","r2","r3","r4","r5","r6","r7","r8"), alpha=c(12,28,18,36,22,40,16,30), beta=c(48,22,36,18,44,26,40,20), gamma=c(8,16,24,14,30,12,22,28), delta=c(30,42,18,36,14,38,26,16), cohort=c("Weekday","Weekday","Weekday","Weekday","Weekend","Weekend","Weekend","Weekend"))
diag <- data.table(fitted=c(8,14,18,22,27,31,36,40,45,49,54,58,63,68,72,78), residual=c(1.2,-0.8,2.1,-1.4,0.6,-2.2,1.8,-0.4,2.6,-1.1,0.3,-2.5,1.5,-0.7,2.0,-1.6))
surf <- data.table(x=c(0,1,2,3,0,1,2,3,0,1,2,3,0,1,2,3), y=c(0,0,0,0,1,1,1,1,2,2,2,2,3,3,3,3), z=c(0,2,2,0,2,4,4,2,2,4,4,2,0,2,2,0))
surf_path <- data.table(x=c(0,1,2,3,0,1,2,3,0,1,2,3,0,1,2,3), y=c(0,0,0,0,1,1,1,1,2,2,2,2,3,3,3,3), z=c(0,2,2,0,2,4,4,2,2,4,4,2,0,2,2,0), path="one")
vecs <- data.table(x=c(0,0,0), y=c(0,0,0), z=c(0,0,0), xend=c(2,1,1.2), yend=c(1,2,0.4), zend=c(0.4,0.2,1.5))
plane <- data.table(x=c(0,0,1,1), y=c(0,1,0,1), xend=c(1.4,0.8,2.2,1.6), yend=c(0.6,2,0.4,1.8))
nodes <- data.table(id=c("dock","storage","roaster","kitchen","bar","counter","retail"), label=c("Dock","Storage","Roaster","Kitchen","Bar","Counter","Retail"))
links <- data.table(source=c("dock","storage","storage","storage","roaster","kitchen","bar"), target=c("storage","roaster","kitchen","retail","bar","bar","counter"), value=c(12,8,6,3,7,5,9))
states <- data.table(id=c("a","b","c","d"), label=c("Arrive","Queue","Serve","Leave"))
trans <- data.table(source=c("a","b","c","b","c"), target=c("b","c","d","b","b"), value=c(8,6,5,2,1))
trans_r <- data.table(from=c("a","b","c","b","c"), to=c("b","c","d","b","b"), value=c(8,6,5,2,1))
evo <- data.table(t=c(0,0,0,1,1,1,2,2,2,3,3,3), id=c("a","b","c","a","b","c","a","b","c","a","b","c"), x=c(1,2,3,1.4,2.2,3.1,1.8,2.5,3.4,2.2,2.8,3.6), y=c(12,18,9,20,16,14,28,22,18,24,30,21))
panel <- data.table(month=c("Jan","Jan","Jan","Feb","Feb","Feb","Mar","Mar","Mar","Apr","Apr","Apr","May","May","May","Jun","Jun","Jun","Jan","Jan","Jan","Feb","Feb","Feb","Mar","Mar","Mar","Apr","Apr","Apr","May","May","May","Jun","Jun","Jun"), region=c("Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden"), amount=c(18,24,12,22,26,16,28,30,20,34,33,24,40,36,27,36,34,22,21,27,15,26,29,19,33,34,23,39,37,28,46,40,31,41,38,26), plan=c(20,25,14,23,27,17,27,29,19,32,32,23,38,35,26,37,35,24,22,26,16,25,28,18,31,33,22,36,35,26,42,38,29,40,37,27), scenario=c("base","base","base","base","base","base","base","base","base","base","base","base","base","base","base","base","base","base","alt","alt","alt","alt","alt","alt","alt","alt","alt","alt","alt","alt","alt","alt","alt","alt","alt","alt"))
guide_frame <- data.table(t=c(1,2,3), id=c("a","a","a"), x=c(0,1,2), y=c(3,5,4), heading=c("Open","Next","Later"), note=c("Start","Middle","Close"), xmin=c(0,0,0), xmax=c(3,3,3), ymin=c(0,0,0), ymax=c(8,8,8), px=c(0,1,2), py=c(3,5,4), plabel=c("A","A","A"))
tern <- data.table(a=c(0.2,0.5,0.1,0.4,0.3,0.15), b=c(0.3,0.2,0.6,0.4,0.1,0.25), c=c(0.5,0.3,0.3,0.2,0.6,0.6), name=c("P","Q","R","S","T","U"))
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
            f'chart = vi.{ctor}({py_xy}, title="{series_title}", theme="nocturne", x_label="{axis_x}", y_label="{axis_y}", zoom=True,\n'
            '    native={"legend": {"itemGap": 28}, "viReadmeProbe": True})\n'
            'chart = chart.customize(legend="bottom")'
        )
        r_adv = (
            f'chart <- {rctor}({r_xy}, title="{series_title}", theme="nocturne", x_label="{axis_x}", y_label="{axis_y}", zoom=TRUE,\n'
            '  native=list(legend=list(itemGap=28), viReadmeProbe=TRUE))\n'
            'chart <- vi_customize(chart, legend="bottom")'
        )
        out_examples.append(ex(f"{fam}-single-advanced", fam, "Single series, theme, zoom, and native options", "advanced", "single", fam, table, [ctor, "customize"], py_adv, r_adv,
                                note="`viReadmeProbe` is not an ECharts property. It stays on the option and is left unverified. The native legend gap is a real ECharts field. R keeps its source subtitle, so this example does not replace `title.subtext`."))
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
    add(dict(family="boxes", title="Boxes", blurb="Each row is one five-number summary you already computed. R can add a table of supplied outliers. Python draws the five numbers.", hero="boxes-minimal"), [
        ex("boxes-minimal", "boxes", "Five supplied numbers", "minimal", "single", "boxes", "boxes", ["Boxes"],
           'chart = vi.Boxes(data=boxes, label="label", lower="lower", q1="q1", median="median", q3="q3", upper="upper", title="Summaries")',
           'chart <- Boxes(boxes, label="label", lower="lower", q1="q1", median="median", q3="q3", upper="upper", title="Summaries")'),
        ex("boxes-common", "boxes", "Axis names", "common", "single", "boxes", "boxes", ["Boxes"],
           'chart = vi.Boxes(data=boxes, label="label", lower="lower", q1="q1", median="median", q3="q3", upper="upper", title="Summaries").customize(y_label="Value")',
           'chart <- vi_customize(Boxes(boxes, label="label", lower="lower", q1="q1", median="median", q3="q3", upper="upper", title="Summaries"), y_label="Value")'),
        ex("boxes-facet", "boxes", "One panel per lab", "advanced", "facet", "boxes", "boxes_lab", ["Boxes"],
           'chart = vi.Boxes(data=boxes_lab, label="label", lower="lower", q1="q1", median="median", q3="q3", upper="upper", title="Summaries", group="lab", display="grid")',
           'chart <- Boxes(boxes_lab, label="label", lower="lower", q1="q1", median="median", q3="q3", upper="upper", title="Summaries", group="lab", display="grid")',
           note="Each lab keeps the five numbers supplied for that lab."),
    ])
    add(dict(family="distribution", title="Distribution", blurb="A density here is a supplied curve, not a density estimated from raw points. Python can overlay curves with group. R draws one prepared curve through vi_distribution.", hero="distribution-minimal"), [
        ex("distribution-minimal", "distribution", "One supplied curve", "minimal", "single", "distribution", "dens", ["Distribution"],
           'chart = vi.Distribution(data=dens, x="x", y="y", kind="density", title="Curve")',
           'chart <- vi_distribution(vi_prepare_distribution(dens, "density"), "density", title="Curve")'),
        ex("distribution-group", "distribution", "Overlaid curves", "common", "grouped", "distribution", "dens_series", ["Distribution"],
           'chart = vi.Distribution(data=dens_series, x="x", y="y", group="series", kind="density", title="Curves")',
           None,
           note="R vi_distribution refuses a grouped density. Build one curve per series, or use Python group."),
        ex("distribution-facet", "distribution", "One curve per series", "advanced", "facet", "distribution", "dens_series", ["Distribution"],
           'chart = vi.Distribution(data=dens_series, x="x", y="y", kind="density", title="Curve", group="series", display="grid")',
           None,
           note="The R prepared-density helper keeps a single series. Python display=\"grid\" builds one curve per series."),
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
    add(dict(family="forest", title="Forest", blurb="Each row is a supplied estimate and a supplied interval. The interval is not recalculated.", hero="forest-minimal"), [
        ex("forest-minimal", "forest", "Supplied intervals", "minimal", "single", "forest", "forest", ["Forest"],
           'chart = vi.Forest(data=forest, label="label", estimate="estimate", lower="lower", upper="upper", title="Intervals")',
           'chart <- Forest(forest, label="label", estimate="estimate", lower="lower", upper="upper", title="Intervals")'),
        ex("forest-common", "forest", "A supplied reference", "common", "single", "forest", "forest", ["Forest"],
           'chart = vi.Forest(data=forest, label="label", estimate="estimate", lower="lower", upper="upper", reference=0, title="Intervals")',
           'chart <- Forest(forest, label="label", estimate="estimate", lower="lower", upper="upper", reference=0, title="Intervals")'),
        ex("forest-facet", "forest", "One forest per set", "advanced", "facet", "forest", "forest_study", ["Forest"],
           'chart = vi.Forest(data=forest_study, label="label", estimate="estimate", lower="lower", upper="upper", title="Intervals", group="set", display="grid")',
           'chart <- Forest(forest_study, label="label", estimate="estimate", lower="lower", upper="upper", title="Intervals", group="set", display="grid")',
           note="Each set keeps the estimates and intervals supplied for that set."),
    ])
    add(dict(family="hierarchy", title="Treemap and sunburst", blurb="Area and angle are the supplied value. roots must name every parentless id. Child values may not exceed the parent. These charts are not partitioned by group: splitting the table would drop parents.", hero="treemap-minimal"), [
        ex("treemap-minimal", "hierarchy", "Treemap", "minimal", "single", "treemap", "tree", ["Treemap"],
           'chart = vi.Treemap(data=tree, roots=["root"], label="label", title="Tree")',
           'chart <- Treemap(tree, roots="root", label="label", title="Tree")'),
        ex("sunburst-common", "hierarchy", "Sunburst", "common", "single", "sunburst", "tree", ["Sunburst"],
           'chart = vi.Sunburst(data=tree, roots=["root"], label="label", title="Rings")',
           'chart <- Sunburst(tree, roots="root", label="label", title="Rings")'),
        ex("treemap-advanced", "hierarchy", "Treemap with a native tooltip", "advanced", "single", "treemap", "tree", ["Treemap"],
           'chart = vi.Treemap(data=tree, roots=["root"], label="label", title="Tree", native={"tooltip": {"formatter": "{b}: {c}"}})',
           'chart <- Treemap(tree, roots="root", label="label", title="Tree", native=list(tooltip=list(formatter="{b}: {c}")))'),
    ])
    add(dict(family="parallel", title="Parallel coordinates", blurb="Each variable keeps its own supplied range. Values are not normalized onto one scale.", hero="parallel-minimal"), [
        ex("parallel-minimal", "parallel", "Four axes", "minimal", "single", "parallel", "par", ["Parallel"],
           'chart = vi.Parallel(data=par, variables=["alpha", "beta", "gamma", "delta"], id="id", title="Axes")',
           'chart <- Parallel(par, variables=c("alpha", "beta", "gamma", "delta"), id="id", title="Axes")'),
        ex("parallel-group", "parallel", "One series per cohort", "common", "grouped", "parallel", "par_group", ["Parallel"],
           'chart = vi.Parallel(data=par_group, variables=["alpha", "beta", "gamma", "delta"], id="id", group="cohort", title="Axes")',
           'chart <- Parallel(par_group, variables=c("alpha", "beta", "gamma", "delta"), id="id", group="cohort", title="Axes")'),
        ex("parallel-facet", "parallel", "One panel per cohort", "advanced", "facet", "parallel", "par_group", ["Parallel"],
           'chart = vi.Parallel(data=par_group, variables=["alpha", "beta", "gamma", "delta"], id="id", title="Axes", group="cohort", display="grid")',
           'chart <- Parallel(par_group, variables=c("alpha", "beta", "gamma", "delta"), id="id", title="Axes", group="cohort", display="grid")',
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
    add(dict(family="surface", title="Surface, points, paths, and vectors", blurb="Scientific geometry uses the coordinates you supply. Python Path3D is one trajectory. R vi_path_3d requires a path column. Planar vectors and the surface board are R constructors.", hero="surface-minimal"), [
        ex("surface-minimal", "surface", "Surface", "minimal", "analytical", "surface3d", "surf", ["Surface3D"],
           'chart = vi.Surface3D(data=surf, x="x", y="y", z="z", title="Grid")',
           'chart <- Surface3D(surf, x="x", y="y", z="z", title="Grid")'),
        ex("points3d-common", "surface", "Points in three dimensions", "common", "analytical", "points3d", "surf", ["Points3D"],
           'chart = vi.Points3D(data=surf, x="x", y="y", z="z", title="Points")',
           'chart <- vi_points_3d(surf, x="x", y="y", z="z", title="Points")'),
        ex("path3d-advanced", "surface", "One supplied path", "advanced", "analytical", "path3d", "surf", ["Path3D"],
           'chart = vi.Path3D(data=surf, x="x", y="y", z="z", title="Path")',
           'chart <- vi_path_3d(surf_path, x="x", y="y", z="z", path="path", title="Path")',
           note="Python treats the row order as one trajectory. R requires the path column."),
        ex("vectors3d", "surface", "One 3D vector", "advanced", "analytical", "vectors3d", "vecs", ["Vectors3D"],
           'chart = vi.Vectors3D(data=vecs, x="x", y="y", z="z", xend="xend", yend="yend", zend="zend", title="Vector")',
           'chart <- vi_vectors_3d(vecs, x="x", y="y", z="z", xend="xend", yend="yend", zend="zend", title="Vector")'),
        ex("vectors-planar", "surface", "Planar vectors", "common", "analytical", "vectors", "plane", ["Vectors"],
           None,
           'chart <- Vectors(plane, x="x", y="y", xend="xend", yend="yend", title="Vectors")',
           note="Planar vectors are an R constructor."),
        ex("surface-views", "surface", "Surface and two sections", "advanced", "analytical", "surface-views", "surf", ["SurfaceViews"],
           None,
           'chart <- SurfaceViews(surf, x="x", y="y", z="z")',
           note="SurfaceViews is the R board: the surface plus the supplied sections."),
        ex("ternary", "surface", "Ternary composition", "analytical", "analytical", "ternary", "tern", ["Ternary"],
           None,
           'chart <- Ternary(tern, a="a", b="b", c="c")',
           note="Ternary is R-only. a, b, and c are the supplied components."),
    ])
    add(dict(family="network", title="Network and Sankey", blurb="Nodes and links are the rows you supply. A zero weight stays zero. Nothing is balanced or aggregated.", hero="network-minimal"), [
        ex("network-minimal", "network", "Supplied routes", "minimal", "single", "network", "nodes", ["Network"],
           'chart = vi.Network(nodes, links, title="Links")',
           'chart <- Network(nodes, links, title="Links")'),
        ex("network-common", "network", "Weights on a circle", "common", "single", "network", "nodes", ["Network"],
           'chart = vi.Network(nodes, links, value="value", layout="circular", title="Links")',
           'chart <- Network(nodes, links, weight="value", layout="circular", title="Links")'),
        ex("sankey-advanced", "network", "Sankey", "advanced", "single", "sankey", "links", ["Sankey"],
           'chart = vi.Sankey(data=links, source="source", target="target", value="value", title="Flow")',
           'chart <- Sankey(links, source="source", target="target", value="value", title="Flow")'),
    ])
    add(dict(family="scene", title="Scene", blurb="A scene places the supplied process. Relationship endpoints must exist on the node table.", hero="scene-minimal"), [
        ex("scene-minimal", "scene", "Nodes and routes", "minimal", "analytical", "scene", "nodes", ["Scene"],
           'chart = vi.Scene(nodes, links, title="Scene")',
           'chart <- Scene(nodes, links, title="Scene")'),
        ex("scene-common", "scene", "Show the supplied weight", "common", "analytical", "scene", "nodes", ["Scene"],
           'chart = vi.Scene(nodes, links, value="value", title="Scene")',
           'chart <- Scene(nodes, links, title="Scene")'),
        ex("scene-advanced", "scene", "Circular layout", "advanced", "analytical", "scene", "nodes", ["Scene"],
           'chart = vi.Scene(nodes, links, value="value", layout="circular", title="Scene")',
           'chart <- Scene(nodes, links, layout="layered", title="Scene")',
           note="Python layout names include circular and force. R layout is supplied, layered, or NULL."),
    ])
    add(dict(family="transitions", title="Transitions", blurb="Python Transitions is one directed chart, including a self-loop. Python TransitionBoard and R Transitions are the matrix-and-graph board. R can focus a state. Python's single chart does not take focus.", hero="transitions-minimal"), [
        ex("transitions-minimal", "transitions", "Directed states", "minimal", "analytical", "transitions", "states", ["Transitions"],
           'chart = vi.Transitions(states, trans, value="value", title="States")',
           'chart <- Transitions(states, trans_r)'),
        ex("transitions-common", "transitions", "Board", "common", "analytical", "transitions", "states", ["TransitionBoard", "Transitions"],
           'chart = vi.TransitionBoard(states, trans, value="value", title="States")',
           'chart <- Transitions(states, trans_r, display="tabs")',
           note="The Python board and the R board are the paired calls. The minimal example above is Python's single graph; R Transitions is already a board."),
        ex("transitions-advanced", "transitions", "Focus one state on the R board", "advanced", "analytical", "transitions", "states", ["Transitions"],
           None,
           'chart <- Transitions(states, trans_r, focus="a")',
           note="focus is an R board argument."),
    ])
    add(dict(family="evolution", title="Evolution", blurb="Playback walks supplied states. time and keys are required. The player does not interpolate a new observation.", hero="evolution-minimal"), [
        ex("evolution-minimal", "evolution", "Supplied states", "minimal", "analytical", "evolution", "evo", ["Evolution"],
           'chart = vi.Evolution(data=evo, x="x", y="y", time="t", keys="id", title="States")',
           'chart <- Evolution(evo, x="x", y="y", time="t", keys="id", title="States")'),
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
catalog = vi.capabilities("line")
''',
        '''
guide <- vi_discover()
cards <- vi_discover("compare amounts across regions", limit=3, executable=TRUE, compact=TRUE)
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
        note="A native property that is absent from the basis tables stays on the option. High-level arguments that are not in the function signature are still refused."))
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
        note="The design registry is the installed theme list. R also still accepts the legacy presets report, midnight, paper, and presentation. Bars, Lines, Areas, and Points default to theme=\"report\" in R. Pass nocturne, studio, editorial, aurora, copper, or ink when you want one of the registry themes. Custom theme authoring stays with the theme work documented in THEMES.md."))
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
    return [dict(family="lifecycle", title="Lifecycle, discovery, parameters, and themes", blurb="The same chart object is what you customize, save, and reopen.", hero="lifecycle", examples=items)]


def all_families():
    return cartesian() + other_families() + lifecycle_and_reference()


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


def render_readme(families, themes, api_md):
    lines = []
    a = lines.append
    a("# VisualizationIntelligence")
    a("")
    a("Prepared tables in. A chart you can title, zoom, group, save, and reopen.")
    a("")
    a("This README is the interface for learning the library. Every fenced example was executed against the installed package. The picture beside a fenced block is the render of that block.")
    a("")
    a(NAV)
    a("")
    a("Regenerate this file with `python tools/build_readme_m6.py` after an API change. The example source is that script. The machine-readable record is [inst/examples/readme/MANIFEST.json](inst/examples/readme/MANIFEST.json).")
    a("")
    a("## Start here")
    a("")
    a("A line needs a table, an x column, and a y column. The table below is a supplied counter ledger for one year. The title is yours.")
    a("")
    start = next(e for e in families[0]["examples"] if e["id"] == "lines-single-minimal")
    sales_row = "sales = " + PY_FIXTURES.split("sales = ", 1)[1].split("\npie = ", 1)[0].strip()
    r_sales = "sales <- " + R_FIXTURES.split("sales <- ", 1)[1].split("\npie <- ", 1)[0].strip()
    a("**Python / Polars**")
    a("")
    a(fence("python", "import polars as pl\nimport visualization_intelligence as vi\n\n" + sales_row + "\n" + start["python"]))
    img = shot_name(start, "py")
    if img:
        a(f"![Lines, one series, Python]({img})")
        a("")
    a("**R / data.table**")
    a("")
    a(fence("r", "library(VisualizationIntelligence)\nlibrary(data.table)\n\n" + r_sales + "\n" + start["r"]))
    img = shot_name(start, "r")
    if img:
        a(f"![Lines, one series, R]({img})")
        a("")
    a("From here: [the gallery](#chart-gallery), [customize and save](#lifecycle), or [look up a parameter](#parameter-discovery).")
    a("")
    a(NAV)
    a("")
    a("## Chart gallery")
    a("")
    a("Each picture is the lead installed render for that family, at the width of this page. Lines, Bars, Areas, Points, and Pie lead with the minimal constructor. The matching R and Python source is in the family section.")
    a("")
    for fam in families:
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
    for fam in families:
        a(f"## {fam['title']}")
        a("")
        a(f"<a id=\"{fam['family']}\"></a>")
        a("")
        a(fam["blurb"])
        a("")
        hero = next(e for e in fam["examples"] if e["id"] == fam["hero"])
        hero_image = shot_name(hero, "py") or shot_name(hero, "r")
        if hero_image:
            a(f"![{fam['title']}]({hero_image})")
            a("")
        a(NAV)
        a("")
        for example in fam["examples"]:
            a("<details>")
            a(f"<summary>{example['title']}</summary>")
            a("")
            if example["note"]:
                a(example["note"])
                a("")
            a(f"Capability `{example['capability']}`. Fixture `{example['fixture'] or 'none'}`. API: " + ", ".join(f"`{name}`" for name in example["api"]) + ".")
            a("")
            if example["python"]:
                a("**Python**")
                a("")
                a(fence("python", example["python"]))
                img = shot_name(example, "py")
                if img:
                    a(f"![{example['title']}, Python]({img})")
                    a("")
            if example["r"]:
                a("**R**")
                a("")
                a(fence("r", example["r"]))
                img = shot_name(example, "r")
                if img:
                    a(f"![{example['title']}, R]({img})")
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
    a("Ordinary customization is `customize` / `vi_customize`: title, axis names, legend, zoom, labels, font, background. You do not need a native ECharts object for those.")
    a("")
    a("Native customization is the `native` argument. Known properties are checked when you ask for a diagnosis. A property the tables do not list, such as `viReadmeProbe` in the examples above, remains on the option.")
    a("")
    a("The high-level theme row in `vi/parameters.csv` still names the legacy presets `report`, `midnight`, `paper`, and `presentation`. The themes installed in the design registry are listed in [Themes](#themes).")
    a("")
    a(NAV)
    a("")
    a("## Themes")
    a("")
    a("<a id=\"themes\"></a>")
    a("")
    a("Installed design-registry themes: " + ", ".join(f"`{name}`" for name in themes) + ".")
    a("")
    a('Use `theme="nocturne"` on a Python chart, or `theme="nocturne"` on an R chart. `vi.theme("name", extends="nocturne")` and `vi_theme("name", extends="nocturne")` derive a theme. `vi.designs().inspect()` and `vi_designs()` list what is installed. Save and reopen a theme as JSON through those APIs.')
    a("")
    a("R `Bars`, `Lines`, `Areas`, and `Points` still default to the legacy preset `report`. `vi_theme()` without `extends` or `colors` still builds `report`, `midnight`, `paper`, or `presentation`.")
    a("")
    a("Theme construction, palettes, inheritance, and chart-specific styling are documented in [THEMES.md](THEMES.md), including the installed gallery there. This README does not keep a second theme catalog.")
    a("")
    a(NAV)
    a("")
    a("## Lifecycle")
    a("")
    a("<a id=\"lifecycle\"></a>")
    a("")
    a("The lifecycle example above is the whole loop: create, customize, navigate, record selection identity, save the editable archive, reopen it, export HTML, and keep editing.")
    a("")
    a("Python selection tokens come from `chart.selection_keys()` after you pass `keys=` to Lines, Bars, Areas, or Points. A running session applies them with `live.select`:")
    a("")
    a(fence("python", "live = chart.serve()\nlive.wait_ready()\nlive.select([tokens[0]], replace=True)\nlive.close()"))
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
    a("- R `Ternary`, `Vectors`, and `SurfaceViews` have no Python constructor.")
    a("- R `vi_path_3d` requires a path column. Python `Path3D` uses row order as one trajectory.")
    a("- R `vi_points_3d` and `vi_vectors_3d` are the Python `Points3D` and `Vectors3D` calls.")
    a("- Python `Transitions` is one directed chart. `TransitionBoard` matches the R `Transitions` board. R `focus` is on that board.")
    a("- `group` names one column. `display` is `single`, `grid`, `tabs`, or `sections`, or a grid layout list. Lines, bars, areas, points, and parallel coordinates keep `single` as several series in one chart. Pies, histograms, boxes, heatmaps, candles, forests, and funnels keep each group in its own chart, so use `grid`, `tabs`, or `sections`. Each of those charts has its own scale, zoom, legend, and toolbox.")
    a("- Python `Distribution(group=, display=)` can overlay supplied curves or build one chart per series. R `vi_distribution` draws one prepared series.")
    a("- R transition tables use `from` and `to`. Python uses `source` and `target`.")
    a("- Python scene layouts include `circular` and `force`. R scene layout is `supplied`, `layered`, or `NULL`.")
    a("- R refuses extra layers on a long grouped line. Add the layer to one series, or pass several y columns.")
    a("- Python `edit_view` indexes from zero. R `vi_edit_view` indexes from one.")
    a("- Retained relayout returns a new display. Python `live.relayout` and R `vi_relayout(..., session=)` apply that placement on a mounted board.")
    a("- Python `World` is R `vi_world`.")
    a("- R boxes accept a supplied outlier table. The Python `Boxes` call draws the five numbers.")
    a("- A funnel refuses repeated stage names inside one chart. Use `group` and `display` when each group has unique stages, or compose separate funnels with `Display`. Hierarchies, gauges, networks, and transitions are not partitioned by group, because a split would drop parents or misread the table. Build those charts, then compose them with `Display`.")
    a("- The editable archive is `.vi` in Python and RDS in R. HTML is a snapshot either way. R writes a `lib/` directory beside the HTML.")
    a("")
    a("## What is exported, and what is not a chart")
    a("")
    a("The public index below is every export. Lower-level `vi_*` builders remain public. The short constructors above are the ordinary way in.")
    a("")
    a("These catalog rows have no chart constructor here: map, radar, tree, pictorialBar, themeRiver, calendar, matrix, chord, globe, bar3D, graphGL, map3D, scatterGL, linesGL, flowGL. `data_only_option` returns a native option dictionary for a consumer that cannot execute JavaScript. `Forest` is the retained interval chart.")
    a("")
    a(fence("python", 'option = vi.data_only_option(forest, kind="interval", label="label", estimate="estimate", lower="lower", upper="upper", title="Intervals")'))
    a("")
    a("## Public API index")
    a("")
    a("<a id=\"public-api-index\"></a>")
    a("")
    a("Signatures below were read from the package this README was built against. Internal helpers that are not exported are omitted.")
    a("")
    a(api_md)
    a("")
    a(NAV)
    a("")
    a("## Limits worth knowing")
    a("")
    a("- A static HTML file does not receive a later relayout. Export the retained object again, or call `live.relayout` / `vi_relayout(..., session=)` on the mounted board.")
    a("- A display does not add a merged legend or a single playback control for every cell. Each Evolution or world cell keeps its own player. Cells that contain those controls leave the controls clickable.")
    a("- A browser selection made after a static save is not in the HTML file. The editable archive keeps the selection recorded on the object.")
    a("- Independent charts are one chart per observed group level. A later edit of the table can change which levels appear. Panel ids follow those levels.")
    a("- No map, radar, calendar, or WebGL-only series is implemented. Do not treat concept art in older notes as a capability.")
    a("- Additional installed atlases live under [GALLERY.md](GALLERY.md). Where an older sentence disagrees with a call on this page, this page is the one that was executed.")
    a("")
    return "\n".join(lines) + "\n"


def python_api():
    import visualization_intelligence as vi
    chunks = ["### Python"]
    names = list(vi.__all__)
    groups = {
        "Constructors and composition": [n for n in names if n[:1].isupper() or n in ("layer",)],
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
        ("Short constructors", lambda n: n[:1].isupper()),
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
    chunks.append("\n<details>\n<summary>Other exported functions</summary>\n")
    for name in rest:
        chunks.append(f"`{name}` {rows.get(name, '')}\n")
    chunks.append("\n</details>\n")
    return "\n".join(chunks)


def run_python(examples):
    import visualization_intelligence as vi
    import polars  # noqa: F401
    base = {"vi": vi}
    exec(PY_FIXTURES, base)
    html_root = Path(os.environ.get("TEMP", ".")) / "vi-m6-html" / "py"
    if html_root.exists():
        shutil.rmtree(html_root)
    html_root.mkdir(parents=True)
    failures = []
    built = {}
    for example in examples:
        if not example["python"]:
            continue
        ns = dict(base)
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
        eval(parse(text=job$fixtures))
        out <- {json.dumps(str(out).replace("\\\\", "/"))}
        for (item in job$examples) {{
          id <- item$id
          result <- tryCatch({{
            eval(parse(text=item$code))
            if (id %in% unlist(job$shots)) {{
              if (!exists("chart")) stop("example did not assign chart")
              dest <- file.path(out, id)
              dir.create(dest, recursive=TRUE, showWarnings=FALSE)
              vi_save(chart, file.path(dest, "index.html"), overwrite=TRUE)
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


def screenshots(py_html, r_html):
    from playwright.sync_api import sync_playwright
    if FIG.exists():
        shutil.rmtree(FIG)
    FIG.mkdir(parents=True, exist_ok=True)
    jobs = [(path, FIG / f"{id_}-py.png") for id_, path in py_html.items()]
    jobs += [(path, FIG / f"{id_}-r.png") for id_, path in r_html.items()]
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
            slow = any(token in html.name for token in ("surface", "points3d", "path3d", "vectors", "network", "scene", "ternary", "sankey", "world", "evolution"))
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
    }, indent=2), encoding="utf-8")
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
    EXAMPLES_R.write_text("\n".join(r_lines) + "\n", encoding="utf-8")


def flat_examples(families):
    return [example for fam in families for example in fam["examples"]]


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--skip-shots", action="store_true")
    parser.add_argument("--shots-only", action="store_true")
    args = parser.parse_args()
    families = all_families()
    examples = flat_examples(families)
    py_failures, py_html = run_python(examples)
    r_failures, r_html = run_r(examples)
    failures = py_failures + r_failures
    if failures:
        for item in failures:
            print("FAIL", *item)
        raise SystemExit(1)
    if not args.skip_shots:
        screenshots(py_html, r_html)
    import visualization_intelligence as vi
    themes = list(vi.designs().inspect())
    api = python_api() + "\n" + r_api()
    README.write_text(render_readme(families, themes, api), encoding="utf-8", newline="\n")
    write_manifest(examples)
    print("WROTE", README, "examples", len(examples))


if __name__ == "__main__":
    main()
