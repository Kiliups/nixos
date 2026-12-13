# Development options

This file is generated from the option metadata in
[`kiliups/nixos`](https://github.com/kiliups/nixos/tree/main/modules/development).
Do not edit it manually.

Set options in your Home Manager configuration:

```nix
{
  development.shell.enable = true;
  development.herdr.config = builtins.readFile ./herdr.toml;
  development.tmux.config = builtins.readFile ./tmux.conf;
  development.lazyvim.config = ./nvim;
  development.agents.packages = [ "opencode-desktop" ];
  development.agents.skills = {
    project = ./skills/project;
  };
  development.languages.go.enable = false;
}
```

## MCP server integration

Enabling any AI agent also enables Home Manager's shared MCP registry.
Define servers once under `programs.mcp.servers`; Claude Code, Codex, and
OpenCode receive them automatically. Zed also receives them when
`development.zed.enable` is enabled. Cursor receives the same servers in
`~/.cursor/mcp.json` and the shared skills through `~/.agents/skills`.
## `development.agents.instructions`

Base instructions shared by Claude Code, Codex, Cursor, and OpenCode. Setting this option replaces the default base instructions.

Type: `strings concatenated with "\n"`

Default:

```nix
''
  # Agent Instructions

  - Make the smallest idiomatic, maintainable change. Follow existing conventions, avoid duplication and unnecessary complexity, and remove obsolete code.
  - Use `nix shell` for missing tools.
  - Run relevant existing tests. Do not add tests to repositories without them.
  - Ensure lint and formatting checks pass before committing or pushing.
  - Before committing, pushing, or opening a PR, show the proposed changes and commit message, then wait for approval.
  - Never add AI attribution to commit messages.
''
```

Example:

```nix
''
  # Project instructions

  - Run the test suite before committing.
''
```

## `development.agents.packageOverrides`

Individual agent package overrides by upstream name, using complete derivations from pinned inputs.

Type: `attribute set of package`

Default:

```nix
{ }
```

## `development.agents.packages`

Packages installed for enabled AI agents. opencode-desktop installs Numtide's opencode2 desktop package and is installed only when development.opencode.enable is also enabled. rtk from Numtide token-compacts CLI output: when enabled, Claude Code runs commands through its Bash hook, Codex through its PreToolUse hook, and Cursor through its preToolUse hook.

Type: `list of (one of "nodejs", "opencode-desktop", "rtk", "chatgpt", "t3code", "t3code-desktop")`

Default:

```nix
[
  "nodejs"
  "opencode-desktop"
  "rtk"
  "chatgpt"
  "t3code"
  "t3code-desktop"
]
```

## `development.agents.skills`

Complete skill set shared by Claude Code, Codex, Cursor, and OpenCode. The default contains Ponytail skills and Anthropic's frontend-design. Skills set here are merged into the default set, so a single entry only adds one skill. Use `lib.mkForce` to replace the default set entirely.

Type: `attribute set of absolute path`

Default:

```nix
{
  ponytail = "<ponytail>/skills/ponytail";
  ponytail-review = "<ponytail>/skills/ponytail-review";
  ponytail-audit = "<ponytail>/skills/ponytail-audit";
  ponytail-debt = "<ponytail>/skills/ponytail-debt";
  ponytail-gain = "<ponytail>/skills/ponytail-gain";
  ponytail-help = "<ponytail>/skills/ponytail-help";
  frontend-design = "<anthropic-skills>/skills/frontend-design";
}

```

Example:

```nix
{
  project = ./skills/project;
}

```

## `development.claude.enable`

Whether to enable Claude Code with shared instructions and skills, programs.mcp.servers integration, and the cc shell alias.

Type: `boolean`

Default:

```nix
false
```

Example:

```nix
true
```

## `development.codex.enable`

Whether to enable Codex with shared instructions and skills, programs.mcp.servers integration, and the cx shell alias.

Type: `boolean`

Default:

```nix
false
```

Example:

```nix
true
```

## `development.cursor.enable`

Whether to enable Cursor CLI with shared instructions, skills, MCP servers, Ponytail, and the ccli shell alias.

Type: `boolean`

Default:

```nix
false
```

Example:

```nix
true
```

## `development.full.enable`

Whether to enable development.shell, development.herdr, development.tmux, development.starship, development.lazyvim, development.vscode, development.zed, and every built-in language; Git, C, and Nix are enabled by default, while Claude Code, Codex, Cursor, and OpenCode remain disabled.

Type: `boolean`

Default:

```nix
false
```

Example:

```nix
true
```

## `development.git.enable`

Whether to enable Git with main as the default branch, rebasing pulls, and the GitHub CLI.

Type: `boolean`

Default:

```nix
true
```

Example:

```nix
true
```

## `development.herdr.config`

Complete TOML configuration installed as ~/.config/herdr/config.toml. The default disables onboarding, uses Ctrl+Space as the prefix, configures Ctrl+Alt+H/J/K/L pane navigation and prefix-H/V splits, enables pane borders and terminal toasts, and hides the single-tab bar. Setting this option replaces all default Herdr settings.

Type: `strings concatenated with "\n"`

Default:

```nix
''
  onboarding = false

  [keys]
  prefix = "ctrl+space"
  detach = "prefix+d"
  rename_tab = "prefix+comma"
  focus_pane_left = "ctrl+alt+h"
  focus_pane_right = "ctrl+alt+l"
  focus_pane_up = "ctrl+alt+k"
  focus_pane_down = "ctrl+alt+j"
  previous_tab = ["prefix+p", "shift+left"]
  next_tab = ["prefix+n", "shift+right"]
  close_tab = "prefix+ampersand"
  last_pane = "prefix+semicolon"
  cycle_pane_next = "prefix+o"
  split_vertical = ["prefix+v", "prefix+%"]
  split_horizontal = ["prefix+h", "prefix+\""]

  [ui]
  pane_borders = true
  pane_gaps = false
  hide_tab_bar_when_single_tab = true

  [ui.toast]
  delivery = "terminal"
  delay_seconds = 1
  [experimental]
  kitty_graphics = true
''
```

Example:

```nix
''
  onboarding = false

  [keys]
  prefix = "ctrl+a"
''
```

## `development.herdr.enable`

Whether to enable Herdr terminal multiplexer, hdl single-project and hdlm multi-project AI/editor workspace helpers, jq and coreutils helper dependencies, and Herdr's experimental Kitty graphics rendering.

Type: `boolean`

Default:

```nix
false
```

Example:

```nix
true
```

## `development.languages`

Language toolchains, each wiring its packages, VS Code extensions and settings, Zed extensions and settings, and LazyVim extras into the enabled editors. C and Nix are enabled by default. The built-in languages are angular, astro, c, go, java, nix, php, python, rust, svelte, typescript, typst, vue; adding an attribute defines a new one.

Type: `attribute set of (submodule)`

Default:

```nix
{ }
```

Example:

```nix
{
  go.enable = true;
  typescript.packages = [ pkgs.bun ];
  elixir = {
    enable = true;
    packages = [ pkgs.elixir ];
    lazyvim.extras = [ "lang.elixir" ];
  };
}

```

## `development.lazyvim.config`

Complete Neovim configuration directory installed as ~/.config/nvim.

Type: `absolute path`

Example:

```nix
./nvim
```

## `development.lazyvim.enable`

Whether to enable Neovim as the default editor with vi and vim aliases, the complete LazyVim configuration, cargo, rustc, tree-sitter, marksman, lazygit, and lazydocker.

Type: `boolean`

Default:

```nix
false
```

Example:

```nix
true
```

## `development.opencode.enable`

Whether to enable OpenCode with shared instructions and skills, programs.mcp.servers integration, the Ponytail plugin, and the opc shell alias.

Type: `boolean`

Default:

```nix
false
```

Example:

```nix
true
```

## `development.shell.enable`

Whether to enable Zsh with completion, autosuggestions, syntax highlighting, desktop-style word movement and deletion (Ctrl/Option+Arrow, Ctrl+Backspace/Delete stopping at punctuation), direnv with nix-direnv, zoxide replacing cd, aliases for eza, fastfetch, and nix develop, plus bat, btop, fastfetch, ripgrep, eza, and fd.

Type: `boolean`

Default:

```nix
false
```

Example:

```nix
true
```

## `development.starship.enable`

Whether to enable Starship with a one-line prompt showing the Nix shell indicator, username (plus @hostname over SSH), three-segment directory path, Git branch, and red or green command-status character.

Type: `boolean`

Default:

```nix
false
```

Example:

```nix
true
```

## `development.tmux.config`

Configuration appended to ~/.config/tmux/tmux.conf after the plugins. Setting this option replaces all default tmux keybindings and settings; tmux, tmux-sensible, tmux-yank, Catppuccin Macchiato, tdl, tdlm, tsl, and tml remain installed.

Type: `strings concatenated with "\n"`

Default:

```nix
builtins.readFile <default tmux.conf>
```

Example:

```nix
builtins.readFile ./tmux.conf
```

## `development.tmux.enable`

Whether to enable tmux with mouse and extended keys, Ctrl+Space prefix, prefix-arrow pane navigation, Shift-arrow window navigation, vi copy mode, current-directory splits, tmux-sensible, tmux-yank, Catppuccin Macchiato, and four layout helpers: tdl opens an editor and up to two agents for one project, tdlm applies that layout to every subdirectory, tsl runs one command in multiple panes, and tml runs multiple commands in tiled panes.

Type: `boolean`

Default:

```nix
false
```

Example:

```nix
true
```

## `development.vscode.enable`

Whether to enable VS Code with Catppuccin theme and icon, Prettier, Remote SSH, VSCodeVim, GitLens, and Todo Tree extensions; Catppuccin Macchiato, relative line numbers, format-on-save, autosave, JSON and Markdown wrapping, and the extensions and settings contributed by the enabled languages.

Type: `boolean`

Default:

```nix
false
```

Example:

```nix
true
```

## `development.zed.enable`

Whether to enable Zed patched to hide terminal tab headers and disable resizing, with Vim mode, a fixed hdl-style layout (editor/agent 60/40, full-width terminal below at 15% height), Herdr-style Ctrl+Space keybindings for the agent panel, sidebar, Git panel, bottom dock, terminal splits, closing panes, and zoom, Ctrl+Alt+H/J/K/L pane navigation shared with Herdr, G A code actions, mutable settings and keymaps, programs.mcp.servers integration, and enabled-language extensions and settings.

Type: `boolean`

Default:

```nix
false
```

Example:

```nix
true
```

## `programs.mcp.enable`

Whether to enable mcp.

Type: `boolean`

Default:

```nix
false
```

Example:

```nix
true
```

## `programs.mcp.servers`

MCP server configurations written to `$XDG_CONFIG_HOME/mcp/mcp.json`.

Each server is either a local (stdio) server via `command`
or a remote (HTTP/SSE) server via `url`.

Besides declared options, arbitrary MCP fields are allowed.


Type: `attribute set of (open submodule of (JSON value))`

Default:

```nix
{ }
```

Example:

```nix
{
  everything = {
    command = "npx";
    args = [ "-y" "@modelcontextprotocol/server-everything" ];
  };
  context7 = {
    url = "https://mcp.context7.com/mcp";
    headers.CONTEXT7_API_KEY = "{env:CONTEXT7_API_KEY}";
  };
  codeberg = {
    command = "/path/to/forgejo-mcp";
    args = [ "transport" "stdio" "--url" "https://codeberg.org" ];
    env.FORGEJO_ACCESS_TOKEN.file = "/run/secrets/codeberg_token";
  };
}

```
