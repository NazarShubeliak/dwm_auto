# dwm_rice_aut

Автоматичне встановлення мого dwm-рісу на Arch Linux:
dwm 6.3 (патчі xrdb, alpha, autostart), alacritty, picom, pywal зі змінними шпалерами,
статус-бар із зарядом і годинником, Wi-Fi через dmenu, neovim.

## Встановлення

```bash
git clone https://github.com/CutieFrog/dwm_rice_aut.git
cd dwm_rice_aut
./install.sh
```

Запускайте від звичайного користувача, `sudo` скрипт попросить сам.
Скрипт можна запускати повторно: рядки в конфігах не дублюються,
а ваші старі конфіги зберігаються з суфіксом `.bak.<дата>`.

Після встановлення:
1. Покладіть картинки в `~/media/wallpaper` (або задайте іншу папку змінною `WALLPAPER_DIR`).
2. Відкрийте `nvim` і виконайте `:PlugInstall`.
3. Увімкніть NetworkManager, якщо ще не ввімкнули: `sudo systemctl enable --now NetworkManager`.
4. Перезайдіть на tty1, і dwm запуститься автоматично.

## Структура

```
install.sh                         встановлення
dwm-6.3/                           код dwm (налаштування в config.def.h)
config/dwm/autostart.sh            що запускається разом із dwm
config/alacritty/alacritty.toml    термінал
config/nvim/init.vim               neovim
config/wal/templates/dwm.Xresources  шаблон pywal: кольори для dwm
scripts/wallpaper                  випадкові шпалери + перефарбування
scripts/dwm-status                 статус-бар: заряд і час
scripts/battery-notify             сповіщення про низький заряд
scripts/wifi-menu                  вибір Wi-Fi через dmenu
fonts/agave/                       шрифт agave Nerd Font
```

Конфіги й скрипти встановлюються як посилання на файли в цій папці,
тож після `git pull` зміни підхоплюються одразу. Не видаляйте папку репозиторію.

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

Редагуйте `dwm-6.3/config.def.h`, потім:

```bash
cd dwm-6.3
make clean && make && sudo make install
```
