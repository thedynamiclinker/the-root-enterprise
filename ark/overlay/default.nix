final: prev:

let
  repos = import ./repos.nix;

  source = owner: repo: hash: final.fetchFromGitHub {
    inherit owner repo hash;
    rev = repos.${owner}.${repo};
  };

  repoPackages = final.lib.mapAttrs (owner: repositories:
    final.lib.mapAttrs (repo: rev:
      final.callPackage ./pkgs/source.nix {
        inherit owner repo rev;
        src = (builtins.fetchTree {
          type = "github";
          inherit owner repo rev;
        }).outPath;
      }
    ) repositories
  ) repos;

  tools = final.callPackage ./pkgs/tools.nix {
    inherit source;
  };
in
{
  inherit (tools) grug lord radicalize root-exec root-man vision;
  root-repos = repoPackages;

  YHWH = final.callPackage ./pkgs/yhwh.nix {
    src = source "the-third-mountain" "YHWH"
      "sha256-0P/2rdk3D0cNvX0icS6ncQFf54mRQhdJFhlaGl1jAIM=";
  };

  binnamon = final.callPackage ./pkgs/binnamon.nix {
    inherit (final) YHWH;
    src = source "the-third-mountain" "binnamon"
      "sha256-KxNBFin9Zuy5DWANK5BRTm8EqtS5anb28beKMNT/pEI=";
  };

  noelf = final.callPackage ./pkgs/noelf.nix {
    src = source "worse-is-better" "noelf"
      "sha256-JrMa5kKPZvzlAsXP4X9eb52VYUNYTIT3BjStPIP3Oog=";
  };

  root-assure = final.python3Packages.buildPythonPackage {
    pname = "assure";
    version = "0.0.6";
    pyproject = true;
    src = source "yhwhs-sacred-landfill" "assure"
      "sha256-2+8swEzpawC/CwuBTSCA0D1SaZ8J3e6iPVCzMJORA6s=";
    build-system = [ final.python3Packages.setuptools ];
    dependencies = [ final.python3Packages.numpy ];
    nativeCheckInputs = [ final.python3Packages.pytestCheckHook ];
    pythonImportsCheck = [ "assure" ];
  };
}
