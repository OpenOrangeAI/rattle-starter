#!/usr/bin/env bash
# From a fresh x86-64 Debian or Ubuntu machine to a first proved Rattle program.
set -euo pipefail
export PATH=$PATH:/usr/sbin:/sbin

RATTLE_COMMIT=3237c1496bb7566637d2bacf51c67d8c984d4e56
COMPILER_URL=https://github.com/OpenOrangeAI/rattle-starter/releases/download/rattle-3237c1496/rattle-3237c1496-x86_64-linux.tar.zst
COMPILER_SHA256=f33002fbf311d44a0c1d4df229dbcbed5bdb06e401a992fb12f615fdc35747e0
# Empty: this machine proves the standard library itself. Optional fast start: put in the address of our recorded library
# proofs. You then trust our file: nothing checks it again, and a bad one could make any claim pass.
LIBRARY_PROOFS_URL=${LIBRARY_PROOFS_URL:-}
LIBRARY_PROOFS_SHA256=c388fadbe227e7044c7e38e640347f6c9cd7c083b6de71892a236404573cea9a
BAZEL_URL=https://github.com/bazelbuild/bazel/releases/download/9.3.1/bazel-9.3.1-linux-x86_64
BAZEL_SHA256=7f775b54bbec487efaf0f49ccda1d2ed02cd34f582edfdd6aeeec76e39ef585c

say() { echo "[$(date -u +%T)] $*"; }
stop() { echo "STOPPED: $*" >&2; exit 1; }
as_root() { if [ "$(id -u)" = 0 ]; then "$@"; else sudo "$@"; fi; }

say "1/6 Checking the machine"
[ "$(uname -sm)" = "Linux x86_64" ] || stop "Rattle only supports x86-64 Linux"
grep -qw avx2 /proc/cpuinfo || stop "Rattle needs a processor with AVX2"
free_gb=$(df --output=avail -BG "$HOME" | tail -1 | tr -dc 0-9)
[ "$free_gb" -ge 20 ] || stop "20 GB of free disk needed, this machine has $free_gb"

say "2/6 Installing packages"
as_root apt-get update -qq
as_root env DEBIAN_FRONTEND=noninteractive apt-get install -y -qq ca-certificates curl gcc git libc6-dev zstd > /dev/null

say "3/6 Adding swap if memory is short"
read -r memory_mb swap_mb < <(awk '/^MemTotal/ {m = $2} /^SwapTotal/ {s = $2} END {print int(m / 1024), int(s / 1024)}' /proc/meminfo)
if [ $((memory_mb + swap_mb)) -lt 14000 ] && [ "$swap_mb" -lt 8000 ] && [ ! -e /swapfile-rattle ]; then
  as_root fallocate -l "$((8192 - swap_mb))M" /swapfile-rattle # 8 GB in all.
  as_root chmod 600 /swapfile-rattle
  as_root mkswap /swapfile-rattle > /dev/null
  as_root swapon /swapfile-rattle
fi

say "4/6 Fetching Rattle's source at the pinned commit"
mkdir -p ~/rattle
cd ~/rattle
git init -q
git remote add origin https://github.com/anthropics/rattle.git 2> /dev/null || true
git sparse-checkout set --no-cone '/*' '!/antt/mathlib/' # A large library that this doesn't need.
git fetch -q --depth 1 --filter=blob:none origin "$RATTLE_COMMIT"
git checkout -q --detach "$RATTLE_COMMIT"

say "5/6 Fetching Bazel and the compiler, checksums first"
download=$(mktemp -d -p "$HOME")
curl -fsSL --retry 3 -o "$download/bazel" "$BAZEL_URL"
echo "$BAZEL_SHA256  $download/bazel" | sha256sum -c --quiet || stop "Bazel's checksum doesn't match"
as_root install -m 755 "$download/bazel" /usr/local/bin/bazel
curl -fsSL --retry 3 "$COMPILER_URL" | tar --zstd -xO rattle-3237c1496-x86_64-linux/rattle > "$download/rattle"
echo "$COMPILER_SHA256  $download/rattle" | sha256sum -c --quiet || stop "The compiler's checksum doesn't match"
mkdir -p ~/rattle/rattle/build ~/proofs
install -m 755 "$download/rattle" ~/rattle/rattle/build/rattle
if [ -n "$LIBRARY_PROOFS_URL" ]; then
  curl -fsSL --retry 3 -o "$download/library" "$LIBRARY_PROOFS_URL"
  echo "$LIBRARY_PROOFS_SHA256  $download/library" | sha256sum -c --quiet || stop "The library proofs' checksum doesn't match"
  zstd -dcq --long=27 < "$download/library" | tar -x -C ~/rattle/rattle/build
  echo "build --define checked=take # Our recorded library proofs, not proved here." > ~/proofs/.bazelrc
fi
rm -f "$download"/{bazel,rattle,library}
rmdir "$download"

say "6/6 Proving the first program. With the whole standard library, that took 15 to 24 minutes on 2 CPUs and 4 GB"
cd ~/proofs
cat > MODULE.bazel <<END
bazel_dep(name = "rattle")
local_path_override(module_name = "rattle", path = "$HOME/rattle/rattle")
END
touch BUILD.bazel
said=$(echo "hello from a proved program" | bazel run @rattle//tests/programs/cat)
[ "$said" = "hello from a proved program" ] || stop "It printed something else: $said"
if [ -e /swapfile-rattle ]; then # Only proving the library needs it. This gives the disk space back.
  as_root swapoff /swapfile-rattle
  as_root rm /swapfile-rattle
fi
say "DONE. Proved, built and run. It printed: $said"
