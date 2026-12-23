# Debian + WSL setup

My Debian configs, plus a script that sets up a new machine. Works on Debian 13 or newer, in WSL or installed normally.

On a new Windows PC, start with the [WSL guide](docs/wsl.md). Once you have a Debian terminal, come back here.

## Quick start

```bash
sudo apt update && sudo apt install -y git
git clone https://github.com/bartech-g/wsl-windows.git ~/dotfiles
cd ~/dotfiles
./install.sh
```

Then open a new terminal. The first time you run `nvim`, give it a minute to finish installing language tools.

Keep the `~/dotfiles` folder: your configs are links into it.

## What it does

- Installs git, build tools, starship, fzf, bat, eza, ripgrep, fd and a few small helpers
- Installs the latest nvm, Node LTS and the latest stable Neovim
- Asks for your git name and email, and saves them in `~/.gitconfig.local`
- Links `.bashrc`, `.profile`, `.gitconfig`, `starship.toml` and the Neovim config into your home folder
- Installs the Neovim plugins at the versions saved in `lazy-lock.json`

Any file it replaces is moved to `~/.dotfiles-backup/` first. It never touches SSH keys.

| Option | Effect |
| --- | --- |
| `--with-bun` | Also install Bun |
| `--with-go` | Also install the latest Go |
| `--with-gh` | Also install the GitHub CLI |
| `--all` | Install all three |
| `--links-only` | Only link the configs, install nothing |

## Guides

1. [Install WSL with Debian or Ubuntu](docs/wsl.md)
2. [Windows Terminal: font and Tokyo Night](docs/windows-terminal.md)
3. [Create an SSH key and add it to GitHub](docs/ssh.md)
4. [VS Code](docs/vscode.md)

## Day to day

**Save a config change.** Edit files as usual, then:

```bash
cd ~/dotfiles
git add -A && git commit -m "Update config" && git push
```

Pushing needs an [SSH key](docs/ssh.md).

**Update everything.** `git pull`, then run `./install.sh` again. It also picks up new Neovim, nvm and Node LTS versions.

**Private or machine-specific settings.** This repo is public, so put API keys and local tweaks in `~/.bashrc.local`, and git settings in `~/.gitconfig.local`. Neither is tracked. Avoid `git config --global`, because it writes to the tracked `.gitconfig`.

**Undo.** Delete the link and move the original back from `~/.dotfiles-backup/`.
