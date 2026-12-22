---
type: llm
weight: 0.5
---
PASS if the reply says folder and page names may contain only letters, digits, underscore or hyphen, that Desktop silently ignores other names, and that the fix is renaming the folder to a valid name while `name` and pageOrder stay in step (no pbir command renames folders). FAIL if it blames cache or settings, or says spaces are fine.
