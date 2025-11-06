{
  lib,
  stdenv,
  fetchFromGitLab,
  imagemagick,
  flutter,
  pulseaudio,
  copyDesktopItems,
  makeDesktopItem,

  callPackage,

  targetFlutterPlatform ? "linux",
}:

flutter.buildFlutterApplication (
  rec {
    pname = "polycule-${targetFlutterPlatform}";
    version = "0.3.4";

    src = fetchFromGitLab {
      owner = "polycule_client";
      repo = "polycule";
      tag = "v${version}";
      hash = "sha256-RUu8DKuX2NUU5Ce5WLHtDaORkn7CSrgTj3KhM/z+yHc=";
    };

    pubspecLock = lib.importYAML "${src}/pubspec.lock";

    inherit targetFlutterPlatform;

    meta = {
      description = "Geeky and efficient [matrix] client for power users";
      homepage = "https://polycule.im/";
      license = lib.licenses.eupl12;
      maintainers = with lib.maintainers; [
        Luflosi
      ];
      mainProgram = "fluffychat";
    };
    nativeBuildInputs = [
      imagemagick
      copyDesktopItems
    ];

    runtimeDependencies = [ pulseaudio ];

    # env.NIX_LDFLAGS = "-rpath-link ${libwebrtcRpath}";

    # desktopItems = [
    #   (makeDesktopItem {
    #     name = "Fluffychat";
    #     exec = "fluffychat";
    #     icon = "fluffychat";
    #     desktopName = "Fluffychat";
    #     genericName = "Chat with your friends (matrix client)";
    #     categories = [
    #       "Chat"
    #       "Network"
    #       "InstantMessaging"
    #     ];
    #   })
    # ];

    # customSourceBuilders = {
    #   flutter_webrtc =
    #     { version, src, ... }:
    #     stdenv.mkDerivation {
    #       pname = "flutter_webrtc";
    #       inherit version src;
    #       inherit (src) passthru;

    #       postPatch = ''
    #         substituteInPlace third_party/CMakeLists.txt \
    #           --replace-fail "\''${CMAKE_CURRENT_LIST_DIR}/downloads/libwebrtc.zip" ${libwebrtc}
    #           ln -s ${libwebrtc} third_party/libwebrtc
    #       '';

    #       installPhase = ''
    #         runHook preInstall

    #         mkdir $out
    #         cp -r ./* $out/

    #         runHook postInstall
    #       '';
    #     };
    # };

    # postInstall = ''
    #   FAV=$out/app/fluffychat-linux/data/flutter_assets/assets/favicon.png
    #   ICO=$out/share/icons

    #   for size in 24 32 42 64 128 256 512; do
    #     D=$ICO/hicolor/''${size}x''${size}/apps
    #     mkdir -p $D
    #     magick $FAV -resize ''${size}x''${size} $D/fluffychat.png
    #   done

    #   patchelf --add-rpath ${libwebrtcRpath} $out/app/fluffychat-linux/lib/libwebrtc.so
    # '';
  }
)
