FROM debian:trixie-20261123

ENV PROXMOX_ISO="proxmox-ve_9.3-1.iso"
ENV PROXMOX_ISO_URL="http://download.proxmox.com/iso/"
ENV PROXMOX_ISO_SHA256="cc4fc97b9ac3a5712ad5b665195753571923a18e11f5c2ebb113fdc29a50bd36"

RUN apt-get update -y && \
    apt-get install --no-install-recommends -y curl patch squashfs-tools xorriso && \
    apt-get install --no-install-recommends -y --download-only cryptsetup cryptsetup-initramfs keyutils dropbear-initramfs openvswitch-switch uuid-runtime

RUN curl -L -O --output-dir /tmp/ ${PROXMOX_ISO_URL}${PROXMOX_ISO}

RUN if [ "$(sha256sum /tmp/${PROXMOX_ISO} | awk '{print $1}')" != "${PROXMOX_ISO_SHA256}" ]; then \
        rm -rf /tmp/${PROXMOX_ISO}; \
        echo "PROXMOX ISO sha256 checksum validation failed!" >&2; \
        exit 1; \
    fi

COPY rebuild_iso.sh /sbin/rebuild_iso.sh
COPY patches/ root/patches/
