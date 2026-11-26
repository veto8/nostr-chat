# AGENTS.md — nostr-chat

## What this is

A Nostr chat client with one protocol engine and replaceable frontends. The
engine is Common Lisp; the first frontend is McCLIM; a later frontend is
NAppGUI (C). Full reasoning and sequencing live in `docs/PLAN.md` and
`docs/ARCHITECTURE.md`.

## Layout

```
engine/            Common Lisp: keys, events, relays, store, commands, hooks
frontends/mcclim/  first frontend, in-process during phase 1-2
frontends/nappgui/ later frontend, separate process over a JSON socket
protocol/          shared JSON command/notification schema
docs/              PLAN.md, ARCHITECTURE.md
```

## Stack

- SBCL + Quicklisp
- `cl-nostr` (modus-lisp) or a minimal own NIP-01 layer for keys, canonical
  event serialization, NIP-19, and the WebSocket relay pool
- McCLIM (CLX/X11 backend) for phase 1-2
- NAppGUI (ANSI C, WebView) for the later native frontend

## Rules

1. No CLIM symbols in `engine/`. If a function needs a stream, pane or frame,
   it belongs in a frontend.
2. Frontend commands are thin: call the engine, then redisplay. All logic stays
   in the engine.
3. Frontends own view state (selected channel, scroll, expanded threads). The
   engine owns domain state (events, keys, subscriptions, relay status).
4. Engine commands map to a name plus a flat argument object so they can cross
   a JSON socket unchanged.
5. CLIM presentation methods and rendering are disposable. NAppGUI renders
   notes as HTML in a WebView; it does not port CLIM interactions.
6. No comments in code unless asked.

## Task runner

`./ask.sh` follows the `mctext` pattern: it reads `# id:`, `# group:` and
`# desc:` metadata from `ask.d/*.sh` (skipping `lib.sh`), groups tasks as SETUP,
RUN and MAINTENANCE, and runs each task with `sh`. `ask.d/lib.sh` locates the
project root, nested `nostr-chat/` systems directory, SBCL and Quicklisp.
Tasks: requirements, REPL, McCLIM frontend, compile, clean. The user runs the
menu; the agent does not.

## Workflow

The user installs toolchains, compiles, runs and handles git. The agent reads,
writes files and reports; it runs no git command and no build or check.
