# dwm_rice_aut

Автоматичне встановлення мого dwm-рісу на Arch Linux:
dwm 6.3 (патчі xrdb, alpha, autostart), alacritty, picom, pywal зі змінними шпалерами,
статус-бар із зарядом і годинником, Wi-Fi через dmenu, neovim.

## Встановлення

Після чистого встановлення Arch (потрібні інтернет, `git` і користувач із `sudo`):

```bash
git clone https://github.com/CutieFrog/dwm_rice_aut.git && ./dwm_rice_aut/install.sh
```

Скрипт сам ставить усі пакети (і з AUR), шрифти, конфіги, скрипти й плагіни neovim,
збирає dwm, вмикає NetworkManager, а наприкінці **видаляє папку репозиторію**:
усе потрібне вже скопійовано на місце.

- Запускайте від звичайного користувача, `sudo` скрипт попросить сам.
- `./install.sh --keep` встановлює все, але папку не видаляє.
- Папка не видаляється й тоді, коли в ній є незакомічені зміни або коміти, яких немає на GitHub.
- Скрипт можна запускати повторно: рядки в конфігах не дублюються,
  а змінені вами конфіги перед заміною зберігаються з суфіксом `.bak.<дата>`.

Після встановлення:
1. Покладіть картинки в `~/media/wallpaper` (або задайте іншу папку змінною `WALLPAPER_DIR`).
2. Перезавантажтесь і увійдіть на tty1: dwm запуститься автоматично.

## Структура

```
install.sh                         встановлення
dwm-6.3/                           код dwm (налаштування в config.def.h)
config/dwm/autostart.sh            що запускається разом із dwm
config/alacritty/alacritty.toml    термінал
config/nvim/init.vim               neovim
config/wal/templates/dwm.Xresources  шаблон pywal: кольори для dwm
scripts/wallpaper                  випадкові шпалери + перефарбування
scripts/wal-dwm-contrast           виправляє кольори dwm, щоб текст не зливався з фоном
scripts/dwm-status                 статус-бар: заряд і час
scripts/battery-notify             сповіщення про низький заряд
scripts/wifi-menu                  вибір Wi-Fi через dmenu
fonts/agave/                       шрифт agave Nerd Font
```

Куди що встановлюється:

| Звідки | Куди |
|---|---|
| `config/*` | `~/.config/` |
| `scripts/*` | `~/.local/bin/` |
| `dwm-6.3/` | `~/.local/src/dwm/` (код), `/usr/local/bin/dwm` (програма) |
| `fonts/agave/` | `~/.local/share/fonts/agave/` |

## Гарячі клавіші (Mod = Super)

| Клавіші | Дія |
|---|---|
| Mod+Shift+Enter | термінал |
| Mod+P | dmenu |
| Mod+W | нові випадкові шпалери й кольори |
| Mod+F5 | перечитати кольори з Xresources |
| Mod+H / Mod+L | фокус на попереднє / наступне вікно |
| Mod+J / Mod+K | змінити розмір основного вікна |
| Mod+- / Mod+= | гучність |
| Mod+Shift+C | закрити вікно |
| Alt+Space | перемкнути розкладку us/ua |

## Як змінити dwm

Код dwm після встановлення лежить у `~/.local/src/dwm`. Редагуйте `config.def.h`, потім:

```bash
cd ~/.local/src/dwm
make && sudo make install
```
