{ config, lib, pkgs, ... }:

with lib;

{
  config = mkIf (any (fs: fs == "fuse.apfs-fuse" || fs == "apfs-fuse") config.boot.supportedFilesystems) {

    system.fsPackages = [ pkgs.apfs-fuse ];

  };
}
