{
  lib,
  python3Packages,
  fetchFromGitHub,
}:

python3Packages.buildPythonApplication (finalAttrs: {
  pname = "sideband";
  version = "1.9.4";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "markqvist";
    repo = "sideband";
    tag = finalAttrs.version;
    hash = "sha256-8VWsGpNbBfCmJfwC/ZUnBH1Lff1jwDGzJRabDUgCP0g=";
  };

  build-system = [
    python3Packages.setuptools
  ];

  dependencies = with python3Packages; [
    rns
    lxmf
    lxst
    kivy
    numpy
    mistune
    qrcode
    materialyoucolor
    beautifulsoup4
    # pycodec2
    # audioop
    audioop-lts
  ];

  # pythonImportsCheck = [
  #   "sideband"
  # ];

  meta = {
    description = "LXMF client for Android, Linux and macOS allowing you to communicate with people or LXMF-compatible systems over Reticulum networks using LoRa, Packet Radio, WiFi, I2P, or anything else Reticulum supports";
    homepage = "https://github.com/markqvist/sideband";
    license = lib.licenses.cc-by-nc-sa-40;
    maintainers = with lib.maintainers; [ Luflosi ];
    mainProgram = "sideband";
  };
})
