{ lib
, buildPythonApplication
, fetchFromGitHub
, substituteAll
, warcio
, ipfshttpclient
, flask
, pycryptodome
, requests
, beautifulsoup4
, six
, surt
, pytestCheckHook
, flake8
, pytest-flake8
, kubo
}:

buildPythonApplication rec {
  pname = "ipwb";
  version = "0.2022.09.29.1638";

  src = fetchFromGitHub {
    owner = "oduwsdl";
    repo = "ipwb";
    rev = version;
    sha256 = "sha256-uiOVhxGD6KnC8wdDwjCzxwlDBLTt/5khsCXpvesTY3o=";
  };

  postPatch = ''
    substituteInPlace setup.py --replace '==' '>='
  '';

  propagatedBuildInputs = [
    warcio
    ipfshttpclient
    flask
    pycryptodome
    requests
    beautifulsoup4
    six
    surt
  ];

  checkInputs = [
    pytestCheckHook
    flake8
    pytest-flake8
    kubo
  ];

  patches = [
    (substituteAll {
      src = ./use-web_archive_index-from-file.patch;
      web_archive_index = "${src}/samples/indexes/salam-home.cdxj";
    })
  ];

  preCheck = ''
    export HOME="$TMPDIR"
    ipfs init
    ipfs daemon --offline &
    KUBO_PID="$!"
  '';

  postCheck = ''
    kill "$KUBO_PID"
  '';

  meta = with lib; {
    description = "InterPlanetary Wayback: A distributed and persistent archive replay system using IPFS";
    homepage = "https://github.com/oduwsdl/ipwb";
    license = licenses.mit;
    maintainers = with maintainers; [ Luflosi ];
  };
}
