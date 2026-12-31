if ! command -v tailscale &> /dev/null; then
    curl -fsSL https://tailscale.com/install.sh | sh
else
    echo "Tailscale is already installed"
fi

sudo install -Dm644 tailscaled-lan-access.conf /etc/systemd/system/tailscaled.service.d/lan-access.conf
sudo systemctl daemon-reload
sudo tailscale set --exit-node-allow-lan-access

mkdir -p "$HOME/.zsh/completions"
tailscale completion zsh > "$HOME/.zsh/completions/_tailscale"
