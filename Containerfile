FROM ubuntu:24.04

ENV LANG=C.UTF-8
RUN apt-get update && DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
    ca-certificates curl gnupg perl libwww-perl liblwp-protocol-https-perl xz-utils \
    fontconfig fonts-dejavu fonts-liberation fonts-noto-core fonts-noto-cjk fonts-noto-color-emoji \
    ghostscript poppler-utils imagemagick inkscape make zip unzip time \
    python3 python3-pygments r-base-core r-cran-knitr pandoc default-jre-headless \
    && rm -rf /var/lib/apt/lists/*

ARG YEAR=2026
ENV PATH=/usr/local/texlive/${YEAR}/bin/x86_64-linux:${PATH} \
    TEXMFVAR=/tmp/texmf-var XDG_CACHE_HOME=/tmp/cache
RUN set -eu; \
    repo=https://mirrors.mit.edu/CTAN/systems/texlive/tlnet; \
    work=$(mktemp -d); cd "$work"; \
    curl -fsSL --retry 4 https://tug.org/texlive/files/texlive.asc -o texlive.asc; \
    gpg --batch --homedir "$work" --import texlive.asc; \
    gpg --homedir "$work" --export C78B82D8C79512F79CC0D7C80D5E5D9106BAB6BC > signing.gpg; \
    for file in install-tl-unx.tar.gz install-tl-unx.tar.gz.sha512 install-tl-unx.tar.gz.sha512.asc; do \
        curl -fsSL --retry 4 "$repo/$file" -o "$file"; \
    done; \
    gpgv --keyring "$work/signing.gpg" install-tl-unx.tar.gz.sha512.asc install-tl-unx.tar.gz.sha512; \
    sha512sum -c install-tl-unx.tar.gz.sha512; \
    tar -xzf install-tl-unx.tar.gz; \
    ./install-tl-*/install-tl --repository "$repo" --scheme scheme-full --no-interaction \
        --no-doc-install --no-src-install --no-continue --verify-downloads; \
    test -x "/usr/local/texlive/$YEAR/bin/x86_64-linux/latexmk"; \
    cd /; rm -rf "$work"

RUN printf '<fontconfig><dir>/usr/local/texlive/%s/texmf-dist/fonts/opentype</dir><dir>/usr/local/texlive/%s/texmf-dist/fonts/truetype</dir></fontconfig>\n' "$YEAR" "$YEAR" > /etc/fonts/conf.d/09-texlive.conf \
    && fc-cache -f && rm -rf /tmp/cache \
    && install -d -o www-data -g www-data "$TEXMFVAR"

ENV TEXMFCACHE=${TEXMFVAR}
USER www-data
RUN luaotfload-tool --update && test -d "$TEXMFCACHE/luatex-cache"

ARG VERSION=2026.1
LABEL org.opencontainers.image.source="https://github.com/ambr-s/texlive" \
      org.opencontainers.image.version="${VERSION}"
