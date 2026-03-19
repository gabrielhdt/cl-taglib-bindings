(in-package #:cl-user)

(defpackage #:taglib.test
  (:use #:cl #:parachute #:cffi))

(in-package #:taglib.test)

(define-test round-trip
  (let* ((tfile (taglib::taglib-file-new "fixtures/empty.flac"))
         (tags (taglib::taglib-file-tag tfile)))
    (true (taglib::taglib-file-is-valid tfile))
    (is equal "" (taglib::taglib-tag-title tags))
    (finish (taglib::taglib-tag-set-title tags "Some Title"))
    (is equal "Some Title" (taglib::taglib-tag-title tags))
    ;; Here try to save, close and re open file
    (finish (taglib::taglib-tag-set-title tags ""))
    (finish (taglib::taglib-file-free tfile))))

