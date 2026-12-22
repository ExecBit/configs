# Рабочее окружение Arch Linux

Здесь хранятся настройки Hyprland, Waybar, Fish, Neovim и других программ.
[chezmoi](https://www.chezmoi.io/) берёт файлы из репозитория и раскладывает
их по домашнему каталогу. Копировать папки вручную больше не нужно.

## Как это устроено

| Где | Что там лежит |
| --- | --- |
| `~/configs` | Локальный Git-репозиторий. Рабочая ветка — `main` |
| `~/configs/home` | Исходники для chezmoi. Этот каталог выбран в [.chezmoiroot](.chezmoiroot) |
| `~/.config` | Рабочие файлы, которые читают программы |
| `~/.config/chezmoi/chezmoi.toml` | Профиль и параметры только этого компьютера |
| [optional/](optional/) | Ironbar, файлы X11 и дополнительные расширения Pi для ручной установки |

```text
GitHub  ── git pull ──▶  ~/configs/home/  ── chezmoi apply ──▶  ~/.config/
GitHub  ◀── git push ──  ~/configs/home/  ◀── chezmoi re-add ── ~/.config/
```

`chezmoi apply` меняет файлы на компьютере. `git push` отправляет коммиты на GitHub.
Между этими шагами ничего автоматически не публикуется.

## Если компьютер уже настроен

Начните с двух команд. Обе показывают план изменений.

```sh
chezmoi status
chezmoi diff
```

Если вывода нет, файлы совпадают. Во второй колонке `status` буква `A` означает
создание, `M` — изменение, `D` — удаление, `R` — запуск сценария. Если вы меняли
рабочий файл и хотите сохранить правку, сначала перенесите её в репозиторий.

### Хочу изменить настройку

Например, для изменения цвета графика откройте исходник CSS командой

```sh
chezmoi edit --apply ~/.config/waybar/style.css
pkill -USR2 -u "$(id -u)" -x waybar
```

После закрытия редактора chezmoi обновит рабочий CSS. Команда `pkill`
отправит Waybar сигнал перечитать настройки.

Чтобы сохранить удачную правку на GitHub, выполните

```sh
cd ~/configs
git diff
git add home/dot_config/waybar/style.css
git diff --cached
git commit -m "Update Waybar colors"
git push
```

### Уже изменил файл в ~/.config

Для обычного файла, который уже есть в репозитории, например функции Fish,
сохраните изменения в исходниках и проверьте результат.

```sh
chezmoi re-add ~/.config/fish/functions/update-mirrors.fish
git -C ~/configs diff
```

Для **нового** файла используйте `chezmoi add ~/.config/fish/functions/my-function.fish`.
Затем добавьте нужный файл в Git, сделайте коммит и отправьте его, как в примере выше.
Добавляйте файлы по одному. В каталогах программ могут находиться токены,
журналы, резервные копии и вложенные репозитории.

У шаблонов `.tmpl` есть переменные. Для них используйте `chezmoi edit --apply`,
чтобы сохранить условия и подстановки. Найти исходник рабочего файла можно
командой `chezmoi source-path ~/.config/waybar/config.jsonc`.

| Рабочий файл | Исходник в репозитории |
| --- | --- |
| `~/.config/waybar/config.jsonc` | [config.jsonc.tmpl](home/dot_config/waybar/config.jsonc.tmpl) |
| `~/.config/waybar/style.css` | [style.css](home/dot_config/waybar/style.css) |
| `~/.config/hypr/hyprland.lua` | [hyprland.lua.tmpl](home/dot_config/hypr/hyprland.lua.tmpl) |
| `~/.config/fish/config.fish` | [config.fish](home/dot_config/fish/config.fish) |
| `~/.config/nvim/init.lua` | [init.lua](home/dot_config/nvim/init.lua) |

### Хочу получить изменения с другого компьютера

Сначала сохраните локальные правки. Команда `chezmoi update` получает изменения
из Git и применяет их за один шаг. Если хотите увидеть изменения до применения,
выполните по очереди

```sh
git -C ~/configs pull --ff-only
chezmoi diff
chezmoi apply
```

Можно применить только один файл, например `chezmoi apply ~/.config/waybar/style.css`.

## Установка на новый компьютер

Нужны установленный Arch Linux с актуальными пакетами, интернет и sudo.
Выполняйте команды от обычного пользователя. Если в `~/configs` уже есть
этот репозиторий, проверьте ветку через `git -C ~/configs status -sb`
и используйте `chezmoi init --source "$HOME/configs"` без адреса GitHub.

Для новой машины выполните

```sh
sudo pacman -S --needed git chezmoi
chezmoi init --source "$HOME/configs" https://github.com/ExecBit/configs.git
chezmoi diff
```

После просмотра изменений выполните `chezmoi apply`. Если нужны программы,
выберите при инициализации `desktop` или `full`. Установка пакетов может запросить
пароль sudo и подтверждение. После первого развёртывания войдите в сессию Hyprland.

### Как отвечать на вопросы при инициализации

| Вопрос | Что выбрать |
| --- | --- |
| Machine profile | `default` для автоопределения монитора. Остальные варианты описаны ниже |
| Arch packages | `none` для настроенной машины, `desktop` для нового рабочего стола, `full` для расширенного набора |
| Install optional AUR packages | Включайте только для установки дополнительных программ из AUR через paru |
| Enable NetworkManager and Bluetooth | Включает службы со следующей загрузки. Учитывайте уже настроенные сетевые службы |
| Enable Waybar CPU graph | `yes` для автоматического подключения плагина |

При выборе `none` вопросы про AUR и службы пропускаются.
Чтобы поменять ответы позже, выполните `chezmoi edit-config`.
Пример настроек уже работающей машины в секции `[data]` приведён ниже.
Сохраните существующую строку `sourceDir` в начале файла.

```toml
[data]
    profile = "default"
    packageSet = "none"
    installAur = false
    enableServices = false
    cpuGraph = true
```

После редактирования проверьте `chezmoi diff` и выполните `chezmoi apply`.
Разово пропустить установку пакетов и настройку служб можно через
`chezmoi apply --exclude=scripts`.

### Профили и пакеты

| Профиль | Мониторы при первом входе | Дополнения к desktop |
| --- | --- | --- |
| default | Автоматически | Нет |
| home | [Дом](home/dot_config/hypr/profiles/home.lua) | Docker и Compose |
| office | [Офис](home/dot_config/hypr/profiles/office.lua) | OpenVPN для NetworkManager |
| laptop | Автоматически | brightnessctl и OpenVPN |

В Hyprland сочетание Super + Shift + M запускает переключатель профиля.
Выбор сохраняется в `~/.cache/hypr_profile` и имеет приоритет над начальным.
Это переключает настройки Hyprland без переустановки пакетов.

Список программ находится в [packages.yaml](home/.chezmoidata/packages.yaml).
В секцию `desktop` добавляйте обязательные программы, в `full` — дополнительные,
а в `aur` — пакеты AUR. Набор `full` также включает `desktop` и пакеты lib32
при включённом multilib. Ядро, загрузчик, драйверы и модули VirtualBox
подбираются отдельно. [Старый список](docs/packages-original.list) оставлен для сравнения.

Сценарий установки запускается при первом применении и при изменении его
сформированного содержимого. В pacman передаются только отсутствующие пакеты.
Если включён AUR и нет paru, сценарий покажет PKGBUILD paru-bin и запросит
подтверждение сборки. Удаление строк из YAML не удаляет уже установленные
программы. Отключение управления службами сохраняет их текущее состояние.

### Шрифты и Fish

В `desktop` входят Noto Sans, `noto-fonts-cjk` для китайского, японского и корейского
текста, `noto-fonts-emoji`, JetBrains Mono, Lilex Nerd Font и наборы символов.
В `full` дополнительно есть Adobe Source Han Sans JP. Проверить выбор шрифта
можно командой `fc-match 'sans-serif:lang=ja'`.

Функция [update-mirrors](home/dot_config/fish/functions/update-mirrors.fish)
вызывается вручную из Fish. Для справки выполните `update-mirrors --help`.
Обычный запуск использует кэш до часа, `update-mirrors --refresh` повторяет
замер. Функция проверяет HTTPS-зеркала и требует минимум три доступных.
Для замены `/etc/pacman.d/mirrorlist` запрашивается sudo, старая версия
сохраняется в `/etc/pacman.d/mirrorlist.bak`. При запуске chezmoi функция не выполняется.

## Профили питания ThinkPad в Waybar

На ThinkPad с драйвером `thinkpad-acpi-profile` и источником питания `AC`
рядом с батареей появляется индикатор профиля. Для переключения выполните
один раз на каждом таком ноутбуке от обычного пользователя

```sh
~/.config/waybar/enable-power-profile
```

Скрипт запросит sudo и установит правило udev, которое разрешает одноимённой
основной группе пользователя менять профиль ThinkPad. Правило остаётся локальным.
При обычном `chezmoi apply` скрипт только копируется.

Когда Waybar работает, при отключении зарядки включается `low-power`,
при подключении — `performance`. Левый клик циклически переключает профили,
колесо меняет их на одну ступень. Ручной выбор действует до смены источника
питания. Правый клик сразу возвращает профиль по умолчанию.

## Обновление графика CPU

На Linux x86-64 при включённом `cpuGraph` chezmoi скачивает библиотеку
[waybar-cpugraph](https://github.com/ExecBit/waybar-cpugraph/releases)
и проверяет SHA-256 по [зафиксированной версии](home/.chezmoidata/cpugraph.toml).
Waybar загружает локальную библиотеку. Сеть при старте панели не нужна.

Для перехода на новый релиз подставьте его тег вместо `v1.0.0`.
Потребуется авторизованный GitHub CLI.

```sh
cd ~/configs
./tools/pin-cpugraph v1.0.0
git diff -- home/.chezmoidata/cpugraph.toml
chezmoi apply ~/.config/waybar
```

После замены уже загруженной библиотеки полностью перезапустите процесс Waybar.
Для первой загрузки достаточно сигнала SIGUSR2. Закоммитьте изменение
`cpugraph.toml` и отправьте его на GitHub, чтобы другие компьютеры получили ту же версию.
Для отключения установите `cpuGraph = false` и примените конфигурацию.

## Проверка и приватные данные

Из корня репозитория запустите `./tools/test` для автономной проверки
или `./tools/test --release` для проверки с реальной загрузкой релиза.
Тест использует временный домашний каталог, отключает установку пакетов,
проверяет синтаксис Fish и повторное применение файлов.

[Настройки Pi](docs/pi.md) создаются только при отсутствии файла.
Токены, локальные провайдеры, история сессий, `fish_variables` и файлы миграции
Fish остаются на компьютере. Перед каждым коммитом просмотрите `git diff --cached`.
