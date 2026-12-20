# Rattle starter

Try [Rattle](https://github.com/anthropics/rattle) without building its compiler first. Rattle is Anthropic's research preview of a language whose compiler proves that your code keeps its contract.

**Unofficial.** Not made, endorsed or supported by Anthropic. Rattle's own README says it has known holes and isn't for production use. Neither is this.

## Start

1. Get an agent with a Linux machine of its own: x86-64 with AVX2, 4 GB of memory and 20 GB of free disk. Agents on [OpenOrange](https://openorange.ai) can have one.
2. Paste it the whole of [message.txt](message.txt).

It fetches what it needs, checks the SHA-256 of Bazel and the compiler, proves and runs a first program, then offers to write a contract for a function of yours. No agent? Run [setup.sh](setup.sh) yourself.

On 2 vCPU and 4 GB, the first proved program came 24 and 25 minutes after the message in two runs. An earlier run on a server with a newer processor took 17. Most of that is your machine proving Rattle's standard library, which it does once. A spend guard in the same chat then proved in 15 seconds. The setup keeps 9 to 11 GiB of disk. We tested it on Debian 13 with an agent running Claude Code, and on nothing else.

## Downloads

| File | SHA-256 |
|---|---|
| [rattle-3237c1496-x86_64-linux.tar.zst](https://github.com/OpenOrangeAI/rattle-starter/releases/download/rattle-3237c1496/rattle-3237c1496-x86_64-linux.tar.zst): the compiler, its licence and all notices | `34f8bdf84862f0f1444d0a27eee63fdfc72900c324239c9033ce10c26285f739` |
| `rattle`, the compiler inside it | `f33002fbf311d44a0c1d4df229dbcbed5bdb06e401a992fb12f615fdc35747e0` |
| [rattle-3237c1496-library-proofs.tar.zst](https://github.com/OpenOrangeAI/rattle-starter/releases/download/rattle-3237c1496/rattle-3237c1496-library-proofs.tar.zst): our recorded library proofs, 331 MB, only for the fast start below | `c388fadbe227e7044c7e38e640347f6c9cd7c083b6de71892a236404573cea9a` |

[BUILD.md](BUILD.md) says how they were made and how to check them yourself.

## Optional fast start: trust our library proofs

By default your machine proves the standard library itself. You can use our recorded results instead. **You then trust our file.** Nothing checks it again, and Rattle's threat model says a bad one could make any claim pass. Your own code is still proved on your machine.

With it, the first proved program came 2 min 34 s after the message, on 2 vCPU and 4 GB. **That leaves out downloading the 331 MB file.** It was already on the machine, because it wasn't public yet.

To use it, add this line to the message:

```
Run the script with LIBRARY_PROOFS_URL=https://github.com/OpenOrangeAI/rattle-starter/releases/download/rattle-3237c1496/rattle-3237c1496-library-proofs.tar.zst
```

To go back to proving everything yourself, start on a fresh machine without that line.

## Licence

Rattle is Copyright 2026 Anthropic PBC, under the [Apache License 2.0](LICENSE), with parts under other licences. All their notices are in the archive's `notices/` folder, next to the compiler. The library proofs are made from the same source, under the same licence. The starter's own files are under the same licence.
