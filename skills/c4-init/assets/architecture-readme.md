# Architecture ({{SYSTEM_NAME}})

{{SYSTEM_DESCRIPTION}}

This folder holds the [C4 model](https://c4model.com) diagrams of the system.
Setup: `.c4/config.yaml` (mode: **{{MODE}}**, notation: **{{NOTATION}}**).

| Diagram | Question it answers | Where |
|---|---|---|
{{DIAGRAM_TABLE}}

<!-- MODE:model -->
## How this works (model mode)

`workspace.dsl` is the single source of truth. Every person, system, container and
relationship is defined there **once**; diagrams are *views* on that model.

- **Change the architecture?** Edit the model in `workspace.dsl` (or ask your agent
  to run `c4-sync`), never a rendered image.
- **View it locally:**
  ```bash
  docker run -it --rm -p 8080:8080 -v "$PWD/{{ROOT}}:/usr/local/structurizr" structurizr/lite
  ```
  then open http://localhost:8080.
- **Export images:** run the `c4-export` skill (SVG/PNG into `{{EXPORT_DIR}}`).
<!-- /MODE:model -->

<!-- MODE:sketch -->
## How this works (sketch mode)

Diagrams here are **sketches**: quick, standalone, and *not* maintained. Each file
records the date it was drawn; treat older sketches as historical. When the
architecture changes, draw a new sketch instead of patching an old one.

Sketches are written in {{NOTATION}} and render in GitHub/GitLab and most IDE
Markdown previews.
<!-- /MODE:sketch -->

## Notation

- **Person**: a human user or role.
- **Software system**: the highest level of abstraction; something that delivers
  value to its users. Grey = external system (not owned by us).
- **Container**: a separately runnable or deployable unit (app, service, database,
  queue, file store). *Not* a Docker container per se.
- **Component**: a grouping of related functionality behind a well-defined
  interface inside one container.
- **Arrows**: one direction, labelled with intent ("Sends orders to") and,
  from container level on, technology ("HTTPS/JSON").
