{ lib
, stdenv
, fetchFromGitHub
, makeWrapper
, perl
, hwinfo
, curl
, dmidecode
, smartmontools
, pciutils
, usbutils
, edid-decode
, mcelog
, hdparm
, systemd
, acpica-tools
, drm_info
, mesa-demos
, vulkan-tools
, memtester
, util-linux
, sysstat
, cpuid
, xinput
#, vainfo
, inxi
, i2c-tools
, opensc
, efibootmgr
, ddcutil
}:

stdenv.mkDerivation rec {
  pname = "hw-probe";
  version = "1.6.2";

  src = fetchFromGitHub {
    owner = "linuxhw";
    repo = "hw-probe";
    rev = version;
    sha256 = "sha256-yW2kU0GR9PYEZUfS3hA1w1+Jg9j+eGrLKlFn5qtiUS8=";
  };

  nativeBuildInputs = [
    makeWrapper
  ];

  buildInputs = [
    perl
  ];

  installFlags = [
    "DESTDIR="
    "prefix=$(out)"
  ];

  postInstall = let
    deps = [
      # REQUIRED dependencies
      hwinfo
      curl
      dmidecode
      smartmontools
      pciutils
      usbutils
      edid-decode

      # RECOMMENDED dependencies
      mcelog
      hdparm
      systemd
      acpica-tools
      drm_info
      mesa-demos
      vulkan-tools
      memtester
      util-linux
      sysstat
      cpuid
      xinput
      #vainfo
      inxi
      i2c-tools
      opensc

      # default
      efibootmgr

      # maximal
      ddcutil
    ];
  in ''
    wrapProgram "$out/bin/hw-probe" --prefix PATH : "${lib.makeBinPath deps}"
  '';

#depends=('net-tools')
#optdepends=('' '' '' 'pnputils' 'efibootmgr')
  meta = with lib; {
    description = "Probe for hardware, check operability and find drivers";
    license = with licenses; [ lgpl21Plus bsdOriginal ];
    homepage = "https://linux-hardware.org";
    platforms = platforms.linux;
    maintainers = with maintainers; [ Luflosi ];
  };
}
