{ stdenv, lib, fetchFromGitHub, installShellFiles }:

stdenv.mkDerivation rec {
  pname = "gpufetch";
  version = "0.10";

  src = fetchFromGitHub {
    owner  = "Dr-Noob";
    repo   = "gpufetch";
    rev    = "v${version}";
    sha256 = "sha256-wQGfd9nrKOxVnJF2F1dPxTlKYD11Z8lnz60/iKL+uY8=";
  };

  nativeBuildInputs = [ installShellFiles ];

  installPhase = ''
    runHook preInstall

    install -Dm755 gpufetch   $out/bin/gpufetch
    install -Dm644 LICENSE    $out/share/licenses/gpufetch/LICENSE
    installManPage gpufetch.1

    runHook postInstall
  '';

  meta = with lib; {
    description = "Simple yet fancy GPU architecture fetching tool";
    license = licenses.mit;
    homepage = "https://github.com/Dr-Noob/gpufetch";
    platforms = platforms.linux;
    maintainers = with maintainers; [ Luflosi ];
  };
}
