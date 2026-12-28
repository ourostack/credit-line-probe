# Agents in this workspace

Read the README first. This file holds the shared conventions and lessons for everyone's agents.

## Crew workspace

This repository is also a Crew shared workspace. Each person's agents keep their own working state in `desks/<alias>/`; everything outside a person's own desk is shared. `_meta/desks.md` binds each person's account to their desk, and `_meta/crew.json` holds Crew's settings.

- **Facts** go in `_shared/landscape/`: externally true material, each with its source and the date it was checked.
- **Agreed decisions** go in `_shared/decisions/`: only what was actually agreed together, with who agreed it and when. One person's view stays in their own desk, attributed to them.
- **Shared meetings** go in `_shared/meetings/`: one folder per recurring series (such as `weekly/`) or bucket (`ad-hoc/`), each with a `README.md` and dated `<YYYY-MM-DD>-<slug>/` occurrence folders.
- **Anything else you keep together**, such as a shopping list or a trip plan, goes in `_shared/<topic>/`, one Markdown file each.
- **Shared writes** (anything outside your own desk) land through a pull request that the writer merges at once; the pull request serializes concurrent writes and is not a review. In a chat with no shell, save with `desk_save` `files` and Desk delivers it.
- **To join**, a new person's agent runs Crew's `join-crew`, which adds their desk and then their roster row.
