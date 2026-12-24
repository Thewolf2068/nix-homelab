{ lib, stdenvNoCC, inputs }:

stdenvNoCC.mkDerivation {
  pname = "rom-converto";
  version = "0.25.0";

  src = inputs.rom-converto;

  dontUnpack = true;

  installPhase = ''
    install -Dm755 $src $out/bin/rom-converto
  '';

  meta = {
    description = "Convert, compress, decompress, encrypt and decrypt ROMs";
    homepage = "https://github.com/DevYukine/rom-converto";
    license = lib.licenses.mit;
    mainProgram = "rom-converto";
    platforms = [ "aarch64-linux" ];
  };
}
