{
  config,
  lib,
  pkgs,
  agentPackages,
  agentSources,
  ...
}:
let
  cfg = config.development.agents;
  inherit (agentSources) ponytail;
  packageNames = [
    "nodejs"
    "opencode-desktop"
    "rtk"
    "chatgpt"
    "t3code"
    "t3code-desktop"
  ];
  claudeEnabled = config.development.claude.enable;
  codexEnabled = config.development.codex.enable;
  cursorEnabled = config.development.cursor.enable;
  opencodeEnabled = config.development.opencode.enable;
  anyAgentEnabled = claudeEnabled || cursorEnabled || codexEnabled || opencodeEnabled;
  rtkEnabled = lib.elem "rtk" cfg.packages;
in
{
  options.development = {
    agents = {
      packageOverrides = lib.mkOption {
        type = lib.types.attrsOf lib.types.package;
        default = { };
        description = "Individual agent package overrides by upstream name, using complete derivations from pinned inputs.";
      };

      packages = lib.mkOption {
        type = lib.types.listOf (lib.types.enum packageNames);
        default = packageNames;
        description = "Packages installed for enabled AI agents. opencode-desktop installs Numtide's opencode2 desktop package and is installed only when development.opencode.enable is also enabled. rtk from Numtide token-compacts CLI output: when enabled, Claude Code runs commands through its Bash hook, Codex through its PreToolUse hook, and Cursor through its preToolUse hook.";
      };

      instructions = lib.mkOption {
        type = lib.types.lines;
        default = ''
          # Agent Instructions

          - Make the smallest idiomatic, maintainable change. Follow existing conventions, avoid duplication and unnecessary complexity, and remove obsolete code.
          - Use `nix shell` for missing tools.
          - Run relevant existing tests. Do not add tests to repositories without them.
          - Ensure lint and formatting checks pass before committing or pushing.
          - Before committing, pushing, or opening a PR, show the proposed changes and commit message, then wait for approval.
          - Never add AI attribution to commit messages.
        '';
        description = "Base instructions shared by Claude Code, Codex, Cursor, and OpenCode. Setting this option replaces the default base instructions.";
        example = ''
          # Project instructions

          - Run the test suite before committing.
        '';
      };
    };

    claude.enable = lib.mkEnableOption "Claude Code with shared instructions and skills, programs.mcp.servers integration, and the cc shell alias";
    codex.enable = lib.mkEnableOption "Codex with shared instructions and skills, programs.mcp.servers integration, and the cx shell alias";
    cursor.enable = lib.mkEnableOption "Cursor CLI with shared instructions, skills, MCP servers, Ponytail, and the ccli shell alias";
    opencode.enable = lib.mkEnableOption "OpenCode with shared instructions and skills, programs.mcp.servers integration, the Ponytail plugin, and the opc shell alias";
  };

  config = {
    _module.args = {
      inherit anyAgentEnabled;
      agentPackages =
        agentSources.llm-agents.packages.${pkgs.stdenv.hostPlatform.system} // cfg.packageOverrides;
    };

    programs = {
      mcp.enable = anyAgentEnabled;

      claude-code = lib.mkIf claudeEnabled {
        enable = true;
        package = agentPackages.claude-code;
        enableMcpIntegration = true;
        mutableSettings = true;
        context = cfg.instructions + lib.optionalString rtkEnabled "\n@RTK.md";
        inherit (cfg) skills;
        settings.env.CLAUDE_CODE_CERT_STORE = "bundled,system";
        settings.hooks = lib.optionalAttrs rtkEnabled {
          PreToolUse = [
            {
              matcher = "Bash";
              hooks = [
                {
                  type = "command";
                  command = "rtk hook claude";
                }
              ];
            }
          ];
        };
      };

      codex = lib.mkIf codexEnabled {
        enable = true;
        package = agentPackages.codex;
        enableMcpIntegration = true;
        mutableSettings = true;
        settings = {
          approval_policy = "on-request";
          approvals_reviewer = "auto_review";
          sandbox_mode = "workspace-write";
          features.browser_use = true;
          features.computer_use = true;
        };
        context =
          cfg.instructions + lib.optionalString rtkEnabled "\n@${config.home.homeDirectory}/.codex/RTK.md";
        inherit (cfg) skills;
        hooks = lib.optionalAttrs rtkEnabled {
          PreToolUse = [
            {
              matcher = "Bash";
              hooks = [
                {
                  type = "command";
                  command = "rtk hook codex";
                }
              ];
            }
          ];
        };
      };

      opencode = lib.mkIf opencodeEnabled {
        enable = true;
        package = agentPackages.opencode2;
        enableMcpIntegration = true;
        tui = lib.mkForce { };
        cli = lib.mkIf (config.programs.opencode.themes ? stylix) {
          theme.name = "stylix";
        };
        context = cfg.instructions;
        skills = lib.filterAttrs (
          _: source: !lib.hasPrefix "${ponytail}/skills/" (toString source)
        ) cfg.skills;
        settings = {
          plugin = [ "${ponytail}/.opencode/plugins/ponytail.mjs" ];
          permissions = [
            {
              action = "browser";
              resource = "*";
              effect = "allow";
            }
          ];
        };
      };

      zsh.shellAliases =
        lib.optionalAttrs claudeEnabled { cc = "claude"; }
        // lib.optionalAttrs cursorEnabled { ccli = "cursor-agent"; }
        // lib.optionalAttrs codexEnabled { cx = "codex"; }
        // lib.optionalAttrs opencodeEnabled {
          opc = "opencode2";
          opencode = "opencode2";
        };
    };

    home.file =
      lib.optionalAttrs (claudeEnabled && rtkEnabled) {
        ".claude/RTK.md".source = "${agentPackages.rtk.src}/hooks/rtk-awareness.md";
      }
      // lib.optionalAttrs (codexEnabled && rtkEnabled) {
        ".codex/RTK.md".source = "${agentPackages.rtk.src}/hooks/rtk-awareness.md";
      }
      // lib.optionalAttrs (cursorEnabled && rtkEnabled) {
        ".cursor/hooks.json".text = builtins.toJSON {
          version = 1;
          hooks.preToolUse = [
            {
              command = "rtk hook cursor";
              matcher = "Shell";
            }
          ];
        };
      };
  };
}
