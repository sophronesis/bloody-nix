# Changelog

Notable changes to `bloody-nix` and **BloodyOS**.

## [Unreleased]

- **New evaluator `nix_expr.vm`:** evaluates real nixpkgs and NixOS, with the same `drvPath` as `nix 2.35.6` for all 93,816 packages of nixpkgs 27.05pre and in less than half the time. `nix_expr.thunk_eval` keeps its functions and is now a thin layer on top of it.
  - All `118` builtins. New are `path`, `filterSource`, `scopedImport`, `storePath`, `parseFlakeRef`, `flakeRefToString`, `getEnv`, `currentSystem`, `currentTime`, `nixPath`, `addDrvOutputDependencies`, `unsafeDiscardOutputDependency`, `fetchurl`, `fetchTarball`, `fetchGit`, `fetchTree` and `getFlake`. `fetchMercurial` only checks its arguments.
  - Error messages, warnings, hints and source positions as in Nix.
  - The same work as in Nix, where a program can notice it: what nothing needed stays `<CODE>` or `«thunk»`, a set is equal to itself before its attributes are compared, and `sort` makes the same comparisons in the same order.
  - `bloody-nix-eval` takes the options of `nix-instantiate --eval`: `-A`, `--arg`, `--argstr`, `-I`, `--strict`, `--parse`, `--xml`, `--raw`, `--show-trace`, `--max-call-depth` and more. It reads the settings where Nix does (`nix.conf`, `NIX_USER_CONF_FILES`, `NIX_CONFIG`), and every setting is an option too.
  - The search path knows channels and flake registries, so `nixpkgs=flake:nixpkgs`, which NixOS sets, works. `NIX_STORE_DIR` sets another store directory.
  - `bloody-switch` and `bloody-nix-store build` download nothing. What is missing because of that is an error with its URL, also in `pathExists`.
- **Flakes and downloads:** `builtins.getFlake` and `bloody-nix-eval --flake nixpkgs#hello.drvPath`, which does what `nix eval` does.
  - Inputs can be directories, Git repositories, archives, files, and repositories at GitHub, GitLab and SourceHut. Registries, lock files, `follows`, `--override-input`, `--override-flake` and pure evaluation work as in `nix 2.35.6`. Lock files are not written.
  - Everything from other machines goes through the new service `nix_fetchers.remote.Remote`. `bloody-nix-eval` uses the programs `curl` and `git` for it, with the settings of Nix for time limits, attempts, `netrc-file`, `access-tokens` and `ssl-cert-file`. The other programs refuse.
  - What was downloaded stays in `~/.cache/bloody-nix`. Nothing is copied to the store.
  - New modules read what Nix reads with libgit2 and libarchive: `nix_fetchers.git_source`, `git_attributes` (`export-ignore`), `unpack` (tar) and `zip_reader`, and `nix_util.bzip2`.
- **Real builds:** the new program `bloody-nix-build` does what `nix-build` and `nix-instantiate` do, with a store of its own. `hello` from its source, a NixOS container and a NixOS machine give the same stores as from `nix-build 2.35.6`: every file, every row of the database, every exit code.
  - Derivations get into the store with everything that they need. What binary caches have is fetched, with signatures and priorities, the rest is built, several at a time.
  - The sandbox is that of Nix, with a filter for system calls, time limits, and without root. The programs of `util-linux` make it, because there is no C here.
  - All rules for outputs (`allowedReferences`, `outputChecks` and so on), `exportReferencesGraph`, fixed outputs, `builtin:fetchurl`, `--check`, `--keep-failed`, `--keep-going`, `--dry-run`, `--fallback`, and the settings of `nix.conf`.
  - A program that is killed at any moment leaves a good store behind.
  - The new crate `nix_cmd` has what the programs with an evaluator share: options, settings, and downloads with `curl` and `git`.
  - What is missing and what differs is in `spec/builds.md`.
- **`nix_util.compression`:** `decompress_with_limit` knows `bzip2`, and there is a new error `CompressionError.Bzip2`.
- **Fixed in the new evaluator:** a derivation with an attribute `__json` that is written by hand gets the same `drvPath` as in Nix, and its warning. `sandbox = relaxed` in `nix.conf` is not an error. A Git work tree counts as changed exactly when Nix says so: other commits of submodules, files that are assumed to be unchanged, converted line ends and `$Id$` do not make it dirty. A repository behind a symbolic link works, and a repository that cannot be read is an error in the words of Nix.
- **New test scripts:** `scripts/lang_suite.sh` runs Nix's own language tests (exit gate of M1), `scripts/nixpkgs_parity.sh` compares all of nixpkgs with Nix, and `scripts/build_parity.py` compares the stores after a build.
- **Behaviour that changed to that of `nix 2.35.6`:** `genericClosure` refuses keys of different types and Booleans, `fromTOML` is a global variable and knows `inf` and `nan`, `unsafeGetAttrPos` is `null` for sources without a file, and 200 nested parentheses are not too many. The tests for these and the 18 `err_*.err` files in `tests/` now expect what Nix does. In `tests/integration/run.sh` a crash no longer counts as an expected failure.
- **`nix_util.url`:** checks which characters a URL can have like Nix, `BadURL.message` and `scp_warning` give Nix's texts, `encode_query` sorts. **`nix_util.hash`:** `problem` and `sri_problem` give Nix's texts, an unknown algorithm in `algo-hash` is reported as such.
- **`nix_util.configuration`:** settings can be integers with the units `K`, `M`, `G` and `T` (`SettingValue.Int`), `Config.missing_feature` names the experimental feature that a setting needs, and the message for a missing `include` has the quotes of Nix.

## [v0.4.0] - 2026-12-29

- **Phase I complete (Native Blood config & fast incremental switching):**
  - Added compile-checked `crates/bloody-switch/native_config.blood` (`bloody-switch rebuild --native wsl-x86_64|qemu-x86_64`), JSON config input (`--json`), and `--hostname`/`--timezone` overrides.
  - Added content-addressed `.bloody-units/` hard-linking (`write_system_etc_cached`), diff-only symlink activation (`activate_etc_incremental`), no-op fast path, `bloody-switch diff <sys-a> <sys-b>`, and automatic `reload=<services>` classification.
  - Fresh Blood `0.0.26` (`--lto thin`) vs `nix 2.35.6` benchmarks in `docs/benchmarks.md`: `eval --expr` **29.8× faster** (`0.57 ms`), `hash path sha256` **30.8× faster** (`0.52 ms`), `rebuild` cold `9.23 ms` (**3.7×**), 1-field edit `5.96 ms` (**5.8×**), no-op `.nix` `0.88 ms` (**39.2×**), no-op `--native` `0.56 ms` (**61.6×**).
  - Added `--prebuilt-dir` to `scripts/build_rootfs.sh` and pinned `--lto thin` across Stage 1/2 (**6/6 bit-for-bit double-bootstrap** on both NixOS and Ubuntu 24.04).
- **Phase H complete (Blood-native daemon RPC & `bloody-coreutils`):**
  - Expanded `nix_store_os.daemon_server` (`worker_protocol 1.38`, `bloody-nix-0.4.0`) to 13 opcodes (`SetOptions`, `IsValidPath`, `QueryReferrers`, `AddTempRoot`, `QueryDeriver`, `QueryAllValidPaths`, `QueryPathInfo`, `QueryPathFromHashPart`, `QueryValidPaths`, `QuerySubstitutablePaths`, `QueryValidDerivers`, `NarFromPath`, `QueryMissing`).
  - Added zero-C-FFI `crates/bloody-coreutils` (**29** pure-Blood commands: `echo`, `true`, `false`, `pwd`, `cat`, `ls`, `mkdir`, `rm`, `cp`, `mv`, `ln`, `touch`, `stat`, `basename`, `dirname`, `head`, `tail`, `wc`, `sha256sum`, `readlink`, `grep`, `printenv`, `hostname`, `uname`, `id`, `sort`, `uniq`, `seq`, `cut`).
  - Hardened daemon framing (`MAX_DAEMON_COLLECTION_LEN = 65536`) and `bloody-init` supervisor validation.
- **4-job parallel GitHub Actions CI green:** `verify` (incl. live Nix differential parity & daemon RPC), `sanitizers` (`--guard`/`--ubsan`/`--asan`/VM `fuzz:`), `os-e2e` (`tests/os/run.sh` + 6/6 bootstrap), and `qemu-boot` (real Linux `bzImage`).

## [v0.3.0] - 2026-12-29

- **Upgraded toolchain to Blood `0.0.26`:** updated `bsqlite` lockfile, fixed 3 `v0.0.26` borrow/exhaustiveness checks (`http_binary_cache_store.blood`, `error.blood`, `pool.blood`), and verified `410/410` across VM, native, `--guard`, `--ubsan`, and `--asan` plus `7/7` VM fuzz.
- **Double-bootstrap self-hosting (Phase G complete):** `scripts/bootstrap_check.sh` rebuilds all 5 BloodyOS binaries inside an isolated Stage 1 BloodyOS chroot and matches **5/5 SHA-256s bit-for-bit**.
- **Working BloodyOS userland (Phase H.1, `18M` reproducible tarball):** bundled `xz`, `zstd`, `bzip2`, `diff`, `cmp`, `patch`, `less`, `which`, `ps`, `free`, `jq`, `nano`, `ssh`, and `openssl` (all verified inside `unshare -rU chroot` + QEMU Linux `6.18.68`).
- **Signed binary-cache pull CLI (Phase H.2):** added `bloody-nix-store fetch-cache` reusing zero-FFI `nix_fetchers.cache_fetcher` + `nix_store.named_key`.

## [v0.2.0] - 2026-12-26

- **QEMU Linux `6.18.68` boot verified:** added `/sbin/bloody-stage1` (mounts `devtmpfs`/`proc`/`sysfs`/`tmpfs`), `--boot`/0-arg PID 1 path in `bloody-init`, `-cpu max` in `qemu.args` (`blood` `--release` emits AVX), and `scripts/test_qemu.sh` (`2.97s` to `# ` shell).
- **Re-enabled `qemu-x86_64` release assets** alongside `wsl-x86_64` and standalone CLIs (`11` assets total).
- **Docs & CI:** streamlined `README.md`, added `docs/getting-started.md`, updated `docs/benchmarks.md` with Blood `0.0.23` vs `nix 2.35.6` CLI numbers (`eval` 25.9×, `hash path` 27.0×, `store ping` 5.9× faster) and build/RSS rows for all 5 binaries, and added `paths-ignore` for docs-only CI skips.

## [v0.1.2] - 2026-12-26

- **On-host declarative `bloody-switch rebuild`:** evaluates `os/targets/wsl-x86_64/config.nix` directly via `nix_expr.thunk_eval` (zero subprocesses) into Nix32-hashed store paths; rootfs generation 1 is now self-built.
- **Networking & HTTPS in WSL2:** bundled `curl`, `ip`, TLS CA bundle (`/etc/ssl/certs/ca-bundle.crt` + `SSL_CERT_FILE`), and glibc NSS DNS libs (`libnss_dns.so.2`, `libnss_files.so.2`, `libresolv.so.2`). Verified live `HTTP/2 200` and config-mutation `rebuild -> rollback`.
- **Release safety:** `release.yml` no longer `--clobber`s pre-verified release assets.

## [v0.1.1] - 2026-12-26

- **WSL2 userland:** added `generateResolvConf = true`, `/etc/nsswitch.conf`, `/etc/profile`, and bundled `grep`, `sed`, `awk`, `find`, `xargs`, `tar`, and `gzip`.
- **Fixed relative `--out` bug** in `scripts/build_rootfs.sh` (`bloodyos-initramfs.cpio.gz`).
- **Scoped releases** to E2E-verified artifacts (pruned untested QEMU assets until verified in `v0.2.0`).

## [v0.1.0] - 2026-12-26

- First public preview release of `bloody-nix` (`174` modules, `405/405` tests, `78` builtins) and bootable **BloodyOS WSL2** rootfs (`bloodyos-wsl-x86_64.tar.gz` with runtime ELF libs, static `busybox` `/bin/sh`, `mount`, GNU `coreutils`, `/etc/fstab`, `mountFsTab = false`, `/mnt`, and `1777` `/tmp`).
- Removed GitHub Pages site/workflow/deployment history while keeping the README logo (`docs/assets/bloody-nix-logo.jpg`).
