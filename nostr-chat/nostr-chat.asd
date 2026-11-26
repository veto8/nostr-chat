(defsystem "nostr-chat"
  :description "Nostr engine with a replaceable frontend boundary"
  :version "0.1.0"
  :serial t
  :components ((:file "src/packages")
               (:file "src/event")
               (:file "src/store")
               (:file "src/engine")))

(defsystem "nostr-chat/mcclim"
  :description "McCLIM frontend for nostr-chat"
  :version "0.1.0"
  :depends-on ("nostr-chat" "mcclim")
  :serial t
  :components ((:file "frontends/mcclim/packages")
               (:file "frontends/mcclim/app")))
