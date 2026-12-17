# Where omp stores an imported session

An imported Codex conversation becomes an ordinary omp session. This is the
layout, so a reader can tell "the import did not run" from "the import ran and
wrote somewhere else".

## The session file

```
~/.omp/agent/sessions/<cwd-slug>/<ISO-timestamp>_<session-id>.jsonl
```

- `<cwd-slug>` — the working directory the conversation ran in, with every
  non-alphanumeric character replaced by `-`. `/tmp` becomes `-tmp`, and
  `/home/algochad/Projects/x` becomes `-home-algochad-Projects-x`.
- `<ISO-timestamp>` — the session's start time, `YYYY-MM-DDTHH-mm-ss-mmmZ`.
- `<session-id>` — a UUID; the same id is the session's key everywhere else.

The file is JSON Lines. The first entries are, in order:

```json
{"type":"title","v":1,"title":"<the conversation title>","source":"auto","updatedAt":"<ISO>","pad":"<spaces>"}
{"type":"session","version":3,"id":"<uuid>","timestamp":"<ISO>","cwd":"<the conversation's cwd>","title":"<title>","titleSource":"auto"}
{"type":"model_change","id":"<n>","parentId":null,"timestamp":"<ISO>","model":"<provider/model>"}
```

The `pad` field is fixed-width padding the renderer uses to overwrite a title
in place; keep its length when editing a title by hand.

## The session title row

```
~/.omp/agent/history.db -> session_titles(session_id, title, updated_at)
```

One row per session, keyed by the session id. `omp --resume` reads the session
file; the session list reads this row. A session whose file exists but whose row
does not is resumable but unlisted — that is the usual cause of "the imported
conversation is missing from the list".

```bash
sqlite3 ~/.omp/agent/history.db \
  "select session_id, title from session_titles where title like '%<part of the title>%'"
```

## The history rows

```
~/.omp/agent/history.db -> history(...)
```

The prompt/response history of the session, indexed by `history_fts` for
search. An import that wrote the session file but not these rows gives a
session that opens with no messages.

## What omp does for you

`omp --from-codex` writes all three: the session file, the title row and the
history rows, from the Codex rollout and thread row. It is the supported path,
and it is the one this playbook uses. The layout above is what to check when an
import appears to have run but the conversation is not there.
