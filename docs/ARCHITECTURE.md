# Architecture and protocol sketch

## Layers

```
┌─────────────────────────────────────────────────────────────┐
│ Frontend (McCLIM now, NAppGUI later)                        │
│  - view state: selected channel, scroll, expanded threads   │
│  - rendering and input widgets                              │
└──────────────────────┬──────────────────────────────────────┘
                       │ direct calls (phase 1-2)
                       │ JSON-RPC over Unix socket (phase 3+)
┌──────────────────────▼──────────────────────────────────────┐
│ Engine (Common Lisp)                                        │
│  - command API: subscribe / publish / timeline / profile    │
│  - notification hooks: on-event, on-relay-status, on-ack    │
│  - event store, filters, contact/profile cache              │
└──────────────────────┬──────────────────────────────────────┘
                       │
┌──────────────────────▼──────────────────────────────────────┐
│ cl-nostr / minimal own implementation                       │
│  - keys, signing, canonical serialization, NIP-19           │
│  - WebSocket relay clients and relay pool                   │
└─────────────────────────────────────────────────────────────┘
```

The engine must be usable with **no GUI loaded**. That is the test of whether
the boundary is real.

## Engine API (Lisp, phase 1)

```lisp
(engine:subscribe relays filters)      ; => subscription id
(engine:unsubscribe subscription-id)
(engine:publish kind content tags)     ; => publish report (per-relay acks)
(engine:timeline channel limit)        ; => list of event objects
(engine:profile pubkey)                ; => metadata object
(engine:reply event-id content)        ; builds e/p tags, delegates to publish
(engine:react event-id shortcode)
(engine:on-event fn)                   ; hook list; frontends register here
(engine:on-relay-status fn)
(engine:on-publish-ack fn)
```

Rules:

- Return plain data, never presentation objects or streams.
- Events use the Nostr JSON shape: `id`, `pubkey`, `created-at`, `kind`, `tags`, `content`, `sig`.
- Commands map to a name plus a flat argument object, so they can cross a JSON socket unchanged.
- Frontend commands must not contain business logic.

## JSON protocol (phase 3+)

Line-delimited JSON over a Unix domain socket. Requests carry `id`; responses echo it; unsolicited messages are notifications.

Client → engine:

```json
{"id":1,"method":"subscribe","params":{"relays":["wss://nos.lol"],"filters":[{"kinds":[1],"limit":50}]}}
{"id":2,"method":"publish","params":{"kind":1,"content":"hello","tags":[]}}
{"id":3,"method":"timeline","params":{"channel":"…","limit":50}}
{"id":4,"method":"profile","params":{"pubkey":"…"}}
```

Engine → client:

```json
{"id":1,"result":{"subscription":"sub-1"}}
{"id":2,"error":{"code":-3201,"message":"no relay accepted"}}
```

Notifications:

```json
{"notification":"event","params":{"id":"…","pubkey":"…","kind":1,"content":"…","tags":[],"sig":"…"}}
{"notification":"relay-status","params":{"url":"wss://nos.lol","state":"connected"}}
{"notification":"publish-ack","params":{"event-id":"…","relay":"…","accepted":true}}
```

Why this works: a Nostr event is already JSON, so serialization is nearly free. The secret key never crosses the boundary.

Keep the protocol at the level of **events and commands**; do not send UI state over it.

## Threading model

Phase 1-2 (single process):

- Relay callbacks arrive on background threads.
- They push events into a single synchronized queue.
- One frame-thread drain step converts queued events into redisplay requests.
- Never touch CLIM sheets or streams from a relay thread.

Phase 3+ (two processes):

- Engine: relay threads → queue → single socket writer. Writes must be serialized.
- Frontend (NAppGUI): socket reader task → Parse JSON → post to UI thread → update panes.
- Handshake on connect; heartbeat or timeout to detect a dead engine; reconnect on restart.

## Key custody

- Phase 1-3: throwaway keypair in the engine process; the `nsec` never reaches a frontend.
- Preferred later: NIP-46 remote signing (Nostr Connect), so the app holds no secret key at all.
- Do not treat the unaudited crypto in `cl-nostr` as production-grade without review.

## Frontend-specific notes

McCLIM:

- Timeline, channel list and status are panes; notes are typed presentations.
- Commands: `com-reply`, `com-react`, `com-open-profile`, `com-copy-id`, `com-publish`, `com-switch-channel`.
- Single-line composer interpreted by the command loop.
- Accept that this UI is a probe; do not invest in rich rendering.

NAppGUI:

- Native text controls for composition; WebView (WebView2 / WebKit2GTK / WKWebView) for note content.
- Render note markdown/links/images as HTML/CSS using the event JSON.
- Socket reader on a worker task; all GUI calls on the UI thread.
- This is a redesign of the interaction model, not a port of CLIM presentations.
