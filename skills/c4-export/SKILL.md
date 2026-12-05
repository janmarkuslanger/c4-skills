---
name: c4-export
description: Validate and render the project's C4 diagrams to SVG or PNG (Structurizr workspace views, Mermaid or PlantUML sketches), e.g. for docs sites, slides, PR descriptions or wikis. Also validates a Structurizr workspace.dsl. Use when the user asks to export, render, generate images of, or check/validate C4 diagrams.
---

# c4-export: validate and render C4 diagrams

Scripts (in this skill's `scripts/` folder; call them with `bash`):

| Script | What it does |
|---|---|
| `c4-structurizr.sh validate <workspace.dsl>` | Parses the workspace, lists the views, fails with line number on errors. |
| `c4-structurizr.sh export <workspace.dsl> <plantuml\|mermaid\|dot> <outdir>` | Exports every view as diagram source. |
| `c4-render.sh [-f svg\|png] [-o outdir] <input>...` | Renders `.dsl`, `.puml`, `.mmd` or `.md` (all ```` ```mermaid ```` / ```` ```plantuml ```` blocks) to images. |

They pick whatever tooling exists: Structurizr CLI or Docker or Java + Maven for
Structurizr; `plantuml` or Java (PlantUML jar downloaded once to
`~/.cache/c4-skills`) for PlantUML, with PlantUML's built-in layout if Graphviz is
missing; `mmdc` or `npx @mermaid-js/mermaid-cli` for Mermaid. If a tool is
missing, the script says what to install. Tell the user instead of working
around it.

## Steps

1. Read `.c4/config.yaml` for `mode`, `root`, `export.format` and `export.dir`.
   Without a config, ask what to render and where to put the result.
2. **Model mode:** validate first:
   ```bash
   bash <skill-dir>/scripts/c4-structurizr.sh validate <root>/workspace.dsl
   ```
   Fix errors in the DSL (or report them) before rendering.
3. Render:
   - Model mode: `bash <skill-dir>/scripts/c4-render.sh -f <format> -o <export.dir> <root>/workspace.dsl`
     → one image per view, named after the view key.
   - Sketch mode: render the requested sketch file(s) from `<root>/sketches/`
     into `<export.dir>`, or next to the sketch if the user prefers.
4. Look at the result if you can view images (open one SVG/PNG). Check that
   labels are readable and nothing overlaps badly; if the layout is poor, adjust
   `autolayout` direction/spacing (Structurizr) or element order / layout hints
   (sketches) and render again.
5. Report the generated files. Ask whether exports should be committed; a
   common choice is to commit them for docs sites and wikis, or to ignore
   `<export.dir>` and generate in CI.

## Tips

- Mermaid in Markdown already renders on GitHub/GitLab; exporting is only
  needed for places that don't render Mermaid (slides, Confluence, PDFs).
- Structurizr Lite (`docker run -it --rm -p 8080:8080 -v "$PWD/<root>:/usr/local/structurizr" structurizr/lite`)
  is the best interactive viewer and allows manual layout; the scripts are for
  automated, reproducible exports.
- In containers without a Chrome sandbox, set `PUPPETEER_EXECUTABLE_PATH` to a
  Chrome/Chromium binary; the render script then passes `--no-sandbox`.
