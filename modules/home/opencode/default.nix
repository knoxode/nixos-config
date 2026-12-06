{...}: {
  programs.opencode = {
    enable = true;

    settings = {
      model = "openrouter/z-ai/glm-5.3-flash";

      mcp.cloudflare = {
        type = "remote";
        url = "https://mcp.cloudflare.com/mcp";
        enabled = true;
        oauth = {};
      };

      providers.openrouter = {
        env = ["OPENROUTER_API_KEY"];

        models = {
          "z-ai/glm-5.3-flash" = {};
          "minimax/minimax-m3.1-flash" = {};
          "deepseek/deepseek-v4-flash-0731" = {};
          "qwen/qwen3.8-27b" = {};
        };
      };
    };
  };
}
