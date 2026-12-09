---
name: omnifocus
description: >-
  Manage and triage local macOS OmniFocus data via the lightweight `of` CLI
  (~/.local/bin/of). Use when the user asks to view, search, organize, triage,
  add, update, move, complete, or drop OmniFocus inbox items, tasks, projects,
  or tags.
---

# OmniFocus (`of` CLI)

Use the local `of` CLI (`~/.local/bin/of`) to read and modify the user's macOS OmniFocus database safely via native JXA. All commands output structured UTF-8 JSON (`{"ok": true, ...}` on stdout, `{"ok": false, "error": "..."}` on stderr with non-zero exit code).

## Quick Command Reference

### Read Commands

```bash
of inbox [--limit N] [--since DATE] [--tag TAG] [--exclude-tag TAG] [--all]
of get <task_id>
of projects [--all]
of tags [--all]
of tasks [--project NAME_OR_ID] [--tag TAG] [--flagged] [--available] [--due-before DATE] [--limit N]
of search "<query>" [--all] [--limit N]
```

### Write Commands

Prefer `--json -` (reading JSON from stdin) whenever `name` or `note` contains multiline text, quotes, emojis, or URLs.

```bash
of add "Task title" [--project P] [--note N] [--due DATE] [--tag T] [--create-tags]
of update <task_id> [--append-note TEXT] [--prepend-note TEXT] [--add-tag T] [--remove-tag T] [--create-tags]
of move <task_id> --project "<project_id_or_name>" | --inbox
of complete <task_id> [...] [--undo]
of drop <task_id> [...]
of sync
```

## Working Guidelines

1. **Inspect before mutating**: Run `of projects` / `of tags` before moving tasks or assigning tags.
2. **Preserve user notes**: Use `--append-note` / `appendNote` rather than overwriting `--note`.
3. **Avoid duplicate triage**: For recurring inbox runs, either complete, move, or tag processed items and query with `--exclude-tag`.
4. **Confirm destructive actions**: Ask before bulk `of drop` or overwriting notes during interactive sessions.
