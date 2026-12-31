#!/bin/sh
root=$(dirname "$0")/../linux-ports/linuxmusl/installed
case " $* " in
  *" -c "*|*" -E "*|*" -S "*) ;;
  *) set -- "$@" -pie "$root/lib/crt1.o" -L"$root/lib" -lc -Wl,--dynamic-linker=/lib/ld-musl-x86_64.so.1 ;;
esac
exec clang --target=x86_64-linux-musl -fuse-ld=lld -Wno-unused-command-line-argument --sysroot="$root" -nostdlibinc -nostdlib -fPIC -I"$root/include" "$@"
