"""Derive grouped counts, never publish individual UCI bank records. Pass bank-full.csv."""
import csv, sys
from collections import Counter
from pathlib import Path

with open(sys.argv[1], encoding="utf8") as stream:
    counts = Counter((r["month"].title(),r["contact"].title(),r["poutcome"].title(),r["y"])
                     for r in csv.DictReader(stream,delimiter=";"))
assert sum(counts.values()) == 45211
with Path(__file__).with_name("campaign.csv").open("w",newline="") as f:
    writer = csv.writer(f,lineterminator="\n")
    writer.writerow(["Month","Channel","Prior","Contacts","Subscribed"])
    for key in sorted({k[:3] for k in counts}):
        n=counts[key+("yes",)]
        writer.writerow([*key,n+counts[key+("no",)],n])
