{ config, pkgs, lib, ... }:

with lib;

let
  prg = config.programs;
  cfg = prg.thefuck;

  tfAlias = shell: pkgs.runCommand "initScript-${shell}" { } ''
    export TF_SHELL='${shell}'
    export HOME="$TMPDIR"
    ${pkgs.thefuck}/bin/thefuck --alias '${cfg.alias}' > "$out"
  '';
  tfAliasStr = shell: builtins.readFile (tfAlias shell);
in
  {
    options = {
      programs.thefuck = {
        enable = mkEnableOption (lib.mdDoc "thefuck");

        alias = mkOption {
          default = "fuck";
          type = types.str;

          description = lib.mdDoc ''
            `thefuck` needs an alias to be configured.
            The default value is `fuck`, but you can use anything else as well.
          '';
        };
      };
    };

    config = mkIf cfg.enable {
      environment.systemPackages = with pkgs; [ thefuck ];

      programs.bash.interactiveShellInit = tfAliasStr "bash";
      programs.zsh.interactiveShellInit = mkIf prg.zsh.enable (tfAliasStr "zsh");
      programs.fish.interactiveShellInit = mkIf prg.fish.enable (tfAliasStr "fish");
    };

    meta = {
      maintainers = with lib.maintainers; [ Luflosi ];
    };
  }
