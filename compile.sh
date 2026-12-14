#!/usr/bin/env bash
set -euo pipefail
mkdir -p aurpkgs
sudo podman run --rm -i --userns=keep-id:uid=1000,gid=1000 --user root \
    -v "$PWD/aurpkgs:/aurpkgs:Z" \
    -v "$PWD/pkglist.aur.txt:/tmp/pkglist.aur.txt:ro,Z" \
    -v "$PWD/pkgbuilds:/tmp/pkgbuilds:ro,Z" \
    ghcr.io/archlinux/archlinux:base-devel bash -se <<'ROOT'
set -euo pipefail
printf '\n[multilib]\nInclude = /etc/pacman.d/mirrorlist\n' >> /etc/pacman.conf
pacman -Syu --noconfirm git
pacman-key --init

useradd -m -u 1000 builder
echo 'builder ALL=(ALL) NOPASSWD: ALL' > /etc/sudoers.d/builder
chmod 0440 /etc/sudoers.d/builder

cp -R /tmp/pkgbuilds /home/builder/pkgbuilds
chown -R builder:builder /home/builder/pkgbuilds
printf '\n[aur]\nSigLevel = Optional TrustAll\nServer = file:///aurpkgs\n' >> /etc/pacman.conf

sudo -u builder bash -se <<'BUILDER'
set -euo pipefail
cd /home/builder

repo-add /aurpkgs/aur.db.tar.gz
sudo pacman -Sy --noconfirm

git clone https://aur.archlinux.org/aurutils.git
(cd aurutils && makepkg -si --noconfirm)

export AUR_PAGER=ls
xargs -r aur sync --noconfirm < /tmp/pkglist.aur.txt

shopt -s nullglob
for package in /home/builder/pkgbuilds/*; do
    cd -- "$package"
    aur build --syncdeps --noconfirm
done
BUILDER
ROOT
