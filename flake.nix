{
  inputs.nixpkgs.url = "github:nixos/nixpkgs";

  outputs =
    {
      self,
      nixpkgs,
    }:
    let
      systems = nixpkgs.lib.systems.flakeExposed;
      forAllSystems = nixpkgs.lib.genAttrs systems;
      define = f: forAllSystems (system: f nixpkgs.legacyPackages.${system});
    in
    {
      packages = define (pkgs: {
        default = pkgs.haskellPackages.callPackage ./default.nix { };
      });
    }
    // {
      lib = {
        buildSite =
          {
            src,
            hypodatassg,
            pname ? "pnwssg-site",
            version,
            stdenv,
          }:
          stdenv.mkDerivation {
            inherit pname version src;

            buildPhase = ''
              hypodata-ssg $src/ -d $out
            '';

            buildInputs = [ hypodatassg ];
          };
      };
    };
}
