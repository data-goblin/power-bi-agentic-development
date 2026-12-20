---
name: creating-good-dashboards
description: Reply to Claude Dashboard comments, apply a requested revision or restyle a dashboard to match the user’s existing visual system.
---

# Creating good dashboards

## Comment rules

- **Never resolve a comment yourself**, even after making the change it asked for. Reply and leave the thread open for its author. A `PreToolUse` hook in this plugin asks the user to confirm any `ArtifactComments` resolve call
- **Reply in a few short bullets**: what changed, where, and anything you could not do. No preamble, no restating the request, no sign-off
- **Ask in the thread** when a comment is ambiguous instead of guessing and rewriting the dashboard
- **One change per comment**: do what it asks, and propose other improvements in the reply rather than slipping them in

## Restyling

- Match the user's existing colours, fonts and chart components unless they request a change. Use one token set for light and dark modes.
- Mark partial periods, missing targets and dashboard-only calculations. See `querying-fabric` for measure selection.
- Check the [dashboard style guide](../../wiki/dashboard-visual-style.md) for layout and chart decisions.
