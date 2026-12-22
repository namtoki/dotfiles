#!/bin/bash
set -euo pipefail

DOTFILES_DIR="$(cd "$(dirname "$0")" && pwd)"
BACKUP_DIR="$HOME/.dotfiles_backup/$(date +%Y%m%d_%H%M%S)"

# Colors
info() { echo -e "\033[34m[INFO]\033[0m $1"; }
success() { echo -e "\033[32m[OK]\033[0m $1"; }
warn() { echo -e "\033[33m[WARN]\033[0m $1"; }
error() { echo -e "\033[31m[ERROR]\033[0m $1"; }

# Backup existing file/directory if it exists and is not a symlink
backup_if_exists() {
    local target="$1"
    if [[ -e "$target" && ! -L "$target" ]]; then
        mkdir -p "$BACKUP_DIR"
        mv "$target" "$BACKUP_DIR/"
        warn "Backed up existing $target to $BACKUP_DIR/"
    elif [[ -L "$target" ]]; then
        rm "$target"
        info "Removed existing symlink $target"
    fi
}

# Create symlink
create_symlink() {
    local src="$1"
    local dest="$2"

    backup_if_exists "$dest"

    # Create parent directory if needed
    mkdir -p "$(dirname "$dest")"

    ln -sf "$src" "$dest"
    success "Linked $src -> $dest"
}

info "Starting dotfiles installation..."
info "Dotfiles directory: $DOTFILES_DIR"

# ============================================
# 1. Home directory dotfiles
# ============================================
info "Installing shell configs..."
create_symlink "$DOTFILES_DIR/shell/.zshrc" "$HOME/.zshrc"

info "Installing git config..."
create_symlink "$DOTFILES_DIR/git/.gitconfig" "$HOME/.gitconfig"
create_symlink "$DOTFILES_DIR/git/.gitconfig.github" "$HOME/.gitconfig.github"
create_symlink "$DOTFILES_DIR/git/.gitconfig.gitlab-su" "$HOME/.gitconfig.gitlab-su"
create_symlink "$DOTFILES_DIR/git/.gitconfig.bitbucket" "$HOME/.gitconfig.bitbucket"

# ============================================
# 2. XDG Config directory (~/.config)
# ============================================
info "Installing XDG config files..."

# Neovim
create_symlink "$DOTFILES_DIR/config/nvim" "$HOME/.config/nvim"

# tmux
create_symlink "$DOTFILES_DIR/config/tmux" "$HOME/.config/tmux"

# tmux plugins (tpm)
TPM_DIR="$HOME/.config/tmux/plugins/tpm"
if [[ ! -f "$TPM_DIR/tpm" ]]; then
    if command -v git &>/dev/null; then
        info "Installing tpm..."
        rm -rf "$TPM_DIR"
        git clone https://github.com/tmux-plugins/tpm "$TPM_DIR"
    else
        warn "git not found — skipping tpm install"
    fi
fi
if [[ -x "$TPM_DIR/bin/install_plugins" ]] && command -v tmux &>/dev/null; then
    "$TPM_DIR/bin/install_plugins"
fi

# Alacritty
create_symlink "$DOTFILES_DIR/config/alacritty" "$HOME/.config/alacritty"

# WezTerm
create_symlink "$DOTFILES_DIR/config/wezterm" "${XDG_CONFIG_HOME:-$HOME/.config}/wezterm"

# Ghostty
create_symlink "$DOTFILES_DIR/config/ghostty" "$HOME/.config/ghostty"

# Starship
create_symlink "$DOTFILES_DIR/config/starship.toml" "$HOME/.config/starship.toml"

# Atuin
create_symlink "$DOTFILES_DIR/config/atuin/config.toml" "${XDG_CONFIG_HOME:-$HOME/.config}/atuin/config.toml"

# Yazi
create_symlink "$DOTFILES_DIR/config/yazi" "$HOME/.config/yazi"

# Lazygit: use the Windows clipboard in WSL
if [[ -r /proc/sys/kernel/osrelease ]] && grep -qi microsoft /proc/sys/kernel/osrelease; then
    create_symlink "$DOTFILES_DIR/config/lazygit/config.wsl.yml" "$HOME/.config/lazygit/config.yml"
fi

# ============================================
# 3. Devbox Global configuration
# ============================================
info "Syncing Devbox global configuration..."
DEVBOX_GLOBAL_DIR="$HOME/.local/share/devbox/global/default"
mkdir -p "$DEVBOX_GLOBAL_DIR"
create_symlink "$DOTFILES_DIR/devbox.json" "$DEVBOX_GLOBAL_DIR/devbox.json"
create_symlink "$DOTFILES_DIR/devbox.lock" "$DEVBOX_GLOBAL_DIR/devbox.lock"

# ============================================
# 4. CLI installations (without devbox)
# ============================================
info "Installing CLI tools..."

# Docker (Docker Desktop is not used because it requires a paid license)
if [[ "$(uname -s)" == "Linux" ]]; then
    # Linux/WSL: Docker Engine from apt
    if command -v docker &>/dev/null; then
        success "docker already installed, skipping"
    elif command -v apt-get &>/dev/null; then
        info "Installing Docker Engine..."
        sudo apt-get update
        sudo apt-get install -y docker.io docker-compose-v2 docker-buildx
        sudo usermod -aG docker "$USER"
        success "Docker installed (re-login required for the docker group)"
    else
        warn "apt-get not found — skipping Docker install"
    fi
else
    # macOS: Colima + docker CLI
    if command -v colima &>/dev/null; then
        success "colima already installed, skipping"
    elif command -v brew &>/dev/null; then
        info "Installing Colima and docker CLI..."
        brew install colima docker docker-compose
        success "Colima installed"
    else
        warn "Homebrew not found — skipping Colima install"
    fi
fi

# ============================================
# Done
# ============================================
echo ""
success "Dotfiles installation complete!"
if [[ -d "$BACKUP_DIR" ]]; then
    info "Backup files are stored in: $BACKUP_DIR"
fi
echo ""
info "Next steps:"
echo "  1. Run 'devbox global install' to install packages"
echo "  2. Restart your shell or run: source ~/.zshrc"
echo "  3. Copy shell/.zshrc.local.example to ~/.zshrc.local and add your secrets"
echo "  4. macOS: start Colima with 'colima start' / Linux(WSL): re-login, then 'sudo service docker start'"
