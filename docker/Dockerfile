FROM ubuntu:18.04
ENV DEBIAN_FRONTEND=noninteractive LC_ALL=C.UTF-8 LANG=C.UTF-8

RUN apt-get update && apt-get install -y --no-install-recommends \
    git gnupg flex bison gperf build-essential zip curl unzip zlib1g-dev \
    gcc-multilib g++-multilib libc6-dev-i386 lib32ncurses5-dev lib32z1-dev \
    x11proto-core-dev libx11-dev libgl1-mesa-dev libxml2-utils xsltproc \
    fontconfig openjdk-8-jdk python python3 bc rsync libssl-dev ccache \
    liblz4-tool cpio file vim-common sudo ca-certificates \
 && rm -rf /var/lib/apt/lists/*

RUN curl -fsSL https://storage.googleapis.com/git-repo-downloads/repo \
      -o /usr/local/bin/repo && chmod +x /usr/local/bin/repo

ARG UID=1000
ARG GID=1000
RUN groupadd -g $GID builder && useradd -m -u $UID -g $GID builder \
 && echo 'builder ALL=(ALL) NOPASSWD:ALL' > /etc/sudoers.d/builder
USER builder
WORKDIR /src
RUN git config --global user.name "builder" \
 && git config --global user.email "builder@localhost" \
 && git config --global color.ui false
ENV USE_CCACHE=1 CCACHE_DIR=/ccache ALLOW_MISSING_DEPENDENCIES=true
