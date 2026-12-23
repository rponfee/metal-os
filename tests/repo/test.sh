#!/usr/bin/env bash
# Prueba las herramientas del repo sobre copias descartables: rompe algo a propósito
# y comprueba que tools/check.sh y tools/build-web.sh lo detecten.
set -uo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/../../tools/lib/marca.sh"
cargar_marca || exit 1

banco=$(mktemp -d)
trap 'rm -rf "$banco"' EXIT
total=0 fallas=0

copia() {
	c="$banco/$total"
	mkdir "$c"
	(cd "$RAIZ" && git ls-files -co --exclude-standard -z | grep -zv '/cuadros/' | tar -c --null -T - --ignore-failed-read) | tar -x -C "$c"
	git -C "$c" init -q
}

# caso <pasa|falla> <texto que tiene que aparecer> <descripción> <comando>
# El comando corre adentro de la copia, después de romperla con preparar()
caso() {
	local espera=$1 texto=$2 que=$3 salida estado
	shift 3
	total=$((total + 1))
	copia
	(cd "$c" && preparar) || { echo "  MAL    $que: no se pudo preparar"; fallas=$((fallas + 1)); return; }
	salida=$(cd "$c" && "$@" 2>&1)
	estado=$?
	if { [[ $espera == pasa ]] && ((estado == 0)); } || { [[ $espera == falla ]] && ((estado != 0)); }; then
		if grep -qF -- "$texto" <<<"$salida"; then
			echo "  bien   $que"
			return
		fi
	fi
	echo "  MAL    $que (esperaba: $espera, salió: $estado)"
	printf '%s\n' "$salida" | sed 's/^/         | /' | tail -n 15
	fallas=$((fallas + 1))
}

pkgbuild() {
	mkdir -p packages/prueba
	cat >packages/prueba/PKGBUILD <<-'FIN'
		# Maintainer: Prueba <prueba@example.com>
		pkgname=prueba
		pkgver=1.0
		pkgrel=1
		pkgdesc="Ejemplo para probar la herramienta"
		arch=('any')
		url="https://example.com"
		license=('GPL-3.0-or-later')
		package() {
		  install -d "$pkgdir/usr/share/prueba"
		}
	FIN
}

echo "tools/check.sh"
preparar() { :; }
caso pasa "todo bien" "el repo como está pasa" tools/check.sh
preparar() { pkgbuild; }
caso pasa "bien   packages/prueba/PKGBUILD" "un PKGBUILD correcto pasa" tools/check.sh
preparar() { pkgbuild && sed -i '/^license/d' packages/prueba/PKGBUILD; }
caso falla "MAL    packages/prueba/PKGBUILD" "un PKGBUILD sin licencia falla" tools/check.sh
preparar() { mkdir -p packages/prueba && printf 'pkgname=(\npkgver=1\n' >packages/prueba/PKGBUILD; }
caso falla "MAL    packages/prueba/PKGBUILD" "un PKGBUILD mal escrito falla" tools/check.sh
# shellcheck disable=SC2016
preparar() { printf '#!/bin/bash\nrm $1\n' >tools/roto.sh; }
caso falla "MAL    tools/roto.sh" "un script con errores falla" tools/check.sh
# shellcheck disable=SC2016
preparar() { printf '#!/usr/bin/env bash\nrm $1\n' >"tools/sin extension"; }
caso falla "MAL    tools/sin extension" "también si no termina en .sh y tiene espacios" tools/check.sh
preparar() { echo "Bienvenido a $NAME" >docs/nota.md; }
caso falla "docs/nota.md:1" "el nombre escrito a mano falla" tools/check.sh
preparar() { echo "Abrí ${NAME_SHORT} Hub" >packages/texto.qml; }
caso falla "packages/texto.qml:1" "el nombre corto escrito a mano falla" tools/check.sh
preparar() { echo "la carpeta /etc/$ID" >docs/nota.md; }
caso pasa "todo bien" "el prefijo técnico en minúscula se permite" tools/check.sh
# shellcheck disable=SC2016
preparar() { echo 'NAME="$(touch colado)"' >>brand.env; }
caso falla "MAL    brand.env" "un comando en brand.env falla" tools/check.sh
if [[ -e $c/colado ]]; then
	echo "  MAL    el comando de brand.env se ejecutó"
	fallas=$((fallas + 1))
fi
preparar() { sed -i '/^VERSION=/d' brand.env; }
caso falla "falta VERSION" "una clave que falta falla" tools/check.sh

echo "tools/build-web.sh"
preparar() { :; }
caso pasa "Web lista" "arma la web" tools/build-web.sh
preparar() { echo '<p>@CLAVE_QUE_NO_EXISTE@</p>' >>web/index.html; }
caso falla "@CLAVE_QUE_NO_EXISTE@" "una clave desconocida falla" tools/build-web.sh

echo "Cambiar el nombre en un solo archivo"
# partido en dos para que este archivo no tenga el nombre nuevo escrito
nuevo="Óxi""do"
renombrada() {
	tools/check.sh && tools/build-web.sh || return 1
	if grep -rnIF -e "$NAME" -e "$NAME_SHORT" --exclude-dir=.git .; then
		echo "quedó el nombre viejo"
		return 1
	fi
	grep -qF "<title>$nuevo &amp; Cía | 2:" out/web/index.html && echo "nombre nuevo en la web"
}
preparar() { sed -i -e "s/^NAME=.*/NAME=\"$nuevo \\& Cía | 2\"/" -e "s/^NAME_SHORT=.*/NAME_SHORT=\"$nuevo\"/" brand.env; }
caso pasa "nombre nuevo en la web" "no queda ningún rastro del anterior" renombrada

echo
if ((fallas)); then
	echo "Resultado: MAL, $fallas de $total"
	exit 1
fi
echo "Resultado: las $total pruebas bien"
