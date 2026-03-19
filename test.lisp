(in-package #:cl-user)

(defpackage #:taglib.test
  (:use #:cl #:parachute #:cffi))

(in-package #:taglib.test)

(define-test round-trip
  (let* ((tfile (with-foreign-string (fname "fixtures/empty.flac")
                  (taglib::taglib-file-new fname)))
         (tags (taglib::taglib-file-tag tfile)))
    (true (taglib::taglib-file-is-valid tfile))
    (is equal "" (foreign-string-to-lisp (taglib::taglib-tag-title tags)))
    (finish (with-foreign-string (title "Some Title")
              (taglib::taglib-tag-set-title tags title)))
    (is equal "Some Title" (foreign-string-to-lisp (taglib::taglib-tag-title tags)))
    ;; Here try to save, close and re open file
    (finish (with-foreign-string (empty "")
              (taglib::taglib-tag-set-title tags empty)))
    (finish (taglib::taglib-file-free tfile))))

