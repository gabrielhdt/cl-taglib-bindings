(load (sb-ext:posix-getenv "ASDF"))
(asdf:test-system 'taglib-bindings)
