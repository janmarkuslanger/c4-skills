# C4 diagram types: what goes where

Source: the C4 model by Simon Brown (https://c4model.com). One rule above all:
**each diagram shows one level of abstraction for one scope**. Don't mix levels.

## Core levels

### L1 System Context (`context`)

- **Question:** What is the system, who uses it, and what does it depend on?
- **Scope:** one software system.
- **Shows:** the system in scope (one box), people/roles, external software
  systems it interacts with.
- **Leaves out:** containers, technologies, protocols, infrastructure.
- **Audience:** everyone, including non-technical people.
- **Recommended:** yes, for every system.

### L2 Container (`container`)

- **Question:** What are the runnable/deployable parts, and how do they talk?
- **Scope:** one software system.
- **Shows:** containers inside the system boundary (web/mobile apps, backend
  services, serverless functions, databases, queues/topics, blob stores, file
  systems), plus the people and external systems they connect to.
- **Each container has:** name, technology ("Spring Boot", "PostgreSQL 16",
  "React SPA"), one-sentence responsibility.
- **Arrows:** intent + technology/protocol ("Reads from and writes to", "SQL/TCP").
- **Leaves out:** deployment details (nodes, replicas, clusters), internal classes.
- **Note:** a "container" is a runtime boundary, not a Docker container. A shared
  library is *not* a container.
- **Recommended:** yes, for every system with more than one runnable unit.

### L3 Component (`component`)

- **Question:** What are the main building blocks inside this one container?
- **Scope:** one container.
- **Shows:** components (groupings of related functionality behind an interface,
  e.g. controllers, services, repositories, modules, bounded contexts), plus the
  containers/people/external systems directly connected to them.
- **Recommended:** only for containers that are complex or critical. Name them in
  `components_for`.

### L4 Code (`code`)

- **Question:** How is one component implemented?
- **Shows:** classes, interfaces, tables (UML class diagram / ER diagram).
- **Recommended:** don't maintain. Generate on demand from the code for a
  specific discussion; it is outdated as soon as the code changes.

## Supplementary diagrams

### System Landscape (`landscape`)

- All software systems and people of an organisation/domain, without a single
  system in scope. Useful once you document more than one system.

### Deployment (`deployment`)

- **Question:** Where and how do the containers run in environment X?
- **Scope:** one software system, one environment (production, staging, …).
- **Shows:** deployment nodes (cloud account/region, cluster, VM, managed service,
  browser, mobile device) nested as they are, container instances inside them,
  infrastructure nodes (load balancers, DNS, firewalls) where relevant.
- **Sources:** Terraform/Pulumi/CDK, Helm/Kubernetes manifests, docker-compose,
  CI/CD deploy steps.

### Dynamic (`dynamic`)

- **Question:** What happens at runtime for use case X?
- **Scope:** one use case or feature, at container (or component) level.
- **Shows:** the elements involved and **numbered** interactions in order.
- Keep it to one flow; for many steps prefer a sequence diagram style.

## Size and layout guidelines

- Aim for **≤ 20 elements** per diagram. More → split by scope or go up a level.
- Every diagram has a **title** stating type and scope, e.g.
  "Container diagram for Online Shop".
- Every diagram has a **key/legend** (shapes, colours, line styles).
- Prefer left-to-right flow: users on the left, the system in the middle,
  external systems/data stores on the right.
