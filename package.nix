
{
  lib,
  stdenv,
  autoPatchelfHook,
  wrapGAppsHook4,
  cacert,
  glib,
  glib-networking,
  gtk3,
  webkitgtk_4_1,
  libsoup_3,
  openssl,
  xz,
  gst_all_1,
  gsettings-desktop-schemas
}:

let
  runtimeLibraries = [
    glib
    glib-networking
    gsettings-desktop-schemas 
    gtk3
    webkitgtk_4_1
    libsoup_3
    openssl
    xz
    gst_all_1.gstreamer
    gst_all_1.gst-plugins-base
    gst_all_1.gst-plugins-good
    gst_all_1.gst-plugins-bad
    gst_all_1.gst-plugins-ugly
    gst_all_1.gst-libav
  ];

in

stdenv.mkDerivation {
  pname = "youtube-music";
  version = "1.0.0";

  src = ./binaries;

  dontUnpack = true;
  dontBuild = true;

  nativeBuildInputs = [
    autoPatchelfHook
    wrapGAppsHook4
  ];

  buildInputs = runtimeLibraries;

  # GIO TLS support
  GIO_EXTRA_MODULES = "${glib-networking}/lib/gio/modules";

  # System certificate bundle
  SSL_CERT_FILE = "${cacert}/etc/ssl/certs/ca-bundle.crt";

  installPhase = ''
    runHook preInstall

    mkdir -p "$out/bin"
    mkdir -p "$out/share/applications"
    mkdir -p "$out/share/icons/hicolor/scalable/apps"

    install -Dm755 "$src/youtube-music" "$out/bin/youtube-music"

    install -Dm644 ${./assets/icon.svg} \
      "$out/share/icons/hicolor/scalable/apps/youtube-music.svg"

    cat > "$out/share/applications/youtube-music.desktop" <<EOF
    [Desktop Entry]
    Name=Music
    Comment=A music streaming service by YouTube
    Exec=youtube-music
    Terminal=false
    Type=Application
    Categories=Music;
    Icon=youtube-music
    EOF

    runHook postInstall
  '';

  meta = {
    description = "YouTube Music application";
    homepage = "https://music.youtube.com/";
    license = lib.licenses.unfree;
    platforms = [ "x86_64-linux" "aarch64-linux" ];
    mainProgram = "youtube-music";
  };
}

