# C4-PlantUML (sketch mode)

Docs: https://github.com/plantuml-stdlib/C4-PlantUML. Included in the PlantUML
standard library, so `!include <C4/...>` works offline.

Same macro names as Mermaid C4 (`Person`, `System_Ext`, `Container`,
`ContainerDb`, `Component`, `Rel`, `System_Boundary`, …). Extras: a real legend
(`SHOW_LEGEND()`), layout hints (`Lay_R(a, b)`, `Rel_R`, `LAYOUT_LEFT_RIGHT()`),
sprites/icons and tags (`AddElementTag`).

Save as a `.puml` file (preferred for rendering) and/or in a ```` ```plantuml ````
block in Markdown (renders on GitLab; GitHub needs an exported image).

## Includes per diagram type

| Type | Include |
|---|---|
| System Context / Landscape | `!include <C4/C4_Context>` |
| Container | `!include <C4/C4_Container>` |
| Component | `!include <C4/C4_Component>` |
| Dynamic | `!include <C4/C4_Dynamic>` |
| Deployment | `!include <C4/C4_Deployment>` |

## System Context

```plantuml
@startuml
!include <C4/C4_Context>
LAYOUT_LEFT_RIGHT()

title System Context diagram for Online Shop

Person(customer, "Customer", "Buys products online.")
System(shop, "Online Shop", "Lets customers browse and buy products.")
System_Ext(psp, "Payment Provider", "Processes card payments.")

Rel(customer, shop, "Browses and orders products using")
Rel(shop, psp, "Charges cards using")

SHOW_LEGEND()
@enduml
```

## Container

```plantuml
@startuml
!include <C4/C4_Container>
LAYOUT_LEFT_RIGHT()

title Container diagram for Online Shop

Person(customer, "Customer", "Buys products online.")

System_Boundary(shop, "Online Shop") {
  Container(web, "Web Shop", "React SPA", "Catalogue and checkout UI.")
  Container(api, "Shop API", "Kotlin, Spring Boot", "Catalogue, cart and order logic.")
  ContainerDb(db, "Shop Database", "PostgreSQL 16", "Products, carts, orders.")
  ContainerQueue(events, "Order Events", "Kafka", "Order lifecycle events.")
}

System_Ext(psp, "Payment Provider", "Processes card payments.")

Rel(customer, web, "Uses", "HTTPS")
Rel(web, api, "Calls", "HTTPS/JSON")
Rel(api, db, "Reads from and writes to", "SQL/TCP")
Rel(api, events, "Publishes order events to", "Kafka")
Rel(api, psp, "Charges cards using", "HTTPS/REST")

SHOW_LEGEND()
@enduml
```

## Component, Dynamic, Deployment

- Component: `!include <C4/C4_Component>`, wrap components in
  `Container_Boundary(id, "Container name") { ... }`.
- Dynamic: `!include <C4/C4_Dynamic>`; `Rel` statements are numbered
  automatically in order (or use `RelIndex(1, a, b, "label")`).
- Deployment: `!include <C4/C4_Deployment>`;
  `Deployment_Node(id, "Label", "Type", "Description") { Container(...) }`,
  `Node(...)` for infrastructure.

## Validation

Render it: `plantuml -tsvg file.puml` (or `java -jar plantuml.jar`). Without
Graphviz installed, add `!pragma layout smetana` after `@startuml`. See `c4-export`.
