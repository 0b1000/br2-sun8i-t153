# Buildroot build environment for Allwinner T153 (ATK-DLT153S).
#
# Local usage (from repo root, reproducible tarball + patches mode):
#   docker build --build-arg UID="$(id -u)" --build-arg GID="$(id -g)" -t buildroot-sun8i-t153 .
#   mkdir -p output dl
#   docker run --rm \
#     -v "$PWD:/work/br2-ext:ro" \
#     -v "$PWD/../buildroot-2026.08:/work/buildroot:ro" \
#     -v "$PWD/output:/work/out" \
#     -v "$PWD/dl:/work/dl" \
#     buildroot-sun8i-t153 bash -lc \
#       'make -C /work/buildroot O=/work/out BR2_EXTERNAL=/work/br2-ext BR2_DL_DIR=/work/dl alientek_atk_dlt153s_defconfig && \
#        make -C /work/buildroot O=/work/out BR2_EXTERNAL=/work/br2-ext BR2_DL_DIR=/work/dl BR2_JLEVEL=$(nproc)'

FROM ubuntu:22.04

ENV DEBIAN_FRONTEND=noninteractive \
    LANG=C.UTF-8 \
    LC_ALL=C.UTF-8 \
    PATH=/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin

RUN apt-get update && apt-get install -y --no-install-recommends \
      bc \
      bison \
      build-essential \
      bzip2 \
      ca-certificates \
      cpio \
      curl \
      device-tree-compiler \
      file \
      findutils \
      flex \
      gawk \
      git \
      gzip \
      libelf-dev \
      libfdt-dev \
      libgnutls28-dev \
      libncurses-dev \
      libssl-dev \
      libusb-1.0-0-dev \
      locales \
      lzop \
      make \
      patch \
      perl \
      pkg-config \
      python3 \
      python3-dev \
      python3-pyelftools \
      python3-setuptools \
      rsync \
      sed \
      swig \
      tar \
      u-boot-tools \
      unzip \
      uuid-dev \
      wget \
      xz-utils \
      zstd \
    && locale-gen C.UTF-8 \
    && rm -rf /var/lib/apt/lists/*

ARG UID=1000
ARG GID=1000

RUN groupadd -o -g "${GID}" builder \
    && useradd -o -m -u "${UID}" -g "${GID}" -s /bin/bash builder \
    && mkdir -p /work/out /work/dl \
    && chown -R "${UID}:${GID}" /work

USER builder
WORKDIR /work
