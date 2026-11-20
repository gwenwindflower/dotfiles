import type { Palette } from "../../scripts/theme.ts";

const ink = "#282923";
const paper = "#eeeee6";
const trace = "#813f43";

export const ledgerFont = "PT Mono, Courier New, monospace";
export const ledger: Palette = {
  vars: {
    bg: paper,
    fg: ink,
    muted: "#57594e",
    line: "#706d63",
    surface: "#e3e2d8",
    "surface-alt": paper,
    border: "#77776c",
    accent: trace,
    critical: trace,
    error: trace,
  },
  classes: {
    process: { fill: "#c4c6ac", stroke: "#66694f", text: ink },
    decision: { fill: "#d5b9a4", stroke: "#805e48", text: ink },
    data: { fill: "#d0c2db", stroke: "#735489", text: ink },
    warn: { fill: paper, stroke: trace, text: ink },
    external: { fill: paper, stroke: "#77776c", text: ink, dash: "3 3" },
  },
};
