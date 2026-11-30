{ inputs, ... }:
{
  imports = [ inputs.git-hooks.flakeModule ];

  perSystem =
    { ... }:
    {
      pre-commit.settings.hooks = {
        deadnix.enable = true;
        editorconfig-checker.enable = true;
        nixfmt.enable = true;
        stylua.enable = true;
        typos.enable = true;
      };
    };
}
