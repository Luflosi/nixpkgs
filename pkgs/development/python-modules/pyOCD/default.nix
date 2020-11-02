{ lib
, buildPythonPackage
, fetchFromGitHub
, libusb1
, typing-extensions
, hidapi
, prettytable
}:

buildPythonPackage rec {
  pname = "pyOCD";
  version = "0.33.1";
  format = "pyproject";

  src = fetchFromGitHub {
    owner = "pyocd";
    repo = "pyOCD";
    rev = "v${version}";
    sha256 = "sha256-GGeHaKe2gOQzHaoo6BjfALg5Ch9oouyD7+v8xJseMnU=";
  };

  propagatedBuildInputs = [
    libusb1
    typing-extensions
    hidapi
    prettytable
  ];

  # no tests
  #doCheck = false;

  pythonImportsCheck = [ "pyocd" ];

  meta = with lib; {
    description = "Python based tool and package for programming and debugging Arm Cortex-M microcontrollers with a wide range of debug probes";
    homepage = "https://github.com/pyocd/pyOCD";
    license = licenses.apsl20;
    maintainers = with maintainers; [ Luflosi ];
  };
}
