{
  lib,
  stdenv,
  nixosTests,
  fetchFromGitea,
  cmake,
  pkg-config,
  mapnik,
  expat,
  libxdmcp,
  libtiff,
  # gd,
  vips,
  libsysprof-capture,
  pcre2,
  icu,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "nik5";
  version = "2.0";

  src = fetchFromGitea {
    domain = "codeberg.org";
    owner = "Geofabrik";
    repo = "Nik5";
    tag = "v${finalAttrs.version}";
    hash = "sha256-JHM6EfbpNvoOW/ExPp8oYmV6VgN08Hiej6aHFUijftU=";
  };

  nativeBuildInputs = [
    cmake
    pkg-config
  ];

  buildInputs = [
    mapnik
    expat
    # libxdmcp
    libsysprof-capture
    # pcre2.dev
    # libtiff
    vips
  ]
  ++ mapnik.buildInputs; # ++ libtiff.buildInputs;

  passthru.tests = {
    inherit (nixosTests) nik5;
  };

  # strictDeps = true;
  strictDeps = false;

  meta = {
    description = "Mapnik to image export, C++ port of https://github.com/Zverik/Nik4";
    homepage = "https://codeberg.org/Geofabrik/Nik5";
    license = lib.licenses.wtfpl;
    maintainers = with lib.maintainers; [
      Luflosi
    ];
    mainProgram = "nik5";
    platforms = lib.platforms.linux;
  };
})
