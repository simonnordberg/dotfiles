## Project

Dotfiles repo managed by a simple bash-based installer. Each service is a self-contained directory under `services/` with an `install.sh` script.

## Structure

- `install.sh` — top-level entry point, runs `bash install.sh services/<name>` for each service
- `services/<name>/install.sh` — installs one service (packages, config files, etc.)
- `services/<name>/followup.sh`: optional, runs after all installs; asks for settings that stay out of this repo
- Config files live alongside their service install script and get copied to `$HOME`

## Services

Base (installed first): `base`, `shell`, `flatpak`

Default: `1password`, `chromium`, `claude-code`, `discord`, `dms`, `docker`, `fingerprint`, `gdm`, `ghostty`, `git`, `hibernate`, `neovim`, `niri`, `node`, `obsidian`, `proton-mail`, `signal`, `slack`, `spotify`, `ssh`, `steam`, `syncthing`, `tailscale`

Manual (explicit install only): `aider`, `ollama`

Optional: `audio`, `calibre`, `codebahn-runner`, `flatseal`, `fonts`, `github`, `golang`, `himalaya`, `lazygit`, `printing`, `pyenv`, `rust`, `scaleway`, `scripts`, `terraform`, `tmux`, `tracker`, `vscode`, `yazi`, `zathura`

## Conventions

- Install scripts use `dnf` (Fedora)
- Config files are copied, not symlinked
- Keep services independent — no cross-service dependencies
- Shell config is a single `.zshrc` file, no framework
