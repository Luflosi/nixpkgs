{ stdenv, fetchFromGitHub, perl, installShellFiles }:

stdenv.mkDerivation rec {
  pname = "ionice";
  version = "1";

  src = fetchFromGitHub {
    owner = "DrHyde";
    repo = "ionice-MacOS";
    rev = "release-${version}";
    sha256 = "sha256-7gtAPQfxZuPQB7xglIYn64UVxZ2Y5XUsfi7qPH2OEyw=";
  };

  nativeBuildInputs = [
    perl # for pod2man
    installShellFiles
  ];

  postPatch = ''
    substituteInPlace Makefile \
      --replace gcc ${stdenv.cc}/bin/cc
  '';

  dontConfigure = true;

  installPhase = ''
    runHook preInstall
    install -m 0755 ionice $out/bin
    installManPage 'ionice.1'
    runHook postInstall
  '';

  meta = {
    homepage = "https://github.com/DrHyde/ionice-MacOS";
    description = "A simple implementation of ionice for macOS.";
    platforms = stdenv.lib.platforms.darwin;
    license = stdenv.lib.licenses.gpl2;
    maintainers = [ stdenv.lib.maintainers.Luflosi ];
  };
}
