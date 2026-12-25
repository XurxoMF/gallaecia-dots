#!/usr/bin/env bash

set -u
set -o pipefail

VERSION="2.0.0"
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

# Sincroniza o sistema e instala o compositor, o portal e a versión actual
# de Noctalia. O portal trae a súa propia configuración para Umbriel.
install_umbriel_packages() {
  yay -Syu --needed umbriel xdg-desktop-portal-umbriel xdg-desktop-portal-gtk noctalia noctalia-greeter
}

# Actualiza as categorías instaladas para que apunten a Umbriel e ofrezan Luciole.
update_desktop_apps() {
  replace_file "$INTERNAL_DIR/apps.sh" "$HOME/.local/share/gallaecia-dots/scripts/internal/apps.sh"
}

# Actualiza a axuda do menú instalado para reflectir a nova sesión.
update_gallaecia_module() {
  replace_file "$MODULES_DIR/gallaecia.sh" "$HOME/.local/share/gallaecia-dots/scripts/modules/gallaecia.sh"
}

# Cambia a base de Noctalia aos templates actuais e ao selector nativo de cor.
update_noctalia_config() {
  replace_file \
    "$DOTFILES_DIR/.config/noctalia/gallaecia.toml" \
    "$HOME/.config/noctalia/gallaecia.toml"
}

# Actualiza só a liña do greeter distribuída en 1.x. Os demais axustes de
# greetd consérvanse e a sesión actual segue aberta ata que o usuario saia.
update_greeter_session() {
  sudo sed -i \
    's|^command = "/usr/bin/noctalia-greeter-session"$|command = "/usr/bin/noctalia-greeter-session -- --session umbriel"|' \
    /etc/greetd/config.toml
}

# Mostra os cambios antes de pedir confirmación no modo escritorio.
show_changelog() {
  title "Update $VERSION"
  info "· Umbriel substitúe a Hyprland como compositor do escritorio con Noctalia."
  info "· Luciole pasa a ser a primeira opción na categoría Explorador de arquivos."
  info "· Reinicia para que Noctalia Greeter propoña a sesión de Umbriel."
}

# Completa cada paso antes de avanzar. O greeter cambia de sesión cando o
# compositor e a configuración xa están instalados e validados.
apply_update() {
  if ! install_umbriel_packages; then
    return 1
  fi
  if ! install_umbriel_base; then
    return 1
  fi
  if ! install_umbriel_apps; then
    return 1
  fi
  if ! install_umbriel_custom_config; then
    return 1
  fi
  if ! install_umbriel_wrapper; then
    return 1
  fi
  if ! umbriel config validate -c "$HOME/.config/umbriel/config.toml"; then
    return 1
  fi
  if ! update_desktop_apps; then
    return 1
  fi
  if ! update_gallaecia_module; then
    return 1
  fi
  if ! update_noctalia_config; then
    return 1
  fi
  if ! update_greeter_session; then
    return 1
  fi
}

# No servidor a versión rexístrase sen instalar compoñentes de escritorio.
main() {
  if ! get_install_mode > /dev/null; then
    fail "Non se puido determinar o modo da instalación."
  fi
  if is_server; then
    return 0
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
