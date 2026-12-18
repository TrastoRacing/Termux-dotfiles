# Chezmoi Dotfiles Management in Termux

Automated configuration management and provisioning workflow powered by [chezmoi](https://www.chezmoi.io/) for Termux environments on Android.

---

## 1. Managed Components

| Category | Path in `$HOME` | Path in Repository | Description |
| :--- | :--- | :--- | :--- |
| **Zsh** | `~/.zshrc` | `private_dot_zshrc` | Shell configuration, plugins, aliases (`bat`, `eza`, `duf`, `nvim`), FZF integration, Zoxide, Mise, and Atuin. |
| **Yazi** | `~/.config/yazi/` | `private_dot_config/private_yazi/` | Asynchronous file manager, Tokyo Night theme, preview renderers, Android clipboard, and Termux open hooks. |
| **Tmux** | `~/.tmux.conf` | `private_dot_tmux.conf` | Terminal multiplexer, session persistence against Android background process termination, and mouse/touch navigation. |
| **Oh My Posh** | `~/.config/oh-my-posh/...` | `private_dot_config/private_oh-my-posh/...` | Self-contained Powerlevel10k Classic prompt theme configuration. |
| **Fastfetch** | `~/.config/fastfetch/` | `private_dot_config/private_fastfetch/` | System information display configuration with automatic OS logo detection. |
| **Neovim / LazyVim** | `~/.config/nvim/` | `private_dot_config/private_nvim/` | LazyVim on Neovim 0.13+, extras (`chezmoi`, `dap.core`, `dot`, `lang.helm`, `lang.java`, `lang.kotlin`, `yanky`, `inc-rename`, `mini-move`), native `virtual_lines` diagnostics (`diagnostics.lua`), `sops.lua`, plugins (`auto-save`, `cloak`, `devops`, `diffview`, `emmet`, `java-kotlin`, `markdown-preview`, `markdownlint`, `mason`, `mini-splitjoin`, `neominimap`, `quicker`, `smart-splits`, `yazi`), and locks. |
| **Markdownlint** | `~/.markdownlint.json` | `private_dot_markdownlint.json` | Global markdownlint configuration tuned for technical documentation. |
| **Termux UI** | `~/.termux/` and `~/.hushlogin` | `private_dot_termux/` | MesloLGS Nerd Font (`font.ttf`), Tokyo Night Moon color scheme (`colors.properties`), and silent MOTD startup. |
| **CLI Utilities** | `~/.config/` | `private_dot_config/...` | Configurations for Bottom (`btm`), Atuin, Tealdeer (`tldr`), Lazygit, Htop, and `yamllint`. |
| **Documentation** | `~/docs/` | `docs/` | Comprehensive technical manuals (`ReadmeTmux.md`, `ReadmeYazi.md`, `ReadmeZsh.md`, `ReadmeNeovim.md`, `ReadmeChezmoi.md`). |
| **Provisioning** | Lifecycle scripts | `run_once_*.sh` | Automated, unattended installer for packages (`openjdk-21`, `maven`, `gradle`, `kotlin`, `helm`, `helm-ls`, `kubectl`, `k9s`, `kubecolor`, `sops`, `age`), Node.js LSPs, Python DevOps venv (`yamllint`, `ansible-lint`), Eclipse `jdtls` + `lombok.jar`, `dotenv-linter`, plugins, and binary tools. |

---

## 2. Zero-Secrets Architecture

This repository strictly enforces a zero-secrets security baseline:

- **Restricted File Attributes:** Configurations maintain restricted permissions (`0600`/`0700`) through chezmoi's `private_` attribute prefixes.
- **Strict Secrets Exclusion:**
  - No SSH private/public keys (`~/.ssh`) or GPG keyrings (`~/.gnupg`).
  - No Git credentials, personal signing keys, or GitHub CLI auth tokens (`~/.config/gh/hosts.yml`).
  - No shell history files (`~/.zsh_history`, `~/.bash_history`).
  - No AI assistant session databases or telemetry tokens (`~/.gemini`, `~/.omp`).
- **Defensive Safeguards & Pre-Push Audit (`gitleaks`):** `.gitignore` and `.chezmoiignore` block accidental tracking of `.env`, `.pem`, `.key`, or files matching credential patterns, and `gitleaks` is bundled to scan both the working directory and Git history before pushing:

  ```bash
  gitleaks dir .
  gitleaks git .
  ```

---

## 3. Daily Usage

### Check Workspace Status

Compare your local environment against the tracked repository:

```bash
chezmoi status
chezmoi diff
```

### Save Modifications

After making adjustments to a tracked file (such as `~/.zshrc` or `~/.config/nvim/`):

```bash
# Update all modified tracked files in the chezmoi source directory:
chezmoi re-add

# Or add a specific file:
chezmoi add ~/.zshrc
```

Commit changes within the chezmoi repository:

```bash
chezmoi git -- add -A
chezmoi git -- commit -m "feat(config): update shell settings"
```

### Apply Repository State

To restore or sync configurations back to your `$HOME` directory:

```bash
chezmoi apply
```

---

## 4. Fresh Installation on a New Device

To reproduce the entire setup on a clean Termux installation (F-Droid or GitHub Releases, Android `aarch64`) without GitHub credentials:

```bash
pkg update -y && pkg upgrade -y
pkg install -y git chezmoi
chezmoi init --apply https://github.com/TrastoRacing/Termux-dotfiles.git
```

To clone into an independent local repository detached from upstream:

```bash
pkg update -y && pkg upgrade -y
pkg install -y git chezmoi
git clone https://github.com/TrastoRacing/Termux-dotfiles.git ~/.local/share/chezmoi
git -C ~/.local/share/chezmoi remote remove origin
chezmoi apply
```

The lifecycle scripts execute automatically during initialization:

1. `run_once_before_01-install-packages.sh`: Installs native Termux packages (including `openssl-tool`, `openjdk-21`, and DevOps CLIs) and pinned global Node.js language servers.
2. `run_once_after_02-setup-environment.sh`: Configures Zsh as default shell, reloads Termux styling (Nerd Font deployed by chezmoi), clones pinned Zsh plugins, downloads and verifies SHA-256 checksums for `bottom`, Eclipse `jdtls` + `lombok`, and `dotenv-linter`, sets up `~/.local/share/devops-venv` (`yamllint`, `ansible-lint`), generates a local Atuin encryption key, and restores LazyVim plugins.
3. Afterward, start Zsh (`exec zsh`), configure personal Git identity in `~/.gitconfig`, and open `nvim` once to let Mason and Treesitter finish remaining grammars and adapters.
