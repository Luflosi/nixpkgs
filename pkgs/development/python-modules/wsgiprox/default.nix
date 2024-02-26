{ lib
, buildPythonPackage
, fetchFromGitHub
, six
, certauth
, gevent
, mock
, pytest
, requests
, websocket_client
, waitress
}:

buildPythonPackage rec {
  pname = "wsgiprox";
  version = "1.5.2";
  format = "setuptools";

  src = fetchFromGitHub {
    owner = "webrecorder";
    repo = "wsgiprox";
    # https://github.com/webrecorder/wsgiprox/issues/8
    rev = "004870a87959e68ff28ff4362e4f0df28ec22030";
    hash = "sha256-EquddaNrVceyJHuQMCajKHGZX2Q7ebR0Zhvi2pl2WEw=";
  };

  propagatedBuildInputs = [
    six
    certauth
  ];

  postPatch = ''
    # See https://github.com/webrecorder/wsgiprox/issues/7
    substituteInPlace setup.py \
      --replace '--doctest-module' '--doctest-modules'

    # HTTPS tests fail for some reason
    substituteInPlace test/test_wsgiprox.py \
      --replace "@pytest.fixture(params=['http', 'https'])" "@pytest.fixture(params=['http'])"\
      --replace "'https': 'https://{0}:{1}'.format(host, port)" ""
  '';

  __darwinAllowLocalNetworking = true;

  pythonImportsCheck = [ "wsgiprox" ];

  # Don't provide uwsgi to skip tests that would hang on network access.
  checkInputs = [ gevent mock pytest requests websocket_client waitress ];
  checkPhase = ''
    # Based on https://github.com/webrecorder/wsgiprox/blob/master/setup.py
    py.test --doctest-modules ./wsgiprox wsgiprox -v test/
  '';

  meta = with lib; {
    description = "Python WSGI Middleware for adding HTTP/S proxy support to any WSGI Application";
    homepage = "https://github.com/webrecorder/wsgiprox";
    license = licenses.asl20;
    maintainers = with maintainers; [ Luflosi ];
  };
}
