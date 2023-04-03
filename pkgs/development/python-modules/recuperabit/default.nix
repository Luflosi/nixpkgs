{ lib
, buildPythonPackage
, fetchFromGitHub
, substituteAll
, pypy3
, python3
, usePyPy ? true
}:

buildPythonPackage rec {
  pname = "recuperabit";
  version = "1.1.6";

  passthru = rec {
    pythonPkg = if usePyPy then pypy3 else python3;
    pythonInterp = pythonPkg.interpreter;
  };

  src = fetchFromGitHub {
    owner = "Lazza";
    repo = "RecuperaBit";
    rev = "v${version}";
    hash = "sha256-4UdQgG8NdeprUh4pQvHQT0iRRyJgrXR+SWqCAVsOcCE=";
  };

  buildInputs = [
    passthru.pythonPkg
  ];

  dontConfigure = true;

  patches = [
    (substituteAll {
      src = ./add-setup.py.patch;
      inherit version;
    })
  ];

  postPatch = ''
    substituteInPlace 'main.py' \
      --replace '/usr/bin/env python3' '${passthru.pythonInterp}'
    mkdir 'scripts'
    mv 'main.py' 'scripts/recuperabit'
  '';

  # No tests
  doCheck = false;

  pythonImportsCheck = [
    "recuperabit"
  ];

  meta = with lib; {
    homepage = "https://github.com/Lazza/RecuperaBit";
    description = "A tool for forensic file system reconstruction";
    license = licenses.gpl3Plus;
    platforms = platforms.linux;
    maintainers = with maintainers; [ Luflosi ];
  };
}
