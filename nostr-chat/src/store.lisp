(in-package #:nostr-chat)

(defclass event-store ()
  ((events :initform (make-hash-table :test #'equal))
   (order :initform '())))

(defun make-store ()
  (make-instance 'event-store))

(defun store-add (store event)
  (with-slots (events order) store
    (let ((id (event-id event)))
      (if (nth-value 1 (gethash id events))
          nil
          (progn
            (setf (gethash id events) event)
            (push id order)
            t)))))

(defun store-get (store id)
  (with-slots (events) store
    (gethash id events)))

(defun store-timeline (store &key kind pubkey limit)
  (with-slots (events order) store
    (let ((result '()))
      (dolist (id (reverse order))
        (let ((event (gethash id events)))
          (when (and event
                     (or (null kind) (eql (event-kind event) kind))
                     (or (null pubkey) (string= (event-pubkey event) pubkey)))
            (push event result))))
      (if limit
          (subseq result 0 (min limit (length result)))
          result))))
