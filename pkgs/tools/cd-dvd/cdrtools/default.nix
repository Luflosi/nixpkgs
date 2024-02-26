{ lib
, stdenv
, fetchFromGitea
, m4
, acl
, libcap
, Carbon
, IOKit
}:

stdenv.mkDerivation rec {
  pname = "cdrtools";
  version = "3.02";

  src = fetchFromGitea {
    domain = "codeberg.org";
    owner = "schilytools";
    repo = "schilytools";
    rev = "e44f804bf0d3c932a8f99de54cb06370655ff913";
    hash = "sha256-TMvTRdGS8cZnaiMZblrW5voHGmLV3jiVJqdgx1iFMkE=";
  };

  nativeBuildInputs = [ m4 ];
  buildInputs = if stdenv.isDarwin then [ Carbon IOKit ] else [ acl libcap ];

  postPatch = ''
    sed "/\.mk3/d" -i libschily/Targets.man
    substituteInPlace man/Makefile --replace "man4" ""
    substituteInPlace RULES/rules.prg --replace "/bin/" ""
  '' + lib.optionalString (stdenv.isDarwin && stdenv.isAarch64) ''
    ln -sv i386-darwin-clang64.rul RULES/arm64-darwin-cc.rul
    ln -sv i386-darwin-clang64.rul RULES/arm64-darwin-clang.rul
    ln -sv i386-darwin-clang64.rul RULES/arm64-darwin-clang64.rul
  '';

  dontConfigure = true;

  makeFlags = [ "GMAKE_NOWARN=true" "INS_BASE=/" "INS_RBASE=/" "DESTDIR=${placeholder "out"}" ];

  enableParallelBuilding = false; # parallel building fails on some linux machines

  hardeningDisable = lib.optional stdenv.hostPlatform.isMusl "fortify";

  meta = with lib; {
    homepage = "https://cdrtools.sourceforge.net/private/cdrecord.html";
    description = "Highly portable CD/DVD/BluRay command line recording software";
    license = with licenses; [ cddl gpl2 lgpl21 ];
    platforms = with platforms; linux ++ darwin;
    # Licensing issues: This package contains code licensed under CDDL, GPL2
    # and LGPL2. There is a debate regarding the legality of distributing this
    # package in binary form.
    hydraPlatforms = [];
  };
}
