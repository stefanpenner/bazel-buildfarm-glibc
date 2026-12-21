set -euo pipefail
cc=$1 src=$2 binary=$3 report=$4
shift 4

root=$PWD/sysroot
for package in "$@"; do
  dpkg-deb -x "$package" "$root"
done

# Prefer the sysroot's startup objects over GCC's native search paths.
"$cc" --sysroot="$root" -B"$root/usr/lib/x86_64-linux-gnu/" "$src" -o "$binary"
echo "$(hostname): $(getconf GNU_LIBC_VERSION)" > "$report"
