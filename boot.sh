qemu-system-x86_64 \
    -enable-kvm \
    -machine q35,smm=on,kernel-irqchip=split \
    -drive if=pflash,format=raw,unit=0,readonly=on,file=/usr/share/edk2/x64/OVMF_CODE.4m.fd \
    -drive if=pflash,format=raw,unit=1,file=OVMF_VARS.fd \
    -cpu host \
    -smp 4 \
    -m 8192 \
    -drive file=image.raw,format=raw,if=virtio \
    -device virtio-vga-gl \
    -display sdl,gl=on \
    -device virtio-net-pci,netdev=net0 \
    -netdev user,id=net0,hostfwd=tcp:127.0.0.1:2222-:22 \
    -device qemu-xhci \
    -device usb-tablet \
    -boot menu=on
    # -chardev socket,id=chrtpm,path="$PWD/tpm/swtpm.sock" \
    # -tpmdev emulator,id=tpm0,chardev=chrtpm \
    # -device tpm-tis,tpmdev=tpm0 \
    # -device intel-iommu,intremap=on \
