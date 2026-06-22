{
  lib,
  python3Packages,
  fetchFromGitHub,
  fetchNpmDeps,
  nodejs,
  npmHooks,
}:

python3Packages.buildPythonApplication (finalAttrs: {
  pname = "reticulum-meshchat";
  version = "2.3.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "liamcottle";
    repo = "reticulum-meshchat";
    tag = "v${finalAttrs.version}";
    hash = "sha256-fydX3isqsUCMWX8PRdmk2b3G2164qTCBZsuYvww1X9c=";
  };

  npmDeps = fetchNpmDeps {
    # src = "${finalAttrs.src}/${finalAttrs.npmRoot}";
    src = "${finalAttrs.src}";
    hash = "sha256-Q4xxqKd0SeWxK7oVHQ4uZmmy0xasNN/GvOiO10RSAC8=";
  };

  # npmRoot = "src/frontend";

  build-system = with python3Packages; [
    setuptools
    nodejs
    npmHooks.npmConfigHook
  ];

  dependencies = with python3Packages; [
    aiohttp
    cx-freeze
    lxmf
    peewee
    rns
    websockets
  ];

  pythonImportsCheck = [
    "reticulum_meshchat"
  ];

  meta = {
    description = "A simple mesh network communications app powered by the Reticulum Network Stack";
    homepage = "https://github.com/liamcottle/reticulum-meshchat";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [
      Luflosi
    ];
    mainProgram = "reticulum-meshchat";
  };
})
