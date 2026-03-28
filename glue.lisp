(in-package #:taglib)

(define-foreign-library libtag
  (:unix (:or "libtag_c.so.2.1.1" "libtag_c.so.2" "libtag_c.so"))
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

(defun call-with-iostream (f data)
  "Call a function on some data.

Arguments and Values:

F --- a function designator
DATA --- a vector of (signed-byte 8)

Description:

The function F is called on the iostream generated from the vector.
The vector is freed after the function is evaluated."
  (with-pointer-to-vector-data (ptr data)
    (let ((iostream (taglib-memory-iostream-new ptr (length data))))
      (prog1 (funcall f iostream)
        (taglib-iostream-free iostream)))))

(defmacro with-iostream ((data var) &body body)
  "Execute code with an iostream in context.

This is a macro wrapper for CALL-WITH-IOSTREAM.

Examples:

(with-iostream (d v)
  (taglib-file-is-valid v))
=
(call-with-iostream (lambda (v)
                      (taglib-file-is-valid v))
                    d)"
  `(call-with-iostream (lambda (,var)
                         ,@body)
                       ,data))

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

(defcfun "taglib_file_new" (:pointer (:struct taglib-file))
  (filename :string))

#+windows
(defcfun "taglib_file_new_wchar" (:pointer (:struct taglib-file))
  (filename :string))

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
  "True if the file is open and readable and valid information for the
Tag and / or AudioProperties was found."
  (file (:pointer (:struct taglib-file))))

(defcfun "taglib_file_tag" (:pointer (:struct taglib-tag))
  "Returns a pointer to the tag associated with this file. This will
   be freed automatically when the file is freed."
  (file (:pointer (:struct taglib-file))))

(defcfun "taglib_file_audioproperties" (:pointer (:struct taglib-audioproperties))
  "Returns a pointer to the audio properties associated with this
file. This will be freed automatically when the file is freed."
  (file (:pointer (:struct taglib-file))))

(defcfun "taglib_file_save" :boolean
  "Saves a file to disk."
  (file (:pointer (:struct taglib-file))))

;; TODO determine what to do with Windows wchar

(defun call-with-file (f filename &optional type)
  (let ((file
          (if type
              (taglib-file-new-type filename type)
              (taglib-file-new filename))))
    (prog1 (funcall f file)
      (taglib-file-free file))))

(defmacro with-file ((filename var &optional type) &body body)
  `(call-with-file (lambda (,var)
                     ,@body)
                   ,filename
                   ,type))

(defun call-with-file-iostream (f iostream)
  (let ((file (taglib-file-new-iostream iostream)))
    (prog1 (funcall f file)
      (taglib-file-free file))))

(defmacro with-file-iostream ((iostream var) &body body)
  `(call-with-file-iostream (lambda (,var)
                              ,@body)
                            ,iostream))

;;; Tag API

(defcfun "taglib_tag_title" :string
  (tag (:pointer (:struct taglib-tag))))

(defcfun "taglib_tag_artist" :string
  (tag (:pointer (:struct taglib-tag))))

(defcfun "taglib_tag_album" :string
  (tag (:pointer (:struct taglib-tag))))

(defcfun "taglib_tag_comment" :string
  (tag (:pointer (:struct taglib-tag))))

(defcfun "taglib_tag_genre" :string
  (tag (:pointer (:struct taglib-tag))))

(defcfun "taglib_tag_year" :uint
  (tag (:pointer (:struct taglib-tag))))

(defcfun "taglib_tag_track" :uint
  (tag (:pointer (:struct taglib-tag))))

(defcfun "taglib_tag_set_title" :void
  (tag (:pointer (:struct taglib-tag)))
  (title :string))

(defcfun "taglib_tag_set_artist" :void
  (tag (:pointer (:struct taglib-tag)))
  (artist :string))

(defcfun "taglib_tag_set_album" :void
  (tag (:pointer (:struct taglib-tag)))
  (album :string))

(defcfun "taglib_tag_set_comment" :void
  (tag (:pointer (:struct taglib-tag)))
  (comment :string))

(defcfun "taglib_tag_set_genre" :void
  (tag (:pointer (:struct taglib-tag)))
  (genre :string))

(defcfun "taglib_tag_set_year" :void
  (tag (:pointer (:struct taglib-tag)))
  (year :uint))

(defcfun "taglib_tag_set_track" :void
  (tag (:pointer (:struct taglib-tag)))
  (track :uint))

(defcfun "taglib_tag_free_strings" :void)

;;; Audio properties API

(defcfun "taglib_audioproperties_length" :int
  "Returns the length of the file in seconds."
  (audioproperties (:pointer (:struct taglib-audioproperties))))

(defcfun "taglib_audioproperties_bitrate" :int
  "Returns the bitrate of the file in kb/s."
  (audioproperties (:pointer (:struct taglib-audioproperties))))

(defcfun "taglib_audioproperties_samplerate" :int
  (audioproperties (:pointer (:struct taglib-audioproperties))))

(defcfun "taglib_audioproperties_channels" :int
  (audioproperties (:pointer (:struct taglib-audioproperties))))

;;; Special convenience ID3v2 functions

(defcenum taglib-id3v2-encoding
  :latin1
  :utf16
  :utf16be
  :utf8
  :encoding)

(defcfun "taglib_id3v2_set_default_text_encoding" :void
  (encoding taglib-id3v2-encoding))

;;; Properties API

(defcfun "taglib_property_set" :void
  (file (:pointer (:struct taglib-file)))
  (prop :string)
  (value :string))

(defcfun "taglib_property_set_append" :void
  (file (:pointer (:struct taglib-file)))
  (prop :string)
  (value :string))

(defcfun "taglib_property_keys" (:pointer (:pointer :char))
  "Get the keys of the property map

Return NULL terminated array of C-strings (char *), only NULL if empty.
It must be freed by the client using taglib_property_free()."
  (file (:pointer (:struct taglib-file))))

(defcfun "taglib_property_get" (:pointer (:pointer :char))
  "Get value(s) of a property PROP.

Return NULL terminated array of C-strings (char*), only NULL if empty.
It must be freed by the client using taglib_property_free()."
  (file (:pointer (:struct taglib-file)))
  (prop :string))

(defcfun "taglib_property_free" :void
  (props (:pointer (:pointer :char))))

;; Lispy interface for properties

(defun list-of-null-terminated-c-array* (ptr &optional (i 0))
  (let ((v (mem-aref ptr :pointer i)))
    (unless (null-pointer-p v)
      (cons (foreign-string-to-lisp v)
            (list-of-null-terminated-c-array* ptr (1+ i))))))

(defun list-of-null-terminated-c-array (ptr)
  "When PTR points to a C array of strings terminated by the NULL pointer,
convert it to a list of strings."
  (unless (null-pointer-p ptr)
    (list-of-null-terminated-c-array* ptr)))

(defun property-keys (file)
  "Get the keys of the file as a list of strings."
  (let* ((keys (taglib-property-keys file))
         (res (list-of-null-terminated-c-array keys)))
    (taglib-property-free keys)
    res))

(defun property-get (file prop)
  (typep prop 'string)
  (let* ((p (taglib-property-get file prop))
         ;; TODO use prog1
         (res (list-of-null-terminated-c-array p)))
    (taglib-property-free p)
    res))

(defun property-set (file prop val)
  (taglib-property-set file prop (or val (null-pointer))))

(defun property-set-append (file prop val)
  (taglib-property-set-append file prop (or val (null-pointer))))

;;; Complex Properties API

;; TODO
