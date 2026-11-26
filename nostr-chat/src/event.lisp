(in-package #:nostr-chat)

(defstruct event
  id pubkey created-at kind tags content sig)

(defun event-from-plist (plist)
  (make-event :id (getf plist :id)
              :pubkey (getf plist :pubkey)
              :created-at (getf plist :created-at)
              :kind (getf plist :kind)
              :tags (getf plist :tags)
              :content (getf plist :content)
              :sig (getf plist :sig)))

(defun event->plist (event)
  (list :id (event-id event)
        :pubkey (event-pubkey event)
        :created-at (event-created-at event)
        :kind (event-kind event)
        :tags (event-tags event)
        :content (event-content event)
        :sig (event-sig event)))

(defun event-tag (event name)
  (find-if (lambda (tag)
             (and (consp tag)
                  (string= (first tag) name)))
           (event-tags event)))
