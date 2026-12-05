# Structurizr DSL (model mode)

Docs: https://docs.structurizr.com/dsl · Language reference:
https://docs.structurizr.com/dsl/language

## Principles

- **Model once, view many times.** Elements and relationships live in `model`;
  views only select (`include`/`exclude`) what to show.
- Use `!identifiers hierarchical` (already in the template): nested elements are
  referenced as `system.container.component`.
- Identifiers: short, lowercase, stable (`shop`, `shop.api`, `shop.api.orders`).
  Renaming a display name is cheap; renaming an identifier touches every reference.
- View keys are stable and descriptive (`SystemContext`, `Containers`,
  `Components-Api`, `Deployment-Production`, `Flow-Checkout`); exports and links
  depend on them.

## Elements

```
model {
    customer = person "Customer" "Buys products online."

    shop = softwareSystem "Online Shop" "Lets customers browse and buy products." {
        web = container "Web Shop" "Product catalogue and checkout UI." "React SPA" {
            tags "Browser"
        }
        api = container "Shop API" "Catalogue, cart and order logic." "Kotlin, Spring Boot" {
            orders = component "Order Service" "Creates and tracks orders." "Spring Service"
            payments = component "Payment Adapter" "Talks to the payment provider." "Spring Bean"
        }
        db = container "Shop Database" "Products, carts, orders." "PostgreSQL 16" {
            tags "Database"
        }
        events = container "Order Events" "Order lifecycle events." "Kafka topic" {
            tags "Queue"
        }
    }

    psp = softwareSystem "Payment Provider" "Processes card payments." {
        tags "External"
    }
}
```

Element syntax: `person "Name" "Description" ["Tags"]`,
`softwareSystem "Name" "Description" ["Tags"]`,
`container "Name" "Description" "Technology" ["Tags"]`,
`component "Name" "Description" "Technology" ["Tags"]`.

Tags used by the template styles: `Database` (cylinder), `Queue` (pipe),
`External` (grey). Add more tags + styles as needed (e.g. `Browser`, `Mobile`).

## Relationships

```
customer -> shop.web "Browses and orders products using" "HTTPS"
shop.web -> shop.api "Calls" "HTTPS/JSON"
shop.api -> shop.db "Reads from and writes to" "SQL/TCP"
shop.api.payments -> psp "Charges cards using" "HTTPS/REST"
shop.api -> shop.events "Publishes order events to" "Kafka"
```

- Syntax: `source -> destination "Description" "Technology" ["Tags"]`.
- Define relationships at the **lowest level you know** (component or container).
  Structurizr derives the implied higher-level relationships
  (e.g. `customer -> shop`) automatically for context/container views, so don't
  also add them manually unless the element has no lower-level detail.
- Avoid duplicate relationships between the same pair with the same meaning.

## Views

```
views {
    systemContext shop "SystemContext" "System context of the Online Shop." {
        include *
        autolayout lr
    }
    container shop "Containers" "Containers of the Online Shop." {
        include *
        autolayout lr
    }
    component shop.api "Components-Api" "Components of the Shop API." {
        include *
        autolayout lr
    }
    systemLandscape "Landscape" "All systems." {
        include *
        autolayout lr
    }
    deployment shop production "Deployment-Production" "Production deployment." {
        include *
        autolayout lr
    }
    dynamic shop "Flow-Checkout" "Customer places an order." {
        customer -> shop.web "Submits order using"
        shop.web -> shop.api "Sends order to"
        shop.api -> shop.db "Stores order in"
        shop.api -> shop.events "Publishes OrderPlaced to"
        autolayout lr
    }
}
```

- `include *` on a context/container/component view = the scope plus everything
  directly connected to it. Narrow with `exclude <id>` or `exclude "element.tag==X"`.
- `autolayout lr|tb [rankSep] [nodeSep]` gives a deterministic layout; remove it
  only if someone lays out the diagram manually in Structurizr Lite.
- **Dynamic views:** each step must correspond to a relationship that exists in
  the model (between the same elements, or their parents); the description
  in the step may differ. Steps are numbered in the order written. Use
  `{ ... }` blocks for parallel sequences only when needed.
- **Deployment views:** scope is a software system (or `*`) plus the
  deployment environment identifier.

## Deployment model

```
production = deploymentEnvironment "Production" {
    deploymentNode "AWS" "" "Amazon Web Services" {
        tags "Amazon Web Services - Cloud"
        region = deploymentNode "eu-central-1" {
            deploymentNode "EKS cluster" "" "Kubernetes 1.30" {
                deploymentNode "shop-api pod" "" "Docker" "" 3 {
                    containerInstance shop.api
                }
            }
            deploymentNode "RDS" "" "Amazon RDS for PostgreSQL" {
                containerInstance shop.db
            }
            lb = infrastructureNode "Load Balancer" "" "AWS ALB"
        }
    }
    deploymentNode "Customer's computer" "" "Windows, macOS, Linux" {
        deploymentNode "Web browser" "" "Chrome, Firefox, Safari" {
            containerInstance shop.web
        }
    }
}
```

`deploymentNode "Name" "Description" "Technology" "Tags" instances`. Container
instances inherit relationships from the model, so don't redefine them.

## Larger workspaces

When `workspace.dsl` grows beyond ~300 lines, split with `!include`:

```
model {
    !include model/people.dsl
    !include model/shop.dsl
    !include model/external.dsl
    !include model/relationships.dsl
    !include model/deployment.dsl
}
views {
    !include views.dsl
}
```

Paths are relative to the including file. Keep a single `workspace.dsl` entry point.

## Validation

Run the validator that ships with the `c4-export` skill (it uses the Structurizr
CLI, Docker or a local Java + Maven fallback, whichever is available):

```bash
bash <c4-export skill dir>/scripts/c4-structurizr.sh validate <root>/workspace.dsl
```

If nothing is available, check by hand: every identifier is defined before use,
braces balance, every string with spaces is quoted, view keys are unique, and
dynamic-view steps match model relationships.

## Viewing

```bash
docker run -it --rm -p 8080:8080 -v "$PWD/<root>:/usr/local/structurizr" structurizr/lite
```

Open http://localhost:8080. Structurizr Lite writes `workspace.json` and
`.structurizr/` next to the DSL (layout info); both are in `.gitignore` unless the
team wants to keep manual layouts, in which case commit `workspace.json`.
