{ lib
, buildNpmPackage
, fetchFromGitHub
, runCommand
, prefetch-npm-deps
}:

buildNpmPackage rec {
  pname = "postcss-cli";
  version = "10.1.0";

  src = fetchFromGitHub {
    owner = "postcss";
    repo = "postcss-cli";
    rev = version;
    hash = "sha256-lzjgc+F/7IV6yoe44F7tGoIufRwUTtaXCd4ecDRti0Q=";
  };

  #npmDepsHash = "sha256-LBr/Gwe7bazEaUltw/5d0a257vRZq0oUGeYEZqhaMBc=";
  npmDepsHash = "sha256-LBr/Gwe7bazEaUltw/5d0a257vRZq0oUGeYEZqhaMBc=";

  postPatch = ''
    cp '${./package-lock.json}' 'package-lock.json'
  '';

  meta = with lib; {
    changelog = "https://github.com/postcss/postcss-cli/blob/${src.rev}/CHANGELOG.md";
    description = "CLI for postcss";
    homepage = "https://github.com/postcss/postcss-cli";
    license = licenses.mit;
    mainProgram = "postcss";
    maintainers = with maintainers; [ Luflosi ];
  };
}
