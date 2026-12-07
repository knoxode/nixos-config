{pkgs, ...}: {
  programs.opencode = {
    enable = true;

    settings = {
      model = "openrouter/z-ai/glm-5.3-flash";

      providers.openrouter = {
        env = ["OPENROUTER_API_KEY"];

        models = {
          "z-ai/glm-5.3-flash" = {};
          "minimax/minimax-m3.1-flash" = {};
          "deepseek/deepseek-v4-flash-0731" = {};
          "qwen/qwen3.8-27b" = {};
        };
      };

      # Official GitHub MCP server, local stdio mode. GitHub's remote endpoint
      # does not support dynamic client registration, so OpenCode's OAuth flow
      # fails. Use the existing `gh` token instead; it never enters the Nix
      # store or the config file.
      #
      # Keep the toolset list narrow: the server otherwise registers enough
      # tools to crowd the context window. Add toolsets as needed.
      mcp.servers.github = {
        type = "local";
        enabled = true;
        command = [
          "sh"
          "-c"
          "GITHUB_PERSONAL_ACCESS_TOKEN=$(gh auth token) exec github-mcp-server stdio --toolsets context,repos,issues,pull_requests,projects,actions,labels"
        ];
      };
    };
  };

  # Available for a local stdio fallback (PAT/device auth) if a host cannot
  # complete the remote OAuth flow.
  home.packages = [pkgs.github-mcp-server];
}
