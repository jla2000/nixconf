{
  perSystem =
    { pkgs, ... }:
    {
      packages.grimoire = pkgs.stdenv.mkDerivation (finalAttrs: {
        pname = "grimoire";
        version = "0.11.1";
        src = pkgs.fetchzip {
          url = "https://github.com/grimoire-rs/grimoire/releases/download/v${finalAttrs.version}/grimoire-x86_64-unknown-linux-gnu.tar.gz";
          hash = "sha256-4xo7bRCItFRc95guI1PBlIW8cGfKu3Q841ExeWC8h50=";
        };
        nativeBuildInputs = [ pkgs.autoPatchelfHook ];
        buildInputs = [ pkgs.libgcc ];
        installPhase = ''
          install -Dm755 grim $out/bin/grim
        '';
        meta.mainProgram = "grim";
      });
    };
}
