{ lib, stdenv, fetchurl, unzip, xorg, libGLU, libGL
, AppKit
, Foundation
, OpenGL
, GLUT
}:

stdenv.mkDerivation rec {
  pname = "AntTweakBar";
  version = "1.16";

  nativeBuildInputs = [ unzip ];
  buildInputs = [
    xorg.libX11
    libGLU
    libGL
  ] ++ lib.optionals stdenv.isDarwin [
    AppKit
    Foundation
    OpenGL
    GLUT
  ];

  src = fetchurl {
    url = "mirror://sourceforge/project/anttweakbar/AntTweakBar_${lib.replaceStrings ["."] [""] version}.zip";
    sha256 = "0z3frxpzf54cjs07m6kg09p7nljhr7140f4pznwi7srwq4cvgkpv";
  };

  postPatch = ''
    cd src
    substituteInPlace Makefile --replace "gcc" "clang"
    substituteInPlace Makefile.osx --replace "g++" "clang++"
    substituteInPlace LoadOGLCore.h --replace \
                                      "glMultiDrawElements, (GLenum mode, const GLsizei *count, GLenum type, const GLvoid* *indices, GLsizei primcount)" \
                                      "glMultiDrawElements, (GLenum mode, const GLsizei *count, GLenum type, const GLvoid* const *indices, GLsizei primcount)" \
                                    --replace \
                                      "glShaderSource, (GLuint shader, GLsizei count, const GLchar* *string, const GLint *length)" \
                                      "glShaderSource, (GLuint shader, GLsizei count, const GLchar* const *string, const GLint *length)"
  '';

  buildPhase = ''
    runHook preBuild

    make -f Makefile.osx
    mv ../lib/libAntTweakBar.dylib ../lib/libAntTweakBar.so.1
    ln -s ../lib/libAntTweakBar.so.1 ../lib/libAntTweakBar.so

    runHook preBuild
  '';

  installPhase = ''
    mkdir -p $out/lib/
    cp ../lib/{libAntTweakBar.so,libAntTweakBar.so.1,libAntTweakBar.a} $out/lib/
    cp -r ../include $out/
  '';

  meta = {
    description = "Add a light/intuitive GUI to OpenGL applications";
    longDescription = ''
      A small and easy-to-use C/C++ library that allows to quickly add a light
      and intuitive graphical user interface into graphic applications based on OpenGL
      (compatibility and core profiles), DirectX 9, DirectX 10 or DirectX 11
      to interactively tweak parameters on-screen
    '';
    homepage = "http://anttweakbar.sourceforge.net/";
    license = lib.licenses.zlib;
    maintainers = [ lib.maintainers.razvan ];
    platforms = lib.platforms.linux;
  };
}
