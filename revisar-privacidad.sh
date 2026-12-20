#!/usr/bin/env bash
# revisar-privacidad.sh — busca datos que NO deben publicarse, antes de subir nada.
#
#   ./revisar-privacidad.sh              revisa los archivos actuales
#   ./revisar-privacidad.sh --historial  revisa además todo el historial de git
#
# Nunca muestra el dato encontrado: solo archivo, línea y tipo. Para verlo,
# abre el archivo en esa línea.
#
# Patrones personales (tu correo, tus IPs...) van en .privado/patrones.txt, que
# está en .gitignore: así este script se puede publicar sin publicar lo que busca.
# Formato de ese archivo: una expresión regular extendida (grep -E) por línea.
set -uo pipefail
cd "$(dirname "$(readlink -f "$0")")"

# tipo|expresión  (grep -E, sin distinguir mayúsculas)
GENERICOS=(
  'token de Notion|(ntn|secret)_[A-Za-z0-9]{30,}'
  'token de GitHub|(ghp|gho|ghu|ghs)_[A-Za-z0-9]{30,}|github_pat_[A-Za-z0-9_]{30,}'
  'clave de API|(sk|pk)-[A-Za-z0-9_-]{30,}|AKIA[0-9A-Z]{16}|AIza[0-9A-Za-z_-]{35}'
  'llave privada|BEGIN [A-Z ]*PRIVATE KEY'
  # La palabra clave suelta (no dentro de otro nombre, como showPassword) con un
  # valor literal entre comillas; y la forma de shell/ini (CLAVE=valor) sin variables.
  'contraseña escrita|(^|[^A-Za-z_])(password|passwd|contraseña|psk|secret|token)["'\'']?[[:space:]]*[=:][[:space:]]*["'\''][^"'\''[:space:]$]{8,}["'\'']'
  'contraseña escrita|^[[:space:]]*(export[[:space:]]+)?[A-Za-z_]*(password|passwd|psk|secret|token)[A-Za-z_]*=[A-Za-z0-9+/_.-]{8,}([[:space:]]|$)'
  'IP de NetBird/Tailscale|(^|[^0-9.])100\.(6[4-9]|[7-9][0-9]|1[01][0-9]|12[0-7])\.[0-9]{1,3}\.[0-9]{1,3}'
  'dirección MAC|(^|[^0-9A-Fa-f:])([0-9A-F]{2}:){5}[0-9A-F]{2}([^0-9A-Fa-f:]|$)'
  'correo electrónico|[A-Za-z0-9._%+-]+@(gmail|hotmail|outlook|yahoo|live|icloud|protonmail|([a-z0-9-]+\.)+edu)\.[a-z.]+'
)
PERSONALES=()
if [[ -f .privado/patrones.txt ]]; then
    while IFS= read -r p; do
        [[ -z "$p" || "$p" == \#* ]] && continue
        PERSONALES+=("dato personal (.privado/patrones.txt)|$p")
    done < .privado/patrones.txt
else
    echo "(sin .privado/patrones.txt: solo se buscan patrones genéricos)"
fi

# Archivos que entrarían en el commit: los ya seguidos + los nuevos no ignorados.
mapfile -t ARCHIVOS < <(git ls-files -co --exclude-standard | grep -v -x -e 'revisar-privacidad.sh')

hallazgos=0
for par in "${GENERICOS[@]}" "${PERSONALES[@]}"; do
    tipo=${par%%|*}; expr=${par#*|}
    while IFS= read -r r; do
        [[ -z "$r" ]] && continue
        echo "  [$tipo] $r"; hallazgos=$((hallazgos+1))
    done < <(grep -I -n -i -E -o -e "$expr" -- "${ARCHIVOS[@]}" 2>/dev/null | cut -d: -f1,2 | sort -u)
done

if [[ "${1:-}" == --historial ]]; then
    echo "--- historial de git ---"
    for par in "${GENERICOS[@]}" "${PERSONALES[@]}"; do
        tipo=${par%%|*}; expr=${par#*|}
        n=$(git log -p --all --format='commit %h' | grep -c -i -E -e "$expr")
        [[ "$n" -gt 0 ]] && { echo "  [$tipo] $n línea(s) en commits antiguos"; hallazgos=$((hallazgos+n)); }
    done
    n=$(git log --all --format='%ae%n%ce' | grep -v -c 'users.noreply.github.com')
    [[ "$n" -gt 0 ]] && { echo "  [autor] $n commit(s) con un correo que no es el privado de GitHub"; hallazgos=$((hallazgos+n)); }
fi

if command -v gitleaks >/dev/null; then
    echo "--- gitleaks ---"
    gitleaks dir . --no-banner --redact -l warn || hallazgos=$((hallazgos+1))
    [[ "${1:-}" == --historial ]] && { gitleaks git . --no-banner --redact -l warn || hallazgos=$((hallazgos+1)); }
else
    echo "(gitleaks no está instalado: sudo pacman -S gitleaks)"
fi

if [[ $hallazgos -eq 0 ]]; then
    echo "Limpio: no se encontró nada."
    exit 0
fi
echo "Hallazgos: $hallazgos"
exit 1
