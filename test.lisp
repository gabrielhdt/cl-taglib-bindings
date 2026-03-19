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

(defun listofptr* (ptr &optional (i 0))
  (let ((v (mem-aref ptr :pointer i)))
    (unless (null-pointer-p v)
      (cons (foreign-string-to-lisp v) (listofptr* ptr (1+ i))))))

(defun listofptr (ptr)
  (unless (cffi:null-pointer-p ptr)
    (listofptr* ptr)))

(define-test properties
  (trace listofptr)
  (let* ((tfile (taglib:taglib-file-new "fixtures/empty.flac"))
         (keys (taglib:taglib-property-keys tfile))
         (lkeys (listofptr keys)))
    (false lkeys)
    (finish (taglib:taglib-property-set tfile "originalyear" "1997"))
    (true (taglib:taglib-file-save tfile))
    (finish (taglib:taglib-file-free tfile)))
  (let* ((tfile (taglib:taglib-file-new "fixtures/empty.flac"))
         (keys (taglib:taglib-property-keys tfile))
         (lkeys (listofptr keys)))
    (false (null-pointer-p keys))
    (is = 1 (length lkeys))
    (is equal (list "1997")
        (listofptr (taglib:taglib-property-get tfile "originalyear")))
    (finish (taglib:taglib-property-set tfile "originalyear" (null-pointer)))
    (finish (taglib:taglib-file-save tfile))
    (finish (taglib:taglib-file-free tfile))))
