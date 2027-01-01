# Builds

What `bloody-nix-build` does, compared with `nix-build` of Nix 2.35.6. How it works inside is in [docs/architecture.md](../docs/architecture.md#builds).

## 1. What It Builds

A package is an expression, a file, an output of a flake or a derivation in the store. What binary caches have is fetched, the rest is built in a sandbox.

- **Derivations:** variables, `passAsFile`, `__structuredAttrs` with `.attrs.json` and `.attrs.sh`, `exportReferencesGraph`, `impureEnvVars`, several outputs, fixed outputs with every hash that Nix has, `requiredSystemFeatures`, and `builtin:fetchurl`.
- **Rules for outputs:** `allowedReferences`, `allowedRequisites`, `disallowedReferences`, `disallowedRequisites`, `maxSize`, `maxClosureSize`, `ignoreSelfRefs` and `unsafeDiscardReferences`, for all outputs or in `outputChecks`.
- **Sandbox:** its own mounts, processes, network, host name, users and terminal. A builder sees its inputs, `/build`, a small `/dev` and `/etc`, and `/proc`. Fixed outputs may use the network. System calls for setuid files and extended attributes are filtered, address space randomization is off, and there are no core dumps.
- **Binary caches:** `https://`, `http://` and `file://`, with their priorities, signatures, and NARs that are compressed with xz, zstd, bzip2, gzip or brotli, or not at all.
- **Options:** `--check`, `--keep-going`, `--keep-failed`, `--dry-run`, `--fallback`, `--max-jobs`, `--cores`, `--timeout`, `--max-silent-time` and more, and every setting of `nix.conf`.

## 2. Conformance

The comparisons build the same thing with Nix and with this, each in an empty store. Then they compare what is printed, the exit codes, the rows of both databases, and every file with its contents, permissions and time. `scripts/build_parity.py` does that for anything that `nix-build` can build.

| What | Result |
|---|---|
| 205 small builds for everything above, what fails included, with one job and with four | the same texts, exit codes and stores, except for what is listed below |
| `hello` from its source, with a compiler from a binary cache | 824 store paths with 7,549 files, all the same |
| a NixOS container and a NixOS machine, with 349 paths from a cache and 167 builds for the container alone | 4,532 store paths with 61,607 files, all the same |
| the derivations and sources of the NixOS configuration of a real laptop, a flake (`--instantiate`) | 35,524 store paths with 141,552 files, all the same |
| `--check` of the `hello` that `cache.nixos.org` has | the same bits |
| `nix-store --verify --check-contents` in a store that this has filled | no errors |

If the program is killed at any moment, the store stays good: the next run finds a database that matches the files, and goes on.

## 3. Not There Yet

What is missing is an error or a warning that says so.

- Import from derivation, and the other things that [the evaluator](syntax.md#5-known-differences) does not know.
- Derivations that are content-addressed, impure, or made by other derivations. Those are experimental features of Nix.
- Builds on other machines (`builders`), the store of the machine itself, and its daemon.
- Garbage collection. Nix can do it: `nix-store --store 'local?root=<dir>' --gc` keeps what the links to results need.
- Binary caches at `s3://` and `ssh://`, and NARs that are compressed with lz4, lzma, lzip or compress.
- `post-build-hook`, `pre-build-hook`, `diff-hook`, `build-dir`, `impure-env`, `external-builders`, `allow-new-privileges` and `impersonate-linux-26`.
- The feature `uid-range`, with which a builder has 65,536 users, and derivations with text that is not UTF-8.
- Structured attributes that are nested deeper than 128 levels.
- `min-free`, `max-free`, `auto-optimise-store`, `use-cgroups`, `auto-allocate-uids`, `compress-build-log` and the `fsync` settings do nothing, without a warning. They change no result, only how much space or time it takes.
- A fixed output has the network of the machine, as in Nix. Nix also keeps its builder away from abstract sockets of other programs, with Landlock. This does not.
- A NAR is in memory while it is packed or unpacked, and what binary caches say is asked again in each run.

## 4. Different on Purpose

- **Store:** without `--store` it is in `~/.local/share/bloody-nix/root`, and a warning says so. Only what the result needs gets into it, while Nix writes every derivation that the evaluation sees. Log files are not compressed, and the end of a failed build names the file instead of `nix log`, which would look into another store. The directory of a build, which `--keep-failed` keeps, has the name of the derivation.
- **Sandbox:** there is always one. `sandbox = false` is ignored with a warning, and with `sandbox = relaxed` a derivation that wants none (`__noChroot`) is an error. The inputs are read-only for a builder, also when the user is not root. Store paths in `sandbox-paths` that are missing are fetched.
- **Order:** builds that do not need each other can come in another order than in Nix. After a failure Nix sometimes starts one more build, this does not. It downloads several store paths at the same time.
- **Messages:** an error comes once, where Nix can repeat it. Damaged NARs, signing keys that cannot be read and `builtin:fetchurl` without a URL have words of their own. For the last one Nix only says `map::at`.
- **Binary caches:** the plan already knows that a path has no good signature, or that something that it needs is nowhere, and lists it under those that will be built. A cache that fails is not asked again until the program ends, in Nix it is a minute.
- **`builtin:fetchurl`** refuses `..` in a `file:` URL. As in Nix, it sees no more files than a builder.
