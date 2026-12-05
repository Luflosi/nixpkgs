{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.services.xserver.desktopManager.phosh;

  phocConfigType = lib.types.submodule {
    options = {
      xwayland = lib.mkOption {
        description = ''
          Whether to enable XWayland support.

          To start XWayland immediately, use `immediate`.
        '';
        type = lib.types.enum [
          "true"
          "false"
          "immediate"
        ];
        default = "false";
      };
      cursorTheme = lib.mkOption {
        description = ''
          Cursor theme to use in Phosh.
        '';
        type = lib.types.str;
        default = "default";
      };
      outputs = lib.mkOption {
        description = ''
          Output configurations.
        '';
        type = lib.types.attrsOf phocOutputType;
        default = {
          DSI-1 = {
            scale = 2;
          };
        };
      };
    };
  };

  phocOutputType = lib.types.submodule {
    options = {
      modeline = lib.mkOption {
        description = ''
          One or more modelines.
        '';
        type = lib.types.either lib.types.str (lib.types.listOf lib.types.str);
        default = [ ];
        example = [
          "87.25 720 776 848  976 1440 1443 1453 1493 -hsync +vsync"
          "65.13 768 816 896 1024 1024 1025 1028 1060 -HSync +VSync"
        ];
      };
      mode = lib.mkOption {
        description = ''
          Default video mode.
        '';
        type = lib.types.nullOr lib.types.str;
        default = null;
        example = "768x1024";
      };
      scale = lib.mkOption {
        description = ''
          Display scaling factor.
        '';
        type =
          lib.types.nullOr (lib.types.addCheck (lib.types.either lib.types.int lib.types.float) (x: x > 0))
          // {
            description = "null or positive integer or float";
          };
        default = null;
        example = 2;
      };
      rotate = lib.mkOption {
        description = ''
          Screen transformation.
        '';
        type = lib.types.enum [
          "90"
          "180"
          "270"
          "flipped"
          "flipped-90"
          "flipped-180"
          "flipped-270"
          null
        ];
        default = null;
      };
    };
  };

  optionalKV = k: v: lib.optionalString (v != null) "${k} = ${toString v}";

  renderPhocOutput =
    name: output:
    let
      modelines = if builtins.isList output.modeline then output.modeline else [ output.modeline ];
      renderModeline = l: "modeline = ${l}";
    in
    ''
      [output:${name}]
      ${lib.concatStringsSep "\n" (map renderModeline modelines)}
      ${optionalKV "mode" output.mode}
      ${optionalKV "scale" output.scale}
      ${optionalKV "rotate" output.rotate}
    '';

  renderPhocConfig =
    phoc:
    let
      outputs = lib.mapAttrsToList renderPhocOutput phoc.outputs;
    in
    ''
      [core]
      xwayland = ${phoc.xwayland}
      ${lib.concatStringsSep "\n" outputs}
      [cursor]
      theme = ${phoc.cursorTheme}
    '';
in

{

  meta = {
    maintainers = with lib.maintainers; [ armelclo ];
  };

  options = {
    services.xserver.desktopManager.phosh = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Enable the Phone Shell.";
      };

      package = lib.mkPackageOption pkgs "phosh" { };

      user = lib.mkOption {
        description = "The user to run the Phosh service.";
        type = lib.types.str;
        example = "alice";
      };

      group = lib.mkOption {
        description = "The group to run the Phosh service.";
        type = lib.types.str;
        example = "users";
      };

      phocConfig = lib.mkOption {
        description = ''
          Configurations for the Phoc compositor.
        '';
        type = lib.types.oneOf [
          lib.types.lines
          lib.types.path
          phocConfigType
        ];
        default = { };
      };
    };
  };

  config = lib.mkIf cfg.enable {
    services.displayManager.enable = true;
    systemd.services.phosh = {
      wantedBy = [ "graphical.target" ];
      serviceConfig = {
        ExecStart = [ "" ''${lib.getExe' pkgs.libcap "capsh"} --noamb -- -c "exec ${cfg.package}/bin/phosh-session"''];
        User = cfg.user;
        Group = cfg.group;
      };
    };

    xdg.portal = {
      enable = true;
      extraPortals = [
        pkgs.xdg-desktop-portal-phosh
        pkgs.xdg-desktop-portal-gnome
        pkgs.xdg-desktop-portal-gtk
      ];
      configPackages = lib.mkDefault [ pkgs.phosh ];
    };

    environment.systemPackages = [
      pkgs.phoc
      cfg.package
      pkgs.stevia
    ];

    systemd.packages = [ cfg.package ];

    programs.feedbackd.enable = true;

    # Without this, the stevia OSK does not function when selecting text fields.
    i18n.inputMethod = {
      type = "ibus";
      ibus.waylandFrontend = true;
    };

    security.pam.services.phosh = { };

    services.graphical-desktop.enable = true;

    services.gnome.core-shell.enable = true;
    services.gnome.core-os-services.enable = true;
    services.displayManager.sessionPackages = [ cfg.package ];

    environment.etc."phosh/phoc.ini".source =
      if builtins.isPath cfg.phocConfig then
        cfg.phocConfig
      else if builtins.isString cfg.phocConfig then
        pkgs.writeText "phoc.ini" cfg.phocConfig
      else
        pkgs.writeText "phoc.ini" (renderPhocConfig cfg.phocConfig);
  };
}
