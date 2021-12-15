{ mkDerivation, lib, fetchFromGitHub, cmake, pkg-config
, qtbase, qtmultimedia, qtsvg, qttools
, libvncserver, libvirt, pcre, pixman, qtermwidget, spice-gtk, spice-protocol
, libselinux, libsepol, util-linux
}:

mkDerivation rec {
  pname = "virt-manager-qt";
  version = "0.72.98";

  src = fetchFromGitHub {
    owner  = "F1ash";
    repo   = "qt-virt-manager";
    rev    = version;
    sha256 = "sha256-R1W2+eJvfoDZAhSqRhVXQ/FJt4hjDLGG5G2vb8uCRA8=";
  };

  cmakeFlags = [
    "-DBUILD_QT_VERSION=5"
    "-DQTERMWIDGET_INCLUDE_DIRS=${qtermwidget}/include/qtermwidget5"
    "-DWITH_LIBCACARD=0"
    "-DBUILD_TYPE=Release"
    "-DUSE_SPICE_AUDIO=1"
    "-DQT5_LIB_PATH=${qtbase}/${qtbase.qtPluginPrefix}"
    #"-DVNC_LIB_PATH=${libvnc}"
    #"-DSPICE_LIB_PATH=${spice-protocol}"
  ];

  buildInputs = [
    qtbase qtmultimedia qtsvg
    libvirt libvncserver pcre pixman qtermwidget spice-gtk spice-protocol
    util-linux
  ];

  nativeBuildInputs = [ cmake pkg-config qttools ];

  meta = with lib; {
    homepage    = "https://f1ash.github.io/qt-virt-manager";
    description = "Desktop user interface for managing virtual machines (QT)";
    longDescription = ''
      The virt-manager application is a desktop user interface for managing
      virtual machines through libvirt. It primarily targets KVM VMs, but also
      manages Xen and LXC (linux containers).
    '';
    license     = licenses.gpl2;
    maintainers = with maintainers; [ peterhoeg ];
    inherit (qtbase.meta) platforms;
  };
}
