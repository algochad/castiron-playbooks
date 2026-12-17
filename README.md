# Playbooks for omp

**Technique playbooks** — versioned file bundles that capture one repeatable
procedure, with runnable scripts, references and verification, so another agent
can repeat it on another machine without rediscovering the traps.

This repository is an omp plugin: it ships two skills (how to *read* a playbook,
how to *author* one) and one built-in playbook
(`codex-session-import`) that imports a Codex conversation into a native omp
session.

Ported from [jhonburn-villamor/mcode-playbooks](https://github.com/jhonburn-villamor/mcode-playbooks),
which ships the same technique for MiniMax Code.

## What a playbook is — and why it is not a skill

| | Skill | Playbook |
|---|---|---|
| Granularity | one instruction file | a file bundle per **technique** |
| Trigger | the model loads it when a description matches | a reader *chooses* it to apply a known procedure |
| Identity | one behaviour the model owns | one technique the team owns |
| Lifetime | travels with the runtime | versioned, shareable, outlives the agent |

They compose: `playbook-reader` teaches an agent to find and follow a playbook;
`playbook-author` teaches it to design one.

## Anatomy

```
<playbook-id>/
  PLAYBOOK.md        entry point: front-matter, purpose, steps, guardrails, verification, traps
  playbook.json     machine-readable manifest (same id/title/version as the front-matter)
  steps/            optional: one file per long step
  scripts/          optional: runnable helpers (paths as arguments, never machine-specific)
  references/       optional: deep detail, loaded on demand
  templates/        optional: copyable starting points
  examples/         optional: worked examples
```

`PLAYBOOK.md` front-matter:

```yaml
---
id: codex-session-import
title: Import Codex conversations into native omp sessions
version: 1.0.0
technique: migration
status: stable            # stable | draft | deprecated
requires: [omp]
applies_to: [omp]
read_when: >
  The user wants their Codex conversations brought into omp.
tags: [migration, codex, omp]
files:
  - references/format-reference.md
---
```

## The built-in playbook: `codex-session-import`

Imports a Codex conversation into a native omp session — a real session file
plus its runtime rows, so it appears in the session list, groups by workspace, is
searchable by title, and can be resumed.

omp reads the Codex rollout itself, so the procedure is short: inventory the
sources, run `omp --from-codex`, then check the session landed.

```bash
omp --from-codex          # pick from the conversations found
omp --from-codex <id>     # import one
omp --resume              # the imported session is listed
```

## Where playbooks live

| Scope | Location |
|---|---|
| Built into a plugin | `<plugin>/playbooks/<id>/` |
| User-level | `~/.omp/agent/playbooks/<id>/` |
| Project-level | `<workspace>/.omp/playbooks/<id>/` |
| Inside a skill | `skills/<name>/playbooks/<id>/` |

## Install

As an omp plugin:

```bash
omp plugin install github:algochad/castiron-playbooks
```

Or locally — the runtime discovers these artifacts in different places, so the
installer puts each one where it is found:

| Artifact | Location | How it is found |
|---|---|---|
| plugin package | `~/.omp/plugins/playbooks/` | plugin-package scan |
| `playbook-reader` skill | `~/.omp/agent/skills/playbook-reader/` | the CLI loads user skills here |
| `playbook-author` skill | `~/.omp/agent/skills/playbook-author/` | the CLI loads user skills here |
| built-in playbook | `~/.omp/agent/playbooks/<id>/` | where the reader skill looks |

```bash
bash install.sh
```

## License

MIT.
