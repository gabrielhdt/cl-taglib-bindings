# `cl-taglib-bindings`: Lisp [Taglib](https://taglib.org) bindings

Copyright Gabriel Hondet 2026

Read and write metadata of audio files using Common Lisp.

This library is a subset of the [Taglib](https://taglib.org)
library. Most tag operations that don't depend on file types of
[taglib](https://taglib.org) are available in `cl-taglib-bindings`.
It is similar to [this taglib](https://github.com/mv2devnul/taglib).

You are free to copy, modify and distribute this library under the terms
of the Apache license. See the [LICENSE](./LICENSE) file for details.

## Limitations

The _Complex properties API_ isn't implemented yet.

## Getting started

The library depends on

- some lisp implementation (SBCL has been tested)
- ASDF
- [Taglib](https://taglib.org)
- [CFFI](https://cffi.common-lisp.dev) (available in Quicklisp)
- trivial-features (available in Quicklisp)

It can be installed like any Common Lisp libraries using ASDF.

## Contact

If you found a bug, want to ask for help, start a discussion or say hello
please use the
[issue tracker](https://forge.tedomum.net/dimucolor/cl-taglib-bindings/issues).

## LLM Policy

No LLM nor AI has been used to develop `cl-taglib-bindings`. Generative AI
or LLM based contributions are forbidden.

[AIA No AI v1.0](https://aiattribution.github.io/statements/AIA-No-AI-v1.0)

