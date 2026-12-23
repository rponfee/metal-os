# shellcheck shell=bash
# Lee brand.env. Se usa con: source tools/lib/marca.sh; cargar_marca

RAIZ=$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)

# Muestra las líneas de brand.env que no son CLAVE="valor".
# Se revisa antes de cargarlo: así un comando adentro nunca llega a ejecutarse.
marca_invalida() {
	grep -nvE '^(#.*|[[:space:]]*|[A-Z][A-Z0-9_]*="[^"$`\\]*")$' "$RAIZ/brand.env"
}

claves_de_marca() {
	grep -oE '^[A-Z][A-Z0-9_]*' "$RAIZ/brand.env"
}

cargar_marca() {
	local malas
	if malas=$(marca_invalida); then
		printf 'brand.env tiene líneas que no son CLAVE="valor":\n%s\n' "$malas" >&2
		return 1
	fi
	# shellcheck source=../../brand.env
	source "$RAIZ/brand.env"
	local clave
	for clave in NAME NAME_SHORT ID VERSION HOME_URL ARCH_DATE LOGO; do
		if [[ -z ${!clave:-} ]]; then
			echo "brand.env: falta $clave" >&2
			return 1
		fi
	done
}
