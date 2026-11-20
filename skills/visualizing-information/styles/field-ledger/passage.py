"""Render the synthetic banding log as a standalone SVG beside the source CSV."""

import csv
from datetime import date
from html import escape
from itertools import accumulate
from pathlib import Path

HERE = Path(__file__).resolve().parent
with (HERE / "passage.csv").open() as stream:
    rows = list(csv.DictReader(stream))

groups = ["sparrows", "thrushes", "warblers"]
counts = {g: [int(r[g]) for r in rows] for g in groups}
dates = [date.fromisoformat(r["week_ending"]) for r in rows]
totals = [sum(counts[g]) for g in groups]
n = sum(totals)
pulse = max(range(1, len(rows)), key=lambda i: sum(counts["warblers"][i-1:i+1]))
peak = sum(counts["warblers"][pulse-1:pulse+1])
ink, paper = "#282923", "#eeeee6"
fills = ["#bdc1ae", "#d5b9a4", "#d0c2db"]
edges = ["#61694e", "#805e48", "#735489"]
left, top, width, height = 80, 185, 361, 430


def x(count):
    return round(left + width * count / n, 1)


def y(i):
    return round(top + height * (dates[i] - dates[0]).days / (dates[-1] - dates[0]).days, 1)


def label(xpos, ypos, value, size=13, extra=""):
    return f'<text x="{xpos}" y="{ypos}" font-size="{size}" {extra}>{escape(str(value))}</text>'


svg = [f'<svg xmlns="http://www.w3.org/2000/svg" width="690" height="710" viewBox="0 0 690 710" role="img" aria-labelledby="title desc">',
       '<title id="title">A two-week pulse of warblers</title>',
       f'<desc id="desc">{peak} of {totals[-1]} warblers were banded in the weeks ending {dates[pulse-1]} and {dates[pulse]}. Synthetic weekly observations.</desc>',
       f'<rect width="100%" height="100%" fill="{paper}"/>',
       f'<g font-family="PT Mono, Courier New, monospace" fill="{ink}">',
       label(28, 34, "NORTH MARSH  /  BANDING STATION", 12),
       label(660, 34, "AUTUMN 2025", 12, 'text-anchor="end"'),
       label(28, 83, "A two-week pulse of warblers", 29),
       label(28, 111, f"{peak} of {totals[-1]} warblers were banded in two September counts.", 15),
       label(left, 151, "Birds banded · running total", 13),
       label(474, 151, "FROM THE WEEKLY LOG", 12)]
for tick in range(0, n+1, 50):
    svg.extend([f'<path d="M{x(tick)} {top}v{height}" stroke="#d8d9cf"/>',
                label(x(tick), top-9, tick, 11, 'text-anchor="middle"')])
for i, day in enumerate(dates):
    svg.extend([f'<path d="M{left} {y(i)}h{width}" stroke="#d8d9cf"/>',
                label(left-10, y(i)+4, day.strftime("%b %d"), 12, 'text-anchor="end"')])

# Draw outer envelopes first so the visible width of each band equals its count.
running = [list(accumulate(counts[g])) for g in groups]
for j in reversed(range(len(groups))):
    boundary = [x(sum(series[i] for series in running[:j+1])) for i in range(len(rows))]
    outline = f'M{left} {top}H{boundary[0]}' + ''.join(
        f'V{y(i)}H{boundary[i]}' for i in range(1, len(rows)))
    svg.append(f'<path d="{outline}v5H{left}Z" fill="{fills[j]}"/>')
    svg.append(f'<path d="{outline}v5" fill="none" stroke="{edges[j]}"/>')

notes = [(0, 2, "Opening count"), (pulse-1, 2, "Pulse begins"),
         (pulse, 2, "Peak warbler week"), (pulse+1, 2, "Passage eases"),
         (len(rows)-1, 0, "Final sparrow count")]
for i, j, note in notes:
    end = x(sum(series[i] for series in running[:j+1]))
    yy = y(i)
    svg.extend([f'<path d="M{end} {yy} L466 {yy-8}" fill="none" stroke="{edges[j]}" stroke-width=".8" stroke-dasharray="2 3"/>',
                f'<circle cx="{end}" cy="{yy}" r="2.8" fill="{edges[j]}"/>',
                label(474, yy-5, f'+{counts[groups[j]][i]} {groups[j]}', 14, 'font-weight="bold"'),
                label(474, yy+11, note, 12, f'fill="{edges[j]}"')])

for j, g in enumerate(groups):
    center = x(sum(totals[:j]) + totals[j]/2)
    svg.extend([label(center, 638, totals[j], 14, 'font-weight="bold" text-anchor="middle"'),
                label(center, 655, g.title(), 11, 'text-anchor="middle"')])
svg.extend([label(28, 691, f"12 weekly counts  ·  {n} birds  ·  Synthetic station records", 12),
            '</g></svg>'])
(HERE / "passage.svg").write_text("\n".join(svg) + "\n")
