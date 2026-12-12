#!/usr/bin/env bash
# Встановлення dwm-рісу на чистий Arch Linux.
# Запускати від звичайного користувача (не root): ./install.sh
# Скрипт можна запускати повторно: він нічого не дублює,
# а наявні конфіги перед заміною зберігає з суфіксом .bak.<дата>.

set -euo pipefail

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
WALLPAPER_DIR="$HOME/media/wallpaper"
STAMP="$(date +%Y%m%d-%H%M%S)"

info() { printf '\n\033[1;32m==> %s\033[0m\n' "$*"; }
warn() { printf '\033[1;33m  -> %s\033[0m\n' "$*"; }

if [ "$(id -u)" -eq 0 ]; then
    echo "Не запускайте цей скрипт від root. sudo він попросить сам, коли треба." >&2
    exit 1
fi

# Робить посилання dst -> src. Якщо dst — справжній файл або папка, зберігає копію.
link() {
    local src="$1" dst="$2"
    mkdir -p "$(dirname "$dst")"
    if [ -e "$dst" ] && [ ! -L "$dst" ]; then
        mv "$dst" "$dst.bak.$STAMP"
        warn "старий $dst збережено як $dst.bak.$STAMP"
    fi
    ln -sfn "$src" "$dst"
}

# Дописує рядок у файл, тільки якщо його там ще немає.
append_once() {
    local line="$1" file="$2"
    touch "$file"
    grep -qxF -- "$line" "$file" || printf '%s\n' "$line" >> "$file"
}

# ---------------------------------------------------------------------------
info "Встановлюю пакети з офіційних репозиторіїв"
sudo pacman -S --needed \
    base-devel git \
    xorg-server xorg-xinit xorg-xsetroot xorg-xrdb xorg-setxkbmap \
    libx11 libxft libxinerama \
    alacritty dmenu picom feh firefox ranger \
    python-pywal imagemagick xdotool \
    libnotify dunst networkmanager alsa-utils \
    neovim nodejs npm python-pip

# ---------------------------------------------------------------------------
info "Встановлюю yay (помічник для AUR)"
if command -v yay >/dev/null 2>&1; then
    warn "yay вже встановлений"
else
    tmp="$(mktemp -d)"
    git clone https://aur.archlinux.org/yay-bin.git "$tmp/yay-bin"
    (cd "$tmp/yay-bin" && makepkg -si)
    rm -rf "$tmp"
fi

info "Встановлюю пакети з AUR"
yay -S --needed python-pywalfox wal-telegram-git
pywalfox install || warn "pywalfox install не вдався. Запустіть його пізніше, коли буде Firefox."

# ---------------------------------------------------------------------------
info "Шрифти"
mkdir -p "$HOME/.local/share/fonts/agave"
cp "$REPO"/fonts/agave/*.ttf "$HOME/.local/share/fonts/agave/"
fc-cache -f

# ---------------------------------------------------------------------------
info "Конфіги (посилання на файли з репозиторію)"
link "$REPO/config/alacritty"                     "$HOME/.config/alacritty"
link "$REPO/config/nvim"                          "$HOME/.config/nvim"
link "$REPO/config/dwm"                           "$HOME/.config/dwm"
link "$REPO/config/wal/templates/dwm.Xresources"  "$HOME/.config/wal/templates/dwm.Xresources"

info "Скрипти в ~/.local/bin"
chmod +x "$REPO"/scripts/* "$REPO"/config/dwm/autostart.sh
for script in "$REPO"/scripts/*; do
    link "$script" "$HOME/.local/bin/$(basename "$script")"
done

mkdir -p "$WALLPAPER_DIR"

# ---------------------------------------------------------------------------
info "vim-plug для neovim"
plug="${XDG_DATA_HOME:-$HOME/.local/share}/nvim/site/autoload/plug.vim"
if [ ! -f "$plug" ]; then
    curl -fLo "$plug" --create-dirs \
        https://raw.githubusercontent.com/junegunn/vim-plug/master/plug.vim
fi

# ---------------------------------------------------------------------------
info "Налаштування оболонки"
# Одинарні лапки: змінні мають підставлятися при вході в систему, а не зараз.
# shellcheck disable=SC2016
append_once 'export PATH="$HOME/.local/bin:$PATH"' "$HOME/.bash_profile"
append_once 'export EDITOR=nvim VISUAL=nvim'      "$HOME/.bash_profile"
append_once '[[ -f ~/.bashrc ]] && . ~/.bashrc'   "$HOME/.bash_profile"
# startx має бути останнім рядком, тому прибираємо його і дописуємо в кінець
sed -i '/exec startx/d' "$HOME/.bash_profile"
# shellcheck disable=SC2016
append_once '[ -z "$DISPLAY" ] && [ "${XDG_VTNR:-0}" -eq 1 ] && exec startx' "$HOME/.bash_profile"

append_once '(cat ~/.cache/wal/sequences &)' "$HOME/.bashrc"

info "Файл .xinitrc"
if [ -f "$HOME/.xinitrc" ] && ! grep -q 'dwm_rice_aut' "$HOME/.xinitrc"; then
    cp "$HOME/.xinitrc" "$HOME/.xinitrc.bak.$STAMP"
    warn "старий ~/.xinitrc збережено як ~/.xinitrc.bak.$STAMP"
fi
cat > "$HOME/.xinitrc" << 'EOF'
# створено dwm_rice_aut/install.sh
setxkbmap -layout us,ua -option '' -option grp:alt_space_toggle
picom -b
exec dwm
EOF

# ---------------------------------------------------------------------------
info "Збираю dwm"
cd "$REPO/dwm-6.3"
make clean
make
sudo make install

info "Готово!"
cat << EOF
  1. Покладіть картинки в $WALLPAPER_DIR
  2. Відкрийте nvim і виконайте :PlugInstall
  3. Перезайдіть у систему на tty1, і dwm запуститься сам.
     Super+W: нові шпалери, Super+F5: перечитати кольори.
EOF
