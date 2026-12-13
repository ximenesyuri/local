#!/usr/bin/env bash
# Build w3m 0.5.6 with text-selection / clipboard support.
#
# The patched binary is installed to ~/bin/w3m (with a symlink in
# ~/.local/bin so it wins over /usr/bin on the current PATH). Helpers stay
# under ~/.local/libexec/w3m.
set -euo pipefail

here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
repo="${W3M_REPO:-https://git.sr.ht/~rkta/w3m}"
ref="${W3M_REF:-v0.5.6}"
src="${W3M_SRC:-$HOME/.cache/w3m-src}"
prefix="${PREFIX:-$HOME/.local}"
bindir="${BINDIR:-$HOME/bin}"

if [ ! -e "$src/.git" ]; then
    git clone "$repo" "$src"
fi

cd "$src"
git fetch origin "tag" "$ref" 2>/dev/null || git fetch origin 2>/dev/null || true
git checkout "$ref"
git checkout -- . 2>/dev/null || true
git apply "$here/w3m-selection.patch"

if [ ! -x ./configure ]; then
    ./autogen.sh
fi

# Match Arch's w3m build: X11/framebuffer image support, Imlib2, ncurses.
./configure --prefix="$prefix" \
    --libexecdir="$prefix/libexec" \
    --enable-image=x11,fb \
    --with-imagelib=imlib2 \
    --with-termlib=ncurses \
    --disable-w3mmailer

# Force the system OpenSSL headers: this machine has an old OpenSSL 1.1
# header tree in /usr/local/include but links against the system OpenSSL.
# A clean is required so w3mimg objects pick up the configured image backend.
make clean
make -j"$(nproc)" CPPFLAGS="-isystem /usr/include"

install -Dm755 ./w3m "$bindir/w3m"
if [ "$bindir" != "$prefix/bin" ]; then
    mkdir -p "$prefix/bin"
    ln -sfn "$bindir/w3m" "$prefix/bin/w3m"
fi
install -Dm755 ./w3mimgdisplay "$prefix/libexec/w3m/w3mimgdisplay"
install -Dm755 ./inflate "$prefix/libexec/w3m/inflate"

"$bindir/w3m" -version
