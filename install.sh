#!/usr/bin/env bash
# Встановлення dwm-рісу на чистий Arch Linux однією командою:
#
#   git clone https://github.com/CutieFrog/dwm_rice_aut.git && ./dwm_rice_aut/install.sh
#
# Скрипт ставить пакети, копіює конфіги й скрипти, збирає dwm,
# а наприкінці видаляє папку репозиторію: після встановлення вона не потрібна.
# Код dwm копіюється в ~/.local/src/dwm, щоб його можна було змінювати й далі.
#
# Прапорці:
#   --keep   не видаляти папку репозиторію
#
# Запускати від звичайного користувача (не root). Скрипт можна запускати повторно:
# рядки в конфігах не дублюються, а змінені вами файли перед заміною
# зберігаються з суфіксом .bak.<дата>.

set -euo pipefail

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
WALLPAPER_DIR="$HOME/media/wallpaper"
DWM_SRC="$HOME/.local/src/dwm"
STAMP="$(date +%Y%m%d-%H%M%S)"
KEEP=0

info() { printf '\n\033[1;32m==> %s\033[0m\n' "$*"; }
warn() { printf '\033[1;33m  -> %s\033[0m\n' "$*"; }

# Копіює файл або папку src у dst.
# Посилання (від старої версії рісу) просто замінюється.
# Якщо dst — ваш файл і він відрізняється від нового, зберігає копію.
put() {
    local src="$1" dst="$2"
    mkdir -p "$(dirname "$dst")"
    if [ -L "$dst" ]; then
        rm -f "$dst"
    elif [ -e "$dst" ]; then
        if diff -rq "$src" "$dst" >/dev/null 2>&1; then
            rm -rf "$dst"
        else
            mv "$dst" "$dst.bak.$STAMP"
            warn "старий $dst збережено як $dst.bak.$STAMP"
        fi
    fi
    cp -rT "$src" "$dst"
}

# Дописує рядок у файл, тільки якщо його там ще немає.
append_once() {
    local line="$1" file="$2"
    touch "$file"
    grep -qxF -- "$line" "$file" || printf '%s\n' "$line" >> "$file"
}

# Видаляє папку репозиторію, але тільки якщо в ній не загубиться нічого вашого:
# незакомічені зміни або коміти, яких немає на GitHub, зупиняють видалення.
remove_repo() {
    if [ "$KEEP" -eq 1 ]; then
        warn "папку $REPO залишено (--keep)"
        return
    fi
    # Захист від помилок: видаляємо тільки папку, схожу на цей репозиторій
    if [ "$REPO" = "$HOME" ] || [ "$REPO" = "/" ] \
        || [ ! -f "$REPO/install.sh" ] || [ ! -d "$REPO/dwm-6.3" ]; then
        warn "папку $REPO не видалено: вона не схожа на репозиторій рісу"
        return
    fi
    if [ -d "$REPO/.git" ]; then
        if [ -n "$(git -C "$REPO" status --porcelain)" ]; then
            warn "папку $REPO не видалено: у ній є незакомічені зміни"
            return
        fi
        local ahead
        if ! ahead="$(git -C "$REPO" rev-list --count '@{upstream}..HEAD' 2>/dev/null)" \
            || [ "$ahead" -ne 0 ]; then
            warn "папку $REPO не видалено: у ній є коміти, яких немає на GitHub"
            return
        fi
    fi
    cd "$HOME"
    rm -rf "$REPO"
    info "Папку $REPO видалено"
}

main() {
    for arg in "$@"; do
        case "$arg" in
            --keep) KEEP=1 ;;
            -h|--help) sed -n '2,15p' "$REPO/install.sh" | sed 's/^# \{0,1\}//'; exit 0 ;;
            *) echo "Невідомий параметр: $arg (див. --help)" >&2; exit 1 ;;
        esac
    done

    if [ "$(id -u)" -eq 0 ]; then
        echo "Не запускайте цей скрипт від root. sudo він попросить сам, коли треба." >&2
        exit 1
    fi

    # -----------------------------------------------------------------------
    info "Встановлюю пакети з офіційних репозиторіїв"
    sudo pacman -Syu --needed --noconfirm \
        base-devel git \
        xorg-server xorg-xinit xorg-xsetroot xorg-xrdb xorg-setxkbmap \
        libx11 libxft libxinerama \
        alacritty dmenu picom feh firefox ranger \
        python-pywal imagemagick xdotool \
        libnotify dunst networkmanager alsa-utils \
        neovim nodejs npm python-pip

    # -----------------------------------------------------------------------
    info "Встановлюю yay (помічник для AUR)"
    if command -v yay >/dev/null 2>&1; then
        warn "yay вже встановлений"
    else
        local tmp
        tmp="$(mktemp -d)"
        git clone https://aur.archlinux.org/yay-bin.git "$tmp/yay-bin"
        (cd "$tmp/yay-bin" && makepkg -si --noconfirm)
        rm -rf "$tmp"
    fi

    info "Встановлюю пакети з AUR"
    yay -S --needed --noconfirm --answerdiff None --answerclean None \
        python-pywalfox wal-telegram-git
    pywalfox install || warn "pywalfox install не вдався. Запустіть його пізніше, коли буде Firefox."

    # -----------------------------------------------------------------------
    info "Шрифти"
    mkdir -p "$HOME/.local/share/fonts/agave"
    cp "$REPO"/fonts/agave/*.ttf "$HOME/.local/share/fonts/agave/"
    fc-cache -f

    # -----------------------------------------------------------------------
    info "Конфіги"
    put "$REPO/config/alacritty"                     "$HOME/.config/alacritty"
    put "$REPO/config/nvim"                          "$HOME/.config/nvim"
    put "$REPO/config/dwm"                           "$HOME/.config/dwm"
    put "$REPO/config/wal/templates/dwm.Xresources"  "$HOME/.config/wal/templates/dwm.Xresources"
    chmod +x "$HOME/.config/dwm/autostart.sh"

    info "Скрипти в ~/.local/bin"
    for script in "$REPO"/scripts/*; do
        put "$script" "$HOME/.local/bin/$(basename "$script")"
        chmod +x "$HOME/.local/bin/$(basename "$script")"
    done

    mkdir -p "$WALLPAPER_DIR"

    # -----------------------------------------------------------------------
    info "Плагіни neovim"
    local plug="${XDG_DATA_HOME:-$HOME/.local/share}/nvim/site/autoload/plug.vim"
    if [ ! -f "$plug" ]; then
        curl -fLo "$plug" --create-dirs \
            https://raw.githubusercontent.com/junegunn/vim-plug/master/plug.vim
    fi
    nvim --headless +PlugInstall +qall >/dev/null 2>&1 \
        || warn "плагіни не встановились. Відкрийте nvim і виконайте :PlugInstall"

    # -----------------------------------------------------------------------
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

    append_once '(cat ~/.cache/wal/sequences 2>/dev/null &)' "$HOME/.bashrc"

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

    # -----------------------------------------------------------------------
    info "Збираю dwm (код у $DWM_SRC)"
    put "$REPO/dwm-6.3" "$DWM_SRC"
    make -C "$DWM_SRC" clean
    make -C "$DWM_SRC"
    sudo make -C "$DWM_SRC" install
    # Прибираємо зібране, щоб папка лишилась такою, як у репозиторії
    # (config.h make знову створить з config.def.h під час наступного збирання)
    make -C "$DWM_SRC" clean
    rm -f "$DWM_SRC/config.h"

    # -----------------------------------------------------------------------
    info "NetworkManager"
    # Без --now: якщо зараз інтернет іде через iwd чи dhcpcd, не обриваємо його.
    # NetworkManager запуститься з наступного завантаження.
    sudo systemctl enable NetworkManager

    remove_repo

    info "Готово!"
    cat << EOF
  1. Покладіть картинки в $WALLPAPER_DIR
  2. Перезавантажтесь і увійдіть на tty1: dwm запуститься сам.
     Super+W: нові шпалери, Super+F5: перечитати кольори, Wi-Fi: wifi-menu.
  Змінити dwm: правте $DWM_SRC/config.def.h, потім
     make -C $DWM_SRC && sudo make -C $DWM_SRC install
EOF
}

# main і exit в одному рядку: bash дочитав скрипт до кінця ще до того,
# як remove_repo видалить цей файл разом із папкою.
main "$@"; exit
