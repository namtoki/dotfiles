# dotfiles

macOS development environment managed with Devbox

## Prerequisites

This configuration assumes the following tool stack:

- **zsh** - Default shell (macOS default since Catalina)
- **ghq** - Repository management (`~/ghq/github.com/...` structure)
- **tmux** - Terminal multiplexer
- **Neovim** - Text editor (LazyVim based)
- **GitHub Copilot CLI** - AI coding assistant CLI (`copilot`, installed via npm in devbox init hook)

> **Note:** This dotfiles configuration is designed for zsh. Make sure zsh is your default shell before proceeding.

## Quick Start

### 1. Install Terminal

Install a terminal emulator. **Ghostty** or **Alacritty** is recommended because this repository includes pre-configured config files.

```bash
# Ghostty (recommended)
brew install --cask ghostty

# Or Alacritty
brew install --cask alacritty
```

### 2. Run Bootstrap Script

Open your terminal and run the following command to complete the setup:

```bash
bash -c "$(curl -fsSL https://raw.githubusercontent.com/namtoki/dotfiles/main/bootstrap.sh)"
```

## Post-Setup Configuration

### Terminal appearance

Ghostty and Alacritty use Kanagawa Wave at 90% opacity. The prompt directory is blue,
the active tmux pane has a gold border, and a failed command turns the prompt arrow red.
The preview is a color reference, not a screenshot.

![Kanagawa Wave prompt and tmux pane preview](docs/wave-preview.svg)

For an optional system-aware Ghostty theme, replace `theme = Kanagawa Wave` with
`theme = light:Kanagawa Lotus,dark:Kanagawa Wave`. This switches Ghostty, not tmux or Neovim.

### Local history search

Press `Ctrl+R` for Atuin history in the current Git workspace. Press `Ctrl+R` again
inside search to cycle filters. Enter returns the command to the prompt for editing;
it does not execute it. The arrow keys and `Ctrl+P` / `Ctrl+N` retain their zsh behavior.
History stays local; no account or sync setup is needed.

New commands are recorded automatically. To also search pre-existing zsh history,
run `atuin import zsh` once, then use the global filter to find imported commands
that have no working directory.

### Terminal presentations

Presenterm is included in Devbox. Open a Markdown slide deck with:

```bash
presenterm slides.md
```

Separate slides with `<!-- end_slide -->`. Use the arrow keys to navigate and `q`
to quit. Saved edits reload automatically.

WezTerm and Ghostty support image rendering; tmux passthrough is enabled for this.
For Windows WezTerm with WSL, use `presenterm --image-protocol iterm2 slides.md`
if automatic image detection fails.
Windows Terminal 1.22+ supports Sixel images; use
`presenterm --image-protocol sixel slides.md`.

### Git User Settings

After setup, edit the Git config files with your actual name and email:

```bash
# GitHub (personal)
vim ~/.gitconfig.github

# GitLab Sound United (work) - if applicable
vim ~/.gitconfig.gitlab-su
```

### Secrets Management

Sensitive information (API keys, etc.) is managed in `~/.zshrc.local`:

```bash
# Copy template
cp ~/ghq/github.com/namtoki/dotfiles/shell/.zshrc.local.example ~/.zshrc.local

# Edit and add secrets
vim ~/.zshrc.local
```

`.zshrc.local` is included in `.gitignore` and will not be committed to Git.

### Alacritty on Windows (WSL)

When using Alacritty on Windows with these dotfiles installed inside WSL, Alacritty reads its config from the Windows side (`%APPDATA%\alacritty\alacritty.toml`), not from `~/.config/alacritty` in WSL. After installation, copy the config to the Windows side:

```bash
# Run inside WSL
WIN_APPDATA="$(wslpath "$(cmd.exe /c 'echo %APPDATA%' 2>/dev/null | tr -d '\r')")"
mkdir -p "$WIN_APPDATA/alacritty"
cat ~/ghq/github.com/namtoki/dotfiles/config/alacritty/{alacritty,windows}.toml > "$WIN_APPDATA/alacritty/alacritty.toml"
```

The generated config combines the shared appearance with a Windows-only shell setting
that starts a login zsh in the home directory of the default WSL distribution
instead of PowerShell.
Re-run the `cat` command whenever either source file changes.

The config uses **FiraCode Nerd Font**, which must be installed on Windows (the bootstrap script installs it only inside WSL). Download it from [Nerd Fonts](https://www.nerdfonts.com/font-downloads) and install it on Windows.

### WezTerm on Windows (WSL)

`config/wezterm/wezterm.lua` matches Alacritty's Kanagawa Wave palette, 90% opacity,
FiraCode Nerd Font at size 12, borderless maximized window, and `Ctrl+Space` tmux prefix.
The tab bar is hidden because tmux manages windows. On Windows it starts a login zsh
in the default WSL distribution's home directory.

Copy it to the Windows home directory (back up an existing `.wezterm.lua` first):

```bash
# Run inside WSL
WIN_HOME="$(wslpath "$(cmd.exe /c 'echo %USERPROFILE%' 2>/dev/null | tr -d '\r')")"
cp ~/ghq/github.com/namtoki/dotfiles/config/wezterm/wezterm.lua "$WIN_HOME/.wezterm.lua"
```

Re-run the copy after editing the config. Install FiraCode Nerd Font on Windows,
as described above. On macOS/Linux, `install.sh` links the config under
`~/.config/wezterm` (or `$XDG_CONFIG_HOME/wezterm`); the default shell is unchanged.

### Windows Terminal (WSL)

`config/windows-terminal/settings.json` matches Alacritty's Kanagawa Wave palette,
90% opacity, FiraCode Nerd Font at size 12, and `Ctrl+Space` tmux prefix.
It starts maximized in focus mode (title bar and tabs hidden), with no padding or
scrollbar, and launches a login zsh in the default WSL distribution's home directory.

Open Windows Terminal settings with `Ctrl+,`, then select **Open JSON file**.
Back up that file before replacing its contents with
`config/windows-terminal/settings.json`; this replaces your existing customizations.
Save and reopen Windows Terminal to apply the startup settings. Repeat after editing
the repository config; `install.sh` does not install this Windows-side file.
Use the command palette (`Ctrl+Shift+P`) and **Toggle focus mode** to restore the
title bar and tabs when needed.

Install FiraCode Nerd Font on Windows, as described above. Unblurred transparency
requires Windows 11; on Windows 10, set `"useAcrylic": true` for blurred transparency.
Use Windows Terminal 1.22 or later for Sixel image support.

The background uses the official Ubuntu 26.04 wallpaper at 20% image opacity,
while the terminal background remains 90% opaque. Download it on Windows before
applying the config (PowerShell):

```powershell
New-Item -ItemType Directory -Force "$env:USERPROFILE\Pictures\Terminal" | Out-Null
Invoke-WebRequest -Uri "https://ubuntu.com/wp-content/uploads/834a/High-contrastResolute_Raccoon_Wallpaper_Color_1920x1080.png" -OutFile "$env:USERPROFILE\Pictures\Terminal\ubuntu-26.04.png"
```

Wallpaper source: [Canonical's Ubuntu 26.04 announcement](https://ubuntu.com/blog/unmasking-the-resolute-raccoon).
Remove the three `backgroundImage*` settings to return to a plain background.

## Customization

### Adding Packages

```bash
# Add package with Devbox
devbox global add <package>

# Update and commit devbox.json
cd ~/ghq/github.com/namtoki/dotfiles
git add devbox.json
git commit -m "Add package: <package>"
git push
```

### Updating Configuration

Changes to files in dotfiles are immediately reflected via symlinks.

```bash
# Example: Edit Neovim config
nvim ~/ghq/github.com/namtoki/dotfiles/config/nvim/lua/config/options.lua

# Commit changes
cd ~/ghq/github.com/namtoki/dotfiles
git add -A && git commit -m "Update nvim config"
git push
```

## Sync Across Machines

```bash
# Pull updates from other machines
cd ~/ghq/github.com/namtoki/dotfiles
git pull

# Re-sync Devbox packages
devbox global install
```

## Troubleshooting

### Devbox command not found

```bash
# Restart shell
exec $SHELL -l

# Or manually load
eval "$(devbox global shellenv --init-hook)"
```

### tmux plugins not installed

After starting tmux, press `prefix + I` to install plugins.

### Neovim plugin errors

LazyVim automatically installs plugins when Neovim starts.
If errors occur, run `:Lazy sync`.

## Requirements

- macOS (Intel / Apple Silicon)
- Internet connection
- Git (included in Xcode Command Line Tools)

## License

MIT
