# Plan

## Premise

A Nostr chat client is a good fit for CLIM's ideas: Nostr is a stream of typed,
signed, immutable events with relationships, and CLIM's presentation model is
about typed objects with context-sensitive operations. But NAppGUI is the
better *product* UI — native text entry, WebView rendering for notes, native
macOS support — while the protocol work is dramatically easier in Lisp.

So the project is split: one engine, two frontends, with McCLIM first.

The goal of phase 1 is **not** a polished McCLIM app. It is to discover the
real command surface and to put a hard boundary between domain logic and UI.

## Why this ordering

- **McCLIM first:** no IPC, no C build, no protocol to design up front. Every iteration is a REPL eval. You can inspect live events and add NIP handling while connected.
- **Presentations force good modelling:** "what can the user do to this object?" is exactly the question the eventual API must answer.
- **The McCLIM app becomes the reference client:** after the socket adapter exists, point the same McCLIM frame at the socket instead of calling the engine directly. If it still works, the protocol is correct. Then NAppGUI has a known-good client to compare against.
- **NAppGUI later:** you will already know which commands and data shapes matter, instead of guessing at a JSON API on paper.

## Ground rules (decide now, or pay later)

1. **No CLIM in the engine.** If a function needs a stream, pane or frame to do its job, it is in the wrong layer.
2. **Frontend commands are thin.** `com-reply` calls `(engine:reply …)` and then redisplays. All logic stays in the engine.
3. **Rendering belongs to the frontend.** Presentation methods, formatting, colors and layout are disposable. The NAppGUI version renders notes in a WebView anyway; it must not inherit CLIM display decisions.
4. **Frontends own view state only** — selected channel, scroll position, expanded threads. The engine owns domain state — events, keys, subscriptions, relay status.
5. **Design Lisp commands as if they were already JSON.** A command should be a name plus a flat argument object. If it cannot be, the socket protocol will hurt.
6. **Do not polish the McCLIM UI.** Some of its best features (output recording, dragging a presentation onto another) do not translate to NAppGUI. Treat it as a probe, not the product.

## Phases

### Phase 0 — scaffolding

- Create the repo structure and record these decisions.
- Check out the relevant libraries and get them loadable:
  - `cl-nostr` (modus-lisp) and its sibling dependencies, or a deliberately minimal own NIP-01 implementation.
  - McCLIM (development has moved to Codeberg; the CLX/X11 backend is the solid path).
- Decide key storage policy: for the prototype, an ephemeral keypair; later, NIP-46 remote signing so the `nsec` is never held by the app.

**Done when:** a Lisp image loads `cl-nostr` and can build, sign and verify one event offline.

### Phase 1 — read-only feed in McCLIM

- Engine: relay pool, `subscribe`, event store keyed by event id, deduplication, profile/contact caches.
- Frontend: one window with a timeline pane, a relay/status pane and a command pane. Notes are presentations with basic commands (`copy id`, `open author`).
- Bridge: relay threads → thread-safe queue → frame thread → redisplay.

**Done when:** notes appear live from two relays and the frame stays responsive.

### Phase 2 — make it a client, and discover the command surface

- Add publishing with a single-line composer (IRC-style), then replies, reactions, profiles and channel switching.
- Keep a written list of every command and data shape that the UI actually needed.
- Do not add image rendering, zaps or rich markdown in McCLIM.

**Done when:** you can read, publish and reply from the McCLIM frame, and the command list is written down.

### Phase 3 — extract the socket boundary

- Wrap the engine command API in a line-delimited JSON-RPC adapter over a Unix socket.
- Flip the McCLIM frontend to call the socket rather than the engine directly. It should keep working unchanged in behavior.
- Add handshake, timeouts, reconnect logic, and a `relay-status` notification.

**Done when:** the McCLIM frame runs against the socket, and a raw `nc` session can drive the UI manually. This validates the protocol.

### Phase 4 — NAppGUI frontend

- C shell with panes for channels, timeline, composer and status; notes rendered as HTML in the WebView.
- Socket reader task marshals notifications onto the UI thread.
- Native text input, clipboard, scrolling, unread counts, window state.
- This is a redesign, not a port of the McCLIM interactions.

**Done when:** the NAppGUI app can do everything the McCLIM app could at the end of phase 2.

### Phase 5 — keep both

McCLIM remains the dev/power-user tool; NAppGUI is the daily driver. Two frontends sharing one engine is a valid end state, not a transitional one.

## Risks and mitigations

| Risk | Mitigation |
| --- | --- |
| `cl-nostr` is research software, unaudited, 0 stars, with sibling deps not on Quicklisp | Vendor it or treat it as a reference implementation; implement a minimal own NIP-01 subset first if needed. Do not rely on it for production key security. |
| McCLIM on macOS is effectively X11/XQuartz | Acceptable for a prototype; run development under Linux/XQuartz. This is a reason for NAppGUI in phase 4, not a reason to skip phase 1. |
| Text composition is McCLIM's weak point | Single-line composer with command interpretation; external editor for long posts. |
| Relay threads vs. UI thread | A single queue and one explicit frame-thread bridge, built in phase 1. Retrofitting this later is painful. |
| CLIM leaking into the engine | Enforced by rule 1; review each new function for `clim:` symbols. |
| Two-process packaging in phase 3+ | Keep the socket protocol tiny; ship the Lisp engine as a subprocess with a clear handshake. |
| Scope creep | Text-first, one channel, no zaps, no media pipeline until phase 4 at the earliest. |

## Explicit non-goals (for now)

- Native mobile or web clients.
- A general-purpose Nostr client with full NIP coverage.
- Reproducing CLIM interactions (output recording, presentation drag-and-drop) in NAppGUI.
- Building a rich text editor or a markdown renderer in Lisp.
- Production-grade key custody. Prefer NIP-46 remote signing over storing an `nsec`.

## References

- `cl-nostr` — <https://github.com/modus-lisp/cl-nostr>
- `cl-nosso` — <https://github.com/orthzar/cl-nosso> (incomplete)
- McCLIM — <https://codeberg.org/McCLIM/McCLIM>, manual at <https://mcclim.common-lisp.dev/static/manual/mcclim.html>
- NAppGUI — <https://www.nappgui.com/>, source at <https://github.com/frang75/nappgui_src>
