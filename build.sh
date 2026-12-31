#!/bin/bash
# Copyright 2026 wainohito. SPDX-License-Identifier: MIT
#
# Builds the RenkuOS image for the 12" MacBooks. In an empty directory that
# contains this checkout as renkuos-macbook12/, run
#
#   renkuos-macbook12/build.sh
#
# Needs Linux on amd64 and what building Haiku needs (gcc, g++, flex, bison,
# gawk, nasm, texinfo, autoconf, automake, xorriso, mtools, python3, ...).
set -euo pipefail

BASE=76ed459aa5c2d9073e023bd9f2a895746f9f216d	# RenkuOS main the patch is for
HERE="$(cd "$(dirname "$0")" && pwd)"
TOP="$PWD"
OUT="$TOP/renkuos-macbook12.iso"
JOBS="${JOBS:-$(nproc)}"
export HAIKU_IMAGE_LABEL=RenkuOS PATH="$TOP/buildtools/jam/bin.linuxx86:$PATH"

[ -d renku ] || {
	git clone https://github.com/RenkuOS/Source.git renku
	git -C renku checkout -b macbook12 "$BASE"
	git -C renku apply --index --whitespace=nowarn "$HERE/patches/renkuos-macbook12.diff"
}
[ -d buildtools ] || git clone https://github.com/haiku/buildtools.git
[ -x buildtools/jam/bin.linuxx86/jam ] || make -C buildtools/jam

P="$TOP/packages"
mkdir -p "$P"
while read -r sum url; do
	case "$sum" in "#"*|"") continue ;; esac
	file="$P/${url##*/}"
	echo "$sum  $file" | sha256sum -c --status 2>/dev/null && continue
	curl -fL --retry 3 -o "$file" "$url"
	echo "$sum  $file" | sha256sum -c
done < "$HERE/packages.txt"

mkdir -p generated
cd generated
[ -f build/BuildConfig ] || ../renku/configure \
	--cross-tools-source ../buildtools --build-cross-tools x86_64 \
	--distro-compatibility default --use-gcc-pipe -j"$JOBS"
jam -q -j"$JOBS" -sHAIKU_IMAGE_SIZE=4000 @nightly-anyboot
jam -q "<build>bfs_shell"

# Put the packages and settings on the BFS partition of the image, the MBR
# entry of type 0xeb.
cp --sparse=always haiku-nightly-anyboot.iso "$OUT"
chmod 644 "$OUT"
read -r START SIZE < <(python3 - "$OUT" <<'P'
import struct, sys
mbr = open(sys.argv[1], 'rb').read(512)
for i in range(4):
    entry = mbr[446 + 16 * i:462 + 16 * i]
    if entry[4] == 0xeb:
        print(*struct.unpack('<II', entry[8:16]))
P
)
S=/myfs/home/config/settings
Q=/myfs/home/Desktop/Qt-Japanese-Input
BFS_SHELL="$(find objects/linux -name bfs_shell -type f -perm -u+x | head -1)"
LD_LIBRARY_PATH="$PWD/objects/linux/lib" "$BFS_SHELL" \
	--start-offset $((START * 512)) --end-offset $(((START + SIZE) * 512)) \
	-n "$OUT" 3<<COMMANDS 4>/dev/null </dev/null
cp -f :$P/shunti_ime-0.1.0-3-x86_64.hpkg /myfs/system/packages/shunti_ime-0.1.0-3-x86_64.hpkg
rm /myfs/system/packages/gcc_syslibs-13.3.0_2023_08_10-6-x86_64.hpkg
rm /myfs/system/packages/sqlite-3.50.4.0-1-x86_64.hpkg
rm /myfs/system/packages/libpng16-1.6.53-1-x86_64.hpkg
cp -f :$P/cairo-1.18.6-1-x86_64.hpkg /myfs/system/packages/cairo-1.18.6-1-x86_64.hpkg
cp -f :$P/firefox-162.0.1-1-x86_64.hpkg /myfs/system/packages/firefox-162.0.1-1-x86_64.hpkg
cp -f :$P/gcc_syslibs-15.3.0_2026_10_11-2-x86_64.hpkg /myfs/system/packages/gcc_syslibs-15.3.0_2026_10_11-2-x86_64.hpkg
cp -f :$P/glib2-2.90.1-9-x86_64.hpkg /myfs/system/packages/glib2-2.90.1-9-x86_64.hpkg
cp -f :$P/libevent-2.1.13-1-x86_64.hpkg /myfs/system/packages/libevent-2.1.13-1-x86_64.hpkg
cp -f :$P/libffi-3.4.6-1-x86_64.hpkg /myfs/system/packages/libffi-3.4.6-1-x86_64.hpkg
cp -f :$P/libpng16-1.6.59-1-x86_64.hpkg /myfs/system/packages/libpng16-1.6.59-1-x86_64.hpkg
cp -f :$P/libvpx-1.13.1-1-x86_64.hpkg /myfs/system/packages/libvpx-1.13.1-1-x86_64.hpkg
cp -f :$P/media_helpers-0.1-1-x86_64.hpkg /myfs/system/packages/media_helpers-0.1-1-x86_64.hpkg
cp -f :$P/noto_emoji-20230311-2-any.hpkg /myfs/system/packages/noto_emoji-20230311-2-any.hpkg
cp -f :$P/noto_emoji_color-2.042-1-any.hpkg /myfs/system/packages/noto_emoji_color-2.042-1-any.hpkg
cp -f :$P/nspr-4.39-1-x86_64.hpkg /myfs/system/packages/nspr-4.39-1-x86_64.hpkg
cp -f :$P/nss-3.134-1-x86_64.hpkg /myfs/system/packages/nss-3.134-1-x86_64.hpkg
cp -f :$P/pixman-0.46.4-1-x86_64.hpkg /myfs/system/packages/pixman-0.46.4-1-x86_64.hpkg
cp -f :$P/sqlite-3.54.1.0-1-x86_64.hpkg /myfs/system/packages/sqlite-3.54.1.0-1-x86_64.hpkg
mkdir -p $S/kernel/drivers
cp -f :$HERE/files/hid $S/kernel/drivers/hid
cp -f :$HERE/files/nvme_disk $S/kernel/drivers/nvme_disk
mkdir -p $S/boot/launch
ln -s /boot/system/servers/bluetooth_server $S/boot/launch/bluetooth_server
mkdir -p $Q
cp -f :$HERE/files/Qt-Japanese-Input/README.txt $Q/README.txt
cp -f :$HERE/files/Qt-Japanese-Input/install $Q/install
chmod 755 $Q/install
cp -f :$P/qt6_base-6.10.3.2-1-x86_64.hpkg $Q/qt6_base-6.10.3.2-1-x86_64.hpkg
cp -f :$P/qthaikuplugins-5.15.16.0.3-1-x86_64.hpkg $Q/qthaikuplugins-5.15.16.0.3-1-x86_64.hpkg
cp -f :$HERE/files/services /myfs/system/settings/network/services
sync
quit
COMMANDS
ls -la "$OUT"
