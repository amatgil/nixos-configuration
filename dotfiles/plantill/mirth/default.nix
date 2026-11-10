# build with: nix-build -A package
# shell with: nix-shell -A devShell
#   (the devShell includes the package!)
{ pkgs ? import <nixpkgs> {} }:
let
  paquets = with pkgs; [clang SDL2 pkg-config];
  mirth = pkgs.stdenv.mkDerivation {
    name = "mirth";
    src = fetchGit {
      url = "https://git.sr.ht/~typeswitch/mirth";
    };
    system = "x86_64-linux";
    buildInputs = paquets;

    # hardeningDisable = [ "fortify" ]; <- for when using gcc
    buildPhase = ''
      make CC=clang
    '';

    installPhase = ''
      mkdir -p $out/bin
      mkdir -p $out/lib
      cp bin/mirth2 $out/bin/mirth
      cp -r lib/ $out/lib/
    '';
  };
in {
  devShell = pkgs.mkShell {
    buildInputs = paquets ++ [mirth];
    env = {
      LIBCLANG_PATH = "${pkgs.libclang.lib}/lib";
      LD_LIBRARY_PATH = "${pkgs.lib.makeLibraryPath paquets}";
    };
  };
  package = mirth;
}
