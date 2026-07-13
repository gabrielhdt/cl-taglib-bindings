(in-package #:cl-user)

(defpackage #:taglib
  (:use #:cl #:cffi)
  (:export
   #:call-with-iostream
   #:with-iostream
   #:taglib-file-is-valid
   #:file-tag
   #:file-audioproperties
   #:file-save
   #:unsupported-file-type-error
   #:unsupported-file-type-error-type
   #:call-with-file
   #:with-file
   #:call-with-file-iostream
   #:with-file-iostream
   ;; Tag API
   #:tag-title
   #:tag-artist
   #:tag-album
   #:tag-comment
   #:tag-genre
   #:tag-year
   #:tag-track
   #:tag-set-title
   #:tag-set-artist
   #:tag-set-album
   #:tag-set-comment
   #:tag-set-genre
   #:tag-set-year
   #:tag-set-track
   #:tag-free-strings
   ;; Audio properties API
   #:audioproperties-length
   #:audioproperties-bitrate
   #:audioproperties-samplerate
   #:audioproperties-channels
   ;; Special convenience for ID3v2 functions
   #:taglib-id3v2-set-default-text-encoding
   ;; Properties API
   #:property-keys
   #:property-get
   #:property-set
   #:property-set-append))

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
      (unwind-protect (funcall f iostream)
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

(defun supported-file-type-p (k)
  (member k
          (list :mpeg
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
                :matroska)))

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

(defcfun ("taglib_file_tag" file-tag) (:pointer (:struct taglib-tag))
  "Returns a pointer to the tag associated with this file. This will
   be freed automatically when the file is freed."
  (file (:pointer (:struct taglib-file))))

(defcfun ("taglib_file_audioproperties" file-audioproperties)
    (:pointer (:struct taglib-audioproperties))
  "Returns a pointer to the audio properties associated with this
file. This will be freed automatically when the file is freed."
  (file (:pointer (:struct taglib-file))))

(defcfun ("taglib_file_save" file-save) :boolean
  "Saves a file to disk."
  (file (:pointer (:struct taglib-file))))

(define-condition unsupported-file-type-error (error)
  ((file-type :initarg :type
              :reader unsupported-file-type-error-type
              :type keyword))
  (:documentation "Condition raised when a not supported file type is
given to CALL-WITH-FILE or WITH-FILE."))

;; TODO add possibility to raise a file-error condition when the file
;; isn't valid
(defun call-with-file (f filename &key type (if-not-readable :error))
  "Run a function on some file

Arguments and Values:

F --- a function designator
FILENAME --- a string designator
TYPE --- a keyword symbol
IF-NOT-READABLE --- a keyword symbol or nil

Description:

Call the function F on the taglib-file obtained from FILENAME if the
resulting file is valid according to TAGLIB-FILE-IS-VALID. Otherwise,
F is called on NIL if IF-NOT-READABLE is NIL and a file-type
error is raised if IF-NOT-READABLE is :error (the default).

The keyword TYPE indicates the type of the audio file (e.g. mp3, flac,
etc.).  When it is not given, the library guesses the file type.
If the TYPE keyword isn't a valid file type, a condition
UNSUPPORTED-FILE-TYPE-ERROR is raised. If the TYPE keyword doesn't
match the actual type of the file, attempts to read or write the tags
will cause segmentation faults."
  (let ((file
          (if type
              (progn
                (unless (supported-file-type-p type)
                  (error 'unsupported-file-type-error :type type))
                (taglib-file-new-type filename type))
              (taglib-file-new filename))))
    (unwind-protect (funcall f
                             (if (taglib-file-is-valid file)
                                 file
                                 (when (eq :error if-not-readable)
                                   (error 'file-error :pathname filename))))
      (taglib-file-free file))))

;;; NOTE
;; Although the API says that if FILE cannot be opened, it returns the
;; NULL pointer, it appears not to be the case, so we explicitly check
;; the returned pointer designates a valid file using
;; TAGLIB-FILE-IS-VALID in CALL-WITH-FILE
;;
;; For instance, if I'm correct, this should be the expected behaviour
;; (cffi:null-pointer-p (taglib-file-new "something/that/doesnt/exist.flac"))
;; but this returns nil.

(defmacro with-file ((filename var &key type (if-not-readable :error)) &body body)
  "Like CALL-WITH-FILE but in macro form.

(with-file (f v)
  (taglib-is-valid-file v))
&equiv;
(call-with-file (lambda (v)
                  (taglib-is-valid-file v))
                f)."
  `(call-with-file (lambda (,var)
                     ,@body)
                   ,filename
                   :type ,type
                   :if-not-readable ,if-not-readable))

(define-condition iostream-error (error)
  ((iostream :initarg :address
             :reader iostream-error-address
             :type (integer 0)))
  (:documentation "Condition raised when the file generated from an IOSTREAM
isn't valid. The address of the stream can be accessed with
IOSTREAM-ERROR-ADDRESS."))

(defun call-with-file-iostream (f iostream &key (if-not-readable :error))
  "Run a function on some in-memory data.

Arguments and Values:

F --- a function designator
IOSTREAM --- an iostream
IF-NOT-READABLE --- NIL or a keyword symbol

Description:

Call the function F on the taglib-file obtained through the IOSTREAM if
the file is valid according to TAGLIB-FILE-IS-VALID.
If it isn't valid, either call F on NIL if IF-NOT-READABLE is NIL,
otherwise, when IF-NOT-READABLE is :error, raise a FILE-ERROR condition.
The file is automatically freed."
  (let ((file (taglib-file-new-iostream iostream)))
    (unwind-protect (funcall f
                             (if (taglib-file-is-valid file)
                                 file
                                 (when (eq :error if-not-readable)
                                   (error 'iostream-error
                                          :address (pointer-address iostream)))))
      (taglib-file-free file))))

(defmacro with-file-iostream ((iostream var &key (if-not-readable :error)) &body body)
  "Like CALL-WITH-FILE-IOSTREAM but in macro form."
  `(call-with-file-iostream (lambda (,var)
                              ,@body)
                            ,iostream
                            :if-not-readable ,if-not-readable))

;;; Tag API

(defcfun ("taglib_tag_title" tag-title) :string
  "Returns a string with this tag's title.

Notes:

By default this string should be UTF8 encoded and its memory should be
freed using taglib_tag_free_strings()."
  (tag (:pointer (:struct taglib-tag))))

(defcfun ("taglib_tag_artist" tag-artist) :string
  "Returns a string with this tag's artist.

Notes:

By default this string should be UTF8 encoded and its memory should be
freed using taglib_tag_free_strings()."
  (tag (:pointer (:struct taglib-tag))))

(defcfun ("taglib_tag_album" tag-album) :string
  "Returns a string with this tag's album name.

Notes:

By default this string should be UTF8 encoded and its memory should be
freed using taglib_tag_free_strings()."
  (tag (:pointer (:struct taglib-tag))))

(defcfun ("taglib_tag_comment" tag-comment) :string
  "Returns a string with this tag's comment.

Notes:

By default this string should be UTF8 encoded and its memory should be
freed using taglib_tag_free_strings()."
  (tag (:pointer (:struct taglib-tag))))

(defcfun ("taglib_tag_genre" tag-genre) :string
  "Returns a string with this tag's genre.

Notes:

By default this string should be UTF8 encoded and its memory should be
freed using taglib_tag_free_strings()."
  
  (tag (:pointer (:struct taglib-tag))))

(defcfun ("taglib_tag_year" tag-year) :uint
  "Returns the tag's year or 0 if the year is not set."
  (tag (:pointer (:struct taglib-tag))))

(defcfun ("taglib_tag_track" tag-track) :uint
  "Returns the tag's track number or 0 if the track number is not set."
  (tag (:pointer (:struct taglib-tag))))

(defcfun ("taglib_tag_set_title" tag-set-title) :void
  "Sets the tag's title.

Notes:

By default this string should be UTF8 encoded."
  (tag (:pointer (:struct taglib-tag)))
  (title :string))

(defcfun ("taglib_tag_set_artist" tag-set-artist) :void
  "Sets the tag's artist.

Notes:

By default this string should be UTF8 encoded."
  (tag (:pointer (:struct taglib-tag)))
  (artist :string))

(defcfun ("taglib_tag_set_album" tag-set-album) :void
  "Sets this tag's album.

Notes:

By default this string should be UTF8 encoded."
  (tag (:pointer (:struct taglib-tag)))
  (album :string))

(defcfun ("taglib_tag_set_comment" tag-set-comment) :void
  "Sets this tag's comment.

Notes:

By default this string should be UTF8 encoded."
  (tag (:pointer (:struct taglib-tag)))
  (comment :string))

(defcfun ("taglib_tag_set_genre" tag-set-genre) :void
  "Sets this tag's genre.

Notes:

By default this string should be UTF8 encoded."
  (tag (:pointer (:struct taglib-tag)))
  (genre :string))

(defcfun ("taglib_tag_set_year" tag-set-year) :void
  "Sets this tag's year. 0 indicates that this field should be
cleared."
  (tag (:pointer (:struct taglib-tag)))
  (year :uint))

(defcfun ("taglib_tag_set_track" tag-set-track) :void
  "Sets the tag's track number. 0 indicates that this field should be
cleared."
  (tag (:pointer (:struct taglib-tag)))
  (track :uint))

(defcfun "taglib_tag_free_strings" :void
  "Frees all of the strings that have been created by the tag.")

;;; Audio properties API

(defcfun ("taglib_audioproperties_length" audioproperties-length) :int
  "Returns the length of the file in seconds."
  (audioproperties (:pointer (:struct taglib-audioproperties))))

(defcfun ("taglib_audioproperties_bitrate" audioproperties-bitrate) :int
  "Returns the bitrate of the file in kb/s."
  (audioproperties (:pointer (:struct taglib-audioproperties))))

(defcfun ("taglib_audioproperties_samplerate" audioproperties-samplerate) :int
  "Returns the sample rate of the file in Hz."
  (audioproperties (:pointer (:struct taglib-audioproperties))))

(defcfun ("taglib_audioproperties_channels" audioproperties-channels) :int
  "Returns the number of channels in the audio stream."
  (audioproperties (:pointer (:struct taglib-audioproperties))))

;;; Special convenience ID3v2 functions

(defcenum taglib-id3v2-encoding
  :latin1
  :utf16
  :utf16be
  :utf8
  :encoding)

(defcfun "taglib_id3v2_set_default_text_encoding" :void
  "This sets the default encoding for ID3v2 frames that are written to
tags."
  (encoding taglib-id3v2-encoding))

;;; Properties API

(defcfun "taglib_property_set" :void
  "Sets the property PROP with VALUE. Use VALUE = NULL to remove the
property."
  (file (:pointer (:struct taglib-file)))
  (prop :string)
  (value :string))

(defcfun "taglib_property_set_append" :void
  "Appends VALUE to the property PROP (sets it if non-existing).
Use value = NULL to remove all values associated with the property."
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
  "Frees the NULL terminated array PROPS and the C-strings it
contains."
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
  "Get the value(s) of property PROP. It returns a list of values."
  (typep prop 'string)
  (let ((p (taglib-property-get file prop)))
    (prog1 (list-of-null-terminated-c-array p)
      (taglib-property-free p))))

(defun property-set (file prop val)
  "Sets the property PROP with VALUE. Use the value NIL to remove the
property."
  (taglib-property-set file prop (or val (null-pointer))))

(defun property-set-append (file prop val)
  "Appends VALUE to the property PROP (sets if non-existing). Use the
value NIL to remove all values associated with the property."
  (taglib-property-set-append file prop (or val (null-pointer))))

;;; Complex Properties API

;; TODO
