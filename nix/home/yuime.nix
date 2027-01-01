{ pkgs, config, ... }:

let
  version = "0.1.2";
  archive = pkgs.fetchurl {
    url = "https://github.com/YuigaWada/YuIME/releases/download/v${version}/YuIME-${version}-arm64.zip";
    hash = "sha256-VGuyOZ7oMudJcWfnwi7rPG+TFmJw6Ngn+Jm4Irb+CDE=";
  };
  register = pkgs.runCommandCC "yuime-register" { } ''
    $CC -Wall -O2 ${../../scripts/register-yuime.c} -framework Carbon -framework CoreFoundation -o "$out"
  '';
in
{
  # TIS needs the user's Aqua session. Run at login and on agent updates.
  launchd.agents.yuime = {
    enable = true;
    config = {
      ProgramArguments = [
        "${pkgs.bash}/bin/bash"
        "${../../scripts/install-yuime.sh}"
        "${archive}"
        "${register}"
      ];
      LimitLoadToSessionType = "Aqua";
      RunAtLoad = true;
      StandardErrorPath = "${config.home.homeDirectory}/Library/Logs/yuime-register.log";
    };
  };
}
