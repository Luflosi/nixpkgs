{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  pkg-config,
  bzip2,
  libxml2,
  libzip,
  boost,
  lua,
  luabind,
  onetbb,
  expat,
  nixosTests,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "osrm-backend";
  version = "6.0.0-unstable-2026-03-06";

  src = fetchFromGitHub {
    owner = "Project-OSRM";
    repo = "osrm-backend";
    rev = "314c566cd63da80b2a9ced6a71bbb36610113fb9";
    hash = "sha256-hOGBmPFPY66ikAoeL0/sqMhNkXfTqSqTpzV6PPy2ouU=";
  };

  nativeBuildInputs = [
    cmake
    pkg-config
  ];

  buildInputs = [
    bzip2
    libxml2
    libzip
    boost
    lua
    luabind
    onetbb
    expat
  ];

  # env.NIX_CFLAGS_COMPILE = toString [
    # Needed with GCC 12
    # "-Wno-error=uninitialized"
    # Needed with GCC 14
    # "-Wno-error=maybe-uninitialized"
  # ];

  postInstall = ''
    mkdir -p $out/share/osrm-backend
    cp -r ../profiles $out/share/osrm-backend/profiles
  '';

  passthru.tests = {
    inherit (nixosTests) osrm-backend;
  };

  meta = {
    homepage = "https://project-osrm.org/";
    description = "Open Source Routing Machine computes shortest paths in a graph. It was designed to run well with map data from the Openstreetmap Project";
    changelog = "https://github.com/Project-OSRM/osrm-backend/blob/${finalAttrs.src.tag}/CHANGELOG.md";
    license = lib.licenses.bsd2;
    maintainers = with lib.maintainers; [ erictapen ];
    platforms = lib.platforms.unix;
  };
})
