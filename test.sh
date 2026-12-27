#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
image=${1:-ghcr.io/ambr-s/texlive:2026.1}
runtime=${2:-podman}
security=(--security-opt no-new-privileges)
if [[ $runtime == podman && -f ../podman-compat/compile-seccomp.json ]]; then
  security+=(--security-opt "seccomp=$PWD/../podman-compat/compile-seccomp.json")
fi
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
cp smoke.tex "$work"
chown 33:33 "$work"
compile() {
  "$runtime" run --rm --pull never --network none --user www-data --cap-drop ALL \
    "${security[@]}" \
    -v "$work:/compile" -w /compile "$image" "$@"
}
compile bash -ec 'biber --version; chktex --version; Rscript -e "library(knitr)"'
for engine in pdf xelatex lualatex; do
  compile latexmk "-$engine" -cd -auxdir=/compile -outdir=/compile -synctex=1 \
    -halt-on-error -interaction=nonstopmode -jobname="$engine" /compile/smoke.tex
  test -s "$work/$engine.synctex.gz"
  pdffonts "$work/$engine.pdf" | tee "$work/$engine.fonts"
  grep -qi geist "$work/$engine.fonts"
done
