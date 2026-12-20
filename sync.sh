#!/usr/bin/env bash
# sync.sh — copia la configuración VIVA de este equipo al repositorio.
#
#   ./sync.sh             copia y revisa la privacidad (no guarda nada en git)
#   ./sync.sh "mensaje"   copia, revisa y, si la revisión sale limpia, hace commit
#
# Qué se copia lo decide SOLO lista.txt. Este script borra y vuelve a generar
# home/, así que lo que se quite de la lista también desaparece del repositorio
# (git lo mostrará como borrado).
set -euo pipefail
cd "$(dirname "$(readlink -f "$0")")"
REPO=$PWD

# Lo que nunca se copia aunque esté dentro de una carpeta permitida.
EXCLUIR=(--exclude='.git' --exclude='*.bak*' --exclude='*~' --exclude='*.swp'
         --exclude='__pycache__' --exclude='*.pyc' --exclude='.~lock.*'
         # Enlace al repositorio PRIVADO daily-tasks-app: no se publica.
         --exclude='/modules/dailytasks')

rm -rf home
mkdir -p home docs paquetes
faltan=0

while read -r origen destino _; do
    [[ -z "${origen:-}" || "$origen" == \#* ]] && continue
    destino=${destino:-home/$origen}
    if [[ "$origen" == */ ]]; then
        if [[ -d "$HOME/$origen" ]]; then
            mkdir -p "$destino"
            rsync -a --delete "${EXCLUIR[@]}" "$HOME/$origen" "$destino"
        else
            echo "AVISO: no existe la carpeta ~/$origen"; faltan=1
        fi
    else
        if [[ -f "$HOME/$origen" ]]; then
            mkdir -p "$(dirname "$destino")"
            cp -p "$HOME/$origen" "$destino"
        else
            echo "AVISO: no existe ~/$origen"; faltan=1
        fi
    fi
done < lista.txt

# --- Ocultar en la documentación las direcciones MAC (audífonos Bluetooth...) ---
# Solo en docs/: en los scripts y la configuración una MAC sería funcional.
find docs -type f -name '*.md' -exec \
    sed -E -i 's/\b([0-9A-Fa-f]{2}:){5}[0-9A-Fa-f]{2}\b/XX:XX:XX:XX:XX:XX/g' {} +

# --- Listas de paquetes (solo los instalados a propósito, no sus dependencias) ---
pacman -Qqen > paquetes/repos.txt
pacman -Qqem > paquetes/aur.txt

# --- Qué cambié en Caelestia respecto a la versión original ---
# Sale del git del clon, pero sin autores ni correos: solo fecha y asunto.
CLON="$HOME/.config/quickshell/caelestia"
if git -C "$CLON" rev-parse -q --verify HEAD >/dev/null 2>&1; then
    base=$(git -C "$CLON" rev-list --max-parents=0 HEAD | tail -1)
    {
        echo "# Cambios sobre caelestia-shell"
        echo
        echo "La carpeta \`home/.config/quickshell/caelestia/\` es **caelestia-shell"
        echo "$(git -C "$CLON" log -1 --format=%s "$base" | sed -n 's/.*caelestia-shell \([0-9.]*\).*/\1/p')** (licencia GPL-3.0, ver su \`LICENSE\`), del proyecto"
        echo "[caelestia-dots/shell](https://github.com/caelestia-dots/shell),"
        echo "con las modificaciones propias que se listan aquí (GPL-3.0, sección 5a)."
        echo
        echo "## Historial de cambios"
        echo
        git -C "$CLON" log --reverse --format='- %ad — %s' --date=short "$base"..HEAD
        echo
        echo "## Archivos modificados o añadidos"
        echo
        git -C "$CLON" diff --stat=100 "$base" -- . | sed 's/^/    /'
        if [[ -n "$(git -C "$CLON" status --porcelain)" ]]; then
            echo
            echo "_Hay además cambios sin confirmar en el clon; la copia los incluye._"
        fi
    } > docs/caelestia-shell-cambios.md
fi

# --- Anonimizar: datos personales que NO son secretos (nombre, rutas, universidad) ---
# Las reglas viven en .privado/reemplazos.tsv, que no se publica: una por línea,
# «expresión Perl<TAB>reemplazo». Solo cambia la COPIA de home/ y docs/; tus
# archivos reales quedan igual. Las rutas /home/<tu-usuario> pasan a /home/USUARIO
# y restore.sh las devuelve a tu $HOME al instalar.
if [[ -f .privado/reemplazos.tsv ]]; then
    read -r -d '' ANONIMIZAR <<'PERL' || true
BEGIN {
    open my $f, "<:encoding(UTF-8)", ".privado/reemplazos.tsv" or die "sin reglas: $!";
    while (my $l = <$f>) {
        chomp $l;
        next if $l =~ /^\s*(#|$)/;
        my ($p, $r) = split /\t/, $l, 2;
        push @R, [qr/$p/, $r];
    }
}
for my $x (@R) {
    my ($p, $r) = @$x;
    s{$p}{ my @c = map { $_ // "" } ($1, $2, $3); (my $t = $r) =~ s{\$(\d)}{$c[$1 - 1]}g; $t }ge;
}
PERL
    # Solo archivos de texto (grep -I descarta los binarios, como las imágenes)
    grep -rIlZ '' home docs | xargs -0 -r perl -CSD -i -p -e "$ANONIMIZAR"
else
    echo "(sin .privado/reemplazos.tsv: no se anonimiza nada)"
fi

echo "--- Revisión de privacidad ---"
if ! ./revisar-privacidad.sh; then
    echo
    echo "La revisión encontró algo. NO se hace commit. Revisa la lista de arriba."
    exit 1
fi

git status --short
if [[ -n "${1:-}" ]]; then
    git add -A
    git commit -m "$1"
fi
exit $faltan
