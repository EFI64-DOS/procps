#!/bin/sh
set -eu
if [ -x /opt/homebrew/opt/ncurses/bin/tic ]; then export PATH="/opt/homebrew/opt/ncurses/bin:$PATH"; fi
tmp=$(mktemp -d /tmp/edos-procps.XXXXXXXX)
trap 'unlink "$tmp/src"; unlink "$tmp/out"; rm -f "$tmp/terminfo.src"; rmdir "$tmp"' EXIT
ln -s "$1" "$tmp/src"
shift
ln -s "$PWD" "$tmp/out"
out=$PWD
cd "$tmp"
mkdir -p curses
cd curses
CC="$tmp/out/cc" AR=llvm-ar RANLIB=llvm-ranlib CFLAGS="-Os -ffunction-sections -fdata-sections" \
 "$tmp/src/configure" --host=x86_64-linux-musl --with-build-cc=cc --without-cxx --without-cxx-binding --without-ada --without-tests --without-progs --without-manpages --without-debug --without-shared --disable-widec --with-fallbacks=dumb,edos-256color,xterm,xterm-256color,linux,vt100 --without-ticlib --disable-stripping "$@"
make -j4 -C include

cp "$tmp/src/misc/terminfo.src" "$tmp/terminfo.src"
cat >>"$tmp/terminfo.src" <<'TERM'
edos-256color|edos|EFI64-DOS ANSI console,
    kcuu1=\E[A, kcud1=\E[B, kcuf1=\E[C, kcub1=\E[D,
    am, bce, colors#256, pairs#256, cols#80, lines#25,
    cup=\E[%i%p1%d;%p2%dH, clear=\E[2J\E[H, el=\E[K, ed=\E[J,
    cr=\r, cud1=\n, cub1=^H, cuu1=\E[A, cuf1=\E[C, home=\E[H,
    civis=\E[?25l, cnorm=\E[?25h, bold=\E[1m, rev=\E[7m,
    sgr0=\E[0m, smso=\E[7m, rmso=\E[27m, op=\E[39;49m,
    setaf=\E[38;5;%p1%dm, setab=\E[48;5;%p1%dm,
    khome=\E[H, kend=\E[F, kpp=\E[5~, knp=\E[6~, kbs=^?,
TERM
make -j4 -C ncurses TERMINFO_SRC="$tmp/terminfo.src" ../lib/libncurses.a
mkdir -p "$out/curses/lib" "$out/curses/include"
cp lib/libncurses.a "$out/curses/lib/"
cp -L include/*.h "$out/curses/include/"
cd "$out"
rm -rf "$tmp/curses"
