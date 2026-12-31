#!/usr/bin/env bash
set -eu
port=$1
src=$port/upstream
mkdir -p bin
cp curses/include/curses.h curses/include/ncurses.h
cat "$src/COPYING" "$src/COPYING.LIB" "$src/library/COPYING" "$src/src/ps/COPYING" > bin/PROCPS-LICENSE.txt
sed 's/strcmp (program_invocation_short_name, "pkill")/strcasecmp (program_invocation_short_name, "pkill.exe") == 0 || strcasecmp (program_invocation_short_name, "pkill")/' "$src/src/pgrep.c" > pgrep.c
# watch already forked and redirected its pipes. Exec the native shell
# directly in that child instead of requesting another posix_spawn.
sed 's|status = system(command);|execl("/bin/sh.exe", "sh", "-c", command, (char *)0); status = -1;|' "$src/src/watch.c" > watch.c
compile() {
    ./cc -Os -ffunction-sections -fdata-sections -I"$port" -include "$port/config.h" -I"$src/local" -I"$src/library/include" -Icurses/include "$@"
}
# musl reports Linux USER_HZ (100), while EFI64-DOS exports PIT ticks.
sed 's/hz = sysconf(_SC_CLK_TCK)/hz = getauxval(AT_CLKTCK)/' "$src/library/sysinfo.c" > sysinfo.c
compile -c "$src"/library/*.c "$src"/local/{fileutils,signals,strutils,units}.c
compile -include sys/auxv.h -c sysinfo.c
llvm-ar rcs libproc2.a ./*.o
for cmd in ps free uptime pgrep pidof vmstat kill tload top watch pwdx pmap; do
    case $cmd in
        pgrep) set -- pgrep.c ;;
        ps) set -- "$src"/src/ps/*.c ;;
        top) set -- "$src"/src/top/*.c curses/lib/libncurses.a ;;
        watch) set -- watch.c curses/lib/libncurses.a ;;
        *) set -- "$src/src/$cmd.c" ;;
    esac
    compile "$@" libproc2.a -Wl,--gc-sections -o "bin/$cmd.exe"
done
cp bin/pgrep.exe bin/pkill.exe
