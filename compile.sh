#!/usr/bin/env bash
set -euo pipefail
mkdir -p aurpkgs
sudo podman run --rm -i \
    -v "$PWD/aurpkgs:/aurpkgs:Z" \
    -v "$PWD/pkglist.aur.txt:/pkglist.aur.txt:ro,Z" \
    -v "$PWD/pkgbuilds:/pkgbuilds:ro,Z" \
    ghcr.io/archlinux/archlinux:base-devel bash -se <<'ROOT'
set -euo pipefail
printf '\n[multilib]\nInclude = /etc/pacman.d/mirrorlist\n' >> /etc/pacman.conf
pacman -Syu --noconfirm git
pacman-key --init

useradd -m -u 1000 builder
echo 'builder ALL=(ALL) NOPASSWD: ALL' > /etc/sudoers.d/builder
chmod 0440 /etc/sudoers.d/builder

chown -R builder:builder /aurpkgs
printf '\n[aur]\nSigLevel = Optional TrustAll\nServer = file:///aurpkgs\n' >> /etc/pacman.conf

sudo -u builder bash -se <<'BUILDER'
set -euo pipefail
cd /home/builder

repo-add /aurpkgs/aur.db.tar.gz
sudo pacman -Sy --noconfirm

git clone https://aur.archlinux.org/aurutils.git
(cd aurutils && makepkg -si --noconfirm)

export AUR_PAGER=ls
xargs -r aur sync --noconfirm < /pkglist.aur.txt

shopt -s nullglob
for package in /pkgbuilds/*; do
    cd -- "$package"
    aur build --syncdeps --noconfirm
done
BUILDER
ROOT
