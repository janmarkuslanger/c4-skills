---
name: c4-init
description: Set up C4 architecture diagrams in the current project. Asks whether diagrams should be throwaway sketches or a maintained DSL model, which C4 levels to create, and where they live; then writes the config, folder structure, starter files and agent instructions. Use when the user says "initialize C4", "set up architecture diagrams", "c4 init" or starts C4 work in a project that has no .c4/config.yaml yet.
---

# c4-init: set up C4 diagrams in a project

Goal: every project ends up with the same, predictable C4 setup that the other
`c4-*` skills (`c4-diagram`, `c4-sync`, `c4-review`, `c4-export`) can rely on.
The single source of truth for the setup is `.c4/config.yaml` at the repository root.

## Step 0: check for an existing setup

Look for `.c4/config.yaml`. If it exists, show the user its current values and ask
whether to keep it, change individual settings, or start over. Never overwrite
existing diagrams or a `workspace.dsl` without explicit confirmation.

## Step 1: learn about the project (before asking)

Spend a minute understanding the repository so you can propose good defaults:

- Name and purpose of the system (README, package manifests, repo name).
- Is there already architecture documentation (`docs/`, `architecture/`, `*.dsl`,
  `*.puml`, Mermaid blocks with `C4Context`, ADRs)? Reuse its location.
- Rough shape: monolith vs. several deployables (Dockerfiles, docker-compose,
  Kubernetes/Helm, Terraform, multiple apps in a monorepo).

See `../c4-diagram/references/discovery.md` for where to look.

## Step 2: ask the user

Ask with the structured question tool if you have one (e.g. `AskUserQuestion`),
otherwise as a short numbered list. Put the recommended option first. Use your
findings from step 1 to pre-fill defaults, and say why you recommend them.

**Question 1: Mode** (single choice)

| Option | What it means | Recommend when |
|---|---|---|
| **Model (DSL)** | One Structurizr DSL workspace (`workspace.dsl`) holds the model: people, systems, containers, components and relationships are defined *once*; every diagram is a *view* on that model. Diagrams stay consistent and are kept up to date with `c4-sync`. | Long-lived system, several contributors, documentation that should stay correct. |
| **Sketch (throwaway)** | Each diagram is a standalone Mermaid (or PlantUML) snippet. Fast, renders directly on GitHub/GitLab, but nothing is shared between diagrams and nothing is kept in sync. | Discussions, onboarding a single question, spikes, PR descriptions, early design. |

**Question 2: Notation** (only ask in sketch mode)

- **Mermaid** (recommended): renders natively in GitHub, GitLab, many wikis and IDEs.
- **PlantUML + C4-PlantUML**: more layout control and a proper legend, needs a renderer.

In model mode the notation is `structurizr`; do not ask.

**Question 3: Core diagram levels** (multi-select)

- **System Context (L1)** (recommended, always useful): the system, its users and the external systems it talks to.
- **Container (L2)** (recommended): the deployable/runnable units (apps, services, databases, queues) inside the system.
- **Component (L3)**: the building blocks inside *one* container. Only worth it for complex containers; ask which ones.
- **Code (L4)**: classes/tables. Not recommended to maintain; generate on demand from the code when needed.

**Question 4: Supplementary diagrams** (multi-select, may be empty)

- **Deployment**: how containers map to infrastructure (cloud, clusters, nodes) per environment.
- **Dynamic**: the runtime flow of one important use case (numbered interactions).
- **System Landscape**: all systems of the organisation/domain, for multi-system contexts.

**Question 5: Location** (only if step 1 found no obvious place)

Default `docs/architecture`. Confirm the system name and a one-sentence description
you derived in step 1 at the same time.

If Component (L3) was chosen and the containers are already known, ask which
containers get a component diagram; otherwise leave `components_for` empty.

## Step 3: write the setup

The templates in `assets/` use `{{PLACEHOLDER}}` values and
`<!-- MODE:model -->…<!-- /MODE:model -->` / `<!-- MODE:sketch -->…` blocks.
Fill every placeholder, keep only the block for the chosen mode and remove the
marker comments. In `workspace.dsl`, `# VIEW:<type>` comments mark the views:
keep (and uncomment) those for the chosen diagrams, delete the rest.

1. Create `.c4/config.yaml` from `assets/config.yaml`, filling in the answers.
2. Create the folder `<root>` (default `docs/architecture`) and inside it:
   - `README.md` from `assets/architecture-readme.md` (fill in placeholders, keep
     only the sections for the chosen mode).
   - **Model mode:** `workspace.dsl` from `assets/workspace.dsl`. Fill in the system
     name and description, and add the people, external systems and containers you
     already found in step 1 if you are confident about them (mark anything
     uncertain with a `# TODO verify` comment). Keep only the views for the chosen
     diagram levels.
   - **Sketch mode:** an empty `sketches/` folder with a `.gitkeep` (only if
     `persist_sketches: true`).
3. Add the agent instructions from `assets/agents-snippet.md` to the project's
   agent instruction file so future sessions follow the setup:
   - `CLAUDE.md` if it exists, else `AGENTS.md` if it exists, else create `CLAUDE.md`.
   - Append the section; if a section `## Architecture diagrams (C4)` already
     exists, replace it instead of adding a second one.
4. Model mode only: add `<root>/.structurizr/` and `<root>/workspace.json` to
   `.gitignore` (Structurizr Lite writes these locally).

## Step 4: first diagrams (optional)

Ask whether to create the chosen diagrams now. If yes, follow the `c4-diagram`
skill for each chosen level, starting with System Context, then Container.

## Step 5: summarise

Tell the user, briefly:

- what was created (files and folders),
- how to view the diagrams (model mode: Structurizr Lite or `c4-export`; sketch
  mode: open the Markdown file on GitHub/GitLab or in an IDE preview),
- which skills to use next: `c4-diagram` (new diagram), `c4-sync` (update after
  code changes, model mode), `c4-review` (quality check), `c4-export` (SVG/PNG).
