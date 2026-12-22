# Dotfiles

Personal [Omarchy](https://omarchy.org/) configuration managed with [chezmoi](https://www.chezmoi.io/).

## What's included

- Hyprland keybindings, monitor layouts, input settings, and startup apps
- Omarchy shell settings, a dock with click-to-minimize and restore, and a menu widget
- Ghostty, Bash, and XCompose settings

## Setup

On an Omarchy system with chezmoi installed, run these commands from the
repository root. Review the diff before applying changes to your home directory.

```sh
chezmoi --source "$PWD" init
chezmoi diff
chezmoi apply
```

The init command generates `~/.config/chezmoi/chezmoi.toml` from
`.chezmoi.toml.tmpl`. It sets this checkout as the source directory and enables
automatic Git commits and pushes. To change these settings, edit the template
and rerun the init command.

Check the monitor settings in `dot_config/hypr/monitors.lua` for your hardware.
The Superwhisper panel symlink assumes Superwhisper is installed in `/opt/superwhisper`.
