# procps-ng for EFI64-DOS

Build from the workspace with the combined system CMake configuration.
The build uses the local upstream checkout when present, or fetches
procps-ng commit 9196b59143f6a4d7d54c8a128d753269e496f458.
The compiler and archiver must be LLVM tools. Building the embedded
terminal descriptions also needs ncurses tic and infocmp on the host.

```sh
cmake --build cmake-build-debug --target procps-tools bootdisk installer-iso -j4
```

The upstream programs use libproc2 and the x86-64 Linux ELF personality.
The guest musl interpreter is required. The build compiles a separate
SysV ncurses archive for top and watch, including the EFI64-DOS console
and dumb terminal profiles. No upstream checkout edits are needed.
Setup includes these commands in Userland under /bin.

```sh
ps aux
ps -eLf
top -b -n 1
free -m
vmstat
uptime
pgrep -ia runit
pidof sh.exe
pwdx 1
pmap 1
watch -n 2 uptime
tload
/bin/kill.exe --help
pkill --help
```

Bash has its own kill builtin. Direct execution with watch -x may require
an explicit path such as /bin/uptime.exe. Normal watch commands use
/bin/sh.exe. CPU times use the kernel's AT_CLKTCK value.

The kernel exports a subset of Linux procfs. Mapping reports coalesce
adjacent pages with the same permissions and omit backing filenames.
The snapshot limit is 4096 bytes. RSS uses mapped process bytes. Swap
is absent. Linux-specific fields such as cgroups, NUMA, smaps, diskstats
and utmp session counts are unavailable. Some upstream displays show zero
or a placeholder for missing counters. This port excludes w, sysctl,
slabtop, hugetop, pidwait and the obsolete skill/snice commands.

See upstream/COPYING, upstream/COPYING.LIB, upstream/library/COPYING
and upstream/src/ps/COPYING. Media include these texts in
/usr/share/PROCPS-LICENSE.txt. The SDK notices cover ncurses and musl.
