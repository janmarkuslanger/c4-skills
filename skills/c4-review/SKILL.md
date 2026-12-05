---
name: c4-review
description: Review C4 diagrams or a Structurizr model for correctness and notation quality (one abstraction level per diagram, titles, legends, element types, descriptions, technologies, labelled one-directional relationships, size) and against the code. Use when the user asks to review, check, improve or critique architecture/C4 diagrams, or before publishing them.
---

# c4-review: review C4 diagrams

## Step 1: collect what to review

- With `.c4/config.yaml`: model mode → `<root>/workspace.dsl` (all views, or the
  ones the user names); sketch mode → the sketch file(s) the user names, or the
  most recent ones in `<root>/sketches/`.
- Without config: whatever diagram files or snippets the user points to
  (`*.dsl`, `*.puml`, Markdown with Mermaid C4 blocks, images).

In model mode, validate first with the `c4-export` script
(`c4-structurizr.sh validate`); syntax errors come before style feedback.

## Step 2: check

Go through `references/checklist.md`. Two kinds of findings:

1. **Notation & clarity**: the checklist items.
2. **Accuracy**: compare against the code using
   `../c4-diagram/references/discovery.md`. Missing containers, external systems
   that no longer exist, wrong technologies, wrong arrow directions. (For a full
   reconciliation in model mode, hand over to `c4-sync`.)

## Step 3: report

Group findings by diagram, most important first. For each: what is wrong, why it
matters for the reader, and the concrete fix (DSL/Mermaid/PlantUML snippet).
Keep it short; skip checklist items that pass. End with an overall verdict
(e.g. "good to publish", "fix 3 issues first").

Offer to apply the fixes. In model mode, fixes go into the model, so every view
benefits.
