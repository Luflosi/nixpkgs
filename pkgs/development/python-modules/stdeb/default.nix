{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  setuptools,
  wheel,
  ruff,
}:

buildPythonPackage rec {
  pname = "stdeb";
  version = "0.11.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "astraw";
    repo = "stdeb";
    rev = "release-${version}";
    hash = "sha256-63IXPYVOIutsn4cVQzxoHF/3R1z6FG+gdm4r5zHaVoE=";
  };

  build-system = [
    setuptools
    wheel
  ];

  dependencies = [
    ruff
  ];

  pythonImportsCheck = [
    "stdeb"
  ];

  meta = {
    description = "Produce Debian packages from Python packages";
    homepage = "https://github.com/astraw/stdeb";
    changelog = "https://github.com/astraw/stdeb/blob/${src.rev}/CHANGELOG.txt";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ ];
  };
}
