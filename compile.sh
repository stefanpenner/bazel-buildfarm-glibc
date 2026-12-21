set -euo pipefail
cc=$1 src=$2 binary=$3 report=$4
shift 4

root=$PWD/sysroot
for package in "$@"; do
  dpkg-deb -x "$package" "$root"
done

# Keep the Debian loader link inside the extracted sysroot.
ln -sfn ../lib/x86_64-linux-gnu/ld-2.31.so "$root/lib64/ld-linux-x86-64.so.2"

# Prefer the sysroot's startup objects over GCC's native search paths.
"$cc" --sysroot="$root" -B"$root/usr/lib/x86_64-linux-gnu/" "$src" -o "$binary"
echo "$(cat /etc/hostname): $(getconf GNU_LIBC_VERSION)" > "$report"
