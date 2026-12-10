function vm --description "Run a QEMU VM quickly"
    argparse 'i/iso=' 'm/mem=' 's/size=' 'd/disk=' 'c/cpus=' 'p/port=' 'b/bios=' u/uefi h/help -- $argv
    or return 1

    if set -q _flag_help
        echo "usage: vm -d disk.qcow2 [-i file.iso] [-m 4G] [-s 20G] [-c 4] [-p 2222] [-u | -b firmware.fd]"
        echo "  -d  disk image (required)"
        echo "  -i  ISO to boot from (omit to boot from the disk)"
        echo "  -m  RAM (default 4G)"
        echo "  -s  disk size if it needs to be created (default 20G)"
        echo "  -c  CPU cores (default 4)"
        echo "  -p  host port forwarded to guest SSH (22)"
        echo "  -u  boot with UEFI (auto-detects OVMF, keeps NVRAM next to the disk)"
        echo "  -b  boot with a specific firmware file (BIOS or OVMF)"
        return 0
    end

    if not set -q _flag_disk
        echo "vm: pass a disk with -d (see vm --help)"
        return 1
    end

    set -q _flag_mem;   or set _flag_mem 4G
    set -q _flag_size;  or set _flag_size 20G
    set -q _flag_cpus;  or set _flag_cpus 4

    if not test -e $_flag_disk
        echo "Creating $_flag_disk ($_flag_size)..."
        qemu-img create -f qcow2 $_flag_disk $_flag_size; or return 1
    end

    set -l net user,model=virtio-net-pci
    if set -q _flag_port
        set net $net,hostfwd=tcp::$_flag_port-:22
    end

    set -l args -enable-kvm -cpu host -smp $_flag_cpus -m $_flag_mem \
        -drive file=$_flag_disk,if=virtio \
        -nic $net -vga virtio -display gtk \
        -audiodev pa,id=snd0 \
        -device intel-hda -device hda-duplex,audiodev=snd0

    if set -q _flag_uefi
        # pflash: code (read-only) + vars (writable copy, per VM)
        set -l code (path filter /usr/share/edk2/x64/OVMF_CODE.4m.fd /usr/share/edk2/x64/OVMF_CODE.fd)[1]
        set -l vars_tpl (path filter /usr/share/edk2/x64/OVMF_VARS.4m.fd /usr/share/edk2/x64/OVMF_VARS.fd)[1]
        if test -z "$code" -o -z "$vars_tpl"
            echo "vm: OVMF files not found, check: ls /usr/share/edk2/x64/"
            return 1
        end
        set -l vars $_flag_disk.OVMF_VARS.fd
        test -e $vars; or cp $vars_tpl $vars
        set args $args \
            -drive if=pflash,format=raw,readonly=on,file=$code \
            -drive if=pflash,format=raw,file=$vars
    else if set -q _flag_bios
        set args $args -bios $_flag_bios
    end

    if set -q _flag_iso
        set args $args -cdrom $_flag_iso -boot d
    end

    qemu-system-x86_64 $args
end
