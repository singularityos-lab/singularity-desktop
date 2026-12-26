FROM ghcr.io/containerpak/gtk:main

ARG DEBIAN_FRONTEND=noninteractive
ARG PACKAGES=https://singularityos-lab.github.io/packaging

RUN apt-get update \
    && apt-get install -y --no-install-recommends ca-certificates curl \
    && curl -fsSL "$PACKAGES/install.sh" | SINTY_ACCEPT_RC=1 sh \
    && apt-get install -y --no-install-recommends \
      dbus-user-session \
      fonts-noto-core \
      gstreamer1.0-plugins-good \
      polkitd \
      shared-mime-info \
      upower \
      xdg-desktop-portal \
      xdg-user-dirs \
      xwayland \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/* /usr/share/man/* /tmp/* /var/tmp/*

COPY cpak/singularity-cpak-session cpak/singularity-cpak-headless-session cpak/singularity-cpak-login /usr/bin/
COPY cpak/dev.sinty.leafs.desktop /usr/share/applications/dev.sinty.leafs.desktop

LABEL org.opencontainers.image.source="https://github.com/singularityos-lab/singularity-desktop"
