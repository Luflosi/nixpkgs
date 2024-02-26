{ lib, stdenv, kernel, udev, autoconf, automake, libtool, hwdata, kernelOlder }:

stdenv.mkDerivation {
  name = "usbip-${kernel.name}";

  src = kernel.src;

  patches = lib.optionals (kernelOlder "5.4") [
    # fixes build with gcc8
    ./fix-snprintf-truncation.patch
    # fixes build with gcc9
    ./fix-strncpy-truncation.patch
  ] ++ kernel.patches;

  nativeBuildInputs = [ autoconf automake libtool ];
  buildInputs = [ udev ];

  env.NIX_CFLAGS_COMPILE = toString [ "-Wno-error=address-of-packed-member" ];

  postPatch = ''
    substituteInPlace tools/usb/usbip/libsrc/vhci_driver.c --replace '#include <libudev.h>' '#include <libudev.h>
    #include <errno.h>'
    substituteInPlace tools/usb/usbip/libsrc/vhci_driver.c --replace 'dbg("udev_device_new_from_subsystem_sysname failed: %s", busid);' 'dbg("udev_device_new_from_subsystem_sysname failed: %s (%d: \"%s\")", busid, errno, strerror(errno));'
    substituteInPlace tools/usb/usbip/libsrc/vhci_driver.c --replace 'dbg("controller %d", i);' 'dbg("controller %d, attr_status %s", i, attr_status);'
    substituteInPlace tools/usb/usbip/libsrc/vhci_driver.c --replace "c = strchr(value, '\n');" "c = strchr(value, '\n');c++;c = strchr(c, '\n');c++;c = strchr(c, '\n');"
  '';

  preConfigure = ''
    cd tools/usb/usbip
    ./autogen.sh
  '';

  configureFlags = [ "--with-usbids-dir=${hwdata}/share/hwdata/" ];

  meta = with lib; {
    homepage = "https://github.com/torvalds/linux/tree/master/tools/usb/usbip";
    description = "allows to pass USB device from server to client over the network";
    license = with licenses; [ gpl2Only gpl2Plus ];
    platforms = platforms.linux;
    broken = kernelOlder "4.10";
  };
}
