{ ... }:
{
  xdg.configFile."opencode/opencode.jsonc".text = builtins.toJSON {
    "$schema" = "https://opencode.ai/config.json";
    mcp = {
      "open-pencil" = {
        type = "local";
        command = [ "openpencil-mcp" ];
        enabled = true;
      };
    };
  };
}
