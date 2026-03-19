(in-package #:taglib)

(define-foreign-library libtag
  (:unix (:or "libtag_c.so.0" "libtag_c.so"))
  (t (:default "libtag_c")))

(use-foreign-library libtag)

;; The macro BOOL is int in the source code. We'll use the :boolean there

(defcstruct taglib-file
  (dummy :int))
(defcstruct taglib-tag
  (dummy :int))
(defcstruct taglib-audioproperties
  (dummy :int))
(defcstruct taglib-iostream
  (dummy :int))

(defcfun "taglib_set_strings_unicode" :void
  (unicode :boolean))

(defcfun "taglib_set_string_management_enabled" :void
  (management :boolean))

(defcfun "taglib_free" :void
  (pointer (:pointer :void)))

;;; Stream API

(defcfun "taglib_memory_iostream_new" (:pointer (:struct taglib-iostream))
  (data (:pointer :char))
  (size :uint))

(defcfun "taglib_iostream_free" :void
  (stream (:pointer (:struct taglib-iostream))))

;;; File API

(defcenum taglib-file-type
  :mpeg
  :oggvorbis
  :flac
  :mpc
  :oggflac
  :wavpack
  :speex
  :trueaudio
  :mp4
  :asf
  :aiff
  :wav
  :ape
  :it
  :mod
  :s3m
  :xm
  :opus
  :dsf
  :dsdiff
  :shorten
  :matroska)

#-windows
(defcfun "taglib_file_new" (:pointer (:struct taglib-file))
  (filename :string))

#+windows
(defcfun "taglib_file_new_wchar" (:pointer (:struct taglib-file))
  (filename :string))

#-windows
(defcfun "taglib_file_new_type" (:pointer (:struct taglib-file))
  (filename :string)
  (type taglib-file-type))

#+windows
(defcfun "taglib_file_new_type_wchar" (:pointer (:struct taglib-file))
  (filename :string)
  (type taglib-file-type))

(defcfun "taglib_file_new_iostream" (:pointer (:struct taglib-file))
  (stream (:pointer (:struct taglib-iostream))))

(defcfun "taglib_file_free" :void
  (file (:pointer (:struct taglib-file))))

(defcfun "taglib_file_is_valid" :boolean
  (file (:pointer (:struct taglib-file))))

(defcfun "taglib_file_tag" (:pointer (:struct  taglib-tag))
  (file (:pointer (:struct taglib-file))))

(defcfun "taglib_audio_properties" (:pointer (:struct taglib-audioproperties))
  (file (:pointer (:struct taglib-file))))

(defcfun "taglib_file_save" :boolean
  (file (:pointer (:struct taglib-file))))

;;; Tag API

(defcfun "taglib_tag_title" :string
  (tag (:pointer (:struct taglib-tag))))

(defcfun "taglib_tag_set_title" :void
  (tag (:pointer (:struct taglib-tag)))
  (title :string))
