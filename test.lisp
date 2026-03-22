(in-package #:cl-user)

(defpackage #:taglib.test
  (:use #:cl #:parachute #:cffi))

(in-package #:taglib.test)

(define-test set-read-title
  :serial t
  (let* ((tfile (taglib:taglib-file-new "fixtures/empty.flac"))
         (tags (taglib:taglib-file-tag tfile)))
    (true (taglib:taglib-file-is-valid tfile))
    (is equal "" (taglib:taglib-tag-title tags))
    (finish (taglib:taglib-tag-set-title tags "Some Title"))
    (is equal "Some Title" (taglib:taglib-tag-title tags))
    (true (taglib:taglib-file-save tfile))
    (finish (taglib:taglib-file-free tfile)))
  (let* ((tfile (taglib:taglib-file-new "fixtures/empty.flac"))
         (tags (taglib:taglib-file-tag tfile)))
    (is equal "Some Title" (taglib:taglib-tag-title tags))
    (finish (taglib:taglib-tag-set-title tags ""))
    (finish (taglib:taglib-file-save tfile))
    (finish (taglib:taglib-file-free tfile))))

(define-test audio-properties
  (let* ((tfile (taglib:taglib-file-new "fixtures/empty.flac"))
         (ap (taglib:taglib-file-audioproperties tfile)))
    (is = 44100 (taglib:taglib-audioproperties-samplerate ap))
    (is = 1 (taglib:taglib-audioproperties-channels ap))
    (finish (taglib:taglib-file-free tfile))))

(define-test properties
  (trace listofptr)
  (let* ((tfile (taglib:taglib-file-new "fixtures/empty.flac"))
         (keys (taglib:property-keys tfile)))
    (false keys)
    (finish (taglib:property-set tfile "originalyear" "1997"))
    (finish (taglib:property-set-append tfile "originalyear" "1998"))
    (true (taglib:taglib-file-save tfile))
    (finish (taglib:taglib-file-free tfile)))
  (let* ((tfile (taglib:taglib-file-new "fixtures/empty.flac"))
         (keys (taglib:property-keys tfile)))
    (is = 1 (length keys))
    (is equal (list "1997" "1998")
        (taglib:property-get tfile "originalyear"))
    (finish (taglib:property-set-append tfile "originalyear" nil))
    (false (taglib:property-get tfile "originalyear"))
    (finish (taglib:property-set tfile "originalyear" nil))
    (finish (taglib:taglib-file-save tfile))
    (finish (taglib:taglib-file-free tfile))))
