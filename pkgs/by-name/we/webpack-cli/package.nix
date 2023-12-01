{ lib
, fetchFromGitHub
, fetchYarnDeps
, mkYarnPackage
, runCommand
, jq
}:

mkYarnPackage rec {
  pname = "webpack-cli";
  version = "5.1.4";

  src = fetchFromGitHub {
    owner = "webpack";
    repo = "webpack-cli";
    rev = "webpack-cli@${version}";
    hash = "sha256-OjehyUw54n7/CKbDTVFCtcUp88tJCLUlBCJBQRXoyZM=";
  };

  postPatch = ''
    ${jq}/bin/jq '.version = "${version}"' 'package.json' > 'package.json.tmp'
    mv 'package.json.tmp' 'package.json'
  '';

  postBuild = ''
    ls -la
    ls -la *
    rm 'node_modules/webpack-cli-monorepo'
    ln -s '../deps/webpack-cli-monorepo' 'node_modules/webpack-cli-monorepo'
    ls -la
    ls -la *
    ls -la deps/webpack-cli-monorepo
  '';

  meta = with lib; {
    description = "Webpack's Command Line Interface";
    homepage = "https://webpack.js.org/api/cli/";
    license = licenses.mit;
    maintainers = with maintainers; [ Luflosi ];
  };
}
