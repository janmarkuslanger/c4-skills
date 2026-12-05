---
name: c4-sync
description: Bring the C4 model (Structurizr workspace.dsl) back in line with the code. Detects added, removed or renamed containers, external systems, user roles, relationships and deployment changes, proposes the changes and updates the model and views after confirmation. Use after architecture-relevant changes, before a release, in reviews ("are the diagrams still correct?"), or when the user says "sync/update the C4 model".
---

# c4-sync: keep the C4 model in sync with the code

Only meaningful in **model mode**. Read `.c4/config.yaml` first:

- No config → suggest `c4-init`.
- `mode: sketch` → explain that sketches are deliberately not maintained; offer
  to draw a fresh sketch with `c4-diagram` instead, and stop.

## Step 1: decide the scope

- Default: the whole system as listed in the config's `diagrams`.
- If the user points at a change (a branch, PR, commit range), focus on it:
  `git diff --stat <base>...HEAD` and the changed files tell you which parts of
  the model might be affected. Still read the model fully before editing.

## Step 2: build the "as-is" picture from the code

Use `../c4-diagram/references/discovery.md`. Produce a short inventory with
evidence (file paths):

- people/roles, external systems,
- containers (with technology), data stores, queues,
- relationships (who calls whom, with protocol),
- components for each container in `components_for`,
- deployment nodes per environment in `environments`.

## Step 3: compare with the model

Read `<root>/workspace.dsl` (and its `!include` files). Classify differences:

| Kind | Example |
|---|---|
| **Missing in model** | new `notification-service` in docker-compose and Helm |
| **Stale in model** | container `legacy-importer` no longer in the code or deployments |
| **Changed** | technology PostgreSQL 13 → 16; REST call replaced by Kafka event |
| **Renamed** | same responsibility, new name (keep the identifier, change the name) |
| **Unverifiable** | external system mentioned in the model, no trace in this repo (may be called from another repo or via config) |

Don't treat "no evidence in this repo" as "remove": the system may be defined
by other repos or infrastructure. Mark those as unverifiable and ask.

## Step 4: propose, then apply

Present the differences as a compact list grouped by kind, each with evidence
and the concrete DSL change. Ask for confirmation (all, a subset, or none).

When applying:

1. Edit the `model` first, then the views (new component views for new entries
   in `components_for`, new deployment views for new environments, dynamic
   views that reference removed relationships).
2. Keep identifiers stable; change names/descriptions in place.
3. Validate with the `c4-export` skill's script:
   `bash <c4-export skill dir>/scripts/c4-structurizr.sh validate <root>/workspace.dsl`.
4. Update `<root>/README.md` if the list of diagrams changed.

## Step 5: report

Summarise what changed in the model (added / removed / changed), what is still
unverified, and suggest a commit message such as
`docs(architecture): sync C4 model with notification service`.

## Making it a habit (suggest once, don't impose)

- Run `c4-sync` as part of PR reviews that touch deployment files
  (`docker-compose*.yml`, `helm/`, `k8s/`, `terraform/`, `Dockerfile`).
- Add a CI step that validates `workspace.dsl` (see `c4-export`) so broken
  models are caught early.
