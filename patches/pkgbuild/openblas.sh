#!/bin/sh
# La recette d'Arch fixe la cible processeur à « CORE2 », un Intel : sur IBM Z,
# le CMake d'OpenBLAS ne connaît pas ce nom pour l'architecture zarch, et la
# configuration s'arrête avant de compiler.
#
# « ZARCH_GENERIC » est la cible de base de la famille. DYNAMIC_ARCH, que la
# recette garde, ajoute à côté d'elle les noyaux z13 et z14 et choisit à
# l'exécution celui que le processeur supporte : la bibliothèque reste
# portable d'une machine Z à l'autre, comme CORE2 l'est sur x86_64.
#
# Les deux constructions de la recette — entiers 32 bits, puis 64 bits — sont
# visées : chacune porte sa propre ligne -DTARGET.
python3 - <<'ZZPY'
import io, sys
s = io.open("PKGBUILD", encoding="utf-8").read()
vieux, neuf = "-DTARGET=CORE2", "-DTARGET=ZARCH_GENERIC"
n = s.count(vieux)
if n != 2:
    sys.exit(f"openblas: {n} occurrence(s) de {vieux}, 2 attendues")
s = s.replace(vieux, neuf)
io.open("PKGBUILD", "w", encoding="utf-8").write(s)
ZZPY

grep -q -- "-DTARGET=CORE2" PKGBUILD && {
    echo "openblas: une cible CORE2 subsiste" >&2; exit 1; }
[ "$(grep -c -- '-DTARGET=ZARCH_GENERIC' PKGBUILD)" = 2 ] || {
    echo "openblas: la cible ZARCH_GENERIC n est pas posee deux fois" >&2; exit 1; }
echo "openblas: cible ZARCH_GENERIC, noyaux z13/z14 choisis a l execution"
