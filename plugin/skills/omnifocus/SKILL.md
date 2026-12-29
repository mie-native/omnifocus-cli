---
name: omnifocus
description: >-
  Manage local macOS OmniFocus data via the lightweight `of` CLI
  (~/.local/bin/of). Use when the user asks to view, search, organize, add,
  update, move, complete, or drop OmniFocus inbox items, tasks, projects, or
  tags. For full cross-system triage into Obsidian/Feishu, use `inbox-triage`.
---

# OmniFocus (`of` CLI)

Use the local `of` CLI (`~/.local/bin/of`) to read and modify the user's macOS OmniFocus database safely via in-process Omni Automation (`evaluateJavascript`). All commands output structured UTF-8 JSON (`{"ok": true, ...}` on stdout, `{"ok": false, "error": "..."}` on stderr with non-zero exit code).

## Quick Command Reference

### Read Commands

```bash
# List active (non-completed, non-dropped) inbox tasks
of inbox
of inbox --limit 20
of inbox --since 2026-12-01
of inbox --all

# Inspect a single task (includes subtasks)
of get <task_id>

# List active projects (or all including done/dropped/on-hold)
of projects
of projects --all

# List visible tags (or all including hidden; includes parentId and native location)
of tags
of tags --all
of tags --fields id,name,parent,location

# Query tasks across projects
of tasks --today --sort planned
of tasks --today --sort planned --fields id,name,plannedDate,dueDate,estimatedMinutes,blockedReason
of tasks --flagged
of tasks --project "<project_id_or_name>"
of tasks --tag "<tag_name>"
of tasks --due-before 2026-12-15 --available
of tasks --planned-before 2026-12-15 --sort planned
# Date fields default to local timezone ISO-8601; pass global --utc to keep UTC
of --utc tasks --today

# Case-insensitive search across task name and note
of search "<keyword>"
of search "<keyword>" --limit 20
```

### Write Commands

Prefer `--json -` (reading JSON from stdin) whenever `name` or `note` contains multiline text, quotes, emojis, or URLs (e.g., Xiaohongshu / Boss Zhipin / Feishu links).

```bash
# Add a task to Inbox (or to a specific project)
of add "Task title" --note "Notes" --due 2026-12-15 --tag "TagName"
of add --json - <<'EOF'
{
  "name": "Task title",
  "project": "Project name or ID",
  "note": "Multiline notes with quotes or URLs",
  "tags": ["AI", "Triage"],
  "createTags": true,
  "flagged": false
}
EOF

# Update a task (use --append-note to preserve existing user notes)
of update <task_id> --append-note "[Processed] Archived to Obsidian"
of update <task_id> --add-tag "AI-Dev" --create-tags
of update <task_id> --due clear
# Repeat (iCal RRULE); from completion by default, anchor on due date; 'clear' removes it
of update <task_id> --repeat "FREQ=DAILY;INTERVAL=2" --repeat-from completion --repeat-anchor due
of update <task_id> --repeat clear
of update <task_id> --json - <<'EOF'
{
  "appendNote": "[Processed] Obsidian: ...\nFeishu: ..."
}
EOF

# Create a new project (optionally inside a folder)
of project-add "Growth" --folder Life --singleton --note "..."

# Move a task to a project, under a parent task (subtask), or back to Inbox
of move <task_id> --project "<project_id_or_name>"
of move <task_id> --parent <parent_task_id>
of move <task_id> --inbox

# Manage tags: create, rename/visibility/location update, clear location, or re-parent
of tag-add "Gym" --parent "Hangzhou" --location-name "Hangzhou Gym" --lat 30.2741 --lng 120.1551 --radius 0.5 --trigger arriving
of tag-update "<tag_id_or_name>" --name "NewName" --radius 1.0 --trigger leaving
of tag-update "<tag_id_or_name>" --hidden   # or --active / --no-next-action / --allows-next-action
of tag-update "<tag_id_or_name>" --clear-location
of tag-update "<tag_id_or_name>" --json - <<'EOF'
{
  "location": {
    "name": "Office",
    "latitude": 30.2719,
    "longitude": 119.989,
    "radius": 0.5,
    "trigger": "arriving"
  }
}
EOF
of tag-move "<tag_id_or_name>" --parent "<parent_tag_id_or_name>"
of tag-move "<tag_id_or_name>" --top-level

# Mark tasks complete / incomplete / dropped
of complete <task_id> [<task_id_2> ...]
of complete <task_id> --undo
of drop <task_id> [<task_id_2> ...]

# Trigger OmniFocus cloud sync (use --wait 3 before `of inbox` to pull recent phone/iPad captures)
of sync
of sync --wait 3
```

## Working Guidelines

1. **Inspect before mutating**: Before moving tasks or assigning tags, run `of projects` / `of tags` to verify exact project/tag names or IDs.
2. **Always set `defer` for future items**: When creating or scheduling a task that shouldn't be acted on yet (e.g., future events or later-day items), set `--defer` (e.g., event morning `09:00`) so it stays hidden from Available views and reduces visual clutter.
2. **Preserve user notes**: When recording processing results (e.g., Obsidian note path, Feishu sheet link, or AI summary), use `--append-note` / `appendNote` rather than overwriting `--note`.
3. **No redundant completion tags**: Mark processed items complete via `of complete <task_id>` (or move them out of Inbox via `of move --project ...`). Do **not** add redundant completion/processed tags — completed status alone is sufficient.
4. **Invoke bare commands cleanly**: `~/.local/bin` is already on `PATH`. Always invoke bare single commands (`of sync --wait 3`, `of inbox`, etc.) without `~/.local/bin/` path prefixes, `export PATH=...`, or `&&` / `;` chaining so command-prefix permissions match reliably.
5. **Confirm destructive actions**: Ask the user before bulk `of drop` or deleting/replacing existing notes when running interactively.
6. **Automation permission grants**: When configuring a Scheduled Automation (`sidecar.json`), grant only the exact subcommand prefixes needed, such as `command(of inbox)`, `command(of projects)`, `command(of tags)`, `command(of update)`, `command(of move)`, `command(of complete)`.
