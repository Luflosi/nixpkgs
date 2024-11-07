{
  fetchFromGitLab,
  lib,
  libtiff,
  meson,
  ninja,
  pkg-config,
  scdoc,
  stdenv,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "libdng";
  version = "0.2.0";

  src = fetchFromGitLab {
    owner = "megapixels-org";
    repo = "libdng";
    rev = finalAttrs.version;
    hash = "sha256-ZqXqK0QighD844hcgkTvYVgTtD2xAxE9lUsIIEqHwcc=";
  };

  nativeBuildInputs = [
    meson
    ninja
    pkg-config
  ];

  buildInputs = [
    scdoc
    libtiff
  ];

  strictDeps = true;

  meta = {
    description = "Interface library between libtiff and the world to make sure the output is valid DNG";
    homepage = "https://gitlab.com/megapixels-org/libdng";
    changelog = "https://gitlab.com/megapixels-org/libdng/-/tags";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [
      dotlambda
      Luflosi
    ];
    platforms = lib.platforms.linux;
    mainProgram = "makedng";
  };
})
