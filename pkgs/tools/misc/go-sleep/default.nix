{ lib
, buildGoPackage
, fetchFromGitHub
}:

buildGoPackage rec {
  pname = "go-sleep";
  version = "unstable-2015-06-06";

  goPackagePath = "github.com/chriscool/go-sleep";

  src = fetchFromGitHub {
    owner = "chriscool";
    repo = "go-sleep";
    rev = "743ab5f1bb487edf1772bc29ca0bdf572b40785e";
    sha256 = "sha256-FSIpVx0o8hGWqO1gdMH/mU3xzAI4hDMrPo3feTTw8gI=";
  };

  meta = with lib; {
    description = "Unix util to sleep for some milliseconds";
    homepage = "https://github.com/chriscool/go-sleep";
    license = licenses.mit;
    platforms = platforms.unix;
    maintainers = with maintainers; [ Luflosi ];
  };
}
