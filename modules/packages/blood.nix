{
  perSystem =
    { pkgs, lib, ... }:
    {
      packages.blood = pkgs.stdenv.mkDerivation (finalAttrs: {
        pname = "blood";
        version = "0.0.26";
        src = pkgs.fetchurl {
          url = "https://github.com/anomalyco/blood/releases/download/v${finalAttrs.version}/blood-${finalAttrs.version}-linux-x86_64.tar.gz";
          hash = "sha256-SNhVlUCDERKuNdVpnbmQ7sUXZWbu6OOsKVBf005iweY=";
        };
        sourceRoot = ".";
        nativeBuildInputs = [
          pkgs.autoPatchelfHook
          pkgs.makeWrapper
        ];
        # Keep the prebuilt binaries and std-store as released.
        dontStrip = true;
        # blood finds std-store/ and share/ next to its own executable, and
        # links with clang. Suffixed, so a clang already on PATH wins.
        installPhase = ''
          mkdir -p $out/libexec/blood $out/bin
          cp -r . $out/libexec/blood
          for bin in blood blood-dev; do
            makeWrapper $out/libexec/blood/$bin $out/bin/$bin \
              --suffix PATH : ${lib.makeBinPath [ pkgs.clang ]}
          done
        '';
        meta.mainProgram = "blood";
      });
    };
}
