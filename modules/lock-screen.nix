{ pkgs, ... }:
let
  src = builtins.fetchTarball {
    url = "https://github.com/Darkkal44/qylock/archive/c2933f27b655a999911e6699e1b2c67e59cbd428.tar.gz";
    sha256 = "sha256-uTPmmZ/khZVpImOGqgFKPqMtJ1M/GGvQxLsQ7Dk60JQ=";
  };

  qml = pkgs.lib.concatMapStringsSep ":" (p: "${p}/lib/qt-6/qml") [
    pkgs.qt6.qt5compat
    pkgs.qt6.qtdeclarative
    pkgs.qt6.qtmultimedia
    pkgs.qt6.qtsvg
  ];

  qylock-lock = pkgs.writeShellScriptBin "qylock-lock" ''
    export QS_THEME="''${1:-nier-automata}"
    export QS_THEME_PATH="${src}/themes/$QS_THEME"
    export QML2_IMPORT_PATH="${src}/quickshell-lockscreen/imports:${qml}"
    export QML_IMPORT_PATH="${qml}"
    export QML_XHR_ALLOW_FILE_READ=1
    export XDG_SESSION_TYPE="''${XDG_SESSION_TYPE:-wayland}"
    export QT_QUICK_BACKEND="''${QT_QUICK_BACKEND:-software}"
    export PATH="${pkgs.lib.makeBinPath [ pkgs.systemd pkgs.coreutils ]}:$PATH"
    exec ${pkgs.quickshell}/bin/quickshell -p ${src}/quickshell-lockscreen/lock_shell.qml
  '';
in {
  environment.systemPackages = [
    qylock-lock
    pkgs.gst_all_1.gstreamer
    pkgs.gst_all_1.gst-plugins-base
    pkgs.gst_all_1.gst-plugins-good
    pkgs.gst_all_1.gst-plugins-bad
    pkgs.gst_all_1.gst-plugins-ugly
  ];
}
