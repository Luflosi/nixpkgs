{
  lib,
  buildNpmPackage,
  fetchFromGitHub,
  callPackage,
  runCommand,
  prefetch-npm-deps,
}:

buildNpmPackage (finalAttrs: {
  pname = "postcss-cli";
  version = "11.0.1";

  src = fetchFromGitHub {
    owner = "postcss";
    repo = "postcss-cli";
    rev = finalAttrs.version;
    hash = "sha256-47OklUatlbunv3FcS816nZhWlbGjeZb7Vg6891fp2Gs=";
  };

  npmDepsHash = "sha256-/4TcqfBnK8XIsTvxDaQrzOGVuRA+y3dZR3N7haDGARk=";

  postPatch = ''
    cp '${./package-lock.json}' 'package-lock.json'
  '';

  dontNpmBuild = true;
  dontNpmPrune = true;

  passthru.tests = {
    simple-execution = callPackage ./tests/simple-execution.nix {
      postcss-cli = finalAttrs.finalPackage;
    };
  };

  meta = with lib; {
    changelog = "https://github.com/postcss/postcss-cli/blob/${src.rev}/CHANGELOG.md";
    description = "CLI for postcss";
    homepage = "https://github.com/postcss/postcss-cli";
    license = licenses.mit;
    mainProgram = "postcss";
    maintainers = with maintainers; [ Luflosi ];
  };
})
