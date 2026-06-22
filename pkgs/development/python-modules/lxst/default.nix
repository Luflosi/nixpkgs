{
  lib,
  buildPythonPackage,
  fetchPypi,
  setuptools,
  numpy,
  pycodec2,
  soundcard,
  rns,
  lxmf,
  audioop-lts,
}:

buildPythonPackage (finalAttrs: {
  pname = "lxst";
  version = "0.4.6";
  # pyproject = true;
  format = "wheel";

  src = fetchPypi {
    inherit (finalAttrs) pname version;
    format = "wheel";
    dist = "py3";
    python = "py3";
    hash = "sha256-SbPAPpPBjhPIOtBMOfujhtoXSsZJuREkxpWkyvr3j1g=";
  };

  build-system = [
    setuptools
  ];

  dependencies = [
    numpy
    pycodec2
    soundcard
    rns
    lxmf
    audioop-lts
  ];

  pythonImportsCheck = [
    "LXST"
  ];

  meta = {
    description = "Lightweight Extensible Signal Transport for Reticulum";
    homepage = "https://github.com/markqvist/lxst";
    license = lib.licenses.cc-by-nc-nd-40;
    maintainers = with lib.maintainers; [ Luflosi ];
  };
})
