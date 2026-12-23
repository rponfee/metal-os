#!/usr/bin/env bash
# Revisa scripts, PKGBUILD, brand.env y el nombre. Devuelve 1 si algo está mal.
set -uo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/lib/marca.sh"
cd "$RAIZ" || exit 1

fallas=0
bien() { printf '  bien   %s\n' "$*"; }
mal() {
	printf '  MAL    %s\n' "$*"
	fallas=$((fallas + 1))
}

for programa in git shellcheck namcap; do
	command -v "$programa" >/dev/null || {
		echo "Falta instalar $programa: no se puede revisar." >&2
		exit 1
	}
done

# Todo lo que está en git o se va a agregar. Lo ignorado no se mira.
archivos=()
while IFS= read -r -d '' f; do
	[[ -f $f ]] && archivos+=("$f")
done < <(git ls-files -co --exclude-standard -z)
if ((${#archivos[@]} == 0)); then
	echo "git no devolvió ningún archivo: no hay nada revisado." >&2
	exit 1
fi

echo "brand.env"
if cargar_marca; then bien "formato y claves"; else mal "brand.env"; fi

echo "Scripts (shellcheck)"
scripts=() paquetes=()
es_script='^#!.*[/ ](ba)?sh( |$)'
for f in "${archivos[@]}"; do
	primera=''
	IFS= read -r -n 64 primera <"$f"
	if [[ ${f##*/} == PKGBUILD ]]; then
		paquetes+=("$f")
	elif [[ $f == *.sh || $primera =~ $es_script ]]; then
		scripts+=("$f")
	fi
done
for f in "${scripts[@]}"; do
	if shellcheck -x -P SCRIPTDIR -- "$f"; then bien "$f"; else mal "$f"; fi
done
((${#scripts[@]})) || echo "  no hay ninguno todavía"

echo "Paquetes (namcap)"
for f in "${paquetes[@]}"; do
	# namcap devuelve 0 aunque encuentre errores: hay que leer lo que dice
	salida=$(namcap "$f" 2>&1)
	estado=$?
	[[ -n $salida ]] && printf '%s\n' "$salida"
	if ((estado)) || grep -qE '(^Error:|^Traceback|\) E: )' <<<"$salida"; then mal "$f"; else bien "$f"; fi
done
((${#paquetes[@]})) || echo "  no hay ninguno todavía"

echo "El nombre, solo en brand.env"
if [[ -n ${NAME:-} && -n ${NAME_SHORT:-} ]]; then
	# Mayúsculas y minúsculas cuentan: el prefijo técnico va en minúscula y está permitido
	repetidos=$(
		for f in "${archivos[@]}"; do
			[[ $f == brand.env ]] && continue
			grep -HnIF -e "$NAME" -e "$NAME_SHORT" -- "$f" | cut -c1-160
			[[ $f == *"$NAME_SHORT"* ]] && echo "$f: está en el nombre del archivo"
		done
	)
	if [[ -n $repetidos ]]; then
		printf '%s\n' "$repetidos"
		mal "hay $(wc -l <<<"$repetidos") lugares con el nombre escrito a mano"
	else
		bien "${#archivos[@]} archivos revisados"
	fi
else
	mal "no se pudo leer el nombre"
fi

echo
if ((fallas)); then
	echo "Resultado: MAL, $fallas para arreglar"
	exit 1
fi
echo "Resultado: todo bien"
