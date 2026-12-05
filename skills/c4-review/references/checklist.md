# C4 diagram review checklist

Based on the C4 model's notation guidance (https://c4model.com) and the
"diagram review checklist" idea. Treat items as strong defaults, not laws.

## Whole diagram

- [ ] **Title** states the diagram type and scope ("Container diagram for Online Shop").
- [ ] **One level of abstraction**: no components on a container diagram, no
      deployment nodes on a container diagram, no classes on a component diagram.
- [ ] **One scope**: one software system (context/container), one container
      (component), one environment (deployment), one use case (dynamic).
- [ ] **Key/legend** explains shapes, colours, borders and line styles
      (Structurizr and C4-PlantUML generate one; Mermaid needs a note).
- [ ] **Size**: roughly ≤ 20 elements; otherwise split or move up a level.
- [ ] **Understandable on its own**: no unexplained acronyms or jargon; a new
      team member could read it without a walkthrough.
- [ ] Layout reads in one direction (typically left → right), few crossing lines.

## Elements

- [ ] Every element has a **name**, an explicit **type** (Person, Software System,
      Container, Component) and a short **description** of its responsibility.
- [ ] Containers and components state their **technology**
      ("Spring Boot", "PostgreSQL 16", "React SPA").
- [ ] External systems/people are **visually distinct** (e.g. grey, `_Ext`,
      `External` tag) from what the team owns.
- [ ] Data stores and queues use the right shape (cylinder/pipe) or type
      (`ContainerDb`, `ContainerQueue`, tag `Database`/`Queue`).
- [ ] "Containers" are runtime/deployment units, not libraries, folders or
      Docker sidecars used only in local development.
- [ ] Names are consistent across diagrams (same element = same name everywhere).

## Relationships

- [ ] Every arrow is **one-directional** and **labelled with intent**
      ("Sends order confirmation e-mails using"), not just "uses"/"calls" when
      more specific wording helps.
- [ ] From container level down, arrows state the **technology/protocol**
      ("HTTPS/JSON", "gRPC", "SQL/TCP", "Kafka").
- [ ] Arrow direction = who initiates the interaction / dependency direction.
- [ ] Async messaging is drawn consistently (via a queue/topic element or
      "via topic X" labels, not mixed).
- [ ] No orphan elements (every element has at least one relationship, unless it
      is the only element in scope).

## Model mode (Structurizr) specifics

- [ ] Elements are defined once in `model`; views only include/exclude.
- [ ] Relationships are defined at the lowest known level (component or
      container); implied higher-level relationships are not duplicated by hand.
- [ ] View keys are stable and descriptive; every view has a description.
- [ ] `include *` + targeted `exclude` rather than long element lists.
- [ ] Dynamic views reference existing model relationships.
- [ ] Workspace validates without errors.

## Sketch mode specifics

- [ ] File header has title, date, scope and "Sketch: not maintained".
- [ ] Every `Rel` target is declared; IDs are simple alphanumerics.
- [ ] The sketch renders (GitHub preview or `c4-render.sh`).
