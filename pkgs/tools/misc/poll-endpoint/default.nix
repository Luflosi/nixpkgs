{ lib
, buildGoPackage
, fetchFromGitHub
}:

buildGoPackage rec {
  pname = "pollEndpoint";
  version = "unstable-2016-09-30";

  goPackagePath = "github.com/whyrusleeping/pollEndpoint";

  src = fetchFromGitHub {
    owner = "whyrusleeping";
    repo = "pollEndpoint";
    rev = "e095275738b1efdd8140fef2924c06db9e7655e8";
    sha256 = "sha256-nT661gQBj0vOQhrGqiTe9+JggSUGoFYL5zB9Nh1yfsc=";
  };

  goDeps = ./deps.nix;

  meta = with lib; {
    description = "A helper utility that waits for a http endpoint to be reachable and return with http.StatusOK";
    homepage = "https://github.com/whyrusleeping/pollEndpoint";
    license = licenses.mit;
    platforms = platforms.unix;
    maintainers = with maintainers; [ Luflosi ];
  };
}
