{ stdenv
, lib
, fetchFromGitHub
}:

stdenv.mkDerivation rec {
  pname = "throttle";
  version = "1.2";

  src = fetchFromGitHub {
    owner = "xorgy";
    repo = "throttle";
    rev = "ddf169081e4860cb7bdf4e257abbad7674d5d949";
    hash = "sha256-xtTBlI4HY4o8MoynAdCd1VGncrrmvzSp9v9lAXi59aU=";
  };

  meta = with lib; {
    homepage = "https://web.archive.org/web/20121111163443/http://klicman.org/throttle/";
    description = "Copies the standard input to the standard output while limiting bandwidth to the specified maximum";
    license = licenses.gpl2Only;
    maintainers = with maintainers; [ Luflosi ];
    platforms = platforms.all;
  };
}
