{ lib
, buildPythonPackage
, fetchFromGitHub
, pytestCheckHook
}:

buildPythonPackage rec {
  pname = "pypemicro";
  version = "0.1.9";
  format = "pyproject";

  src = fetchFromGitHub {
    owner = "NXPmicro";
    repo = "pypemicro";
    rev = "v${version}";
    sha256 = "sha256-vvTTlOc/wqHHQn1bihe3oXzM6oWTe2jXfoJD4D6tUR4=";
  };

  #checkInputs = [ pytestCheckHook ]; # TODO: fix failing test

  pythonImportsCheck = [ "pypemicro" ];

  meta = with lib; {
    description = "Python PEMicro debug probes support";
    homepage = "https://github.com/NXPmicro/pypemicro";
    license = licenses.bsd3;
    maintainers = with maintainers; [ Luflosi ];
  };
}
