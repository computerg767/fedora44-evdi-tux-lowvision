#!/usr/bin/env bash
set -euo pipefail

BACKUP_FILE="${HOME}/.config/low-vision-setup-backup/gnome_evdi_backup.txt"
ICONS_DIR="${HOME}/.local/share/icons"
THEME_NAME="Tux-Cursor"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# 20/70 low-vision + EVDI/DisplayLink defaults
# Screen magnifier and pointer locator remain disabled to prevent framebuffer flicker
TEXT_SCALING_FACTOR="1.25"
CURSOR_SIZE="40"
NIGHT_LIGHT_TEMP="3400"

KEYS=(
  "org.gnome.desktop.interface color-scheme"
  "org.gnome.desktop.interface text-scaling-factor"
  "org.gnome.desktop.interface cursor-size"
  "org.gnome.desktop.interface cursor-theme"
  "org.gnome.settings-daemon.plugins.color night-light-enabled"
  "org.gnome.settings-daemon.plugins.color night-light-temperature"
)

backup_settings() {
  mkdir -p "$(dirname "${BACKUP_FILE}")"
  : > "${BACKUP_FILE}"
  for entry in "${KEYS[@]}"; do
    read -r schema key <<<"${entry}"
    val="$(gsettings get "${schema}" "${key}" 2>/dev/null || true)"
    if [[ -n "${val}" ]]; then
      printf '%s %s %s\n' "${schema}" "${key}" "${val}" >> "${BACKUP_FILE}"
    fi
  done
  echo "Backed up settings to ${BACKUP_FILE}"
}

restore_settings() {
  if [[ ! -f "${BACKUP_FILE}" ]]; then
    echo "No backup found at ${BACKUP_FILE}" >&2
    exit 1
  fi
  while read -r schema key val; do
    if [[ -n "${schema}" && -n "${key}" && -n "${val}" ]]; then
      gsettings set "${schema}" "${key}" "${val}"
    fi
  done < "${BACKUP_FILE}"
  echo "Restored settings from ${BACKUP_FILE}"
}

show_info() {
  for entry in "${KEYS[@]}"; do
    read -r schema key <<<"${entry}"
    printf '%s %s = %s\n' "${schema}" "${key}" "$(gsettings get "${schema}" "${key}" 2>/dev/null || echo 'N/A')"
  done
}

install_tux_theme() {
  local src="${1:-${SCRIPT_DIR}/Tux-Cursor}"
  if [[ ! -d "${src}/cursors" ]]; then
    echo "Skipping cursor install: '${src}' does not contain a cursors/ directory." >&2
    return 0
  fi
  rm -rf "${ICONS_DIR}/${THEME_NAME}"
  mkdir -p "${ICONS_DIR}/${THEME_NAME}"
  cp -r "${src}/." "${ICONS_DIR}/${THEME_NAME}/"
  gsettings set org.gnome.desktop.interface cursor-theme "${THEME_NAME}"
  echo "Installed and activated '${THEME_NAME}' from ${src}"
}

apply_settings() {
  backup_settings
  gsettings set org.gnome.desktop.a11y.applications screen-magnifier-enabled false 2>/dev/null || true
  gsettings set org.gnome.desktop.interface locate-pointer false 2>/dev/null || true
  gsettings set org.gnome.desktop.interface color-scheme 'prefer-dark'
  gsettings set org.gnome.desktop.interface text-scaling-factor "${TEXT_SCALING_FACTOR}"
  gsettings set org.gnome.desktop.interface cursor-size "${CURSOR_SIZE}"
  gsettings set org.gnome.settings-daemon.plugins.color night-light-enabled true
  gsettings set org.gnome.settings-daemon.plugins.color night-light-temperature "${NIGHT_LIGHT_TEMP}"
  install_tux_theme "${1:-}"
  echo "Applied low-vision GNOME settings (text=${TEXT_SCALING_FACTOR}x, cursor=${CURSOR_SIZE}px, theme=${THEME_NAME}, night-light=${NIGHT_LIGHT_TEMP}K)"
}

case "${1:-}" in
  --info)    show_info ;;
  --restore) restore_settings ;;
  -h|--help) echo "Usage: $0 [path/to/Tux-Cursor-dir] | --info | --restore" ;;
  *)         apply_settings "${1:-}" ;;
esac
