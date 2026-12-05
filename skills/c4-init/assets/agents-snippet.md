## Architecture diagrams (C4)

This project documents its architecture with the C4 model. Setup: `.c4/config.yaml`.

- Mode: **{{MODE}}** · Notation: **{{NOTATION}}** · Location: `{{ROOT}}/`
- Use the `c4-*` skills: `c4-diagram` (create a diagram), `c4-sync` (update after
  architecture changes), `c4-review` (quality check), `c4-export` (render images).
<!-- MODE:model -->
- `{{ROOT}}/workspace.dsl` is the single source of truth. Define each element once
  in `model` and reference it from views; never draw an element only in a view.
- When a change adds, removes or renames a container (service, app, database,
  queue), an external system dependency, or a user role, update `workspace.dsl`
  in the same change (or run `c4-sync`).
<!-- /MODE:model -->
<!-- MODE:sketch -->
- Diagrams are throwaway sketches: don't update old sketches, draw new ones.
<!-- /MODE:sketch -->
