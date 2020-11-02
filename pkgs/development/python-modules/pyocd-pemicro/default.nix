{ lib
, buildPythonPackage
, fetchFromGitHub
, pypemicro
, pyOCD
}:

buildPythonPackage rec {
  pname = "pyocd-pemicro";
  version = "1.1.3";
  format = "pyproject";

  src = fetchFromGitHub {
    owner = "pyocd";
    repo = "pyocd-pemicro";
    rev = "v${version}";
    sha256 = "sha256-agxHo3TO3atD+9i6v1MCXJR8x1uHO+MZD4tmdXDFe+U=";
  };

  propagatedBuildInputs = [
    pypemicro
    pyOCD
  ];

  # no tests
  #doCheck = false;

  pythonImportsCheck = [ "pyocd_pemicro" ];

  meta = with lib; {
    description = "PEMicro probe plugin for pyOCD";
    homepage = "https://github.com/pyocd/pyocd-pemicro";
    license = licenses.bsd3;
    maintainers = with maintainers; [ Luflosi ];
  };
}
