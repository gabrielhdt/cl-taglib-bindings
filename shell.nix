{
  pkgs ? import <nixpkgs> { },
}:
let
  libpath = pkgs.lib.makeLibraryPath [
    pkgs.taglib_1
  ];
in
pkgs.mkShell {
  packages = [
    pkgs.taglib_1
    pkgs.rlwrap
    (pkgs.sbcl.withPackages (ps: [
      ps.cffi
      ps.parachute
      ps.trivial-features
    ]))
  ];
  shellHook = ''
  export LD_LIBRARY_PATH="${libpath}:$LD_LIBRARY_PATH"
  '';
}
