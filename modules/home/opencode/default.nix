{
  pkgs,
  inputs,
  config,
  ...
}: let
  nixAgent = inputs.nix-agent.packages.${pkgs.stdenv.hostPlatform.system}.default;
in {
  programs.opencode = {
    enable = true;

    # The GitHub MCP command needs both binaries inside the wrapped OpenCode
    # PATH, including the systemd web service.
    extraPackages = [pkgs.gh pkgs.github-mcp-server nixAgent];

    # Shared instructions and agents for every host. Project AGENTS.md files
    # still apply on top of this.
    context = ./AGENTS.md;

    agents.reviewer = ./agents/reviewer.md;

    settings = {
      model = "openrouter/deepseek/deepseek-v4.1-flash-1017";

      providers.openrouter = {
        env = ["OPENROUTER_API_KEY"];

        models = {
          "deepseek/deepseek-v4.1-flash-1017" = {};
          "z-ai/glm-5.3-flash" = {};
          "minimax/minimax-m3.1-flash" = {};
          "deepseek/deepseek-v4-flash-0731" = {};
          "qwen/qwen3.8-27b" = {};
        };
      };

      # Subagents inherit the default model. Pin it explicitly so a future
      # default change does not silently make background work more expensive.
      agents = {
        explore = {
          model = "openrouter/deepseek/deepseek-v4.1-flash-1017";
          steps = 8;
        };
        general = {
          model = "openrouter/deepseek/deepseek-v4.1-flash-1017";
          steps = 16;
        };
      };

      # Give multi-step work a visible plan, but keep nesting at one level so
      # a background task cannot multiply itself.
      experimental = {
        todo = true;
        subagent_depth = 1;
      };

      # Production actions still need a human. Keep the prompt at the tool
      # layer as a backstop to the repository AGENTS.md rules.
      permissions = [
        {
          action = "shell";
          resource = "*gh pr merge *";
          effect = "ask";
        }
        {
          action = "shell";
          resource = "*hl deploy *";
          effect = "ask";
        }
        {
          action = "shell";
          resource = "*hl apply *";
          effect = "ask";
        }
        {
          action = "shell";
          resource = "*docker stack deploy *";
          effect = "ask";
        }
      ];

      compaction = {
        auto = true;
        keep.tokens = 15000;
        buffer = "15%";
      };

      tool_output = {
        max_lines = 2000;
        max_bytes = 51200;
      };

      # Official GitHub MCP server, local stdio mode. GitHub's remote endpoint
      # does not support dynamic client registration, so OpenCode's OAuth flow
      # fails. Use the existing `gh` token instead; it never enters the Nix
      # store or the config file.
      #
      # Keep the toolset list narrow: the server otherwise registers enough
      # tools to crowd the context window. Add toolsets as needed.
      #
      # The `projects` toolset needs the `project` scope on the gh OAuth token
      # (`gh auth refresh -s project`); without it project tools fail with
      # "requires one of ['read:project']".
      mcp.servers.github = {
        type = "local";
        enabled = true;
        command = [
          "sh"
          "-c"
          "set -e; token=$(gh auth token); if [ -z \"$token\" ]; then echo 'gh auth token returned empty' >&2; exit 1; fi; GITHUB_PERSONAL_ACCESS_TOKEN=$token exec github-mcp-server stdio --toolsets context,repos,issues,pull_requests,projects,actions,labels"
        ];
      };

      # Operational NixOS/Home Manager tools. Privileged automation is
      # deliberately not enabled: switch/rollback fail with `privilege` until
      # a human authenticates, while build/diff/eval/locate/check stay read-only.
      # Usage logging is on for the trial; it writes only local JSONL events.
      mcp.servers.nix-agent = {
        type = "local";
        enabled = true;
        command = ["${nixAgent}/bin/nix-agent"];
        env = {
          NIX_AGENT_FLAKE = "${config.home.homeDirectory}/alexos";
          NIX_AGENT_USAGE_LOG = "1";
        };
      };
    };
  };

  # Keep the server binary available outside OpenCode for manual use. The MCP
  # command above gets it from the wrapped PATH, not this profile entry.
  home.packages = [pkgs.github-mcp-server nixAgent];
}
