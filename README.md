# NixOS Configuration

<div align="center">
<a href="https://nixos.org/">
  <img src="https://img.shields.io/static/v1?label=NixOS&message=unstable&style=for-the-badge&logo=nixos&color=89B4FA&logoColor=D9E0EE&labelColor=302D41" alt="NixOS unstable">
</a>
<a href="https://nix.dev/manual/nix/stable/command-ref/new-cli/nix3-flake">
  <img src="https://img.shields.io/static/v1?label=Nix%20Flakes&message=enabled&style=for-the-badge&logo=nixos&color=CBA6F7&logoColor=D9E0EE&labelColor=302D41" alt="Nix flakes enabled">
</a>
<a href="https://nix-community.github.io/home-manager/">
  <img src="https://img.shields.io/static/v1?label=Home%20Manager&message=managed&style=for-the-badge&logo=nixos&color=A6E3A1&logoColor=D9E0EE&labelColor=302D41" alt="Home Manager managed">
</a>
<a href="https://github.com/nix-community/stylix">
  <img src="https://img.shields.io/static/v1?label=Stylix&message=catppuccin&style=for-the-badge&logo=nixos&color=F5C2E7&logoColor=D9E0EE&labelColor=302D41" alt="Stylix Catppuccin">
</a>
</div>

Personal Nix flake for Linux and macOS machines. It manages NixOS,
nix-darwin, Home Manager, development tooling, applications, and theming from
one repository.

It features:

- Flake-based NixOS and nix-darwin systems.
- Home Manager user environments for Linux and macOS.
- Stylix with Catppuccin Macchiato theming and a matching GRUB theme.
- KDE Plasma 6 applications and sessions, plus Niri and DankMaterialShell for
  a cohesive tiling desktop.
- Zsh, tmux, Starship, Neovim, VS Code, Git, and AI coding agent tooling.
- Language modules for Angular, Astro, Go, Java, PHP, Python, Rust, Svelte,
  TypeScript, Typst, and Vue.

## Getting Started

This repository is the `public/` subtree of a private monorepo. It contains the
only flake and lockfile. A standalone checkout exposes the NixOS installer ISO,
Home Manager modules, cache modules, packages, and templates.

With the `nix-command` and `flakes` experimental features enabled, inspect the
outputs and build the installer on x86_64 Linux.

```bash
git clone https://github.com/kiliups/nixos.git
cd nixos
nix flake show
nix build .#nixosConfigurations.iso.config.system.build.isoImage
```

The standalone ISO uses the `live` account. Machine configurations are available
only when the flake can read host definitions from the same Git tree.

## Using the Development Module Elsewhere

The development tooling is exported as a standalone Home Manager module, so
another flake can import it without adopting the rest of this repository. It
needs `nixpkgs-unstable` and a recent `home-manager` for the
`programs.claude-code`, `programs.codex`, `programs.opencode`, and `programs.mcp`
options.

A ready-made consumer flake is available as a template:

```bash
nix flake init -t github:kiliups/nixos#development
```

It boils down to importing one module:

```nix
{
  inputs.nixos.url = "github:kiliups/nixos";

  outputs = { home-manager, nixos, ... }: {
    homeConfigurations.me = home-manager.lib.homeManagerConfiguration {
      modules = [
        nixos.homeModules.development
        {
          development = {
            shell.enable = true;
            lazyvim.enable = true;
            claude.enable = true;

            languages.go.enable = true;
          };
        }
      ];
    };
  };
}
```

`development.full.enable` turns on every editor, terminal, and built-in language
at once, leaving the AI agents opt-in.

Use `development.<tool>.enable` to select tools. Herdr, tmux, and LazyVim each
provide a complete `config` override; VS Code and Zed expose `settings` and
`extensions`. Disable a tool and configure its Home Manager program directly
when the bundled setup does not fit.

Languages are data rather than code, so a consumer can add one the same way the
built-ins are defined:

```nix
development.languages.elixir = {
  enable = true;
  packages = [ pkgs.elixir ];
  vscode.extensions = [ pkgs.vscode-extensions.jakebecker.elixir-ls ];
  zed.extensions = [ "elixir" ];
  lazyvim.extras = [ "lang.elixir" ];
};
```

Each enabled language contributes its packages, extensions, settings, and
LazyVim extras only to the editors that are themselves enabled.

## Host Configurations

The private checkout keeps host definitions alongside this subtree.

```text
monorepo/
├── hosts/
│   ├── default.nix
│   └── …
└── public/
    ├── flake.nix
    ├── flake.lock
    └── modules/
```

The flake imports `../hosts/default.nix` when present. Its `nixosHosts` and
`darwinHosts` attribute names become system output names. An optional `isoHost`
sets the installer account and platform. Add new host files to Git so Nix can
see them. Keep credentials out of these files and the Nix store.

Run the following commands from the monorepo root. Choose the rebuild command
for your platform and use the host name defined in `hosts/default.nix`.

```bash
nix flake update --flake ./public
sudo nixos-rebuild switch --flake "./public#$(hostname)"
sudo darwin-rebuild switch --flake "./public#$(hostname -s)"
```

For a standalone checkout, run `nix flake update` from the directory containing
`flake.nix`. The development module and templates work independently of the
host definitions.

## Theming

System theming is handled by Stylix with
`catppuccin-macchiato.yaml` from `base16-schemes`. The wallpaper is
`config/wallpaper.png`, and GRUB uses the bundled Catppuccin Macchiato theme in
`config/catppuccin-macchiato-grub-theme`.

## Repository Layout

| Path                                        | Description                                                |
| ------------------------------------------- | ---------------------------------------------------------- |
| `flake.nix`                                 | Inputs, host builders, exported modules, and templates     |
| `modules/development/`                      | Shell, editors, tmux, Starship, Git, agents, and languages |
| `modules/development/languages/builtin.nix` | Built-in language definitions, as plain data               |
| `modules/linux/hosts/`                      | Linux host config (shared, laptop, workstation)            |
| `modules/linux/`                            | Shared Linux user and terminal modules                     |
| `modules/linux/nixos/`                      | System-level NixOS desktop modules                         |
| `modules/linux/home/`                       | Home Manager desktop modules                               |
| `modules/darwin/`                           | macOS-specific modules                                     |
| `modules/darwin/host/`                      | macOS host config                                          |
| `modules/apps/`                             | Desktop application modules                                |
| `packages/`                                 | Custom package definitions shared by modules and CI        |
| `config/`                                   | Static config files, themes, wallpapers, and Neovim config |
| `templates/`                                | Flake templates for consumers and development shells       |

## Manual Notes

- Some KDE shortcuts may need to overwrite existing Plasma defaults after the
  first switch.
- **eduroam**: Scripts live in `config/eduroam`. Download the `.p12` certificate
  from <https://www.easyroam.de/home>, extract it with the helper script, and fix
  read permissions if needed.
- Templates: `nix flake init -t .#development` for a Home Manager flake built
  on the development module, `nix flake init -t .#python` for a Python shell.
