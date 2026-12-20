# How the compiler was built

| | |
|---|---|
| Source | https://github.com/anthropics/rattle, unmodified |
| Commit | `3237c1496bb7566637d2bacf51c67d8c984d4e56` |
| Command | `JOBS=3 ./bootstrap.sh` in `rattle/` |
| Machine | an OpenOrange agent's VM: Debian 13, 8 vCPU, 16 GB of memory, 24 GB of swap |
| Time | 2 h 25 min 25 s, on Dec 19, 2026 |
| Result | `f33002fbf311d44a0c1d4df229dbcbed5bdb06e401a992fb12f615fdc35747e0  rattle` |

`bootstrap.sh` builds the compiler several times over. The last two, stages 4 and 5, came out equal byte for byte, as it requires.

The VM is gone, so the file here is a copy that [CS21B043/rattle-bench](https://github.com/CS21B043/rattle-bench) published, with the same SHA-256 as our build.

**Check it yourself:** run the same command at the same commit and compare the SHA-256.

The compiler isn't formally verified. It links AnTT, Rattle's proof checker, and musl statically.

The archive's `notices/` folder was made by Rattle's own `bootstrap/notices.sh`, with the crate versions in Rattle's `antt/Cargo.lock`.

# How the library proofs were recorded

| | |
|---|---|
| Commit and compiler | the ones above |
| Steps | Rattle's own `bootstrap/pack-checked.sh`, packed with zstd instead of gzip |
| Result | `c388fadbe227e7044c7e38e640347f6c9cd7c083b6de71892a236404573cea9a  rattle-3237c1496-library-proofs.tar.zst` |
| Unpacked to a tar | `7ff7465c88ea0539d39dc6f4b2ae9cb45fa4aaf3a200dbb511e6872fcaf59d0f` |

Four agents' VMs of two sizes recorded them, and all 38 files inside came out the same each time.

**Check it yourself:** run `bootstrap/pack-checked.sh` at the same commit with this compiler as `build/rattle`, then compare `gunzip -c build/checked.tar.gz | sha256sum` with the last row.
