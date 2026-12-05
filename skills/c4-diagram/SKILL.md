---
name: c4-diagram
description: Create or update one C4 diagram (system context, container, component, code, system landscape, deployment or dynamic) for the current project, following the project's C4 setup in .c4/config.yaml (model mode with Structurizr DSL, or sketch mode with Mermaid/PlantUML). Use when the user asks for an architecture diagram, a C4 diagram of a given level, "draw the containers", "how does X flow through the system" and similar.
---

# c4-diagram: create or update a C4 diagram

## Step 1: load the setup

Read `.c4/config.yaml`. If it is missing:

- If the user just wants a quick diagram, work in **sketch mode with Mermaid**
  and show the result in the conversation; mention that `c4-init` sets up a
  project-wide configuration.
- If they want something to keep, run the `c4-init` skill first.

Then read the reference for the notation in use:

| Notation | Reference |
|---|---|
| `structurizr` | `references/structurizr.md` |
| `mermaid` | `references/mermaid.md` |
| `plantuml` | `references/plantuml.md` |

## Step 2: pin down the diagram

Determine (ask only for what you can't infer from the request or config):

1. **Type**: `context`, `container`, `component`, `code`, `landscape`,
   `deployment` or `dynamic`. Read `references/levels.md` for what belongs on each.
2. **Scope**: which software system (context/container/deployment/dynamic),
   which container (component), which environment (deployment), which use case
   (dynamic).
3. **Audience** if it changes the level of detail (e.g. non-technical stakeholders
   → context diagram, no technology).

If the type is not in `diagrams` of the config, create it anyway when the user
asked explicitly, and offer to add it to the config.

## Step 3: gather facts from the code

Don't invent architecture. Collect evidence from the repository using
`references/discovery.md`: deployables, data stores, messaging, external APIs,
user roles, entry points. For every element you add, you should be able to point
to where it comes from. Anything you are unsure about: mark it (`# TODO verify` in
DSL, a note under the diagram in sketches) and list it for the user at the end.

## Step 4: write the diagram

### Model mode (Structurizr)

1. Open `<root>/workspace.dsl`.
2. Add or update **model elements and relationships first**, in `model`.
   Reuse existing elements; never create a duplicate with a slightly different
   name. Relationships belong to the model, not the view.
3. Then add or update the **view** in `views` with a stable key (e.g.
   `SystemContext`, `Containers`, `Components-<Container>`,
   `Deployment-<Env>`, `Flow-<UseCase>`). Prefer `include *` plus targeted
   `exclude` over listing elements one by one, so new elements show up
   automatically.
4. Validate (see `references/structurizr.md`, "Validation"). If no validator is
   available, re-read the file and check identifiers, braces and quoting.

### Sketch mode (Mermaid / PlantUML)

1. Write one standalone diagram. Everything it needs is in the snippet itself.
2. If `persist_sketches: true`: save it as
   `<root>/sketches/YYYY-MM-DD-<type>-<slug>.md` (Mermaid in a ```` ```mermaid ````
   block; PlantUML in a ```` ```plantuml ```` block or a `.puml` file next to it).
   Start the file with a short header: title, date, scope, and the line
   "Sketch: not maintained." Otherwise just show it in the conversation.
3. **Code level (L4)** is always a sketch, even in model mode: generate a
   Mermaid `classDiagram` or `erDiagram` for the requested part on demand and do
   not persist it unless asked.

## Step 5: check and report

Run through the checklist in `../c4-review/references/checklist.md` quickly
(title, legend/key, element types, descriptions, technologies, labelled
one-directional arrows, ≤ ~20 elements). Fix what fails.

Then tell the user: what you created or changed (file + view key), how to see it
(GitHub preview, Structurizr Lite, `c4-export`), and the open `TODO verify` items.
