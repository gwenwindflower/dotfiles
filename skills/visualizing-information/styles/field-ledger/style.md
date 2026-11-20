# Field ledger

Use this style when a reader needs both the overall pattern and the individual records behind it. Give the plot most of the page. Reserve a narrow outside column for selected observations. A reader should be able to cover the notes and still see the finding.

| Element | Treatment |
| --- | --- |
| Surface and type | Warm gray paper, near-black ink, regular-weight PT Mono with Courier New as fallback. Use the same typewriter face for prose and numbers. Set amounts in bold and descriptions one size smaller. |
| Areas and paths | Give broad areas dusty olive, clay and lavender fills with a thin, darker contour in the same hue. Reserve oxblood for a measured trace or exceptional path. |
| Reference marks | Draw a light grid behind the marks. Use a small ink dot and a fine, short-dashed leader for a selected event. Arrange notes in the same order as their anchors so leaders never cross. |
| Hierarchy | Put a short finding in open space. Keep context, source and dates small at the page edges. Label band totals where the bands end. On narrow screens, move margin notes below the figure and key them to marked events. |

## Charts

Time can run down the page when a sequence of written observations needs vertical room. Use a staircase for a balance that changes at discrete observations. The width of a cumulative band gives its running count. An annotation gives the increment at that observation. Keep those quantities distinct in the labels.

The [autumn passage chart](passage.svg) traces three bird groups through a banding season. Rebuild it with `python3 passage.py` in this folder. The [renderer](passage.py) reads [synthetic weekly counts](passage.csv) and derives the peak fortnight, labels and geometry. For web figures, [ledger.css](ledger.css) supplies scoped colors and type.

## Diagrams

Let node shape identify the operation. Use pale clay for the decision, lavender cylinders for stored data and an oxblood outline for a rejected record. Reserve dotted connectors for explanatory notes so arrowheads consistently mean flow.

The [observation ingestion flowchart](ingest.svg) shows which batches reach the catalog. Render the [Mermaid source](ingest.mmd) from this folder:

```bash
deno run --allow-read --allow-write=. ../../scripts/diagram.ts render ingest.mmd --mode field-ledger -o ingest.svg
```

For D2, set the board fill to paper, use a mono font, and assign the same fills and contours to shape classes.
