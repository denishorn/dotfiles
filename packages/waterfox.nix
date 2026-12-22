{
  lib,
  stdenv,
  stdenvNoCC,
  fetchurl,
  makeWrapper,
  wrapFirefox,
  wrapGAppsHook3,
  autoPatchelfHook,
  patchelfUnstable, # needed for --no-clobber-old-sections (Firefox relrhack)
  alsa-lib,
  curl,
  dbus-glib,
  gtk3,
  libxtst,
  libva,
  pciutils,
  pipewire,
  adwaita-icon-theme,
  # Fixed, writable profile used by the Nix-managed ricing files.
  profileDir,
}:

let
  version = "6.7.10";
  binaryName = "waterfox";

  unwrapped = stdenv.mkDerivation {
    pname = "waterfox-bin-unwrapped";
    inherit version;

    src = fetchurl {
      url = "https://cdn.waterfox.com/waterfox/releases/${version}/Linux_aarch64/waterfox-${version}.tar.bz2";
      hash = "sha256-7hzW50YEIXRyyMVYge+9ORXWk5ftkHnlspVI3tCufTY=";
    };

    nativeBuildInputs = [
      wrapGAppsHook3
      autoPatchelfHook
      patchelfUnstable
    ];

    buildInputs = [
      gtk3
      adwaita-icon-theme
      alsa-lib
      dbus-glib
      libxtst
    ];

    runtimeDependencies = [
      curl
      libva.out
      pciutils
    ];

    appendRunpaths = [ "${pipewire}/lib" ];

    # Firefox uses "relrhack" to manually process relocations from a fixed offset
    patchelfFlags = [ "--no-clobber-old-sections" ];

    installPhase = ''
      runHook preInstall

      mkdir -p $out/lib $out/bin
      cp -r . $out/lib/waterfox-bin-${version}
      ln -s $out/lib/waterfox-bin-${version}/waterfox $out/bin/${binaryName}

      runHook postInstall
    '';

    passthru = {
      inherit binaryName;
      applicationName = "Waterfox";
      libName = "waterfox-bin-${version}";
      withFFmpeg = true;
      withGSSAPI = true;
      inherit gtk3;
    };

    meta = {
      description = "Fork of Firefox focused on privacy, security and freedom (upstream binary release)";
      homepage = "https://www.waterfox.net";
      license = lib.licenses.mpl20;
      platforms = [ "aarch64-linux" ];
      mainProgram = binaryName;
      hydraPlatforms = [ ];
      sourceProvenance = with lib.sourceTypes; [ binaryNativeCode ];
    };
  };

  wrapped = wrapFirefox unwrapped { };
in
stdenvNoCC.mkDerivation {
  pname = "waterfox";
  inherit version;

  nativeBuildInputs = [ makeWrapper ];

  buildCommand = ''
    mkdir -p $out/bin $out/share/applications
    makeWrapper ${wrapped}/bin/waterfox $out/bin/waterfox \
      --add-flags "--profile ${profileDir}"
    ln -s ${wrapped}/share/icons $out/share/icons
    cp ${wrapped}/share/applications/waterfox.desktop $out/share/applications/
    substituteInPlace $out/share/applications/waterfox.desktop \
      --replace-fail 'Exec=waterfox ' "Exec=$out/bin/waterfox "
  '';

  meta = unwrapped.meta // { mainProgram = "waterfox"; };
}
