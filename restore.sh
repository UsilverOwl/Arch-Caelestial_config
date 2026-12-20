#!/usr/bin/env bash
# restore.sh — devuelve al sistema la configuración guardada en este repositorio.
#
#   ./restore.sh --prueba   enseña qué archivos cambiaría, sin tocar nada
#   ./restore.sh            los copia (antes guarda una copia de lo que había)
#
# Nunca borra archivos tuyos: solo escribe los que están en lista.txt. Antes de
# escribir, guarda todo lo que iba a pisar en ~/dotfiles-respaldo-FECHA.tar.gz.
#
# En el repositorio las rutas personales aparecen como /home/USUARIO. Este script
# las cambia por tu carpeta personal ($HOME) en una copia intermedia antes de
# instalarlas, así que sirve para cualquier nombre de usuario.
set -euo pipefail
cd "$(dirname "$(readlink -f "$0")")"
prueba=0; [[ "${1:-}" == --prueba ]] && prueba=1

pares=()
while read -r origen destino _; do
    [[ -z "${origen:-}" || "$origen" == \#* ]] && continue
    destino=${destino:-home/$origen}
    [[ -e "$destino" ]] || { echo "AVISO: el repositorio no tiene $destino"; continue; }
    pares+=("$destino|$origen")
done < lista.txt

# --- Copia intermedia con /home/USUARIO cambiado por tu $HOME ---
intermedia=$(mktemp -d)
trap 'rm -rf "$intermedia"' EXIT
for p in "${pares[@]}"; do
    repo=${p%%|*}; rel=${p#*|}
    mkdir -p "$(dirname "$intermedia/$rel")"
    rsync -a "$repo" "$intermedia/$rel"
done
grep -rIlZ '/home/USUARIO' "$intermedia" |
    xargs -0 -r sed -i "s|/home/USUARIO|${HOME//|/\\|}|g"

if [[ $prueba -eq 1 ]]; then
    for p in "${pares[@]}"; do
        rel=${p#*|}
        if [[ -d "$intermedia/$rel" ]]; then
            rsync -a -n -i --checksum "$intermedia/$rel" "$HOME/$rel" |
                awk -v r="$rel" '/^>f/ { sub(/^[^ ]+ /, ""); print "  cambiaría: ~/" r $0 }'
        elif ! cmp -s "$intermedia/$rel" "$HOME/$rel"; then
            echo "  cambiaría: ~/$rel"
        fi
    done
    echo "(prueba: no se ha tocado nada)"
    exit 0
fi

respaldo="$HOME/dotfiles-respaldo-$(date +%Y%m%d-%H%M%S).tar.gz"
existentes=()
for p in "${pares[@]}"; do
    rel=${p#*|}; [[ -e "$HOME/$rel" ]] && existentes+=("$rel")
done
if [[ ${#existentes[@]} -gt 0 ]]; then
    tar -czf "$respaldo" -C "$HOME" --exclude='.git' "${existentes[@]}"
    echo "Copia de lo que había: $respaldo"
fi

for p in "${pares[@]}"; do
    rel=${p#*|}
    mkdir -p "$(dirname "$HOME/$rel")"
    rsync -a "$intermedia/$rel" "$HOME/$rel"
    echo "restaurado: ~/$rel"
done

cat <<'FIN'

Hecho. Para que todo tome efecto:
  hyprctl reload                 (Hyprland)
  reiniciar-shell                (Caelestia)
  systemctl --user daemon-reload
  systemctl --user enable --now pantalla-vigia.timer
  systemctl --user restart wireplumber

Lo que este repositorio NO trae (ver «Equipo nuevo» en el README): fondos de
pantalla y vídeos, contraseñas y tokens, el panel de hábitos (repositorio
privado), y los cambios de sistema en /etc (kernel, arranque, sudo).
FIN
