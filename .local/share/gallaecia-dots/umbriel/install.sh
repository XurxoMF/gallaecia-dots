#!/usr/bin/env bash

# Instalación compartida pola base e a migración. O chamador xa cargou os
# módulos públicos e só chama estas funcións no modo escritorio.

# Substitúe só a base do proxecto e conserva a selección de aplicacións.
install_umbriel_base() {
  if ! ensure_directory "$HOME/.local/share/gallaecia-dots/umbriel"; then
    return 1
  fi

  replace_file \
    "$DOTFILES_DIR/.local/share/gallaecia-dots/umbriel/gallaecia.toml" \
    "$HOME/.local/share/gallaecia-dots/umbriel/gallaecia.toml"
}

# Crea o ficheiro de aplicacións unha única vez. Se xa existía o wrapper de
# Hyprland, recupera as cinco asignacións da táboa Gallaecia sen executar Lua.
install_umbriel_apps() {
  local source="$DOTFILES_DIR/.local/share/gallaecia-dots/umbriel/gallaecia-apps.toml"
  local target="$HOME/.local/share/gallaecia-dots/umbriel/gallaecia-apps.toml"
  local legacy="$HOME/.config/hypr/hyprland.lua"
  local temporary_file

  if path_exists -- "$target"; then
    return 0
  fi
  if [ ! -r "$legacy" ]; then
    copy_file "$source" "$target"
    return $?
  fi

  if ! ensure_directory "$(dirname -- "$target")"; then
    return 1
  fi
  temporary_file="$(mktemp "$target.XXXXXX")" || return 1

  # Lua e TOML comparten os escapes de barra inversa e comiña que escribía
  # Gallaecia 1.x. Omítense os placeholders, as expresións e os demais escapes.
  if ! awk '
    BEGIN {
      keys["terminal"] = "TERMINAL"
      keys["editor"] = "EDITOR"
      keys["ide"] = "IDE"
      keys["navegador"] = "BROWSER"
      keys["explorador_de_arquivos"] = "FILE_EXPLORER"
    }
    FILENAME == ARGV[1] {
      if ($0 ~ /^[[:space:]]*Gallaecia[[:space:]]*=[[:space:]]*{/) {
        in_gallaecia = 1
      } else if ($0 ~ /^[[:space:]]*}/) {
        in_gallaecia = 0
      } else if (in_gallaecia &&
                 $0 ~ /^[[:space:]]*[a-z_]+[[:space:]]*=[[:space:]]*"([^"\\[:cntrl:]]|\\["\\])+"[[:space:]]*,?[[:space:]]*(--.*)?$/) {
        key = $0
        sub(/^[[:space:]]*/, "", key)
        sub(/[[:space:]]*=.*/, "", key)
        value = $0
        sub(/^[^=]+=[[:space:]]*/, "", value)
        match(value, /^"([^"\\]|\\.)+"/)
        value = substr(value, 1, RLENGTH)
        if (key in keys && value !~ /^"\{\{[a-z_]+\}\}"$/) {
          values[keys[key]] = value
        }
      }
      next
    }
    $1 in values { print $1 " = " values[$1]; next }
    { print }
  ' "$legacy" "$source" > "$temporary_file"; then
    rm -f -- "$temporary_file"
    return 1
  fi
  if ! mv -f -- "$temporary_file" "$target"; then
    rm -f -- "$temporary_file"
    return 1
  fi
}

# Crea o TOML persoal cando falta. Nunha actualización conserva os seus axustes.
install_umbriel_custom_config() {
  local target="$HOME/.config/umbriel/custom.toml"

  if path_exists -- "$target"; then
    return 0
  fi
  copy_file "$DOTFILES_DIR/.config/umbriel/custom.toml" "$target"
}

# Actualiza o punto de entrada de Gallaecia. Se era un ficheiro persoal,
# garda unha copia co nome único que se mostra antes de substituílo.
install_umbriel_wrapper() {
  local target="$HOME/.config/umbriel/config.toml"
  local backup

  if path_exists -- "$target" &&
    ! grep -Fxq -- '# NON MODIFICAR. Ficheiro xestionado por Gallaecia.' "$target"; then
    backup="$(mktemp "$target.anterior.XXXXXX")" || return 1
    if ! cp -p -- "$target" "$backup"; then
      rm -f -- "$backup"
      return 1
    fi
    warning "Gardouse a configuración anterior de Umbriel en $backup. Podes trasladar os teus axustes a custom.toml."
  fi
  replace_file "$DOTFILES_DIR/.config/umbriel/config.toml" "$target"
}
