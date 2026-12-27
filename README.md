# TeX Live for Overleaf sandboxes

`ghcr.io/ambr-s/texlive` builds on Ubuntu 24.04 for Linux amd64. It verifies
the [TeX Live installer](https://tug.org/texlive/) and installs the full
scheme from CTAN without documentation or sources. Includes Geist, Noto,
minted, Biber, knitr and Pandoc. No Overleaf distribution is required to build.

In **Actions → Publish TeX Live → Run workflow**, enter `YYYY.N`, e.g. `2026.1`.
Use `2026.2` for a refresh or `2027.1` once CTAN switches to TeX Live 2027.
The year must match the current CTAN release and determines the compiler path
used by CLSI. Builds use live packages, not historical snapshots. Reusing a tag
replaces it. Pin the resulting digest if you need an exact build.

Blacksmith runs latexmk with pdfLaTeX, XeLaTeX and LuaLaTeX as `www-data`
without network access and checks Geist, minted and SyncTeX before pushing.
Publishing does not deploy the image. Use isolated, resource-limited sandboxes
for untrusted documents; the image itself is not a security boundary.
