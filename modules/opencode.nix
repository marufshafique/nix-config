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
      # Penpot remote MCP (self-hosted).
      # Set env var before running opencode, e.g. per-project with direnv:
      #   export PENPOT_MCP_URL="https://<your-penpot-domain>/mcp/stream?userToken=YOUR_MCP_KEY"
      # Get the key from: Penpot → Your account → Integrations → MCP Server → Generate key.
      # In Penpot open a file and do File → MCP Server → Connect before prompting.
      "penpot" = {
        type = "remote";
        url = "{env:PENPOT_MCP_URL}";
        enabled = true;
      };
    };
  };
}
