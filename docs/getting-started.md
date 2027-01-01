# Getting Started

Complete setup, build, and boot guide for `bloody-nix` and **BloodyOS**.

## Dev Environment

```sh
nix develop                       # reproducible flake shell (or: nix-shell)
./scripts/check.sh                # check, lint, VM + native tests, CLIs, golden/diff suite, docs, audit
./scripts/check.sh --sanitizers   # also run --guard, --ubsan, --asan, and VM fuzz lane
./scripts/test_suite.sh --fuzz    # golden, negative-span, tests/lang/, diff vs nix, lib/*.nix, --fuzz
./scripts/release_artifacts.sh    # release CLIs + SHA256SUMS + CycloneDX 1.5 SBOM -> dist/release/
./scripts/cleanup.sh              # preview local artifact/cache cleanup (add --apply [--old-toolchains])
./scripts/bench.sh                # build time, CLI throughput, and peak RSS
```

> On NixOS-WSL (`ld.bfd` binutils `2.46` + `clang 23.1.7`), bare `blood test` (`--engine native --dev`) hits a TLS link mismatch in `libblood_std`. Use `./scripts/check.sh` or `--release`.

### Standalone CLI Example

```sh
blood build bloody_nix_hash.main --release -o dist/bloody-nix-hash
./dist/bloody-nix-hash path --type blake3 --sri ./crates/nix-util
```

### Evaluating nixpkgs

```sh
blood build bloody_nix_eval.main --release
export NIX_PATH=nixpkgs=$HOME/nixpkgs GLIBC_TUNABLES=glibc.malloc.hugetlb=1
./bloody_nix_eval '<nixpkgs>' -A hello.drvPath
./bloody_nix_eval --json --expr '(import <nixpkgs> { }).lib.version'
./scripts/nixpkgs_parity.sh ~/nixpkgs ./bloody_nix_eval --json --expr   # all of it, compared with nix
```

The second variable makes it about 20% faster ([why](benchmarks.md)). Like `nix-instantiate --eval` this computes paths and builds nothing.

### Flakes

```sh
export NIX_CONFIG='extra-experimental-features = flakes'      # if it is not in your nix.conf
./bloody_nix_eval --flake 'nixpkgs#hello.drvPath'
./bloody_nix_eval --raw --flake '.#nixosConfigurations.laptop.config.system.build.toplevel.drvPath'
./bloody_nix_eval --expr '(builtins.getFlake "github:NixOS/nixpkgs").lib.version'
```

`--flake` takes what `nix eval` takes. Inputs from other machines come with the programs `curl` and `git`, and stay in `~/.cache/bloody-nix`, which can be deleted at any time.

### Building packages

```sh
blood build bloody_nix_build.main --release
./bloody_nix_build --store ~/my-store '<nixpkgs>' -A hello    # from cache.nixos.org, or built in a sandbox
./bloody_nix_build --store ~/my-store '<nixpkgs>' -A hello --check --no-out-link
nix --extra-experimental-features nix-command shell --store "local?root=$HOME/my-store" "$(readlink result)" --command hello
python3 ./scripts/build_parity.py '<nixpkgs>' -A hello        # the same with nix-build, and what is different
```

It takes the options of `nix-build` and `--flake` ([what differs](../spec/builds.md)). The store is a directory of its own, never the one of the machine, so nothing can be damaged there. The programs of `util-linux` have to be installed, and users have to be allowed to make namespaces, which is the case in most systems. Nobody has to be root.

## Packages & CLIs

| Package | Role | Verification |
|---|---|---|
| `nix_util` | 85 modules — zero-FFI `libutil` (full inventory in [roadmap](roadmap.md)) | 246 / 246 passing |
| `nix_util_os` | Tier C OS-isolated `libutil` (`12` modules) | included in suite |
| `nix_store` | Zero-FFI `libstore` crate (`46` modules): paths, NAR/CA, ATerm, protocols, caches | included in suite |
| `nix_store_os` | Tier C store OS layer: live `uds_remote_store`, `flock`, pure-Blood `bsqlite` DBs, a store on disk with builds and binary caches (`local_store`, `realise`, `substitute`) | included in suite |
| `nix_expr` | Zero-FFI `libexpr` crate (`59` modules): lexer, parser, lazy evaluator (`nix_expr.vm`), string contexts | included in suite |
| `nix_builder` | Sandboxed Linux builder (`environment`, `linux_sandbox`, and the older `build_env`, `sandbox_plan`, `output_scanner`, `local_builder`) | included in suite |
| `nix_fetchers` | Fetchers (`lockfile`, `cache_fetcher`, `archive_fetcher`, `git_fetcher`, `nar_bridge`, `castore`), and what flakes need (`git_source`, `git_attributes`, `unpack`, `zip_reader`, `tree_cache`, `remote`) | included in suite |
| `nix_cmd` | What the programs with an evaluator have in common: options, `nix.conf`, downloads with `curl` and `git` | included in suite |
| `bloody_nix_hash` | Standalone CLI (`file`, `path`, `convert`; zero C FFI) | 13 / 13 vs `nix 2.35.6` |
| `bloody_nix_eval` | Standalone CLI (`--expr`, `--file`, `--flake`, `--json`, most options of `nix-instantiate --eval`; zero C FFI) | `250/250` diff fuzz vs `nix eval`, Nix's language tests, all of nixpkgs |
| `bloody_nix_build` | Standalone CLI (`nix-build` and `nix-instantiate` with a store of its own; zero C FFI) | 205 small builds, `hello` from its source and NixOS systems give the same stores as `nix-build 2.35.6` |
| `bloody_nix_store` | Standalone CLI (`ping`, `is-valid`, `path-info`, `query-valid-paths`, `nar-hash`, `fetch-cache`, `fetch-archive`, `fetch-git`, `build`, `daemon`) | Exact match vs `nix 2.35.6` + Blood daemon, fetchers & DAG `build` |
| `bloody_switch` | Declarative OS manager (`init-etc`, `init-config`, `rebuild [--native\|--json]`, `diff`, `switch`, `boot`, `rollback`, `list-generations`, `gc`) | Live WSL2 eval → switch → rollback + pure-Blood `config.blood`/`bloody.lock` |
| `bloody_init` | Minimal PID 1 supervisor (`--boot`, `--plan`, `--check`, `--run`, `--ctl-serve`, `--ctl-ping`, `--ctl-reload`) | Verified in WSL2, QEMU Linux `6.18.68` & live ctl socket |
| `bloody_coreutils` | Zero-FFI Blood-native coreutils (33 commands: `echo`, `true`, `false`, `pwd`, `cat`, `ls`, `mkdir`, `rm`, `cp`, `mv`, `ln`, `touch`, `stat`, `basename`, `dirname`, `head`, `tail`, `wc`, `sha256sum`, `readlink`, `grep`, `printenv`, `hostname`, `uname`, `id`, `sort`, `uniq`, `seq`, `cut`, `tar`, `gzip`, `gunzip`, `zcat`) | Unit + isolated chroot + GNU interop verified |

Reference C++ commit: `NixOS/nix` `1e58ec10a440517a3ff81decac8d501f369ac3d6`.

## BloodyOS on WSL2

Download `bloodyos-wsl-x86_64.tar.gz` from [Releases](https://github.com/shanmukha-sai-chinnam/bloody-nix/releases/latest) (no unzip needed), or build it locally:

```sh
./scripts/build_rootfs.sh --target wsl-x86_64   # -> dist/os/bloodyos-wsl-x86_64.tar.gz
./tests/os/run.sh                               # determinism, parity, chaos switch/gc, chroot suite
./scripts/bootstrap_check.sh                    # Stage 1 -> Stage 2 double-bootstrap (6/6 bit-for-bit SHA-256)
```

The tarball (`20M`, bit-for-bit reproducible) self-builds generation 1 via `bloody-switch rebuild` and bundles all 6 Blood binaries (incl. `bloody-coreutils`), declarative `/etc` (12 files incl. `services.tsv`, `fstab`, `nsswitch.conf`, `profile` with `SSL_CERT_FILE`, `generateResolvConf = true`, CA bundle), `/share/bloody/os/`, static `busybox` `/bin/sh`, `mount`, GNU `coreutils`, `grep`/`sed`/`awk`/`find`/`xargs`/`tar`/`gzip`, `xz`/`zstd`/`bzip2`, `diff`/`cmp`/`patch`/`less`/`which`/`ps`/`free`/`jq`/`nano`, `curl`, `ip`, `ssh`, `openssl`, glibc NSS DNS libs, and runtime ELF libs.

### Import & Verify (Windows PowerShell)

```powershell
wsl --import BloodyOS C:\BloodyOS .\bloodyos-wsl-x86_64.tar.gz
wsl -d BloodyOS
```

Quick smoke test inside BloodyOS:

```sh
. /etc/profile
bloody-switch list-generations
bloody-nix-eval --json --file /share/bloody/os/targets/wsl-x86_64/config.nix
curl -fsSI https://github.com | head -n 3

# Live declarative config mutation & rollback (isolated in /tmp)
cp -r /share/bloody/os /tmp/os-mut
bloody-switch rebuild --store /tmp/s --profile /tmp/p/system --current /tmp/cur --etc /tmp/etc /tmp/os-mut/targets/wsl-x86_64/config.nix
sed -i 's/"bloodyos"/"bloodyos-v2"/' /tmp/os-mut/modules/system.nix
bloody-switch rebuild --store /tmp/s --profile /tmp/p/system --current /tmp/cur --etc /tmp/etc /tmp/os-mut/targets/wsl-x86_64/config.nix
bloody-switch rollback --profile /tmp/p/system --current /tmp/cur --etc /tmp/etc
rm -rf /tmp/os-mut /tmp/s /tmp/p /tmp/cur /tmp/etc
```

Remove afterward (from PowerShell): `wsl --unregister BloodyOS`.

## BloodyOS on QEMU

Build the initramfs (requires `cpio`) and boot with any Linux x86_64 `bzImage`:

```sh
./scripts/build_rootfs.sh --target qemu-x86_64
qemu-system-x86_64 \
  -kernel /path/to/bzImage \
  -initrd dist/os/bloodyos-initramfs.cpio.gz \
  -machine q35 -cpu max -m 1024 -nographic -serial mon:stdio \
  -nic user,model=virtio-net-pci \
  -append "console=ttyS0 rdinit=/sbin/bloody-stage1"
```

`-cpu max` is required because Blood `--release` emits AVX instructions. `/sbin/bloody-stage1` mounts `devtmpfs`, `proc`, `sysfs`, and `tmpfs` on `/run` and `/tmp`, runs `/sbin/bloody-init --boot` (`control-plane: with exit code 0 -> ServiceState.Stopped`), and opens a root `ash` shell (`~3s` on Linux `6.18.68`).
