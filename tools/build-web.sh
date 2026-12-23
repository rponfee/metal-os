#!/usr/bin/env bash
# Arma la web: copia web/ y reemplaza @CLAVE@ por los valores de brand.env.
# Uso: tools/build-web.sh   (el resultado queda en out/web/)
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/lib/marca.sh"
cargar_marca

destino="$RAIZ/out/web"
rm -rf "$destino"
mkdir -p "$destino"
cp -R "$RAIZ/web/." "$destino/"

reglas=$(mktemp)
trap 'rm -f "$reglas"' EXIT
while read -r clave; do
	# primero HTML (& < >) y después lo que sed toma como especial
	valor=$(sed -e 's/&/\&amp;/g' -e 's/</\&lt;/g' -e 's/>/\&gt;/g' <<<"${!clave}" | sed -e 's/[&|]/\\&/g')
	printf 's|@%s@|%s|g\n' "$clave" "$valor" >>"$reglas"
done < <(claves_de_marca)

find "$destino" -type f -name '*.html' -exec sed -i -f "$reglas" {} +

if sobras=$(grep -rnoE --include='*.html' '@[A-Z][A-Z0-9_]*@' "$destino"); then
	printf 'La web usa claves que no están en brand.env:\n%s\n' "$sobras" >&2
	exit 1
fi
echo "Web lista en ${destino#"$RAIZ"/}/"
