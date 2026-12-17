---
id: codex-session-import
title: Import Codex conversations into native omp sessions
version: 1.0.0
technique: migration
status: stable
requires: [omp]
applies_to: [omp]
read_when: >
  The user wants their Codex conversations brought into omp, or asks why an
  imported conversation is missing from the session list.
tags: [migration, codex, omp, sessions]
files:
  - references/format-reference.md
---

# Import Codex conversations into native omp sessions

Turn a Codex conversation into an **omp session**: a real session file plus its
runtime rows, so it shows up in the session list, groups by workspace, is
searchable by title, and can be resumed with `omp --resume`.

The result is not an export. Each conversation becomes a session omp itself could
have written, and it is resumable in place.

## When to use this

- "Bring my Codex conversations into omp."
- "Import the Codex session I was working in."
- "Why is <conversation> missing from the session list?"

Not for: reading a Codex conversation without importing it, or moving a session
between omp profiles (that is `omp --fork`).

## Prerequisites

- Codex with history under `~/.codex`.
- omp on `PATH`.

## Steps

### 1. Preflight — inventory the sources

Read, never write.

- Codex state: `~/.codex/state_5.sqlite` -> `threads` (id, rollout_path, cwd,
  name, created_at_ms, updated_at_ms, model, cli_version, source, archived).
  Transcripts live in `~/.codex/sessions/YYYY/MM/DD/rollout-*.jsonl` (older ones
  `.jsonl.zst`) and `~/.codex/archived_sessions/`.
- The rollout path in `threads.rollout_path` is the transcript to read; do not
  guess it from the thread id.

Note the counts and how many conversations have no messages at all.

**Verify:** you can name every conversation you intend to import and where its
transcript is.

### 2. Convert — let omp do the import

omp reads the Codex rollout itself, so there is no bundle to build and no
intermediate format:

```bash
omp --from-codex
```

The picker lists the Codex conversations it found; choose the one to import. It
starts a fresh omp session carrying that conversation's history.

To import a specific conversation, name its id or path:

```bash
omp --from-codex <thread-id>
```

**Verify:** the session opens with the Codex conversation's messages in it, and
the title is the conversation's name.

### 3. Verify — check the session landed

- The session is resumable: `omp --resume` lists it.
- The title matches the Codex conversation name.
- The workspace grouping is the conversation's cwd, not the directory you ran
  the import from.

If the conversation is missing from the list, read
`references/format-reference.md`: it records where omp stores an imported
session's file and rows, and which field each one comes from.

**Verify:** `omp --resume` shows the conversation, and its messages are the
ones the Codex thread held.

## Guardrails

- The agent must not write to omp's own state directory. The import is a command
  the user runs, not a file the agent edits.
- Do not modify the source data. Read only.

## Verification

- The conversation opens in omp with its history, and `omp --resume` lists it.
- A second run of the same import does not create a duplicate.

## Traps

- **A conversation is missing from the list.** Its rollout file was archived, or
  the thread row points at a path that no longer exists. Check
  `threads.rollout_path` against the filesystem before importing.
- **The title is empty.** A Codex thread with no name gets a fallback title;
  rename it in omp after the import.
- **The workspace grouping is wrong.** The grouping comes from the conversation's
  recorded cwd, not from where the import ran.
