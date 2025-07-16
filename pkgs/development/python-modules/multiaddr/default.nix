{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  pythonOlder,
  setuptools,
  varint,
  base58,
  netaddr,
  idna,
  py-cid,
  py-multicodec,
  pytestCheckHook,
  nix-update-script,
}:

buildPythonPackage rec {
  pname = "py-multiaddr"; # TODO: rename to multiaddr, make separate cleanup commit
  version = "0.0.10";
  pyproject = true;
  disabled = pythonOlder "3.9";

  src = fetchFromGitHub {
    owner = "multiformats";
    repo = "py-multiaddr";
    rev = "v${version}";
    hash = "sha256-N46D2H3RG6rtdBrSyDjh8UxD+Ph/FXEa4FcEI2uz4y8=";
  };

  postPatch = ''
    #substituteInPlace setup.py --replace "'pytest-runner'," ""
  '';

  build-system = [
    setuptools
  ];

  #dependencies = [
  propagatedBuildInputs = [
    varint
    base58
    netaddr
    idna
    py-cid
    py-multicodec
  ];

  nativeCheckInputs = [ pytestCheckHook ];

  #pythonImportsCheck = [ "multiaddr" ];

  passthru.updateScript = nix-update-script { };

  meta = with lib; {
    description = "Composable and future-proof network addresses";
    homepage = "https://github.com/multiformats/py-multiaddr";
    license = with licenses; [
      mit
      asl20
    ];
    maintainers = with maintainers; [ Luflosi ];
  };
}
