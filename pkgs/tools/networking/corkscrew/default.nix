{ lib, stdenv, fetchFromGitHub, autoreconfHook }:

stdenv.mkDerivation rec {
  pname = "corkscrew";
  version = "2.0";
  src = fetchFromGitHub {
    owner = "bryanpkc";
    repo = "corkscrew";
    rev = "e351bdaa911b102094e8c9c50e7fafcf4e660a47"; # Latest git tag marks a commit from Aug 2016
    hash = "sha256-bRVh/0EKuXsr577AbO/PdoKe0u0RuggFbcB0+jDyMkE=";
  };

  nativeBuildInputs = [ autoreconfHook ];

  meta = with lib; {
    homepage = "https://github.com/bryanpkc/corkscrew";
    description = "A tool for tunneling SSH through HTTP proxies";
    license = lib.licenses.gpl2Only;
    platforms = platforms.unix;
    mainProgram = "corkscrew";
  };
}

