(in-package #:cl-user)

(defpackage #:taglib.test
  (:use #:cl #:parachute #:cffi))

(in-package #:taglib.test)

(define-test set-read-title
  :serial t
  (taglib:with-file ("fixtures/empty.flac" tfile)
    (let ((tags (taglib:taglib-file-tag tfile)))
      (true (taglib:taglib-file-is-valid tfile))
      (is equal "" (taglib:taglib-tag-title tags))
      (finish (taglib:taglib-tag-set-title tags "Some Title"))
      (is equal "Some Title" (taglib:taglib-tag-title tags))
      (true (taglib:taglib-file-save tfile))))
  ;; Try to open with type
  (taglib:with-file ("fixtures/empty.flac" tfile :type :flac)
    (let ((tags (taglib:taglib-file-tag tfile)))
      (is equal "Some Title" (taglib:taglib-tag-title tags))
      (finish (taglib:taglib-tag-set-title tags ""))
      (finish (taglib:taglib-file-save tfile)))))

(define-test open-wrong-type
  (true
   (handler-case 
       (taglib:with-file ("fixtures/empty.flac" tfile :type :foo)
         nil)
     (taglib:unsupported-file-type-error (c)
       (is eq (taglib:unsupported-file-type-error-type c) :foo))))
  (true 
   (handler-case
       (taglib:with-file ("fixtures/empty.flac" tfile :type :mpeg)
         ;; When the keyword is wrong, attempts to read tags from the
         ;; file will result in segmentation fault.
         t)
     (error (c)
       (declare (ignore c))
       nil))))

(define-test audio-properties
  (taglib:with-file ("fixtures/empty.flac" tfile)
    (let ((ap (taglib:taglib-file-audioproperties tfile)))
      (is = 44100 (taglib:taglib-audioproperties-samplerate ap))
      (is = 1 (taglib:taglib-audioproperties-channels ap)))))

(define-test properties
  (taglib:with-file ("fixtures/empty.flac" tfile)
    (let ((keys (taglib:property-keys tfile)))
      (false keys)
      (finish (taglib:property-set tfile "originalyear" "1997"))
      (finish (taglib:property-set-append tfile "originalyear" "1998"))
      (true (taglib:taglib-file-save tfile))))
  (taglib:with-file ("fixtures/empty.flac" tfile)
    (let ((keys (taglib:property-keys tfile)))
      (is = 1 (length keys))
      (is equal (list "1997" "1998")
          (taglib:property-get tfile "originalyear"))
      (finish (taglib:property-set-append tfile "originalyear" nil))
      (false (taglib:property-get tfile "originalyear"))
      (finish (taglib:property-set tfile "originalyear" nil))
      (finish (taglib:taglib-file-save tfile)))))

(define-test ogg-vorbis-from-memory
  (let (data size)
    (with-open-file (s "fixtures/NHU05095050.oga" :element-type '(signed-byte 8))
      (setf size (file-length s))
      (setf data (make-array size :element-type '(signed-byte 8)))
      (read-sequence data s))
    (taglib:with-iostream (data iostream)
      (taglib::with-file-iostream (iostream tf)
        (true (taglib:taglib-file-is-valid tf))
        (let ((keys (taglib:property-keys tf)))
          (is = 8 (length keys)))))))

(define-test non-existing-file
  (taglib:with-file ("some/nonexisting/file" tfile :if-not-readable nil)
    (false tfile))
  (taglib:with-file ("fixtures/invalid.flac" tfile :if-not-readable nil)
    (false tfile))
  (handler-case
      (taglib:with-file ("/some/file.flac" tfile :if-not-readable :error)
        (declare (ignore tfile))
        (true nil))
    (file-error (c)
      (is equalp "/some/file.flac" (file-error-pathname c))))
  (handler-case
      (taglib:with-file ("fixtures/invalid.flac" tfile :if-not-readable :error)
        (declare (ignore tfile))
        (true nil))
    (file-error (c)
      (is equalp "fixtures/invalid.flac" (file-error-pathname c)))))
