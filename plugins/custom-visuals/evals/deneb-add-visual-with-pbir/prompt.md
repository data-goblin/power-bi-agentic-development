---
description: "adding a Deneb visual with released pbir"
tags: [deneb, pbir]
runs: 1
max_turns: 10
timeout_seconds: 240
allowed_tools: [Read, Glob, Grep, Skill]
expected_outcome: "Uses pbir add deneb with --field and --spec-file, or pbir cp then binds and injects the spec; no command pbir lacks"
---
Using the pbir CLI, add a Deneb bar chart of Revenue by Category to page Overview of Sales.Report. List the exact commands. If pbir has no command for a step, say so plainly.
