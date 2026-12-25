#!/usr/bin/env bash

set -u
set -o pipefail

VERSION="2.0.2"
DOTFILES_DIR="$HOME/.dotfiles"
MODULES_DIR="$DOTFILES_DIR/.local/share/gallaecia-dots/scripts/modules"
INTERNAL_DIR="$DOTFILES_DIR/.local/share/gallaecia-dots/scripts/internal"

# Todos os updates cargan sempre a API pública e as librarías internas completas.
if [ ! -r "$MODULES_DIR/apps.sh" ] ||
  [ ! -r "$MODULES_DIR/commands.sh" ] ||
  [ ! -r "$MODULES_DIR/files.sh" ] ||
  [ ! -r "$MODULES_DIR/gallaecia.sh" ] ||
  [ ! -r "$MODULES_DIR/network.sh" ] ||
  [ ! -r "$MODULES_DIR/ui.sh" ] ||
  [ ! -r "$INTERNAL_DIR/apps.sh" ] ||
  [ ! -r "$INTERNAL_DIR/mode.sh" ] ||
  [ ! -r "$INTERNAL_DIR/versions.sh" ]; then
  echo "Non se atoparon os módulos ou librarías internas en $DOTFILES_DIR." >&2
  exit 1
fi

# shellcheck source=/dev/null
source "$MODULES_DIR/apps.sh"
# shellcheck source=/dev/null
source "$MODULES_DIR/commands.sh"
# shellcheck source=/dev/null
source "$MODULES_DIR/files.sh"
# shellcheck source=/dev/null
source "$MODULES_DIR/gallaecia.sh"
# shellcheck source=/dev/null
source "$MODULES_DIR/network.sh"
# shellcheck source=/dev/null
source "$MODULES_DIR/ui.sh"
# shellcheck source=/dev/null
source "$INTERNAL_DIR/apps.sh"
# shellcheck source=/dev/null
source "$INTERNAL_DIR/mode.sh"
# shellcheck source=/dev/null
source "$INTERNAL_DIR/versions.sh"

# shellcheck source=/dev/null
source "$DOTFILES_DIR/.local/share/gallaecia-dots/umbriel/install.sh"

# Valida a configuración efectiva de Umbriel, incluídos os ficheiros cargados.
validate_umbriel_config() {
  umbriel config validate -c "$HOME/.config/umbriel/config.toml"
}

# Actualiza só a base de Noctalia e conserva o ficheiro persoal custom.toml.
update_noctalia_config() {
  replace_file \
    "$DOTFILES_DIR/.config/noctalia/gallaecia.toml" \
    "$HOME/.config/noctalia/gallaecia.toml"
}

# Instala o comando fixo sen substituír os Bashrc opcionais.
install_audio_command() {
  local dir="$HOME/.local/share/gallaecia-dots/bashrc"
  if ! ensure_directory "$dir"; then
    return 1
  fi
  replace_file "$DOTFILES_DIR/.local/share/gallaecia-dots/bashrc/101-audio" "$dir/101-audio"
}

# Garante o complemento ALSA de PipeWire e speaker-test só no escritorio.
install_audio_packages() {
  yay -Syu --needed pipewire pipewire-audio wireplumber alsa-utils
}

# Resume as correccións aplicables ao escritorio antes de pedir confirmación.
show_changelog() {
  title "Update $VERSION"
  info "· Novo comando audio-devices para xestionar o son desde a terminal."
  if is_server; then
    return 0
  fi
  info "· Instálanse as ferramentas de PipeWire, WirePlumber e ALSA."
  info "· Super + número cambia de espazo no monitor activo. Con Maiús tamén move a xanela."
  info "· Retirada a plantilla comunitaria de Obsidian da configuración de Noctalia."
}

# Valida Umbriel antes de actualizar a configuración de Noctalia.
apply_update() {
  if ! install_audio_command; then
    return 1
  fi
  if is_server; then
    return 0
  fi
  if ! install_audio_packages; then
    return 1
  fi
  if ! install_umbriel_base; then
    return 1
  fi
  if ! validate_umbriel_config; then
    return 1
  fi
  if ! update_noctalia_config; then
    return 1
  fi
}

# Nos dous modos hai un comando novo que require confirmar a actualización.
main() {
  if ! get_install_mode > /dev/null; then
    fail "Non se puido determinar o modo da instalación."
  fi

  show_changelog
  if ! confirm "Instalar update $VERSION?"; then
    warning "Update $VERSION cancelada."
    exit 1
  fi

  if apply_update; then
    success "Update $VERSION instalada con éxito!"
  else
    fail "Algo fallou ao instalar a update $VERSION."
  fi
}

main "$@"
