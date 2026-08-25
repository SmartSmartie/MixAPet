# Vault Operations Log (pointer)

> This file contains NO log entries. It only explains the structure.
> All entries live in per-day files under `Logs/` - one file per day, append-only.

## Structure

- Per-day file: `Logs/YYYY-MM-DD.md`
- Every vault operation (init, save, capture, ingest, etc.) appends one entry to today's file
- Never edit or delete past entries; never write entries into this pointer file

## Per-day file template

```markdown
---
type: log
date: YYYY-MM-DD
ai-first: true
---

**HH:MM** - action | description
```

## Entry format

`**HH:MM** - action | description`

Examples:
- `**14:30** - capture | Saved idea "X" to Ideas/`
- `**09:12** - save | Updated [[Projects/Y]] with decision Z`
