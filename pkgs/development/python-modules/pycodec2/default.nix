{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  cython,
  numpy,
  setuptools,
  codec2,
}:

buildPythonPackage (finalAttrs: {
  pname = "pycodec2";
  version = "0-unstable-2025-10-27";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "markqvist";
    repo = "pycodec2";
    rev = "438ee4f2f3ee30635a34caddf520cfaccdbbc646";
    hash = "sha256-AQl9EpPTdWqRD2CXpOTSTD4LqEM4oi6sEc7FejT+yLM=";
  };

  build-system = [
    cython
    numpy
    setuptools
  ];

  dependencies = [
    numpy
    codec2
  ];

  pythonImportsCheck = [
    "pycodec2"
  ];

  meta = {
    description = "Python's interface to codec 2";
    homepage = "https://github.com/markqvist/pycodec2";
    license = lib.licenses.bsd3;
    maintainers = with lib.maintainers; [ ];
  };
})
