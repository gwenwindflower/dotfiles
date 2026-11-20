# Field ledger

Bryan Bischof’s *GX expenses over time* (November 18, 2026) reads like a maintenance record. A running total gives the overview. At the edge of a band, a dot locates an expense precisely. A fine dashed leader carries the eye to its amount and description. The reader can move from eight years of ownership to one repair without switching figures.

Use warm paper, dark ink and monospaced labels with aligned numerals. Use muted olive, clay and lavender for broad areas. Put darker strokes at their boundaries and reserve oxblood for the trace the reader should follow. Keep large fills pale enough for crossing lines and labels to survive.

**For charts**, load [ledger.css](ledger.css) into the figure’s document and wrap the figure in `.field-ledger`. Assign its tokens to marks by role. Use a solid line for the measured series and a fine dashed line for an annotation leader. Anchor leaders to selected events and align notes in event order. Bold the value and give the explanation a second line. On a phone, bring the decisive note under the plot and key additional notes to marked events.

The GX figure uses time down the page to make room for chronological notes. Use that orientation when the notes deserve the space. For a shorter history, the [four-month repair log](repair-log.html) uses one horizontal time axis and labels only the decisive expense and ending balance.

**For diagrams**, keep routine steps neutral and tint the step that changes the outcome. Use solid arrows for flow and dashed undirected connectors for notes. The [Mermaid example](review.mmd) includes native Mermaid theme configuration for a host that honors frontmatter. Set the surrounding canvas or export background to the paper color. The bundled diagram renderer applies Frappe and Dawn itself, so use native Mermaid rendering for this treatment. In D2, set board and shape fills explicitly, choose a mono font, and give note edges a dashed stroke with no arrowhead.
