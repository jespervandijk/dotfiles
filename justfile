set shell := ["bash", "-c"]

# Every step runs even if it fails. Failed steps are appended to this per-run log
# and listed by `report` at the end.
export FAIL_LOG := `mktemp`

default:
    @just --list

# ---------- WSL ----------

wsl: base repos apt tools pnpm-global report
    @echo "WSL setup done"

# ---------- Linux desktop (Mint) ----------

linux: base repos desktop-repos apt tools desktop-apt deb-get flatpak pnpm-global report
    @echo "Linux setup done"

# ---------- shared steps ----------

base:
    sudo apt update || echo "apt update" >> "$FAIL_LOG"
    sudo apt install -y curl unzip wget ca-certificates gnupg || echo "base packages" >> "$FAIL_LOG"

repos:
    sudo install -m 0755 -d /etc/apt/keyrings || echo "keyrings dir" >> "$FAIL_LOG"
    sudo curl -fsSL https://download.docker.com/linux/ubuntu/gpg -o /etc/apt/keyrings/docker.asc || echo "docker gpg key" >> "$FAIL_LOG"
    sudo chmod a+r /etc/apt/keyrings/docker.asc || echo "docker gpg chmod" >> "$FAIL_LOG"
    printf '%s\n' "Types: deb" "URIs: https://download.docker.com/linux/ubuntu" "Suites: $(. /etc/os-release && echo "${UBUNTU_CODENAME:-$VERSION_CODENAME}")" "Components: stable" "Signed-By: /etc/apt/keyrings/docker.asc" | sudo tee /etc/apt/sources.list.d/docker.sources >/dev/null || echo "docker repo" >> "$FAIL_LOG"
    wget -qO- https://apt.fury.io/nushell/gpg.key | sudo gpg --dearmor --yes -o /etc/apt/keyrings/fury-nushell.gpg || echo "nushell gpg key" >> "$FAIL_LOG"
    echo "deb [signed-by=/etc/apt/keyrings/fury-nushell.gpg] https://apt.fury.io/nushell/ /" | sudo tee /etc/apt/sources.list.d/fury-nushell.list >/dev/null || echo "nushell repo" >> "$FAIL_LOG"
    echo "deb [trusted=yes] https://apt.fury.io/rsteube/ /" | sudo tee /etc/apt/sources.list.d/fury.list >/dev/null || echo "carapace repo" >> "$FAIL_LOG"
    wget -qO- https://cli.github.com/packages/githubcli-archive-keyring.gpg | sudo tee /etc/apt/keyrings/githubcli-archive-keyring.gpg >/dev/null || echo "github cli gpg key" >> "$FAIL_LOG"
    sudo chmod go+r /etc/apt/keyrings/githubcli-archive-keyring.gpg || echo "github cli gpg chmod" >> "$FAIL_LOG"
    printf '%s\n' "Types: deb" "URIs: https://cli.github.com/packages" "Suites: stable" "Components: main" "Signed-By: /etc/apt/keyrings/githubcli-archive-keyring.gpg" | sudo tee /etc/apt/sources.list.d/github-cli.sources >/dev/null || echo "github cli repo" >> "$FAIL_LOG"

apt:
    sudo apt update || echo "apt update (repos)" >> "$FAIL_LOG"
    sudo apt install -y git docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin nushell carapace-bin fzf github-cli || echo "apt packages" >> "$FAIL_LOG"
    sudo apt install -y libwebkit2gtk-4.1-dev build-essential file libxdo-dev libssl-dev libayatana-appindicator3-dev librsvg2-dev || echo "tauri dependencies" >> "$FAIL_LOG"

tools:
    curl -fsSL https://get.pnpm.io/install.sh | sh - || echo "pnpm" >> "$FAIL_LOG"
    curl -sS https://starship.rs/install.sh | sh || echo "starship" >> "$FAIL_LOG"
    curl -fsSL https://fnm.vercel.app/install | bash || echo "fnm" >> "$FAIL_LOG"
    sh -c "$(curl -fsLS get.chezmoi.io)" -- init --apply jespervandijk || echo "chezmoi" >> "$FAIL_LOG"
    curl -sL https://aka.ms/InstallAzureCLIDeb | sudo bash || echo "azure cli" >> "$FAIL_LOG"
    curl -fsSL https://opencode.ai/install | bash || echo "opencode" >> "$FAIL_LOG"
    curl --proto '=https' --tlsv1.2 -sSf https://just.systems/install.sh | bash -s -- --to ~/bin || echo "just" >> "$FAIL_LOG"
    curl -fsSL https://aka.ms/dotnetup/get-dotnetup.sh | bash || echo "dotnetup" >> "$FAIL_LOG"
    curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh -s -- -y || echo "rust" >> "$FAIL_LOG"
    curl -fsSL https://claude.ai/install.sh | bash || echo "claude code" >> "$FAIL_LOG"

pnpm-global:
    export PNPM_HOME="$HOME/.local/share/pnpm" && export PATH="$PNPM_HOME:$PATH" && pnpm add turbo --global || echo "turbo (pnpm global)" >> "$FAIL_LOG"

# ---------- Linux desktop extras (Mint) ----------

desktop-repos:
    sudo mkdir -pm755 /etc/apt/keyrings || echo "wine keyrings dir" >> "$FAIL_LOG"
    wget -O - https://dl.winehq.org/wine-builds/winehq.key | sudo gpg --dearmor --yes -o /etc/apt/keyrings/winehq-archive.key - || echo "wine gpg key" >> "$FAIL_LOG"
    sudo dpkg --add-architecture i386 || echo "wine i386" >> "$FAIL_LOG"
    sudo wget -NP /etc/apt/sources.list.d/ https://dl.winehq.org/wine-builds/ubuntu/dists/plucky/winehq-plucky.sources || echo "wine repo" >> "$FAIL_LOG"
    sudo add-apt-repository -y ppa:openrazer/stable || echo "openrazer ppa" >> "$FAIL_LOG"
    sudo add-apt-repository -y ppa:polychromatic/stable || echo "polychromatic ppa" >> "$FAIL_LOG"
    curl -fsSL https://apt.fury.io/wez/gpg.key | sudo gpg --yes --dearmor -o /usr/share/keyrings/wezterm-fury.gpg || echo "wezterm gpg key" >> "$FAIL_LOG"
    echo 'deb [signed-by=/usr/share/keyrings/wezterm-fury.gpg] https://apt.fury.io/wez/ * *' | sudo tee /etc/apt/sources.list.d/wezterm.list >/dev/null || echo "wezterm repo" >> "$FAIL_LOG"
    sudo chmod 644 /usr/share/keyrings/wezterm-fury.gpg || echo "wezterm gpg chmod" >> "$FAIL_LOG"

desktop-apt:
    sudo apt update || echo "apt update (desktop)" >> "$FAIL_LOG"
    sudo apt install -y software-properties-gtk openrazer-meta polychromatic wezterm rofi || echo "desktop apt packages" >> "$FAIL_LOG"
    sudo apt install -y --install-recommends winehq-stable || echo "winehq-stable" >> "$FAIL_LOG"

deb-get:
    sudo rm -rf /var/cache/deb-get /etc/deb-get || echo "deb-get cleanup" >> "$FAIL_LOG"
    deb_url=$(curl -s https://api.github.com/repos/wimpysworld/deb-get/releases/latest | grep "browser_download_url.*all.deb" | cut -d '"' -f 4) && wget -qO /tmp/deb-get.deb "$deb_url" && sudo apt install -y /tmp/deb-get.deb && sudo UPSTREAM_CODENAME=noble deb-get update || echo "deb-get bootstrap" >> "$FAIL_LOG"
    sudo UPSTREAM_CODENAME=noble DEBGET_ACCEPT_EULA=y deb-get install google-chrome-stable code || echo "deb-get packages (chrome, code)" >> "$FAIL_LOG"

flatpak:
    flatpak install -y io.dbeaver.DBeaverCommunity md.obsidian.Obsidian com.spotify.Client com.discordapp.Discord com.usebottles.bottles || echo "flatpak apps" >> "$FAIL_LOG"

# ---------- report ----------

report:
    #!/usr/bin/env bash
    if [ -s "$FAIL_LOG" ]; then
        echo
        echo "Failed steps:"
        sed 's/^/  - /' "$FAIL_LOG"
        rm -f "$FAIL_LOG"
        exit 1
    fi
    rm -f "$FAIL_LOG"
    echo "All steps succeeded"
