{
  perSystem =
    { pkgs, ... }:
    {
      # Statically linked Go binary, so no patchelf needed.
      packages.dev-ai = pkgs.stdenv.mkDerivation (finalAttrs: {
        pname = "dev-ai";
        version = "0.25.2";
        src = pkgs.fetchurl {
          url = "https://github1.vg.vector.int/vector/dev-ai-cli/releases/download/v${finalAttrs.version}/dev-ai-linux-amd64";
          hash = "sha256-9C/vfsU+/+lvGamlm/OsNM9l+mQNY3n21sPB0npgIiw=";
        };
        dontUnpack = true;
        installPhase = ''
          install -Dm755 $src $out/bin/dev-ai
        '';
      });
    };
}
