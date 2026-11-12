{ lib
, stdenv
, fetchurl
, dpkg
, autoPatchelfHook
, wrapGAppsHook3
, webkitgtk_4_1
, gtk3
, cairo
, gdk-pixbuf
, glib
, dbus
, libsoup_3
, openssl
, pango
, atk
, at-spi2-atk
, librsvg
, libxkbcommon
, libayatana-appindicator
, glib-networking
, gsettings-desktop-schemas
}:

stdenv.mkDerivation rec {
  pname = "open-pencil";
  version = "0.16.0";

  src = fetchurl {
    url = "https://github.com/open-pencil/open-pencil/releases/download/v${version}/OpenPencil_${version}_amd64.deb";
    hash = "sha256-RR6Q79Rgf1KP9ecF38b2GT6u7yIsM6pp6/vYY9FwvXM=";
  };

  nativeBuildInputs = [
    dpkg
    autoPatchelfHook
    wrapGAppsHook3
  ];

  buildInputs = [
    webkitgtk_4_1
    gtk3
    cairo
    gdk-pixbuf
    glib
    dbus
    libsoup_3
    openssl
    pango
    atk
    at-spi2-atk
    librsvg
    libxkbcommon
    libayatana-appindicator
    glib-networking
    gsettings-desktop-schemas
  ];

  unpackPhase = ''
    runHook preUnpack
    dpkg-deb -x $src .
    runHook postUnpack
  '';

  installPhase = ''
    runHook preInstall
    mkdir -p $out
    cp -r usr/bin usr/share $out/
    substituteInPlace $out/share/applications/OpenPencil.desktop \
      --replace-fail 'Exec=OpenPencil' "Exec=$out/bin/OpenPencil" \
      --replace-fail 'Icon=OpenPencil' "Icon=$out/share/icons/hicolor/128x128/apps/OpenPencil.png"
    runHook postInstall
  '';

  dontBuild = true;
  dontWrapGApps = false;

  meta = with lib; {
    description = "AI-native design editor, open-source Figma alternative";
    homepage = "https://github.com/open-pencil/open-pencil";
    license = licenses.mit;
    platforms = [ "x86_64-linux" ];
    mainProgram = "OpenPencil";
  };
}
