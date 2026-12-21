function update-mirrors --description 'Подобрать и проверить зеркала Arch Linux для pacman'
    argparse r/refresh h/help -- $argv; or return 2
    if set -q _flag_help; or test (count $argv) -gt 0
        echo 'update-mirrors [--refresh]  Подобрать зеркала. --refresh игнорирует часовой кэш.'
        set -q _flag_help; and return 0
        return 2
    end

    set -l root "$XDG_CACHE_HOME"
    test -n "$root"; or set root "$HOME/.cache"
    set -l dir "$root/update-mirrors"
    set -l cache "$dir/mirrorlist"
    set -l pattern '^Server = (https://[a-zA-Z0-9.-]+(?::[0-9]+)?/[a-zA-Z0-9._~/-]*)\$repo/os/\$arch$'
    set -l mirrors

    if not set -q _flag_refresh; and test -f "$cache"
        set -l age (path mtime --relative -- "$cache")
        if test "$age" -ge 0; and test "$age" -lt 3600
            set -l saved (awk '!seen[$0]++' "$cache")
            if test (count $saved) -ge 3; and test (count $saved) -le 10
                and not string match -qrv -- "$pattern" $saved
                set mirrors $saved
                echo "Использую кэш ($(count $mirrors) зеркал). Для нового замера запусти update-mirrors --refresh."
            end
        end
    end

    if not set -q mirrors[1]
        command mkdir -p -m 700 -- "$dir"; or return 1
        set -l candidates (command reflector --country RU,FI,DE,SE,NL \
            --protocol https --age 24 --latest 20 --sort rate \
            --download-timeout 15 --verbose)
        or begin
            echo 'Reflector не смог получить список. Зеркала не изменены.' >&2
            return 1
        end

        for line in $candidates
            set -l base (string match -rg -- "$pattern" "$line")
            or continue
            contains -- "$line" $mirrors; and continue
            command curl -q --proto '=https' --fail --silent --location \
                --connect-timeout 5 --max-time 10 --output /dev/null \
                "$base"multilib/os/x86_64/multilib.db
            or continue
            set -a mirrors "$line"
            echo "✓ $base"
            test (count $mirrors) -ge 10; and break
        end

        if test (count $mirrors) -lt 3
            echo "Доступно зеркал: $(count $mirrors). Нужно минимум 3. Список не изменён." >&2
            return 1
        end

        # Сохранить результат до запроса пароля, в том числе при отмене sudo.
        set -l tmp (command mktemp "$dir/.mirrorlist.XXXXXX"); or return 1
        printf '%s\n' $mirrors >"$tmp"
        and command mv -fT -- "$tmp" "$cache"
        or begin
            command rm -f -- "$tmp"
            echo 'Не удалось сохранить кэш. Зеркала не изменены.' >&2
            return 1
        end
        echo 'Список сохранён на час. Если пропустишь запрос пароля, повтори update-mirrors.'
    end

    set -l current (string match 'Server = *' < /etc/pacman.d/mirrorlist)
    if test "$current" = "$mirrors"
        echo 'Этот список уже установлен.'
        return 0
    end

    # Пишем проверенные строки из памяти. Пароль sudo читает с терминала.
    printf '%s\n' "# Reflector • update-mirrors • $(date -Iseconds)" $mirrors | command sudo sh -c '
        set -eu
        dest=/etc/pacman.d/mirrorlist
        tmp=$(mktemp "$dest.XXXXXX")
        trap "rm -f -- $tmp" EXIT
        cat > "$tmp"
        test -s "$tmp"
        chmod 644 "$tmp"
        cp -p -- "$dest" "$dest.bak"
        mv -f -- "$tmp" "$dest"
    '
    or return 1
    echo "Зеркала обновлены ($(count $mirrors)). Резервная копия в /etc/pacman.d/mirrorlist.bak"
end
