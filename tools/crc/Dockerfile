# ---------- Build stage: compile MEME Suite (fimo, fasta-get-markov) ---------
FROM debian:bookworm-slim AS builder

ARG DEBIAN_FRONTEND=noninteractive
ARG MEME_VERSION=5.5.9
# SHA-256 of meme-5.5.9.tar.gz from meme-suite.org; change it with MEME_VERSION.
ARG MEME_SHA256=0406fb7b1dc27f6aab3d6d3a29ecdf617bbdd946690cfa97ca2129bc210bfd12

RUN apt-get update && \
    apt-get install -y --no-install-recommends \
        gcc \
        g++ \
        make \
        perl \
        python3 \
        zlib1g-dev \
        libxml2-dev \
        libxslt1-dev \
        wget \
        ca-certificates && \
    rm -rf /var/lib/apt/lists/*

# The archive is checked before it is unpacked: a wrong checksum stops the build.
# MEME's licence notice (COPYING) is kept from the checked archive.
RUN wget -q https://meme-suite.org/meme/meme-software/${MEME_VERSION}/meme-${MEME_VERSION}.tar.gz && \
    echo "${MEME_SHA256}  meme-${MEME_VERSION}.tar.gz" | sha256sum -c - && \
    tar xzf meme-${MEME_VERSION}.tar.gz && \
    install -D -m 0644 meme-${MEME_VERSION}/COPYING /licenses/MEME-COPYING && \
    cd meme-${MEME_VERSION} && \
    ./configure --prefix=/opt/meme \
        --enable-build-libxml2 \
        --enable-build-libxslt && \
    make -j$(nproc) && \
    make install && \
    rm -rf /meme-${MEME_VERSION} /meme-${MEME_VERSION}.tar.gz

# ---------- Runtime stage ----------------------------------------------------
# CRC pins networkx<=2.3 in its setup.py; networkx 2.3 runs on Python <= 3.8
# and needs decorator 4.x and numpy < 1.24 (it uses np.int), so the runtime is
# Python 3.8 (no code patches needed).
FROM python:3.8-slim-bookworm

ARG CRC_VERSION=2.0.0a1
ARG CRC_REPO=https://github.com/linlabcode/CRC.git
ARG CRC_REF=713d5090f4c1d1e0d0b407b28069f81142c5900a
ARG MEME_VERSION=5.5.9

LABEL org.opencontainers.image.title="crc" \
      org.opencontainers.image.description="CRC – core regulatory circuitry mapping from super-enhancers" \
      org.opencontainers.image.version="${CRC_VERSION}" \
      org.opencontainers.image.source="https://github.com/khan-lab/biocontainers" \
      org.opencontainers.image.licenses="MIT AND LicenseRef-MEME"

ARG DEBIAN_FRONTEND=noninteractive

RUN apt-get update && \
    apt-get install -y --no-install-recommends \
        git \
        perl \
        zlib1g \
        libxml2 \
        libxslt1.1 \
        procps \
        ca-certificates && \
    rm -rf /var/lib/apt/lists/*

COPY --from=builder /opt/meme /opt/meme

# Licence notices: CRC (MIT) and MEME Suite (non-commercial use; see README.md)
COPY licenses/CRC-LICENSE /usr/local/share/licenses/crc/CRC-LICENSE
COPY --from=builder /licenses/MEME-COPYING /usr/local/share/licenses/crc/MEME-COPYING

ENV PATH="/opt/meme/bin:/opt/meme/libexec/meme-${MEME_VERSION}:${PATH}"

# ---- Python dependencies + CRC (pinned commit) ------------------------------
RUN pip install --no-cache-dir \
        numpy==1.23.5 \
        networkx==2.3 \
        decorator==4.4.2 \
        "git+${CRC_REPO}@${CRC_REF}"

COPY bin/run_crc.sh /usr/local/bin/run_crc.sh
RUN chmod +x /usr/local/bin/run_crc.sh

RUN groupadd -r biouser && useradd -r -u 1001 -g biouser -m -s /bin/bash biouser
RUN mkdir -p /data /out && chown -R biouser:biouser /data /out
USER biouser

WORKDIR /data

CMD ["crc", "--help"]
