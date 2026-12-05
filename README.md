# c4-skills

Agent skills for creating and maintaining [C4 model](https://c4model.com)
architecture diagrams, with the same setup in every project.

Say *"initialize C4 here"* and the agent asks how you want to work (throwaway
sketches or a maintained DSL model), which diagram levels you need, then sets up
config, folders, starter files and agent instructions. The other skills build on
that setup.

## Skills

| Skill | What it does | Typical prompt |
|---|---|---|
| **`c4-init`** | Interactive project setup: mode, notation, diagram levels, location. Writes `.c4/config.yaml`, `docs/architecture/`, a starter `workspace.dsl` (model mode) and a C4 section in `CLAUDE.md`/`AGENTS.md`. | "Initialize C4 diagrams for this repo" |
| **`c4-diagram`** | Creates or updates one diagram of any type, based on evidence from the code. | "Draw the container diagram", "Show the checkout flow as a dynamic diagram" |
| **`c4-sync`** | Model mode: compares code and model, proposes and applies changes (new/removed containers, external systems, technologies, relationships). | "Are the C4 diagrams still correct?", "Sync the model with this PR" |
| **`c4-review`** | Reviews diagrams against a C4 notation checklist and the code. | "Review our architecture diagrams" |
| **`c4-export`** | Validates the Structurizr workspace and renders SVG/PNG from DSL, PlantUML or Mermaid. | "Export the diagrams as SVG" |

## Two modes

| | **Model (DSL)** | **Sketch (throwaway)** |
|---|---|---|
| Notation | [Structurizr DSL](https://docs.structurizr.com/dsl) | [Mermaid C4](https://mermaid.js.org/syntax/c4.html) (default) or [C4-PlantUML](https://github.com/plantuml-stdlib/C4-PlantUML) |
| Source of truth | One `workspace.dsl`: elements and relationships defined once, diagrams are views | Each diagram stands alone |
| Maintained? | Yes, via `c4-sync` and the agent instructions | No, draw a new sketch instead |
| Renders on GitHub/GitLab | Via export (`c4-export`) or Structurizr Lite | Mermaid: natively |
| Best for | Long-lived systems, teams, docs that must stay correct | Discussions, PR descriptions, spikes, early design |

## Recommended diagram levels

| Diagram | Recommendation |
|---|---|
| System Context (L1) | Always |
| Container (L2) | Always, when there is more than one runnable unit |
| Component (L3) | Only for complex/critical containers |
| Code (L4) | Don't maintain; generate on demand |
| Deployment | When infrastructure matters (several environments, cloud setup) |
| Dynamic | For a few important or non-obvious flows |
| System Landscape | When documenting more than one system |

## Installation

### Claude Code (plugin)

```text
/plugin marketplace add janmarkuslanger/c4-skills
/plugin install c4@c4-skills
```

Then, in any project: *"initialize C4 diagrams"* (or invoke the `c4-init` skill
directly).

### Other agents / manual

The skills are plain [Agent Skills](https://agentskills.io) (`SKILL.md` + files).
Copy the `skills/` folders into your agent's skills directory, e.g. for Claude
Code `~/.claude/skills/` (all projects) or `.claude/skills/` (one project).
Keep the five skills together: they reference each other's files.

## What a project looks like after `c4-init`

Model mode:

```text
.c4/config.yaml              # setup, read by all c4-* skills
CLAUDE.md                    # + "Architecture diagrams (C4)" section
docs/architecture/
  README.md                  # which diagrams exist, how to view/update them
  workspace.dsl              # the C4 model + views
  exports/                   # rendered SVG/PNG (c4-export)
```

Sketch mode:

```text
.c4/config.yaml
CLAUDE.md
docs/architecture/
  README.md
  sketches/2026-12-05-container-overview.md
```

## Tooling for validation and rendering

Not needed to write diagrams, only to validate/export. `c4-export` picks what is
available:

- **Structurizr:** [Structurizr CLI](https://docs.structurizr.com/cli), Docker
  (`structurizr/cli`), or Java 17+ with Maven (library downloaded once).
- **PlantUML:** `plantuml`, or Java (jar downloaded once); Graphviz optional.
- **Mermaid:** `mmdc`, or Node.js (`npx @mermaid-js/mermaid-cli`).
- **Viewing a model interactively:**
  `docker run -it --rm -p 8080:8080 -v "$PWD/docs/architecture:/usr/local/structurizr" structurizr/lite`

## Repository layout

```text
.claude-plugin/          plugin + marketplace manifests
skills/
  c4-init/               setup skill + templates (assets/)
  c4-diagram/            diagram skill + references (levels, discovery, notations)
  c4-sync/
  c4-review/             + review checklist
  c4-export/             + scripts (validate, export, render)
tests/selftest.sh        validates skill metadata, the DSL template and examples
```

Run `bash tests/selftest.sh` (add `--render` to also render all examples) after
changing templates or references.

## License

Apache-2.0
