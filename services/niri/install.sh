SCRIPT_DIR="$(dirname "$(readlink -f "$0")")"

sudo dnf install -y niri brightnessctl gnome-keyring gnome-keyring-pam

mkdir -p $HOME/.config/niri
cp $SCRIPT_DIR/config.kdl $HOME/.config/niri/config.kdl

mkdir -p $HOME/.config/fuzzel
cp $SCRIPT_DIR/fuzzel.ini $HOME/.config/fuzzel/fuzzel.ini
