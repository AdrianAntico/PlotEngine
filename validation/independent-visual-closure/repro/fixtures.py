import sys,json
from pathlib import Path
import plotengine as vi
import polars as pl
root=Path(sys.argv[1]);root.mkdir(parents=True,exist_ok=True)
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

chart = vi.Heatmap(data=heat, x="x", y="y", value="value", TitleParams=vi.TitleParams(text="Grid"))
chart.export(root/'heatmap-minimal')
chart = vi.Vectors(data=plane, x="x", y="y", xend="xend", yend="yend", TitleParams=vi.TitleParams(text="Vectors"))
chart.export(root/'vectors-planar')
chart = vi.Vectors(data=plane, x="x", y="y", xend="xend", yend="yend", TitleParams=vi.TitleParams(text="Vectors"), theme="editorial")
chart.export(root/'vectors-theme')
chart = vi.Ternary(data=tern, a="a", b="b", c="c", TitleParams=vi.TitleParams(text="Compositions"))
chart.export(root/'ternary')
chart = vi.Ternary(data=tern, a="a", b="b", c="c", labels=["Roast", "Water", "Milk"], TitleParams=vi.TitleParams(text="Compositions"), theme="editorial")
chart.export(root/'ternary-advanced')
d=pl.DataFrame(dict(x=['A','B','C']*3,y=['One']*3+['Two']*3+['Three']*3,value=[1/3,0.1+0.2,1.2345678901234567,1e-10,1e12,-1/7,0.,5e-324,None]))
vi.Heatmap(d,'x','y','value',TitleParams=vi.TitleParams(text='Supplied precision')).export(root/'heat-precision')
chart = vi.Points3D(data=surf, x="x", y="y", z="z", TitleParams=vi.TitleParams(text="Points"))
chart.export(root/'points3d-common')
chart = vi.Lines(data=sales_region, x="month", y="amount", group="region", TitleParams=vi.TitleParams(text="By counter"))
chart.export(root/'lines-grouped-minimal')

chart = vi.Treemap(data=tree, roots=["root"], label="label", TitleParams=vi.TitleParams(text="Tree"))
chart.export(root/'treemap-minimal')

chart = vi.Parallel(data=par_dense, variables=["density", "roast", "crema", "acidity", "soluble"], id="id", group="cohort", TitleParams=vi.TitleParams(text="Cup profiles"), labels=["Bean density", "Roast minutes", "Crema depth", "Cup acidity", "Soluble yield percent"])
chart.export(root/'parallel-dense')
