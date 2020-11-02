{ lib
, buildPythonPackage
, fetchFromGitHub
, astunparse
, click
, colorama
, cryptography
, deepmerge
, pyocd-pemicro
, pyserial
}:

buildPythonPackage rec {
  pname = "spsdk";
  version = "1.6.0";
  format = "pyproject";

  src = fetchFromGitHub {
    owner = "NXPmicro";
    repo = "spsdk";
    rev = version;
    sha256 = "sha256-u6DqmRZfPnzGelIkvCA9FG/i9+DJTDGd2ligq+FBpnU=";
  };

  propagatedBuildInputs = [
    astunparse
    click
    colorama
    cryptography
    deepmerge
    pyocd-pemicro
    pyserial
  ];

  # no tests
  #doCheck = false;

  pythonImportsCheck = [ "spsdk" ];

  meta = with lib; {
    description = "NXP Secure Provisioning SDK";
    homepage = "https://github.com/NXPmicro/spsdk";
    license = licenses.bsd3;
    maintainers = with maintainers; [ Luflosi ];
  };
}
