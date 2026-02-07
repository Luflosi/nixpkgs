{
  lib,
  organicmaps,
  fetchurl,
  fetchFromCodeberg,
  boost,
  gtest,
  glm,
  gflags,
  imgui,
  jansson,
  python3,
  optipng,
  utf8cpp,
  runCommand,
  jq,
  nix-update-script,
}:
let
  # https://codeberg.org/comaps/comaps/src/branch/main/data/countries.txt
  # TODO: find a way to change this (and the hashes) with the update script
  mapRev = 260122;

  worldMap = fetchurl {
    url = "https://cdn-fi-1.comaps.app/maps/${toString mapRev}/World.mwm";
    hash = "sha256-RVItD7/EYJH7RP+Z8Uqvhn2qHqZ0ziyJmOmfyEWiVMU=";
  };

  worldCoasts = fetchurl {
    url = "https://cdn-fi-1.comaps.app/maps/${toString mapRev}/WorldCoasts.mwm";
    hash = "sha256-gbC5NKoTU2z1Waaceebqn1PSYvw9rx+gQ5e/xfMrGrs=";
  };

  pythonEnv = python3.withPackages (
    ps: with ps; [
      protobuf
    ]
  );
in
organicmaps.overrideAttrs (oldAttrs: rec {
  pname = "comaps";
  version = "2026.01.29-2";

  src = fetchFromCodeberg {
    owner = "comaps";
    repo = "comaps";
    tag = "v${version}";
    hash = "sha256-VZKZVFE/1pPrDMFb4GnKQ0hMkJKasWk8Rt+H2b/NQTs=";
    fetchSubmodules = true;
  };

  patches = [
    ./use-vendored-protobuf.patch

    # Include missing editor_tests_support.
    ./fix-editor-tests.patch
  ];

  postPatch = (oldAttrs.postPatch or "") + ''
    rm -f 3party/boost/b2
    substituteInPlace configure.sh \
      --replace-fail "git submodule update --init --recursive --depth 1" ""

    patchShebangs tools/unix/generate_categories.sh tools/unix/generate_desktop_ui_strings.sh tools/python/generate_desktop_ui_strings.py
    substituteInPlace tools/python/categories/json_to_txt.py \
      --replace-fail "/usr/bin/env python3" "${pythonEnv.interpreter}"
  '';

  nativeBuildInputs = (builtins.filter (x: x != python3) oldAttrs.nativeBuildInputs or [ ]) ++ [
    pythonEnv
    optipng
  ];

  buildInputs = (oldAttrs.buildInputs or [ ]) ++ [
    boost
    gtest
    gflags
    glm
    imgui
    jansson
    utf8cpp
  ];

  preConfigure = ''
    bash ./configure.sh --skip-map-download
  '';

  cmakeFlags = [
    (lib.cmakeBool "WITH_SYSTEM_PROVIDED_3PARTY" true)
  ];

  env = {
    NIX_CFLAGS_COMPILE = toString [
      "-I/build/source/3party/fast_double_parser/include"
    ];
    PROTOCOL_BUFFERS_PYTHON_IMPLEMENTATION = "python";
  };

  postInstall = ''
    install -Dm644 ${worldMap} $out/share/comaps/data/World.mwm
    install -Dm644 ${worldCoasts} $out/share/comaps/data/WorldCoasts.mwm
    ln -s $out/bin/CoMaps $out/bin/comaps
  '';

  passthru.tests.check-map-data-version = runCommand "comaps-check-map-data-version" { } ''
    declared_map_version='${toString mapRev}'
    actual_map_version="$('${lib.getExe jq}' .v < '${src}/data/countries.txt')"
    if [ "$declared_map_version" != "$actual_map_version" ]; then
      echo "mapRev is not set correctly. It should be $actual_map_version but is $declared_map_version."
      exit 1
    fi
    touch "$out"
  '';

  passthru.updateScript = nix-update-script {
    extraArgs = [
      "-vr"
      # Don't match tags like v2026.01.29-2-Linux
      "v([0-9]{4}\\.[0-9]{2}\\.[0-9]{2}-[0-9]*)"
    ];
  };

  meta = oldAttrs.meta // {
    description = "Community-led fork of Organic Maps";
    homepage = "https://comaps.app";
    changelog = "https://codeberg.org/comaps/comaps/releases/tag/v${version}";
    maintainers = [ lib.maintainers.ryand56 ];
    mainProgram = "comaps";
  };
})
