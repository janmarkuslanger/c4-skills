# Mermaid C4 (sketch mode)

Docs: https://mermaid.js.org/syntax/c4.html. Renders in GitHub, GitLab, Azure
DevOps, Obsidian, VS Code/JetBrains Markdown preview.

Mermaid's C4 support follows C4-PlantUML naming. Layout is automatic and limited:
keep diagrams small (≤ ~15 elements) and declare elements in the order you want
them laid out (left → right, top → bottom). Tune with
`UpdateLayoutConfig($c4ShapeInRow="3", $c4BoundaryInRow="1")`.

## Elements

| Macro | Use |
|---|---|
| `Person(id, "Label", "Description")` / `Person_Ext` | people/roles |
| `System(id, "Label", "Description")` / `System_Ext` / `SystemDb` / `SystemQueue` | software systems |
| `Container(id, "Label", "Technology", "Description")` / `ContainerDb` / `ContainerQueue` / `Container_Ext` | containers |
| `Component(id, "Label", "Technology", "Description")` / `ComponentDb` / `ComponentQueue` | components |
| `Enterprise_Boundary(id, "Label") { … }` / `System_Boundary` / `Container_Boundary` | boundaries |
| `Deployment_Node(id, "Label", "Type", "Description") { … }` / `Node` | deployment nodes |
| `Rel(from, to, "Label", "Technology")` / `BiRel` / `Rel_U` `Rel_D` `Rel_L` `Rel_R` | relationships |

Avoid `BiRel`: C4 relationships are one-directional with an explicit intent.

## System Context

```mermaid
C4Context
  title System Context diagram for Online Shop

  Person(customer, "Customer", "Buys products online.")
  System(shop, "Online Shop", "Lets customers browse and buy products.")
  System_Ext(psp, "Payment Provider", "Processes card payments.")
  System_Ext(mail, "E-Mail Service", "Sends transactional e-mails.")

  Rel(customer, shop, "Browses and orders products using")
  Rel(shop, psp, "Charges cards using")
  Rel(shop, mail, "Sends order confirmations using")
```

## Container

```mermaid
C4Container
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
```

## Component

```mermaid
C4Component
  title Component diagram for Shop API

  Container(web, "Web Shop", "React SPA", "Catalogue and checkout UI.")
  ContainerDb(db, "Shop Database", "PostgreSQL 16", "Products, carts, orders.")
  System_Ext(psp, "Payment Provider", "Processes card payments.")

  Container_Boundary(api, "Shop API") {
    Component(orderCtrl, "Order Controller", "Spring MVC", "REST endpoints for orders.")
    Component(orderSvc, "Order Service", "Spring Service", "Creates and tracks orders.")
    Component(payAdapter, "Payment Adapter", "Spring Bean", "Talks to the payment provider.")
    Component(orderRepo, "Order Repository", "Spring Data JPA", "Persists orders.")
  }

  Rel(web, orderCtrl, "Places orders using", "HTTPS/JSON")
  Rel(orderCtrl, orderSvc, "Uses")
  Rel(orderSvc, payAdapter, "Charges payment using")
  Rel(orderSvc, orderRepo, "Stores orders using")
  Rel(orderRepo, db, "Reads from and writes to", "SQL/TCP")
  Rel(payAdapter, psp, "Charges cards using", "HTTPS/REST")
```

## Dynamic

Steps are numbered in the order written.

```mermaid
C4Dynamic
  title Dynamic diagram: customer places an order

  Person(customer, "Customer")
  Container(web, "Web Shop", "React SPA")
  Container(api, "Shop API", "Spring Boot")
  ContainerDb(db, "Shop Database", "PostgreSQL")

  Rel(customer, web, "Submits order")
  Rel(web, api, "POST /orders", "HTTPS/JSON")
  Rel(api, db, "INSERT order", "SQL")
```

## Deployment

```mermaid
C4Deployment
  title Deployment diagram for Online Shop (Production)

  Deployment_Node(aws, "AWS", "eu-central-1") {
    Deployment_Node(eks, "EKS cluster", "Kubernetes 1.30") {
      Container(api, "Shop API", "Spring Boot", "3 replicas")
    }
    Deployment_Node(rds, "RDS", "Amazon RDS for PostgreSQL") {
      ContainerDb(db, "Shop Database", "PostgreSQL 16")
    }
  }

  Rel(api, db, "Reads from and writes to", "SQL/TCP")
```

## Code level (L4, on demand)

Use a plain `classDiagram` or `erDiagram` for the specific component, generated
from the current code. Don't persist unless asked.

## Pitfalls

- Mermaid C4 has no automatic legend: add a short "Key" line under the diagram
  in the Markdown file if colours/shapes need explaining.
- Labels containing `"` or `,` inside quotes are fine; parentheses in IDs are not.
  Use simple alphanumeric IDs.
- Every `Rel` target must be declared; undeclared IDs fail silently or break
  rendering.
- Validate by rendering: `npx -y @mermaid-js/mermaid-cli -i file.md -o /tmp/out.md`
  (see `c4-export`).
