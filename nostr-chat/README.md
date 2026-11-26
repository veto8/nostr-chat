# nostr-chat

Common Lisp systems for the Nostr chat engine and its first frontend.

## Systems

- `nostr-chat` — engine only: event data, event store, command API and hooks. No CLIM dependency.
- `nostr-chat/mcclim` — first frontend: a frame with timeline, info and interaction panes.

## Loading

Add this directory to ASDF's source registry, then:

```lisp
(ql:quickload "nostr-chat/mcclim")

(let ((engine (nostr-chat:make-engine)))
  (nostr-chat/mcclim:load-sample-events engine)
  (nostr-chat/mcclim:start :engine engine))
```

The engine receives offline events through `nostr-chat:submit-event`. A relay
adapter will call the same function; no frontend change is needed for that.
