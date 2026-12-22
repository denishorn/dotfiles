{
  lib,
  stdenvNoCC,
  fetchurl,
  makeWrapper,
  patchelf,
  bintools,

  # Linked dynamic libraries.
  alsa-lib,
  at-spi2-atk,
  at-spi2-core,
  atk,
  cairo,
  cups,
  dbus,
  expat,
  fontconfig,
  freetype,
  gcc-unwrapped,
  gdk-pixbuf,
  glib,
  gtk3,
  gtk4,
  libdrm,
  libglvnd,
  libkrb5,
  libx11,
  libxcb,
  libxcomposite,
  libxcursor,
  libxdamage,
  libxext,
  libxfixes,
  libxi,
  libxkbcommon,
  libxrandr,
  libxrender,
  libxscrnsaver,
  libxshmfence,
  libxtst,
  libgbm,
  nspr,
  nss,
  pango,
  pipewire,
  vulkan-loader,
  wayland,
  systemdLibs,
  libpulseaudio,
  libva,

  # Command line programs / runtime dependencies.
  coreutils,
  curl,
  libexif,
  liberation_ttf,
  pciutils,
  util-linux,
  wget,
  xdg-utils,
  flac,
  harfbuzz,
  icu,
  libopus,
  libpng,
  snappy,
  speechd-minimal,
  bzip2,
  libcap,

  # Needed for XDG_ICON_DIRS / GSETTINGS_SCHEMAS_PATH.
  adwaita-icon-theme,
  gsettings-desktop-schemas,

  # For Vulkan/VA-API driver discovery.
  addDriverRunpath,

  # Extra command line arguments which are always set.
  commandLineArgs ? "",
}:

let
  pname = "helium";
  version = "0.23.4.1";

  opusWithCustomModes = libopus.override { withCustomModes = true; };

  deps = [
    alsa-lib
    at-spi2-atk
    at-spi2-core
    atk
    bzip2
    cairo
    coreutils
    cups
    curl
    dbus
    expat
    flac
    fontconfig
    freetype
    gcc-unwrapped.lib
    gdk-pixbuf
    glib
    harfbuzz
    icu
    libcap
    libdrm
    liberation_ttf
    libexif
    libglvnd
    libkrb5
    libpng
    libpulseaudio
    libva
    libx11
    libxcb
    libxcomposite
    libxcursor
    libxdamage
    libxext
    libxfixes
    libxi
    libxkbcommon
    libxrandr
    libxrender
    libxscrnsaver
    libxshmfence
    libxtst
    libgbm
    nspr
    nss
    opusWithCustomModes
    pango
    pciutils
    pipewire
    snappy
    speechd-minimal
    systemdLibs
    util-linux
    vulkan-loader
    wayland
    wget
    gtk3
    gtk4
  ];

  rpath = lib.makeLibraryPath deps + ":" + lib.makeSearchPathOutput "lib" "lib64" deps;
  binpath = lib.makeBinPath deps;
in
stdenvNoCC.mkDerivation {
  inherit pname version;

  src = fetchurl {
    url = "https://github.com/imputnet/helium-linux/releases/download/${version}/${pname}-${version}-arm64_linux.tar.xz";
    hash = "sha256-OnyFcFCY4c+exTlobpVKfqtKsaY5QC0fG9nlJBC7QQ8=";
  };

  # With strictDeps on, some shebangs were not being patched correctly.
  strictDeps = false;

  nativeBuildInputs = [
    makeWrapper
    patchelf
  ];

  buildInputs = [
    # needed for XDG_ICON_DIRS
    adwaita-icon-theme
    glib
    gtk3
    gtk4
    # needed for GSETTINGS_SCHEMAS_PATH
    gsettings-desktop-schemas
  ];

  installPhase = ''
    runHook preInstall

    mkdir -p $out/bin $out/lib $out/share/applications \
      $out/share/icons/hicolor/256x256/apps

    cp -a . $out/lib/helium
    chmod -R u+w $out/lib/helium

    # Drop the upstream shell wrapper; replaced by the Nix wrapper below.
    rm -f $out/lib/helium/helium-wrapper

    # Replace the bundled vulkan-loader with nixpkgs' vulkan-loader.
    rm -f $out/lib/helium/libvulkan.so.1
    ln -s ${lib.getLib vulkan-loader}/lib/libvulkan.so.1 $out/lib/helium/libvulkan.so.1

    install -m 644 $out/lib/helium/helium.desktop $out/share/applications/helium.desktop
    substituteInPlace $out/share/applications/helium.desktop \
      --replace-fail 'Exec=helium' "Exec=$out/bin/helium"

    if [ -e $out/lib/helium/product_logo_256.png ]; then
      install -m 644 $out/lib/helium/product_logo_256.png \
        $out/share/icons/hicolor/256x256/apps/helium.png
    fi

    # "--simulate-outdated-no-au" disables auto updates and browser outdated popup
    makeWrapper "$out/lib/helium/helium" "$out/bin/helium" \
      --prefix LD_LIBRARY_PATH : "$out/lib/helium:${rpath}" \
      --prefix PATH            : "${binpath}" \
      --suffix PATH            : "${lib.makeBinPath [ xdg-utils ]}" \
      --prefix XDG_DATA_DIRS   : "$XDG_ICON_DIRS:$GSETTINGS_SCHEMAS_PATH:${addDriverRunpath.driverLink}/share" \
      --set CHROME_WRAPPER     "helium" \
      --add-flags "\''${NIXOS_OZONE_WL:+\''${WAYLAND_DISPLAY:+--ozone-platform-hint=auto --enable-features=WaylandWindowDecorations --enable-wayland-ime=true}}" \
      --add-flags "--simulate-outdated-no-au='Tue, 31 Dec 2099 23:59:59 GMT'" \
      --add-flags ${lib.escapeShellArg commandLineArgs}

    for elf in $out/lib/helium/{helium,helium_crashpad_handler,chromedriver}; do
      if [ -e "$elf" ]; then
        patchelf --set-rpath "$out/lib/helium:${rpath}" "$elf"
        patchelf --set-interpreter ${bintools.dynamicLinker} "$elf"
      fi
    done

    runHook postInstall
  '';

  passthru = {
    updateScript = null;
  };

  meta = {
    description = "Chromium-based privacy-focused web browser (upstream binary release)";
    homepage = "https://helium.imput.net";
    license = lib.licenses.gpl3Only;
    platforms = [ "aarch64-linux" ];
    sourceProvenance = with lib.sourceTypes; [ binaryNativeCode ];
    mainProgram = "helium";
  };
}
