{ lib
, buildPythonPackage
, pythonOlder
, fetchFromGitHub
#, webpack-cli
, pythonRelaxDepsHook
, sphinx
, beautifulsoup4
, sphinx-basic-ng
, nodePackages
}:

buildPythonPackage rec {
  pname = "furo";
  version = "2023.09.10";
  format = "flit";
  disable = pythonOlder "3.7";

  src = fetchFromGitHub {
    owner = "pradyunsg";
    repo = "furo";
    rev = version;
    hash = "";
  };

  nativeBuildInputs = [
    nodePackages.webpack-cli
    sphinx
    beautifulsoup4
  ];

  pythonRelaxDeps = [
    "sphinx"
  ];

  propagatedBuildInputs = [
    sphinx
    beautifulsoup4
    sphinx-basic-ng
  ];

  preBuild = ''
    mkdir node_modules
    ln -s '${nodePackages.css-loader}/lib/node_modules/css-loader' 'node_modules/css-loader'
    ln -s '${nodePackages.postcss-loader}/lib/node_modules/postcss-loader' 'node_modules/postcss-loader'
    ln -s '${nodePackages.sass-loader}/lib/node_modules/sass-loader' 'node_modules/sass-loader'
    ln -s '${nodePackages."normalize.css"}/lib/node_modules/normalize.css' 'node_modules/normalize.css'
    webpack-cli
  '';

  installCheckPhase = ''
    # furo was built incorrectly if this directory is empty
    # Ignore the hidden file .gitignore
    cd "$out/lib/python"*
    if [ "$(ls 'site-packages/furo/theme/furo/static/' | wc -l)" -le 0 ]; then
      echo 'static directory must not be empty'
      exit 1
    fi
    cd -
  '';

  pythonImportsCheck = [
    "furo"
  ];

  meta = with lib; {
    description = "A clean customizable documentation theme for Sphinx";
    homepage = "https://github.com/pradyunsg/furo";
    changelog = "https://github.com/pradyunsg/furo/blob/${version}/docs/changelog.md";
    license = licenses.mit;
    maintainers = with maintainers; [ Luflosi ];
  };
}
