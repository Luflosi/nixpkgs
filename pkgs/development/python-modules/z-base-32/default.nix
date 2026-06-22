{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  cargo,
  rustPlatform,
  rustc,
}:

buildPythonPackage (finalAttrs: {
  pname = "z-base-32";
  version = "0.1.4";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "matusf";
    repo = "z-base-32";
    tag = finalAttrs.version;
    hash = "sha256-31rU3XiI7Z/MG6W9lZGIYbyxE/Jf21S8aKP98IfdG6E=";
  };

  cargoDeps = rustPlatform.fetchCargoVendor {
    inherit (finalAttrs) pname version src;
    hash = "sha256-bXD/HuNmj+ehqthneuumTTaUlq0oqKLrJJYSYMp5Nco=";
  };

  build-system = [
    cargo
    rustPlatform.cargoSetupHook
    rustPlatform.maturinBuildHook
    rustc
  ];

  pythonImportsCheck = [
    "zbase32"
  ];

  meta = {
    description = "Z-base-32: human-oriented base-32 encoding";
    homepage = "https://github.com/matusf/z-base-32";
    changelog = "https://github.com/matusf/z-base-32/blob/${finalAttrs.src.rev}/CHANGELOG.md";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ Luflosi ];
  };
})
