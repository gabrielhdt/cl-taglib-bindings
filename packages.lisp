(in-package #:cl-user)

(defpackage #:taglib
  (:use #:cl #:cffi)
  (:export
   #-windows
   #:taglib-file-new
   #+windows
   #:taglib-file-new-wchar
   #-windows
   #:taglib-file-new-type
   #+windows
   #:taglib-file-new-type-wchar
   #:taglib-file-new-iostream
   #:taglib-file-free
   #:taglib-file-is-valid
   #:taglib-file-tag
   #:taglib-file-audioproperties
   #:taglib-file-save
   ;; Tag API
   #:taglib-tag-title
   #:taglib-tag-artist
   #:taglib-tag-album
   #:taglib-tag-comment
   #:taglib-tag-genre
   #:taglib-tag-year
   #:taglib-tag-track
   #:taglib-tag-set-title
   #:taglib-tag-set-artist
   #:taglib-tag-set-album
   #:taglib-tag-set-comment
   #:taglib-tag-set-genre
   #:taglib-tag-set-year
   #:taglib-tag-set-track
   #:taglib-tag-free-strings
   ;; Audio properties API
   #:taglib-audioproperties-length
   #:taglib-audioproperties-bitrate
   #:taglib-audioproperties-samplerate
   #:taglib-audioproperties-channels
   ;; Special convenience for ID3v2 functions
   #:taglib-id3v2-set-default-text-encoding
   #:taglib-property-set
   #:taglib-property-set-append
   #:taglib-property-keys
   #:taglib-property-get
   #:taglib-property-free
   #:property-keys))
