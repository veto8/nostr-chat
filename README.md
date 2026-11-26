<img src="nostr-chat.svg" alt="Nostr chat raven logo" width="120">

# nostr-chat

A planned Nostr chat client with a **language-neutral engine** and swappable frontends.

Status: **phase 1 scaffold** — offline engine + McCLIM frontend in `nostr-chat/`.

## The idea

Build the Nostr protocol work once, in Common Lisp, and treat the GUI as a replaceable shell:

```
cl-nostr → engine → McCLIM frame          (phase 1, one process)
                  ↘ JSON socket → NAppGUI  (phase 2+)
```

McCLIM goes first because it is the fastest way to get a working, inspectable
client and to discover which commands the app actually needs. NAppGUI goes
later because it is the better daily-driver UI on macOS (native text input,
WebView for note content, no X server) — but by then the protocol and command
surface will already be proven.

Run `./ask.sh` for the task menu. Tasks live in `ask.d/` with `# id:`, `# group:` and `# desc:` metadata, following the `mctext` runner pattern. `ask.d/lib.sh` locates SBCL and Quicklisp.

Documents:

- [Plan](docs/PLAN.md) — phases, sequencing, risks, non-goals
- [Architecture](docs/ARCHITECTURE.md) — engine boundary, protocol sketch, threading model

## Planned layout

```
nostr-chat/
├── README.md
├── docs/
│   ├── PLAN.md
│   └── ARCHITECTURE.md
├── engine/            # Common Lisp: keys, events, relays, store, commands
├── frontends/
│   ├── mcclim/        # first frontend
│   └── nappgui/       # later frontend
└── protocol/          # shared JSON command/notification schema
```

## In one sentence

Build the wall between engine and UI first; the McCLIM app is the test harness
for that wall, and NAppGUI is the reason the wall exists.
