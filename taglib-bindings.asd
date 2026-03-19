(asdf:defsystem "taglib-bindings"
  :name "taglib-bindings"
  :version "0.1.0"
  :depends-on ("cffi" "trivial-features")
  :components ((:file "packages")
               (:file "glue" :depends-on ("packages")))
  :in-order-to ((test-op (test-op "taglib-bindings/test"))))

(asdf:defsystem "taglib-bindings/test"
  :depends-on ("taglib-bindings" "parachute")
  :components ((:file "test"))
  :perform (asdf:test-op (op c)
                         (uiop:symbol-call :parachute :test :taglib.test)))
