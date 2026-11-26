(in-package #:nostr-chat)

(defclass engine ()
  ((store :initform (make-store) :reader engine-store)
   (subscriptions :initform (make-hash-table :test #'equal))
   (counter :initform 0)
   (event-hooks :initform '())
   (status-hooks :initform '())
   (ack-hooks :initform '())))

(defun make-engine ()
  (make-instance 'engine))

(defun on-event (engine fn)
  (push fn (slot-value engine 'event-hooks))
  fn)

(defun on-relay-status (engine fn)
  (push fn (slot-value engine 'status-hooks))
  fn)

(defun on-publish-ack (engine fn)
  (push fn (slot-value engine 'ack-hooks))
  fn)

(defun notify-event (engine event)
  (dolist (fn (slot-value engine 'event-hooks))
    (funcall fn event))
  event)

(defun notify-status (engine status)
  (dolist (fn (slot-value engine 'status-hooks))
    (funcall fn status))
  status)

(defun notify-ack (engine report)
  (dolist (fn (slot-value engine 'ack-hooks))
    (funcall fn report))
  report)

(defun submit-event (engine event)
  (when (store-add (engine-store engine) event)
    (notify-event engine event)
    t))

(defun subscribe (engine relays filters)
  (with-slots (subscriptions counter) engine
    (let ((id (format nil "sub-~d" (incf counter))))
      (setf (gethash id subscriptions)
            (list :relays relays :filters filters))
      (notify-status engine (list :id id :state :subscribed :relays relays))
      id)))

(defun unsubscribe (engine id)
  (with-slots (subscriptions) engine
    (remhash id subscriptions)))

(defun publish (engine kind content tags)
  (let ((report (list :kind kind :content content :tags tags :relays '())))
    (notify-ack engine report)
    report))

(defun reply (engine event content)
  (publish engine 1 content
           (list (list "e" (event-id event))
                 (list "p" (event-pubkey event)))))

(defun react (engine event shortcode)
  (publish engine 7 shortcode
           (list (list "e" (event-id event))
                 (list "p" (event-pubkey event)))))

(defun timeline (engine &key kind pubkey limit)
  (store-timeline (engine-store engine) :kind kind :pubkey pubkey :limit limit))

(defun profile (engine pubkey)
  (declare (ignore engine))
  (list :pubkey pubkey :name nil :about nil))
