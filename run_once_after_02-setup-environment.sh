#!/data/data/com.termux/files/usr/bin/bash
# =============================================================================
# chezmoi: run_once_after_02-setup-environment.sh
# Configures default shell, reloads Termux styling, initializes plugins and tools.
# =============================================================================
set -euo pipefail

# 1. Set Zsh as default shell in Termux
if [[ -x "$PREFIX/bin/zsh" ]]; then
    mkdir -p "$HOME/.termux"
    if [[ ! -L "$HOME/.termux/shell" ]] || [[ "$(readlink "$HOME/.termux/shell")" != "$PREFIX/bin/zsh" ]]; then
        ln -sf "$PREFIX/bin/zsh" "$HOME/.termux/shell"
        echo "[chezmoi] Default shell set to Zsh."
    fi
fi

# 2. Reload Termux font and properties
if command -v termux-reload-settings >/dev/null 2>&1; then
    termux-reload-settings || true
    echo "[chezmoi] Termux settings and fonts reloaded."
fi

# 3. Synchronize documentation to Android shared storage if accessible
SHARED_DOCS="/storage/emulated/0/Documents"
if [[ -d "$SHARED_DOCS" ]] && [[ -w "$SHARED_DOCS" ]]; then
    for doc in ReadmeNeovim.md ReadmeZsh.md ReadmeChezmoi.md ReadmeYazi.md ReadmeTmux.md; do
        if [[ -f "$HOME/docs/$doc" ]] && [[ ! -f "$SHARED_DOCS/$doc" ]]; then
            cp "$HOME/docs/$doc" "$SHARED_DOCS/$doc"
            echo "[chezmoi] Copied $doc to $SHARED_DOCS/"
        fi
    done
fi

# 4. Initialize and restore Neovim / LazyVim plugins on clean install
if command -v nvim >/dev/null 2>&1; then
    if [[ ! -d "$HOME/.local/share/nvim/lazy/LazyVim" ]]; then
        echo "[chezmoi] Initializing Neovim and LazyVim plugins..."
        nvim --headless "+Lazy! restore" +qa || true
    else
        echo "[chezmoi] Neovim plugins already initialized."
    fi
fi

# 5. Clone essential Zsh plugins pinned to release tags
ZSH_PLUGINS_DIR="$HOME/.zsh/plugins"
mkdir -p "$ZSH_PLUGINS_DIR"
if [[ ! -d "$ZSH_PLUGINS_DIR/zsh-autosuggestions" ]]; then
    echo "[chezmoi] Cloning zsh-autosuggestions (tag v0.7.1)..."
    git clone --depth 1 --branch v0.7.1 https://github.com/zsh-users/zsh-autosuggestions "$ZSH_PLUGINS_DIR/zsh-autosuggestions"
fi
if [[ ! -d "$ZSH_PLUGINS_DIR/zsh-syntax-highlighting" ]]; then
    echo "[chezmoi] Cloning zsh-syntax-highlighting (tag 0.8.0)..."
    git clone --depth 1 --branch 0.8.0 https://github.com/zsh-users/zsh-syntax-highlighting "$ZSH_PLUGINS_DIR/zsh-syntax-highlighting"
fi

# 6. Initialize Tealdeer (tldr) offline database cache
if command -v tldr >/dev/null 2>&1 && [[ ! -d "$HOME/.cache/tealdeer" ]]; then
    echo "[chezmoi] Updating Tealdeer (tldr) offline cache..."
    tldr --update || true
fi

# 7. Install bottom (btm) official Android aarch64 binary (pinned with SHA-256 integrity check)
if [[ ! -x "$HOME/.local/bin/btm" ]]; then
    BTM_VERSION="0.15.0"
    BTM_SHA256="2cbf2ccc0ee85e826b40d453ff5a41192ee20f0b0d772ca526153cb5551ac75a"
    BTM_URL="https://github.com/ClementTsang/bottom/releases/download/${BTM_VERSION}/bottom_aarch64-linux-android.tar.gz"
    TMP_DIR="${TMPDIR:-/data/data/com.termux/files/usr/tmp}"
    BTM_ARCHIVE="$TMP_DIR/bottom-${BTM_VERSION}.tar.gz"

    echo "[chezmoi] Downloading bottom (btm) v${BTM_VERSION} for Android aarch64..."
    mkdir -p "$HOME/.local/bin" "$TMP_DIR"
    if curl -fsSL "$BTM_URL" -o "$BTM_ARCHIVE"; then
        echo "${BTM_SHA256}  ${BTM_ARCHIVE}" | sha256sum -c - || {
            echo "[chezmoi] Error: Checksum verification failed for bottom (btm). Aborting installation." >&2
            rm -f "$BTM_ARCHIVE"
            exit 1
        }
        tar -xzf "$BTM_ARCHIVE" -C "$HOME/.local/bin" btm
        chmod +x "$HOME/.local/bin/btm"
        rm -f "$BTM_ARCHIVE"
        echo "[chezmoi] bottom (btm) v${BTM_VERSION} verified and installed to ~/.local/bin/btm."
    else
        echo "[chezmoi] Warning: Failed to download bottom (btm). Install manually if needed."
    fi
fi

# 8. Ensure local cryptographic key for Atuin exists (skips if legacy layout exists)
if command -v atuin >/dev/null 2>&1 && [[ ! -f "$HOME/.atuin/data/key" ]] && [[ ! -d "$HOME/.local/share/atuin" ]]; then
    mkdir -p "$HOME/.atuin/data"
    openssl rand -base64 32 > "$HOME/.atuin/data/key"
    chmod 600 "$HOME/.atuin/data/key"
    echo "[chezmoi] Generated local encryption key for Atuin."
fi

# 9. Install Eclipse jdtls (JDK 21 compatible milestone) and lombok.jar with SHA-256 integrity check
if [[ ! -x "$HOME/.local/bin/jdtls" ]]; then
    JDTLS_VERSION="1.61.0"
    JDTLS_ARCHIVE="jdt-language-server-1.61.0-202609031315.tar.gz"
    JDTLS_SHA256="338e7e73d61836651ba2453919a0d34fa763eb4e7c03342092309bffb8934c64"
    JDTLS_URL="https://download.eclipse.org/jdtls/milestones/${JDTLS_VERSION}/${JDTLS_ARCHIVE}"
    LOMBOK_VERSION="1.18.48"
    LOMBOK_SHA256="85477a4655ebb2c074a9099cfb749be454449fee564d4282610df1b85f7c508b"
    LOMBOK_URL="https://projectlombok.org/downloads/lombok-${LOMBOK_VERSION}.jar"
    TMP_DIR="${TMPDIR:-/data/data/com.termux/files/usr/tmp}"
    JDTLS_TMP="$TMP_DIR/$JDTLS_ARCHIVE"

    echo "[chezmoi] Downloading Eclipse jdtls v${JDTLS_VERSION} and lombok.jar..."
    mkdir -p "$HOME/.local/share/jdtls" "$HOME/.local/bin" "$TMP_DIR"
    if curl -fsSL "$JDTLS_URL" -o "$JDTLS_TMP" && curl -fsSL "$LOMBOK_URL" -o "$HOME/.local/share/jdtls/lombok.jar"; then
        if echo "${JDTLS_SHA256}  ${JDTLS_TMP}" | sha256sum -c - \
            && echo "${LOMBOK_SHA256}  $HOME/.local/share/jdtls/lombok.jar" | sha256sum -c -; then
            tar -xzf "$JDTLS_TMP" -C "$HOME/.local/share/jdtls"
            chmod +x "$HOME/.local/share/jdtls/bin/jdtls"
            ln -sf "$HOME/.local/share/jdtls/bin/jdtls" "$HOME/.local/bin/jdtls"
            rm -f "$JDTLS_TMP"
            echo "[chezmoi] Eclipse jdtls v${JDTLS_VERSION} verified and installed to ~/.local/share/jdtls."
        else
            echo "[chezmoi] Error: SHA-256 verification failed for jdtls or lombok.jar. Aborting installation." >&2
            rm -f "$JDTLS_TMP" "$HOME/.local/share/jdtls/lombok.jar"
            exit 1
        fi
    else
        echo "[chezmoi] Warning: Failed to download Eclipse jdtls. Install manually if needed."
    fi
fi

# 10. Install dotenv-linter v4.0.0 (static musl ARM64 binary) with SHA-256 integrity check
if [[ ! -x "$HOME/.local/bin/dotenv-linter" ]]; then
    DL_VERSION="4.0.0"
    DL_ARCHIVE="dotenv-linter-alpine-aarch64.tar.gz"
    DL_SHA256="819153e4f43ce016ebd076653e611431d5207e4fa5623a83028dfca92b1c3201"
    DL_URL="https://github.com/dotenv-linter/dotenv-linter/releases/download/v${DL_VERSION}/${DL_ARCHIVE}"
    TMP_DIR="${TMPDIR:-/data/data/com.termux/files/usr/tmp}"
    DL_TMP="$TMP_DIR/$DL_ARCHIVE"

    echo "[chezmoi] Downloading dotenv-linter v${DL_VERSION}..."
    mkdir -p "$HOME/.local/bin" "$TMP_DIR"
    if curl -fsSL "$DL_URL" -o "$DL_TMP"; then
        if echo "${DL_SHA256}  ${DL_TMP}" | sha256sum -c -; then
            tar -xzf "$DL_TMP" -C "$HOME/.local/bin"
            chmod +x "$HOME/.local/bin/dotenv-linter"
            rm -f "$DL_TMP"
            echo "[chezmoi] dotenv-linter v${DL_VERSION} verified and installed to ~/.local/bin/dotenv-linter."
        else
            echo "[chezmoi] Error: SHA-256 verification failed for dotenv-linter. Aborting installation." >&2
            rm -f "$DL_TMP"
            exit 1
        fi
    else
        echo "[chezmoi] Warning: Failed to download dotenv-linter. Install manually if needed."
    fi
fi

# 11. Isolated Python venv for yamllint and ansible-lint inheriting Termux python-cryptography and python-rpds-py
if command -v python3 >/dev/null 2>&1 && { [[ ! -x "$HOME/.local/bin/yamllint" ]] || [[ ! -x "$HOME/.local/bin/ansible-lint" ]]; }; then
    DEVOPS_VENV="$HOME/.local/share/devops-venv"
    echo "[chezmoi] Provisioning Python venv for yamllint and ansible-lint..."
    if [[ ! -d "$DEVOPS_VENV" ]]; then
        python3 -m venv --system-site-packages "$DEVOPS_VENV"
    fi
    "$DEVOPS_VENV/bin/pip" install --upgrade pip
    "$DEVOPS_VENV/bin/pip" install "yamllint==1.38.0" "ansible-lint==26.11.1"
    mkdir -p "$HOME/.local/bin"
    ln -sf "$DEVOPS_VENV/bin/yamllint" "$HOME/.local/bin/yamllint"
    # Wrapper prevents ansible-lint "PATH altered" warning when invoked outside the venv
    rm -f "$HOME/.local/bin/ansible-lint"
    cat > "$HOME/.local/bin/ansible-lint" <<EOF
#!/data/data/com.termux/files/usr/bin/bash
export PATH="$DEVOPS_VENV/bin:\$PATH"
exec "$DEVOPS_VENV/bin/ansible-lint" "\$@"
EOF
    chmod 755 "$HOME/.local/bin/ansible-lint"
    echo "[chezmoi] yamllint and ansible-lint linked into ~/.local/bin/."
fi
