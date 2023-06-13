{ lib
, stdenv
, mkDerivation
, fetchurl
, autoPatchelfHook
, pkg-config
, undmg
, curl
, ffmpeg
, openssl
, qtbase
, zlib

, withJava ? true
, jre_headless
}:

let
  version = "1.17.4";
  # Using two URLs as the first one will break as soon as a new version is released
  src_bin = fetchurl {
    urls = [
      "https://www.makemkv.com/download/makemkv-bin-${version}.tar.gz"
      "https://www.makemkv.com/download/old/makemkv-bin-${version}.tar.gz"
    ];
    sha256 = "68ebc6f9baba7be4429014b73bdf6da33516a399f011e9e535eb383aff97748b";
  };
  src_oss = fetchurl {
    urls = [
      "https://www.makemkv.com/download/makemkv-oss-${version}.tar.gz"
      "https://www.makemkv.com/download/old/makemkv-oss-${version}.tar.gz"
    ];
    sha256 = "70e3599dd0a120ababa00d44c93ec8d2d001aea93e902355786ed90a7360cc99";
  };
  src_mac = fetchurl {
    urls = [
      "https://www.makemkv.com/download/makemkv_v${version}_osx.dmg"
      "https://www.makemkv.com/download/old/makemkv_v${version}_osx.dmg"
    ];
    hash = "sha256-2YAVfbkDYaioaAtxgIhvXpkNw0BcbZwM5OoVkXrbGb0=";
  };

in mkDerivation {
  pname = "makemkv";
  inherit version;

  srcs = if stdenv.isLinux then [ src_bin src_oss ] else [ src_mac ];

  sourceRoot = if stdenv.isLinux then "makemkv-oss-${version}" else ".";

  nativeBuildInputs = if stdenv.isLinux then
    [ autoPatchelfHook pkg-config ]
  else
    [ undmg ];

  buildInputs = lib.optionals stdenv.isLinux [ ffmpeg openssl qtbase zlib ];

  runtimeDependencies = lib.optionals stdenv.isLinux [ (lib.getLib curl) ];

  qtWrapperArgs =
    let
      binPath = lib.makeBinPath [ jre_headless ];
    in lib.optionals (stdenv.isLinux && withJava) [
      "--prefix PATH : ${binPath}"
    ];

  installPhase = if stdenv.isLinux then ''
    runHook preInstall

    install -Dm555 -t $out/bin                              out/makemkv out/mmccextr out/mmgplsrv ../makemkv-bin-${version}/bin/amd64/makemkvcon
    install -D     -t $out/lib                              out/lib{driveio,makemkv,mmbd}.so.*
    install -D     -t $out/share/MakeMKV                    ../makemkv-bin-${version}/src/share/*
    install -Dm444 -t $out/share/applications               ../makemkv-oss-${version}/makemkvgui/share/makemkv.desktop
    install -Dm444 -t $out/share/icons/hicolor/16x16/apps   ../makemkv-oss-${version}/makemkvgui/share/icons/16x16/*
    install -Dm444 -t $out/share/icons/hicolor/32x32/apps   ../makemkv-oss-${version}/makemkvgui/share/icons/32x32/*
    install -Dm444 -t $out/share/icons/hicolor/64x64/apps   ../makemkv-oss-${version}/makemkvgui/share/icons/64x64/*
    install -Dm444 -t $out/share/icons/hicolor/128x128/apps ../makemkv-oss-${version}/makemkvgui/share/icons/128x128/*
    install -Dm444 -t $out/share/icons/hicolor/256x256/apps ../makemkv-oss-${version}/makemkvgui/share/icons/256x256/*

    runHook postInstall
  '' else ''
    runHook preInstall

    mkdir -p "$out/Applications/"
    cp -R MakeMKV.app "$out/Applications/"

    runHook postInstall
  '';

  meta = with lib; {
    description = "Convert blu-ray and dvd to mkv";
    longDescription = ''
      makemkv is a one-click QT application that transcodes an encrypted
      blu-ray or DVD disc into a more portable set of mkv files, preserving
      subtitles, chapter marks, all video and audio tracks.

      Program is time-limited -- it will stop functioning after 60 days. You
      can always download the latest version from makemkv.com that will reset the
      expiration date.
    '';
    sourceProvenance = with sourceTypes; [ binaryNativeCode ];
    license = licenses.unfree;
    homepage = "http://makemkv.com";
    platforms = [ "x86_64-linux" "x86_64-darwin" "aarch64-darwin" ];
    maintainers = with maintainers; [ titanous Luflosi ];
  };
}
