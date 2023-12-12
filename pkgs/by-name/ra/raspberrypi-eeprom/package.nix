{ stdenvNoCC
, lib
, fetchFromGitHub
, makeWrapper
, substituteAll
, gawk
, util-linux
, coreutils
, findutils
, flashrom
, gnugrep
, pciutils
, unixtools
, openssl
, python3
, gnused
, bash
, binutils
, libraspberrypi
}:
stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "raspberrypi-eeprom";
  version = "2023.12.06-2712";

  src = fetchFromGitHub {
    owner = "raspberrypi";
    repo = "rpi-eeprom";
    rev = "refs/tags/v${finalAttrs.version}";
    hash = "sha256-bX+WSWj8Lk0S9GgauJsqElur+AAp5JB8LMEstB6aRGo=";
  };

  nativeBuildInputs = [ makeWrapper ];

  patches = [
    (substituteAll {
      src = ./binary-paths.patch;

      awk = "${gawk}/bin/awk";
      blkid = "${util-linux}/bin/blkid";
      cat = "${coreutils}/bin/cat";
      chmod = "${coreutils}/bin/chmod";
      cp = "${coreutils}/bin/cp";
      cut = "${coreutils}/bin/cut";
      date = "${coreutils}/bin/date";
      dirname = "${coreutils}/bin/dirname";
      find = "${findutils}/bin/find";
      findmnt = "${util-linux}/bin/findmnt";
      flashrom = "${flashrom}/bin/flashrom";
      grep = "${gnugrep}/bin/grep";
      head = "${coreutils}/bin/head";
      id = "${coreutils}/bin/id";
      lspci = "${pciutils}/bin/lspci";
      md5sum = "${coreutils}/bin/md5sum";
      mktemp = "${coreutils}/bin/mktemp";
      mount = "${unixtools.mount}/bin/mount";
      od = "${coreutils}/bin/od";
      openssl = "${openssl}/bin/openssl";
      python3 = "${python3}/bin/python3";
      rm = "${coreutils}/bin/rm";
      rmdir = "${coreutils}/bin/rmdir";
      sed = "${gnused}/bin/sed";
      sh = "${bash}/bin/sh";
      sha256sum = "${coreutils}/bin/sha256sum";
      sort = "${coreutils}/bin/sort";
      strings = "${binutils}/bin/strings";
      tr = "${coreutils}/bin/tr";
      umount = "${unixtools.umount}/bin/umount";
      vcgencmd = "${libraspberrypi}/bin/vcgencmd";
      wc = "${coreutils}/bin/wc";
      xxd = "${unixtools.xxd}/bin/xxd";
    })
  ];

  postPatch = ''
    # Don't try to verify md5 signatures from /var/lib/dpkg and
    # fix path to the configuration.
    substituteInPlace rpi-eeprom-update \
      --replace 'IGNORE_DPKG_CHECKSUMS=''${LOCAL_MODE}' 'IGNORE_DPKG_CHECKSUMS=1' \
      --replace '/etc/default' '/etc'

    # Replacing @rpi_eeprom_update@ can't be done with the patch above since
    # building the patch happens in a separate derivation and the $out
    # hash isn't yet known at that time.
    substituteInPlace rpi-eeprom-config \
      --replace '@rpi_eeprom_update@' "$out/bin/rpi-eeprom-update"
  '';

  installPhase = ''
    mkdir -p "$out/bin"
    cp rpi-eeprom-config rpi-eeprom-update rpi-eeprom-digest "$out/bin"

    mkdir -p "$out/lib/firmware/raspberrypi"
    for dirname in firmware-*; do
        dirname_suffix="''${dirname/#firmware-}"
        cp -rP "$dirname" "$out/lib/firmware/raspberrypi/bootloader-$dirname_suffix"
    done
  '';

  fixupPhase = ''
    wrapProgram "$out/bin/rpi-eeprom-update" \
      --set FIRMWARE_ROOT "$out/lib/firmware/raspberrypi/bootloader"
  '';

  meta = with lib; {
    description = "Installation scripts and binaries for the closed sourced Raspberry Pi 4 and 5 bootloader EEPROMs";
    homepage = "https://www.raspberrypi.com/documentation/computers/raspberry-pi.html#raspberry-pi-4-boot-eeprom";
    license = with licenses; [ bsd3 unfreeRedistributableFirmware ];
    maintainers = with maintainers; [ das_j Luflosi ];
    # This package may also compile on x86_64-linux
    # but it is pretty useless on anything other than a Raspberry Pi 4 and newer
    platforms = [ "aarch64-linux" ];
  };
})
