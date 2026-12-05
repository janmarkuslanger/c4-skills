/*
 * C4 model for {{SYSTEM_NAME}}.
 *
 * This file is the single source of truth: define every element and relationship
 * once in `model`, and derive diagrams as `views`. Managed with the c4-* skills
 * (see .c4/config.yaml). View it with Structurizr Lite or export it with c4-export.
 */
workspace "{{SYSTEM_NAME}}" "{{SYSTEM_DESCRIPTION}}" {

    !identifiers hierarchical

    model {
        # --- People ---------------------------------------------------------
        user = person "User" "TODO: who uses the system and why."

        # --- System in scope ------------------------------------------------
        {{SYSTEM_ID}} = softwareSystem "{{SYSTEM_NAME}}" "{{SYSTEM_DESCRIPTION}}" {
            # Containers: separately runnable/deployable units and data stores.
            # app = container "Web Application" "What it does." "Technology"
            # db  = container "Database" "What it stores." "PostgreSQL" {
            #     tags "Database"
            # }
        }

        # --- External systems -------------------------------------------------
        # email = softwareSystem "E-Mail Service" "Sends e-mails." {
        #     tags "External"
        # }

        # --- Relationships (one direction, with intent and technology) --------
        user -> {{SYSTEM_ID}} "Uses"
        # user -> {{SYSTEM_ID}}.app "Uses" "HTTPS"
        # {{SYSTEM_ID}}.app -> {{SYSTEM_ID}}.db "Reads from and writes to" "SQL/TCP"
        # {{SYSTEM_ID}}.app -> email "Sends e-mails using" "SMTP"

        # --- Deployment (only if deployment diagrams are enabled) -------------
        # production = deploymentEnvironment "Production" {
        #     deploymentNode "Cloud provider" {
        #         deploymentNode "Kubernetes cluster" {
        #             containerInstance {{SYSTEM_ID}}.app
        #         }
        #     }
        # }
    }

    views {
        # VIEW:context
        systemContext {{SYSTEM_ID}} "SystemContext" "System context of {{SYSTEM_NAME}}." {
            include *
            autolayout lr
        }

        # VIEW:container
        container {{SYSTEM_ID}} "Containers" "Containers of {{SYSTEM_NAME}}." {
            include *
            autolayout lr
        }

        # VIEW:component (one per container listed in components_for)
        # component {{SYSTEM_ID}}.app "Components-App" "Components of the web application." {
        #     include *
        #     autolayout lr
        # }

        # VIEW:landscape
        # systemLandscape "Landscape" "All systems and people." {
        #     include *
        #     autolayout lr
        # }

        # VIEW:deployment
        # deployment {{SYSTEM_ID}} production "Deployment-Production" "Production deployment." {
        #     include *
        #     autolayout lr
        # }

        # VIEW:dynamic
        # dynamic {{SYSTEM_ID}} "Flow-SignIn" "How a user signs in." {
        #     user -> {{SYSTEM_ID}}.app "Submits credentials to"
        #     autolayout lr
        # }

        styles {
            element "Element" {
                color #ffffff
            }
            element "Person" {
                shape person
                background #08427b
            }
            element "Software System" {
                background #1168bd
            }
            element "Container" {
                background #438dd5
            }
            element "Component" {
                background #85bbf0
                color #000000
            }
            element "Database" {
                shape cylinder
            }
            element "Queue" {
                shape pipe
            }
            element "External" {
                background #999999
            }
            relationship "Relationship" {
                dashed false
            }
        }
    }
}
