(in-package #:nostr-chat/mcclim)

(define-presentation-type note ())

(define-application-frame nostr-chat-frame ()
  ((engine :initarg :engine :reader frame-engine)
   (selected :initform nil :accessor selected-event))
  (:panes
   (timeline (application-pane :display-function 'display-timeline
                               :width 700 :height 400))
   (info (application-pane :display-function 'display-info :height 60))
   (interactions (interactions-pane :width 220)))
  (:layouts
   (default (vertically ()
              (horizontally () timeline interactions)
              info))))

(defun short-key (key)
  (if (and key (> (length key) 12))
      (subseq key 0 12)
      (or key "")))

(define-presentation-method present (event (type note) stream view &key)
  (declare (ignore view))
  (format stream "~a | ~a | ~a"
          (nostr-chat:event-created-at event)
          (short-key (nostr-chat:event-pubkey event))
          (nostr-chat:event-content event)))

(defun display-timeline (frame stream)
  (dolist (event (nostr-chat:timeline (frame-engine frame) :kind 1))
    (present event 'note :stream stream)
    (terpri stream)))

(defun display-info (frame stream)
  (let ((event (selected-event frame)))
    (if event
        (format stream "~a | ~a"
                (nostr-chat:event-id event)
                (nostr-chat:event-content event))
        (format stream "Select a note. Commands: inspect, reply, react, refresh"))))

(define-nostr-chat-frame-command (com-inspect :name t) ((event 'note))
  (setf (selected-event *application-frame*) event))

(define-nostr-chat-frame-command (com-reply :name t)
    ((event 'note) (text 'string))
  (nostr-chat:reply (frame-engine *application-frame*) event text)
  (setf (selected-event *application-frame*) event))

(define-nostr-chat-frame-command (com-react :name t)
    ((event 'note) (shortcode 'string))
  (nostr-chat:react (frame-engine *application-frame*) event shortcode))

(define-nostr-chat-frame-command (com-refresh :name t) ()
  (redisplay-frame-pane *application-frame* 'timeline :force-p t))

(defparameter *sample-events*
  (list (list :id "evt-1"
              :pubkey "npub1alice9x2m4q7"
              :created-at 1769000000
              :kind 1
              :tags nil
              :content "first note from the offline slice"
              :sig "sig-1")
        (list :id "evt-2"
              :pubkey "npub1bob4t8w1z6k"
              :created-at 1769000030
              :kind 1
              :tags nil
              :content "second note, same feed"
              :sig "sig-2")))

(defun load-sample-events (engine)
  (dolist (data *sample-events*)
    (nostr-chat:submit-event engine (nostr-chat:event-from-plist data))))

(defun start (&key (engine (nostr-chat:make-engine)))
  (let ((frame (make-application-frame 'nostr-chat-frame :engine engine)))
    (nostr-chat:on-event engine
                         (lambda (event)
                           (declare (ignore event))
                           (redisplay-frame-pane frame 'timeline :force-p t)))
    (run-frame-top-level frame)))
