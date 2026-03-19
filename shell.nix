{
  pkgs ? import <nixpkgs> { },
}:
let
  libpath = pkgs.lib.makeLibraryPath [
    pkgs.kdePackages.taglib
  ];
in
pkgs.mkShell {
  packages = [
    pkgs.kdePackages.taglib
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
