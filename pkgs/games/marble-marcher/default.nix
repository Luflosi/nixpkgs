{ stdenv
, lib
, fetchFromGitHub
, cmake
, eigen
, sfml
, anttweakbar
, glew
, glm
}:

stdenv.mkDerivation rec {
  pname = "Marble-Marcher";
  version = "1.4.5";

  src = fetchFromGitHub {
    owner = "HackerPoet";
    repo = "MarbleMarcher";
    rev = "478afb8ea9c894d6d8b961583aa557e2f63d6198";
    sha256 = "sha256-mK8WKKfwzo/CUi+A4P8msBgAwoJ03HYMOpWT4CxP9s4=";
  };

  nativeBuildInputs = [
    cmake
  ];

  buildInputs = [
    eigen
    sfml
    anttweakbar
    glew
    glm
  ];

  postPatch = ''
    #substituteInPlace CMakeLists.txt --replace "stdc++fs" "c++experimental"
  '';

  preConfigurePhase = ''
    mkdir build
    cd build
  '';

  buildPhase = ''
    runHook preBuild

    cd ..
    cmake --build build

    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall

    cp -a . "$out"

    runHook postInstall
  '';

  meta = with lib; {
    description = "A community-developed version of the original Marble Marcher - a fractal physics game.";
    longDescription = ''
      This is the community edition of Marble Marcher, a procedurally
      rendered fractal physics marble game in which you must get to
      the flag in each level as fast as you can. With 24 levels to
      unlock and an active speedrunning community, along with a
      fully-featured level editor, there's always new features being
      developed. If you complete all levels, you can use cheats to
      create and enhance a more exploratory experience.
    '';
    homepage = "https://github.com/WAUthethird/Marble-Marcher-Community-Edition";
    license = licenses.gpl2Only;
    maintainers = with maintainers; [ Luflosi ];
    platforms = platforms.darwin ++ platforms.linux;
  };
}
