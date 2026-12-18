# Termux Dotfiles for Android Tablets

Automated development environment and configuration management for Termux on Android (aarch64), managed via [chezmoi](https://www.chezmoi.io/).

Optimized for mobile productivity with hardware keyboards, trackpads, and touch input, featuring consistent Tokyo Night styling across all tools.

---

## Overview

![Neovim IDE and Shell Workflow](assets/screenshot-dev.webp)

![Neovim with Floating Code Minimap](assets/screenshot-minimap.webp)

![Yazi File Manager and System Monitoring](assets/screenshot-tools.webp)

---

## Quick Start

> [!NOTE]
> **Requirements:** Android (`aarch64`) running **Termux from F-Droid or GitHub Releases** (the Google Play build is deprecated and unsupported).

To provision this complete environment on a clean Termux installation (no GitHub account or credentials required), run:

```bash
pkg update -y && pkg upgrade -y
pkg install -y git chezmoi
chezmoi init --apply https://github.com/TrastoRacing/Termux-dotfiles.git
```

### Alternative: Local Clone Detached From Upstream

If you want to inspect the files first or maintain your own independent local chezmoi repository without a remote pointing upstream:

```bash
pkg update -y && pkg upgrade -y
pkg install -y git chezmoi
git clone https://github.com/TrastoRacing/Termux-dotfiles.git ~/.local/share/chezmoi
git -C ~/.local/share/chezmoi remote remove origin
chezmoi apply
```

The automated provisioning scripts (`run_once_before_01` and `run_once_after_02`) will:

1. Install native Termux packages (`zsh`, `neovim`, `tmux`, `yazi`, `openjdk-21`, `maven`, `gradle`, `kotlin`, `helm`, `helm-ls`, `kubectl`, `k9s`, `kubecolor`, `sops`, `age`, `openssl-tool`, `gitleaks`, and CLI utilities).
2. Install pinned global Node.js language servers, formatters, and linters (`yaml-language-server`, `docker-langserver`, `docker-compose-langserver`, `ansible-language-server`, `vtsls`, `pyright`, `prettier`, `markdownlint-cli2`, etc.).
3. Configure Zsh as the default login shell and reload Termux styling (MesloLGS Nerd Font and Tokyo Night color scheme).
4. Restore LazyVim plugins from `lazy-lock.json` and clone pinned Zsh plugins (`zsh-autosuggestions`, `zsh-syntax-highlighting`).
5. Warm up the offline `tealdeer` (`tldr`) cache and generate a local encryption key for Atuin command history.
6. Download and verify SHA-256 checksums for `bottom` (`btm`), Eclipse `jdtls` (`1.61.0`) + `lombok` (`1.18.48`), and `dotenv-linter` (`4.0.0`).
7. Create an isolated Python venv (`~/.local/share/devops-venv`) with pinned `yamllint` (`1.38.0`) and `ansible-lint` (`26.11.1`) linked into `~/.local/bin/`.

### Post-Installation Setup

1. **Start Zsh:** Restart Termux or run `exec zsh` to enter your configured Zsh environment.
2. **Configure Personal Git Identity:** Personal commit credentials are omitted under the zero-secrets policy. Set your identity in `~/.gitconfig` (kept separate from the tracked config in `~/.config/git/config`):

   ```bash
   git config --file ~/.gitconfig user.name "Your Name"
   git config --file ~/.gitconfig user.email "your.email@example.com"
   ```

3. **First Neovim Launch:** Run `nvim` once and allow Mason and Treesitter a moment to install Neovim-managed tools (`hadolint`, `kotlin-language-server`, `ktlint`, Java/Kotlin DAP adapters, and Treesitter parsers).
4. **Optional Android Integration:** Install the **Termux:API** companion app (F-Droid/GitHub Releases) to enable the Android clipboard bridge (`termux-clipboard-set/get`), and run `termux-setup-storage` if you want access to `/storage/emulated/0/Documents`.
5. **Optional Local `age` Key for SOPS:** If you edit SOPS-encrypted files, generate a local keypair (`~/.zshrc` exports `SOPS_AGE_KEY_FILE` automatically when present):

   ```bash
   mkdir -p ~/.config/sops/age
   age-keygen -o ~/.config/sops/age/keys.txt
   chmod 600 ~/.config/sops/age/keys.txt
   ```

---

## Architectural Components

| Tool | Role | Configuration Highlights |
| :--- | :--- | :--- |
| **Zsh & Oh My Posh** | Interactive Shell | Powerlevel10k Classic prompt, history sharing, FZF Tmux popups, shell helpers (`rgi`, `vf`, `fo`, `fgb`, `fgl`, `ftldr`), and fast completion. |
| **Tmux** | Terminal Multiplexer | Session persistence against Android process suspension, hardware keyboard splits, floating FZF session/window switcher (`Ctrl + a` then `f`), and trackpad support. |
| **Neovim & LazyVim** | Code Editor / IDE | Tokyo Night Moon on Neovim 0.13+, native `virtual_lines` diagnostics & multicursors, open-source Java/Kotlin IDE & DAP (`jdtls`, `kotlin-language-server`, `ktlint`, `nvim-dap`), DevOps & Cloud stack (`yamllint`, `docker-compose`, `dotenv-linter`, `helm_ls`, `schema-companion`, `ecolog`, `ansible-lint`, in-memory `sops`/`age`), `smart-splits` Tmux bridge, `quicker`, `cloak`, `yanky`, `chezmoi`, touch minimap, auto-save, and Lazygit. |
| **Yazi** | File Manager | Asynchronous TUI file manager with image, PDF, and video previews, plus Android clipboard sync. |
| **Mise** | Polyglot Runtime Manager | High-performance Rust manager replacing `nvm`/`pyenv`/`asdf` for instant project-level toolchain switching. |
| **Modern CLI Stack** | Productivity Utilities | `fzf`, `fd`, `ripgrep`, `bat`, `eza`, `zoxide`, `bottom`, `atuin`, `duf`, `tealdeer`, `gitleaks`, `lazygit`, `kubectl`, `kubecolor`, `k9s`, `helm`, `sops`, `age`, `jq`, and `yq`. |

---

## Hardware Keyboard and Tablet Ergonomics

Standard desktop dotfiles frequently run into compatibility limitations on Android tablets due to OS-level interception of modifier keys like `AltGr`. This configuration addresses those pain points:

- **Keyboard Splits in Tmux:** Primary vertical splits are bound to `Ctrl + a` followed by `v`, and horizontal splits to `Ctrl + a` followed by `s` or `-`, eliminating reliance on fragile `AltGr` symbol keys.
- **Direct Pane Navigation:** Move across Neovim splits and Tmux panes without a prefix using `Ctrl + h/j/k/l` (`smart-splits.nvim`), or jump between Tmux panes with `Alt + Arrow keys`.
- **Trackpad and Mouse Integration:** Global mouse mode is active (`set -g mouse on`), allowing single-tap pane focusing, border dragging to resize splits, and two-finger scrolling for history buffers.
- **Touch-Enabled Code Minimap:** Floating code overview powered by `neominimap.nvim` with Braille pattern rendering and touch support — tap anywhere on the minimap to instantly jump to that line without manual scrolling.
- **Native Android Clipboard Bridge:** Seamless interoperability with Android system clipboards via `termux-clipboard-set` and `termux-open`. Holding `Shift` bypasses terminal mouse capture for native text selection.

---

## Detailed Documentation

Comprehensive reference guides for individual applications are available in the `docs/` directory:

- [Tmux Guide](docs/ReadmeTmux.md): Session management, splits, and pointer controls.
- [Yazi Guide](docs/ReadmeYazi.md): Navigation, file manipulation, and preview engine integrations.
- [Zsh Terminal Guide](docs/ReadmeZsh.md): Interactive search, aliases, and command cheat sheets.
- [Neovim & LazyVim Guide](docs/ReadmeNeovim.md): Modal editing, leader shortcuts, and LSP diagnostics.
- [Chezmoi Guide](docs/ReadmeChezmoi.md): Workflow operations, dotfile maintenance, and zero-secrets architecture.

---

## Security Policy

This repository adheres to a strict zero-secrets policy:

- No SSH, GPG, or SOPS/age keys, nor personal credentials are included.
- No Git credentials, GitHub tokens, or email addresses are tracked.
- Shell histories, machine caches, and runtime databases are excluded via `.gitignore` and `.chezmoiignore`.
- Sensitive dotfile targets are deployed with restricted permissions (`0600`/`0700`).

---

## License and Attribution

- The dotfiles, configurations, and provisioning scripts in this repository are licensed under the [MIT License](LICENSE).
- The bundled terminal font **MesloLGS NF** (`private_dot_termux/private_font.ttf`) is created by André Berg and customized by Roman Perepelitsa, licensed under the [Apache License 2.0](private_dot_termux/private_readonly_LICENSE-font.txt).
