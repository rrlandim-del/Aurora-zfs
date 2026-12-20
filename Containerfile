# Allow build scripts to be referenced without being copied into the final image
ARG FEDORA_VERSION="45"
FROM scratch AS ctx
COPY build_files /
COPY system_files /system_files

# Base Image

FROM ghcr.io/ublue-os/aurora:stable
## Other possible base images include:
# FROM ghcr.io/ublue-os/bazzite:testing
# FROM ghcr.io/ublue-os/aurora:stable
# FROM ghcr.io/ublue-os/bluefin-nvidia-open:stable
# 
# ... and so on, here are more base images
# Universal Blue Images: https://github.com/orgs/ublue-os/packages
# Fedora base image: quay.io/fedora/fedora-bootc:44
# CentOS base images: quay.io/centos-bootc/centos-bootc:stream10

### [IM]MUTABLE /opt
## Some bootable images, like Fedora, have /opt symlinked to /var/opt, in order to
## make it mutable/writable for users. However, some packages write files to this directory,
## thus its contents might be wiped out when bootc deploys an image, making it troublesome for
## some packages. Eg, google-chrome, docker-desktop.
##
## Uncomment the following line if one desires to make /opt immutable and be able to be used



# Puxa os módulos ZFS pré-compilados pelo Universal Blue
COPY --from=ghcr.io/ublue-os/akmods:coreos-stable-${FEDORA_VERSION}-x86_64 / /tmp/akmods
COPY --from=ghcr.io/ublue-os/akmods-zfs:coreos-stable-${FEDORA_VERSION}-x86_64 / /tmp/akmods-zfs

# Instala os módulos do kernel e utilitários zfs (zpool, zfs, etc.)
RUN dnf5 -y install \
    /tmp/akmods-zfs-rpms/kmods/kmod-zfs-*.rpm \
    /tmp/akmods-zfs-rpms/ucore/ublue-os-ucore-addons*.rpm \
    zfs && \
    depmod -a $(rpm -q --qf '%{VERSION}-%{RELEASE}.%{ARCH}\n' kernel) && \
    rm -rf /tmp/akmods-zfs-rpms




## by the package manager.

# RUN rm /opt && mkdir /opt

### MODIFICATIONS
## make modifications desired in your image and install packages by modifying the build.sh script
## the following RUN directive does all the things required to run "build.sh" as recommended.

RUN --mount=type=bind,from=ctx,source=/,target=/ctx \
    --mount=type=cache,dst=/var/cache \
    --mount=type=cache,dst=/var/log \
    --mount=type=tmpfs,dst=/tmp \
    /ctx/build.sh

### LINTING
## Verify final image and contents are correct.
RUN bootc container lint
