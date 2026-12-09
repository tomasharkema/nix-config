{
  stdenvNoCC,
  fetchzip,
  autoPatchelfHook,
  cairo,
  curlFull,
  fontconfig,
  gdk-pixbuf,
  glib,
  gtk3,
  wayland,
  libgcc,
  libjpeg8,
  libpng,
  libsm,
  libtiff,
  libwebp,
  libx11,
  libxkbcommon,
  zlib,
  pango,
  copyDesktopItems,
  makeDesktopItem,
}: let
  isIntel = stdenvNoCC.hostPlatform.isx86_64;
  version = "7620";
  versions = {
    x86_64 = {
      url = "https://www.rocrail-wiki.net/rocrail-snapshot/history/Rocrail-${version}-debian11-i64.zip";
      sha256 = "sha256-9oBkMqi/y4hIPag4MCxCN8LomB6BaatnS8SZ8QGEzmQ=";
    };
    aarch64 = {
      url = "https://www.rocrail-wiki.net/rocrail-snapshot/history/Rocrail-${version}-debian11-ARM64.zip";
      sha256 = "";
    };
  };
  forArch =
    if isIntel
    then versions.x86_64
    else versions.aarch64;

  desktopItem = makeDesktopItem {
    name = "rocview";
    desktopName = "Rocview";
    comment = "Rocrail - Innovative Model Railroad Control System";
    exec = "${placeholder "out"}/bin/rocview -sp ${placeholder "out"}/bin %U";
    icon = "${placeholder "out"}/rocrail.png";
    categories = ["Application"];
    path = "${placeholder "out"}";
  };
in
  stdenvNoCC.mkDerivation (finalAttrs: {
    pname = "rocrail";
    version = version;

    src = fetchzip {
      url = forArch.url;
      sha256 = forArch.sha256;
      stripRoot = false;
    };

    desktopItems = [
      desktopItem
    ];

    nativeBuildInputs = [
      autoPatchelfHook
      # copyDesktopItems
    ];

    buildInputs = [
      cairo.out
      curlFull.out
      fontconfig.lib
      gdk-pixbuf.out
      glib.out
      gtk3.out
      wayland.out
      libgcc.lib
      libjpeg8.out
      libpng.out
      libsm.out
      libtiff.out
      libwebp.out
      libx11.out
      libxkbcommon.out
      zlib.out
      pango.out
    ];

    postInstall = ''
      # ls -la .
      mkdir -p $out/bin $out/lib $out/share/applications
      cp -av . $out

      for file in `find $out/bin -name "*.so"`; do
        filename=`basename $file`
        dest="$out/lib/$filename"
        ln -s $file $dest
      done

      cp ${desktopItem}/share/applications/* $out/share/applications/
      substituteInPlace $out/share/applications/*.desktop \
        --replace-fail "${desktopItem}" "$out"
    '';
  })
