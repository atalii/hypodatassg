{ mkDerivation, base, blaze-html, cmark, directory, file-embed
, filepath, lib, optparse-applicative, parsec, template-haskell
, text
}:
mkDerivation {
  pname = "pnwhypodataunlimitedssg";
  version = "0.1.0.0";
  src = ./.;
  isLibrary = true;
  isExecutable = true;
  libraryHaskellDepends = [
    base blaze-html cmark directory file-embed filepath parsec
    template-haskell text
  ];
  executableHaskellDepends = [ base optparse-applicative ];
  homepage = "https://hypodata.tali.network/";
  license = "unknown";
  mainProgram = "hypodata-ssg";
}
