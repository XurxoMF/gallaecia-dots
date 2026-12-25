#!/usr/bin/env bash

set -u
set -o pipefail

VERSION="2.0.1"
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

# Actualiza o catálogo instalado que usa o menú de categorías.
update_desktop_apps() {
  replace_file "$INTERNAL_DIR/apps.sh" "$HOME/.local/share/gallaecia-dots/scripts/internal/apps.sh"
}

# Valida a configuración efectiva de Umbriel, incluídos os ficheiros cargados.
validate_umbriel_config() {
  umbriel config validate -c "$HOME/.config/umbriel/config.toml"
}

# Resume as correccións aplicables ao escritorio antes de pedir confirmación.
show_changelog() {
  title "Update $VERSION"
  info "· Retirada a opción incompatible workspaces.skip_empty da base de Umbriel."
  info "· Retirado Tor Browser da categoría Navegador."
}

# Actualiza a base e valida o resultado antes de copiar o catálogo instalado.
apply_update() {
  if ! install_umbriel_base; then
    return 1
  fi
  if ! validate_umbriel_config; then
    return 1
  fi
  if ! update_desktop_apps; then
    return 1
  fi
}

# No servidor a versión rexístrase sen cambios de escritorio nin confirmación.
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
