# omnifocus-cli (`of`)

A lightweight, zero-dependency macOS CLI for **OmniFocus 4** (and OmniFocus 3), built specifically for **AI-native workflows**, personal Idea Inbox triage, and scheduled automations.

## Why `of`?

- **Zero third-party dependencies**: Single Python 3 script + macOS native `osascript` calling OmniFocus's in-process **Omni Automation (`evaluateJavascript`)** engine.
- **Fast (single Apple Event)**: Executes queries and batch serialization inside OmniFocus (~0.25–0.6s for `get` / `inbox` / `projects` / `tags` / `tasks`) instead of N×20 per-property Apple Event roundtrips.
- **Safe & sync-friendly**: Talks exclusively to OmniFocus's official Automation API—never touches `.ofocus` or WebDAV sync files directly.
- **Agent-ready JSON I/O**:
  - Every command outputs clean UTF-8 JSON (`{"ok": true, ...}` on stdout, `{"ok": false, "error": "..."}` on stderr).
  - Payloads are passed via JSON environment variables (`OF_PAYLOAD`), eliminating shell/JS escaping bugs with URLs, emojis, quotes, and multiline notes.
  - Write commands accept `--json -` (stdin) for structured updates.
- **Least-privilege automation friendly**: Clean subcommands (`of inbox`, `of update`, `of move`, `of complete`) align cleanly with granular command allowlists in scheduled AI automations.

## Requirements

- macOS with **OmniFocus** installed (tested on OmniFocus 4.10.1)
- Python 3.10+ (macOS standard library only)
- macOS Automation permission granted to your terminal / agent host on first run

## Installation

```bash
git clone https://github.com/mie-native/omnifocus-cli.git
cd omnifocus-cli
./install.sh
```

Or install only the CLI binary:

```bash
mkdir -p ~/.local/bin
cp bin/of ~/.local/bin/of
chmod +x ~/.local/bin/of
```

Make sure `~/.local/bin` is in your `$PATH`.

To also install the bundled Antigravity plugin/skill (`~/.gemini/config/plugins/omnifocus`):

```bash
./install.sh --with-plugin
```

## Usage

### Read Commands

```bash
# Active inbox tasks (excludes completed & dropped by default)
of inbox
of inbox --limit 20 --exclude-tag "processed"
of inbox --since 2026-12-01
of inbox --all

# Single task details (including subtasks)
of get <task_id>

# Active projects / visible tags (tags include native location info)
of projects
of projects --all
of tags
of tags --all
of tags --fields id,name,parent,location

# Query tasks across projects
of tasks --flagged
of tasks --project "Work"
of tasks --tag "urgent" --available
of tasks --due-before 2026-12-31

# Case-insensitive search across name and note
of search "agent"
```

### Write Commands

```bash
# Add a task (defaults to Inbox)
of add "Review RAG paper" --note "Check parser benchmarks" --due tomorrow --tag "Reading"

# Add via JSON stdin (safe for multiline text, emojis, links)
of add --json - <<'EOF'
{
  "name": "Summarize architecture notes",
  "project": "AI-Native",
  "note": "Line 1\nLine 2",
  "tags": ["AI", "Inbox"],
  "createTags": true
}
EOF

# Update a task (append to existing note without overwriting)
of update <task_id> --append-note "[Processed] Archived to Knowledge Base"
of update <task_id> --add-tag "processed" --create-tags
of update <task_id> --due clear

# Move task to a project, under a parent task (subtask), or back to Inbox
of move <task_id> --project "Work"
of move <task_id> --parent <parent_task_id>
of move <task_id> --inbox

# Manage tags (hierarchy + native location binding via OmniFocus AppleScript dictionary)
of tag-add "Gym" --parent "Hangzhou" --location-name "Hangzhou Gym" --lat 30.2741 --lng 120.1551 --radius 0.5 --trigger arriving
of tag-update "Gym" --name "Fitness" --radius 1.0 --trigger leaving
of tag-update "Fitness" --clear-location
of tag-move "Fitness" --parent "Places"
of tag-move "Fitness" --top-level

# Complete / undo / drop / sync
of complete <task_id> [<task_id_2> ...]
of complete <task_id> --undo
of drop <task_id>
of sync
```

## License

MIT
