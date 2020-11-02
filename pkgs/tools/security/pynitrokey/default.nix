{ python3Packages, lib }:

with python3Packages;

buildPythonApplication rec {
  pname = "pynitrokey";
  version = "0.4.18";
  format = "flit";

  src = fetchPypi {
    inherit pname version;
    sha256 = "sha256-PrrMs1e85WVIcgPGrfYussigi5JHvIBDjyEkL4YXzEo=";
  };

  propagatedBuildInputs = [
    cbor
    cffi
    click
    cryptography
    ecdsa
    fido2
    intelhex
    nkdfu
    python-dateutil
    pyusb
    requests
    spsdk
    tqdm
    urllib3
  ];

  # no tests
  doCheck = false;

  pythonImportsCheck = [ "pynitrokey" ];

  meta = with lib; {
    description = "Python client for Nitrokey devices";
    homepage = "https://github.com/Nitrokey/pynitrokey";
    license = with licenses; [ asl20 mit ];
    maintainers = with maintainers; [ frogamic Luflosi ];
    mainProgram = "nitropy";
  };
}
