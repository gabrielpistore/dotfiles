# Dotfiles

Personal [Omarchy](https://omarchy.org/) configuration managed with [chezmoi](https://www.chezmoi.io/).

## Setup

On an Omarchy system with chezmoi installed, run these commands from the
repository root. Review the diff before applying changes to your home directory.

```sh
chezmoi --source "$PWD" init
chezmoi diff
chezmoi apply
```
