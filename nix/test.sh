#!/bin/sh

export CL_SOURCE_REGISTRY="$(pwd)//"
rlwrap sbcl --load nix/test.lisp $*
