"""Rebuild 2011 monthly unit sales. Pass the UCI Online Retail II workbook."""
import csv, sys, collections
from pathlib import Path
import openpyxl

sales = collections.Counter()
for inv, code, _, qty, date, price, _, country in openpyxl.load_workbook(
        sys.argv[1], read_only=True, data_only=True)["Year 2010-2011"].values:
    if (getattr(date, "year", 0) == 2011 and date.month <= 11 and country == "United Kingdom"
            and str(code) in {"85123A", "85099B", "22423", "47566", "84879", "20725"}
            and qty > 0 and price > 0 and not str(inv).startswith("C")):
        sales[str(code), date.month] += qty
with Path(__file__).with_name("retail.csv").open("w", newline="") as f:
    csv.writer(f,lineterminator="\n").writerows([["Item","Month","Units"]]+
        [[sku,m,sales[sku,m]] for sku in sorted({k for k,_ in sales}) for m in range(1,12)])
