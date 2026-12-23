#!/usr/bin/env bash
# Set up a Debian machine: packages, nvm, Node LTS, Neovim and config symlinks.
# Safe to run again; replaced files are moved to ~/.dotfiles-backup.
set -euo pipefail

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BACKUP="$HOME/.dotfiles-backup/$(date +%Y%m%d-%H%M%S)"
LINKS=(.bashrc .profile .gitconfig .config/starship.toml .config/nvim)

links_only=false with_bun=false with_go=false with_gh=false

usage() {
  cat <<'EOF'
Usage: ./install.sh [options]

  --links-only  only link the config files, install nothing
  --with-bun    also install Bun
  --with-go     also install the latest Go
  --with-gh     also install the GitHub CLI
  --all         install everything above
  -h, --help    show this help
EOF
}

for arg in "$@"; do
  case "$arg" in
  --links-only) links_only=true ;;
  --with-bun) with_bun=true ;;
  --with-go) with_go=true ;;
  --with-gh) with_gh=true ;;
  --all) with_bun=true with_go=true with_gh=true ;;
  -h | --help) usage; exit 0 ;;
  *) echo "Unknown option: $arg" >&2; usage >&2; exit 2 ;;
  esac
done

if $links_only && { $with_bun || $with_go || $with_gh; }; then
  echo "--links-only cannot be combined with options that install software." >&2
  exit 2
fi

log() { printf '\n\033[1;34m==> %s\033[0m\n' "$*"; }
die() { printf '\033[1;31mError: %s\033[0m\n' "$*" >&2; exit 1; }

tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT

# Print the tag that a GitHub repo's "latest release" page redirects to.
latest_tag() {
  local url
  url="$(curl -fsSL -o /dev/null -w '%{url_effective}' "https://github.com/$1/releases/latest")"
  [[ "$url" == */tag/* ]] || die "could not find the latest release of $1"
  echo "${url##*/}"
}

check_system() {
  [ "$(id -u)" -ne 0 ] || die "run this as your normal user, not root"
  $links_only && return
  local id version
  id="$(. /etc/os-release && echo "${ID:-}")"
  version="$(. /etc/os-release && echo "${VERSION_ID:-}")"
  [ "$id" = debian ] || die "only Debian is supported (found: ${id:-unknown})"
  # Testing and unstable have no VERSION_ID.
  [ -z "$version" ] || [ "$version" -ge 13 ] || die "Debian 13 or newer is required (found: $version)"
  case "$(uname -m)" in
  x86_64) NVIM_ARCH=x86_64 GO_ARCH=amd64 ;;
  aarch64) NVIM_ARCH=arm64 GO_ARCH=arm64 ;;
  *) die "unsupported CPU: $(uname -m)" ;;
  esac
}

install_packages() {
  log "Installing Debian packages (sudo may ask for your password)"
  local packages=(git curl ca-certificates build-essential unzip bash-completion
    wl-clipboard fzf bat eza ripgrep fd-find starship)
  if $with_gh; then packages+=(gh); fi
  sudo apt-get update
  sudo apt-get install -y "${packages[@]}"

  mkdir -p "$HOME/.local/bin"
  ln -sfn /usr/bin/batcat "$HOME/.local/bin/bat"
  ln -sfn /usr/bin/fdfind "$HOME/.local/bin/fd"
}

install_node() {
  local tag
  tag="$(latest_tag nvm-sh/nvm)"
  log "Installing nvm $tag and Node LTS"
  export NVM_DIR="$HOME/.nvm"
  mkdir -p "$NVM_DIR"
  curl -fsSL "https://raw.githubusercontent.com/nvm-sh/nvm/$tag/install.sh" -o "$tmp/nvm.sh"
  # PROFILE=/dev/null: .bashrc already loads nvm.
  PROFILE=/dev/null bash "$tmp/nvm.sh"
  # nvm does not support `set -eu`, so run it in its own shell.
  bash -c '. "$NVM_DIR/nvm.sh" --no-use && nvm install --lts && nvm alias default "lts/*"'
}

install_neovim() {
  local tag dest="$HOME/.local/opt/nvim"
  tag="$(latest_tag neovim/neovim)"
  if [ -x "$dest/bin/nvim" ] && [ "$("$dest/bin/nvim" --version | awk 'NR==1 {print $2}')" = "$tag" ]; then
    log "Neovim $tag is already installed"
  else
    log "Installing Neovim $tag"
    curl -fL --progress-bar -o "$tmp/nvim.tar.gz" \
      "https://github.com/neovim/neovim/releases/download/$tag/nvim-linux-$NVIM_ARCH.tar.gz"
    tar -xzf "$tmp/nvim.tar.gz" -C "$tmp"
    mkdir -p "$HOME/.local/opt"
    rm -rf "$dest"
    mv "$tmp/nvim-linux-$NVIM_ARCH" "$dest"
  fi
  ln -sfn "$dest/bin/nvim" "$HOME/.local/bin/nvim"
}

install_go() {
  local version file dest="$HOME/.local/opt/go"
  version="$(curl -fsSL 'https://go.dev/VERSION?m=text' | head -n 1)"
  if [ -f "$dest/VERSION" ] && [ "$(head -n 1 "$dest/VERSION")" = "$version" ]; then
    log "$version is already installed"
    return
  fi
  log "Installing $version"
  file="$version.linux-$GO_ARCH.tar.gz"
  curl -fL --progress-bar -o "$tmp/$file" "https://dl.google.com/go/$file"
  echo "$(curl -fsSL "https://dl.google.com/go/$file.sha256")  $tmp/$file" | sha256sum -c -
  tar -xzf "$tmp/$file" -C "$tmp"
  mkdir -p "$HOME/.local/opt"
  rm -rf "$dest"
  mv "$tmp/go" "$dest"
}

install_bun() {
  log "Installing Bun"
  curl -fsSL https://bun.sh/install -o "$tmp/bun.sh"
  # SHELL=/bin/sh stops Bun's installer from editing .bashrc, which already sets it up.
  SHELL=/bin/sh bash "$tmp/bun.sh"
}

# Must run before the links are made, while an existing ~/.gitconfig is still in place.
setup_git_identity() {
  local file="$HOME/.gitconfig.local" name="" email="" answer
  [ -e "$file" ] && return
  log "Setting up your git identity in ~/.gitconfig.local"
  if command -v git >/dev/null; then
    name="$(git config --global user.name || true)"
    email="$(git config --global user.email || true)"
  fi
  if [ -t 0 ]; then
    read -rp "Git name${name:+ [$name]}: " answer
    name="${answer:-$name}"
    read -rp "Git email${email:+ [$email]}: " answer
    email="${answer:-$email}"
  fi
  if [ -z "$name" ] || [ -z "$email" ]; then
    echo "Skipped: no name or email given. Run ./install.sh --links-only to be asked again."
    return
  fi
  git config --file "$file" user.name "$name"
  git config --file "$file" user.email "$email"
}

link_configs() {
  log "Linking config files"
  local path src dest
  for path in "${LINKS[@]}"; do
    src="$REPO/home/$path"
    dest="$HOME/$path"
    if [ "$(readlink "$dest" || true)" = "$src" ]; then
      echo "ok      ~/$path"
      continue
    fi
    if [ -e "$dest" ] || [ -L "$dest" ]; then
      mkdir -p "$(dirname "$BACKUP/$path")"
      mv "$dest" "$BACKUP/$path"
      echo "backup  ~/$path -> $BACKUP/$path"
    fi
    mkdir -p "$(dirname "$dest")"
    ln -s "$src" "$dest"
    echo "linked  ~/$path"
  done
}

# On a first start LazyVim rewrites lazy-lock.json before every plugin is installed,
# which loses the pinned versions. Install once, put the file back, then pin from it.
install_nvim_plugins() {
  local lock="$HOME/.config/nvim/lazy-lock.json" nvim="$HOME/.local/bin/nvim"
  [ -d "${XDG_DATA_HOME:-$HOME/.local/share}/nvim/lazy/LazyVim" ] && return
  log "Installing Neovim plugins (about a minute)"
  cp "$lock" "$tmp/lazy-lock.json"
  timeout -k 5 300 "$nvim" --headless "+qa!" </dev/null >"$tmp/nvim.log" 2>&1 || true
  cp "$tmp/lazy-lock.json" "$lock"
  if ! "$nvim" -l "$REPO/scripts/pin-nvim-plugins.lua" "$lock"; then
    echo "Some Neovim plugins did not install correctly. Check your connection, then run:"
    echo "  rm -rf ~/.local/share/nvim && ./install.sh"
  fi
}

check_system
if ! $links_only; then
  install_packages
  install_node
  install_neovim
  if $with_go; then install_go; fi
  if $with_bun; then install_bun; fi
fi
setup_git_identity
link_configs
if ! $links_only; then install_nvim_plugins; fi

log "Done. Open a new terminal to start using it."
