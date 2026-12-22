# Set up dotfiles on a fresh Omarchy install

Start after your first login to the Omarchy desktop. These files use Omarchy’s
Lua-based Hyprland configuration and shell plugins. Run the commands in the
same terminal as your normal user. Only package installation needs sudo.

## 1. Install the tools and clone the repository

```sh
sudo pacman -S --needed git chezmoi
mkdir -p ~/Projects
git clone https://github.com/gabrielpistore/dotfiles.git ~/Projects/dotfiles
cd ~/Projects/dotfiles
```

Keep this checkout in place. Chezmoi will use it as the source for future
changes. If you use a fork, clone your fork instead.

## 2. Initialize chezmoi

```sh
chezmoi --source "$PWD" init
chezmoi source-path
```

The second command should print the full path to your checkout. If it points
elsewhere, check `sourceDir` in `~/.config/chezmoi/chezmoi.toml` before continuing.

**Automatic Git pushes are enabled.** If you only want to use these settings,
edit the generated `~/.config/chezmoi/chezmoi.toml` and set both `autoCommit`
and `autoPush` to `false` under `[git]`. Running `init` again can restore the
[template defaults](../.chezmoi.toml.tmpl).

## 3. Review the changes

```sh
chezmoi diff
```

Omarchy already provides configuration files. Back up any local edits you
want to keep before applying the diff. Press `q` to exit the pager.

- **Displays** — The [monitor file](../dot_config/hypr/monitors.lua) leaves
  layout and scaling to Omarchy’s monitor panel. Use the panel in the top bar
  to adjust your displays.
- **Apps** — Applying dotfiles does not install apps. Install Ghostty if you
  want to use the included terminal settings.
- **Superwhisper** — The panel expects
  `/opt/superwhisper/assets/omarchy-plugin/superwhisper-panel`. Without
  Superwhisper, the symlink will point to a missing directory. To skip it,
  add `.config/omarchy/plugins/superwhisper-panel` to `.chezmoiignore` and
  remove the `superwhisper.panel` object from
  [the shell configuration](../dot_config/omarchy/private_shell.json).
  These edits change your checkout. Review `chezmoi diff` again afterward.

## 4. Apply and verify

```sh
chezmoi apply
chezmoi status
hyprctl reload
hyprctl configerrors
```

Review any overwrite prompts. An empty `chezmoi status` means the managed
files match the checkout. If Hyprland reports errors, check the named files
before logging out. Open a new terminal for the Bash settings, then check
that the custom dock and menu appear.

## Pull future changes

```sh
cd ~/Projects/dotfiles
git pull --ff-only
chezmoi diff
```

After reviewing the changes, run `chezmoi apply`. If you edited tracked files
locally, check `git status` before pulling and keep any changes you need.
