# Architecture

## Layout

```text
bloody-nix/
├── workspace.blood
├── AGENTS.md
├── README.md
├── .agents/
│   ├── hooks.json
│   ├── agents/
│   │   ├── package-migrator.md
│   │   ├── release-notes-reader.md
│   │   ├── upgrade-reviewer.md
│   │   └── upgrade-verifier.md
│   ├── hooks/
│   │   ├── pre_invocation_drift.py
│   │   ├── safety_gate.py
│   │   ├── session_context.py
│   │   └── stop_gate.py
│   ├── rules/
│   │   ├── upgrade-safety.md
│   │   └── zero-drift-and-dedup.md
│   └── skills/
│       ├── blood-code-audit/SKILL.md
│       ├── blood-upgrade/
│       │   ├── SKILL.md
│       │   └── scripts/blood_upgrade_workflow.py
│       ├── bloodyos-dev/SKILL.md
│       ├── debug-blood/SKILL.md
│       ├── plan-and-search/SKILL.md
│       └── port-nix-module/SKILL.md
├── .github/workflows/
│   ├── blood-release-watch.yml
│   ├── ci.yml
│   └── release.yml
├── plugins/blood-upgrade-kit/
├── scripts/
│   ├── check.sh
│   ├── test_suite.sh
│   ├── test_qemu.sh
│   ├── bootstrap_check.sh
│   ├── test_hooks.py
│   ├── verify_stamp.py
│   ├── build_parity.py
│   ├── build_rootfs.sh
│   ├── release_artifacts.sh
│   ├── sync_stats.py
│   ├── coverage_audit.sh
│   ├── debug_diff.py
│   ├── diff_fuzz.py
│   ├── lang_suite.sh
│   ├── nixpkgs_parity.nix
│   ├── nixpkgs_parity.sh
│   ├── upgrade_blood.sh
│   ├── cleanup.sh
│   └── bench.sh
├── spec/
│   ├── builds.md
│   ├── syntax.md
│   └── store-paths.md
├── lib/
│   ├── attrsets.nix
│   ├── lists.nix
│   └── trivial.nix
├── tests/
│   ├── README.md
│   ├── parse/
│   ├── eval/
│   ├── lang/
│   ├── integration/
│   ├── os/
│   └── store/
├── docs/
│   ├── assets/bloody-nix-logo.svg
│   ├── getting-started.md
│   ├── architecture.md
│   ├── benchmarks.md
│   └── roadmap.md
└── crates/
    ├── bloody-nix-build/
    │   ├── package.blood
    │   ├── build.blood
    │   ├── instantiate.blood
    │   ├── main.blood
    │   └── *_tests.blood
    ├── bloody-nix-eval/
    │   ├── package.blood
    │   ├── main.blood
    │   └── *_tests.blood
    ├── bloody-nix-store/
    │   ├── package.blood
    │   ├── build_cmd.blood
    │   ├── main.blood
    │   └── *_tests.blood
    ├── bloody-init/
    │   ├── package.blood
    │   ├── supervisor.blood
    │   ├── main.blood
    │   └── *_tests.blood
    ├── bloody-coreutils/
    │   ├── package.blood
    │   ├── archive_ops.blood
    │   ├── ops.blood
    │   ├── main.blood
    │   └── *_tests.blood
    ├── bloody-switch/
    │   ├── package.blood
    │   ├── etc_builder.blood
    │   ├── generation.blood
    │   ├── native_config.blood
    │   ├── pkg_manifest.blood
    │   ├── main.blood
    │   └── *_tests.blood
    ├── bloody-nix-hash/
    │   ├── package.blood
    │   └── main.blood
    ├── nix-cmd/
    │   ├── package.blood
    │   ├── evaluation.blood
    │   ├── options.blood
    │   ├── remote.blood
    │   ├── settings.blood
    │   └── *_tests.blood
    ├── nix-builder/
    │   ├── package.blood
    │   ├── build_env.blood
    │   ├── environment.blood
    │   ├── linux_sandbox.blood
    │   ├── local_builder.blood
    │   ├── output_scanner.blood
    │   ├── sandbox_plan.blood
    │   ├── sandbox_runner.blood
    │   └── *_tests.blood
    ├── nix-fetchers/
    │   ├── package.blood
    │   ├── archive_fetcher.blood
    │   ├── cache_fetcher.blood
    │   ├── castore.blood
    │   ├── git_attributes.blood
    │   ├── git_fetcher.blood
    │   ├── git_source.blood
    │   ├── lockfile.blood
    │   ├── nar_bridge.blood
    │   ├── remote.blood
    │   ├── tree_cache.blood
    │   ├── unpack.blood
    │   ├── zip_reader.blood
    │   └── *_tests.blood
    ├── nix-expr/
    │   ├── package.blood
    │   ├── ast.blood
    │   ├── attr_path.blood
    │   ├── diagnose.blood
    │   ├── eval_cache.blood
    │   ├── eval_core.blood
    │   ├── eval_error.blood
    │   ├── eval_profiler.blood
    │   ├── eval_profiler_settings.blood
    │   ├── eval_settings.blood
    │   ├── function_trace.blood
    │   ├── get_drvs.blood
    │   ├── json_value.blood
    │   ├── lexer.blood
    │   ├── parser.blood
    │   ├── paths.blood
    │   ├── print_ambiguous.blood
    │   ├── print_literal.blood
    │   ├── search_path.blood
    │   ├── string_context.blood
    │   ├── symbol_table.blood
    │   ├── thunk_eval.blood
    │   ├── value.blood
    │   ├── value_to_xml.blood
    │   ├── fuzz_tests.blood
    │   ├── *_tests.blood
    │   └── vm/
    │       ├── code.blood
    │       ├── command.blood
    │       ├── convert.blood
    │       ├── corepkgs.blood
    │       ├── derivation.blood
    │       ├── downloads.blood
    │       ├── eval.blood
    │       ├── far_repos.blood
    │       ├── files.blood
    │       ├── flake.blood
    │       ├── flakeref.blood
    │       ├── hashes.blood
    │       ├── heap.blood
    │       ├── inputs.blood
    │       ├── json_problem.blood
    │       ├── lexer.blood
    │       ├── lists.blood
    │       ├── lockfile.blood
    │       ├── mounts.blood
    │       ├── objects.blood
    │       ├── packages.blood
    │       ├── parser.blood
    │       ├── paths.blood
    │       ├── prims.blood
    │       ├── print.blood
    │       ├── regex.blood
    │       ├── registry.blood
    │       ├── scope.blood
    │       ├── session.blood
    │       ├── source.blood
    │       ├── state.blood
    │       ├── store.blood
    │       ├── strings.blood
    │       ├── symbols.blood
    │       ├── unparse.blood
    │       ├── value.blood
    │       └── *_tests.blood
    ├── nix-store/
    │   ├── package.blood
    │   ├── binary_cache_store.blood
    │   ├── build_result.blood
    │   ├── common_protocol.blood
    │   ├── content_address.blood
    │   ├── derivation_options.blood
    │   ├── derivations.blood
    │   ├── derived_path.blood
    │   ├── derived_path_map.blood
    │   ├── downstream_placeholder.blood
    │   ├── dummy_store.blood
    │   ├── export_import.blood
    │   ├── http_binary_cache_store.blood
    │   ├── indirect_root_store.blood
    │   ├── local_binary_cache_store.blood
    │   ├── local_fs_store.blood
    │   ├── local_gc.blood
    │   ├── local_overlay_store.blood
    │   ├── machines.blood
    │   ├── make_content_addressed.blood
    │   ├── named_key.blood
    │   ├── names.blood
    │   ├── nar_info.blood
    │   ├── nar_info_disk_cache.blood
    │   ├── output_specs.blood
    │   ├── outputs_query.blood
    │   ├── path_info.blood
    │   ├── path_references.blood
    │   ├── path_with_outputs.blood
    │   ├── profiles.blood
    │   ├── realisation.blood
    │   ├── references.blood
    │   ├── remote_fs_accessor.blood
    │   ├── restricted_store.blood
    │   ├── s3_binary_cache_store.blood
    │   ├── s3_url.blood
    │   ├── serve_protocol.blood
    │   ├── serve_protocol_connection.blood
    │   ├── store_closure.blood
    │   ├── store_db.blood
    │   ├── store_dir_config.blood
    │   ├── store_path.blood
    │   ├── store_reference.blood
    │   ├── store_registration.blood
    │   ├── structured_attrs.blood
    │   ├── worker_protocol.blood
    │   ├── worker_protocol_connection.blood
    │   ├── fuzz_tests.blood
    │   └── *_tests.blood
    ├── nix-store-os/
    │   ├── package.blood
    │   ├── build_job.blood
    │   ├── build_log.blood
    │   ├── eval_cache_sqlite.blood
    │   ├── fetch_url.blood
    │   ├── local_store.blood
    │   ├── mmap_index.blood
    │   ├── nar_info_disk_cache_sqlite.blood
    │   ├── optimise_store.blood
    │   ├── path_locks.blood
    │   ├── plan.blood
    │   ├── realise.blood
    │   ├── sqlite_helpers.blood
    │   ├── sqlite_store.blood
    │   ├── substitute.blood
    │   ├── uds_remote_store.blood
    │   ├── daemon_server.blood
    │   └── *_tests.blood
    ├── nix-util-os/
    │   ├── package.blood
    │   ├── cgroup_os.blood
    │   ├── current_process_os.blood
    │   ├── file_descriptor_os.blood
    │   ├── file_system_at.blood
    │   ├── file_system_os.blood
    │   ├── linux_namespaces.blood
    │   ├── linux_processes_os.blood
    │   ├── posix_fs_canonicalise.blood
    │   ├── processes_os.blood
    │   ├── signals_os.blood
    │   ├── store_files.blood
    │   ├── stream_descriptor.blood
    │   ├── users.blood
    │   └── *_tests.blood
    └── nix-util/
    ├── AGENTS.md
    ├── package.blood
    ├── lib.blood
    ├── alignment.blood
    ├── ansicolor.blood
    ├── args.blood
    ├── async_util.blood
    ├── base16.blood
    ├── base64.blood
    ├── base_nix32.blood
    ├── bump_memory_resource.blood
    ├── bzip2.blood
    ├── caching_source_accessor.blood
    ├── canon_path.blood
    ├── cgroup.blood
    ├── checked_arithmetic.blood
    ├── chunked_vector.blood
    ├── closure.blood
    ├── compression.blood
    ├── compression_algo.blood
    ├── compression_settings.blood
    ├── compute_levels.blood
    ├── config_global.blood
    ├── configuration.blood
    ├── crypto.blood
    ├── current_process.blood
    ├── english.blood
    ├── environment_variables.blood
    ├── error.blood
    ├── executable_path.blood
    ├── exit.blood
    ├── experimental_features.blood
    ├── file_content_address.blood
    ├── file_descriptor.blood
    ├── file_system.blood
    ├── filename.blood
    ├── float_text.blood
    ├── fs_nar.blood
    ├── fs_sink.blood
    ├── git.blood
    ├── hash.blood
    ├── hilite.blood
    ├── json_utils.blood
    ├── library_versions.blood
    ├── library_versions_init.blood
    ├── logging.blood
    ├── lru_cache.blood
    ├── memo.blood
    ├── memory_source_accessor.blood
    ├── memory_source_accessor_json.blood
    ├── merkle_files.blood
    ├── mounted_source_accessor.blood
    ├── nar.blood
    ├── nar_accessor.blood
    ├── nar_cache.blood
    ├── nar_listing.blood
    ├── os_canon_path.blood
    ├── os_filename.blood
    ├── pool.blood
    ├── pos_idx.blood
    ├── pos_table.blood
    ├── position.blood
    ├── posix_source_accessor.blood
    ├── processes.blood
    ├── regex_util.blood
    ├── repair_flag.blood
    ├── serialise.blood
    ├── signals.blood
    ├── sort.blood
    ├── source_accessor.blood
    ├── source_path.blood
    ├── split.blood
    ├── strings.blood
    ├── suggestions.blood
    ├── table.blood
    ├── tar_writer.blood
    ├── tarfile.blood
    ├── terminal.blood
    ├── thread_pool.blood
    ├── topo_sort.blood
    ├── union_source_accessor.blood
    ├── unix_domain_socket.blood
    ├── url.blood
    ├── users.blood
    ├── util.blood
    ├── with_top.blood
    ├── xml_writer.blood
    ├── zipfile.blood
    └── *_tests.blood
```

## The evaluator: `nix_expr.vm`

`bloody-nix-eval`, `bloody-nix-build`, `bloody-nix-store build` and `bloody-switch` evaluate Nix with the modules in `crates/nix-expr/vm/`. The older `lexer`, `parser`, `ast` and `eval_core` next to them are only used by tests.

| Step | Modules | What happens |
|---|---|---|
| Parse | `source`, `lexer`, `parser` | One pass over the text writes 16-byte nodes with names in them |
| Bind | `scope` | Once for each file: every name becomes a slot some environments up, a constant or a `with` lookup. Unknown names are errors here, as in Nix |
| Evaluate | `eval`, `prims`, `lists`, `strings`, `regex`, `convert`, `files`, `derivation` | `eval` runs a node, `force` evaluates a cell of the heap and stores the value there |
| Fetch | `flakeref`, `registry`, `inputs`, `downloads`, `far_repos`, `mounts`, `flake`, `lockfile`, `command` | [Flakes](#flakes-and-downloads), `fetchTree` and the like |
| Show | `print`, `unparse`, `session`, `value` | Values, expressions and errors in the words of Nix |
| Build | `packages`, `objects` | Which derivations a value has, and how to make what they need, for [builds](#builds) |

- **Values** are 64-bit words in one growing array (`heap`). Small integers, closures and unevaluated expressions fit in the word, so a binding, an argument or a list element costs 8 bytes. Nothing is freed before the evaluation ends. For a package or a NixOS system that still takes less memory than Nix with its collector ([benchmarks](benchmarks.md)).
- **Identity.** Nix compares the addresses of values before their contents, so that `let f = x: x; in [ f ] == [ f ]` is true. Lists, sets and functions therefore stay in the cell they were made in, and copies refer to it.
- **Laziness.** `<CODE>` and `«thunk»` show what has not been evaluated. Functions, `{ }` and constants such as `builtins.true` could be made at once, but Nix does it when something needs them, so they are unevaluated cells too (`LATE` in `code`).
- **Order.** The attributes of a set are in the order in which their names were first seen, not in alphabetical order. A program can notice that through `builtins.deepSeq` and which error comes first, so `symbols` has the names that Nix makes at the start.
- **Errors.** A value that failed keeps its error, as since Nix 2.34. The text is only made when something needs it.
- **Files and the store.** Nothing is written to the store, like in `nix-instantiate --eval`: `store`, `derivation` and `files` compute what the paths would be, and reading one that is not there is an error, not `false` from `pathExists`. A program that builds something calls `Vm.keep_objects` first. Then `objects` remembers how to make the files for these paths, and the program writes those that it needs. `paths` resolves symbolic links itself, because the messages of Nix depend on it.
- **Settings.** The evaluator itself reads neither `nix.conf` nor the environment: `crates/nix-cmd/settings.blood` does, and sets what matters here (`Vm.set_search_path`, `set_store_dir`, `set_system`, `override_flake`, `Vm.fetch` and some other fields).
- **Limits.** Function calls can nest 10,000 deep, as in Nix, or as `--max-call-depth` says. `bloody-nix-eval` and `bloody-nix-build` evaluate on a thread of their own with a stack of 1 GiB, of which only the used part takes memory.

What differs from Nix 2.35.6 on purpose is in [spec/syntax.md](../spec/syntax.md#5-known-differences).

### Flakes and downloads

`getFlake`, `--flake`, `fetchTree`, `fetchGit`, `fetchTarball` and `fetchurl` lead to files in up to four steps:

| Step | Modules | What happens |
|---|---|---|
| Name | `flakeref`, `registry`, `command` | `github:NixOS/nixpkgs`, `.#hello` or a set becomes an input: a map of attributes, as in Nix. A registry says what `nixpkgs` alone stands for |
| Fetch | `inputs`, `downloads`, `far_repos` | The input leads to a directory with its files, and gets the attributes that lock it, such as `rev` and `narHash` |
| Mount | `mounts` | The directory appears at the store path that the input has in Nix |
| Flake | `flake`, `lockfile` | `flake.nix` and `flake.lock` say what the inputs are. Then Nix's own `call-flake.nix`, which is in `corepkgs`, calls the outputs, so that an input is only fetched when something uses it |

- **Nothing is copied.** Nix copies every input to its store. Here a directory on this machine stays where it is, and what was downloaded stays in the cache: `mounts` leads the store path there. So flakes work without a store that can be written.
- **Git.** `nix_fetchers.git_source` reads the index and the commits of a repository itself. Of a work tree, only the files that Git knows count, and `mounts` hides the others. `git_attributes` says what has `export-ignore`. It follows libgit2, which Nix uses and which does not always agree with `git archive`. Whether a work tree is dirty follows libgit2 too, and not `git status`: submodules never count, and a file with another size than in the index always does.
- **Other machines.** The evaluator asks the service `nix_fetchers.remote.Remote` for what is not on this machine, and a program decides what is behind it. For `bloody-nix-eval` and `bloody-nix-build` these are the programs `curl` and `git` (`crates/nix-cmd/remote.blood`), so nothing in this repository has to know about TLS. `curl` gets its options through a pipe, because everybody on a machine can see the arguments of a program and a URL can have a password. The other programs and the tests use `Remote.None`, which refuses.
- **Cache.** `nix_fetchers.tree_cache` keeps the files by their hash, what is known about an input, and copies of repositories. It is in `~/.cache/bloody-nix`, or where `$XDG_CACHE_HOME` says, and all of it can be deleted. Nix has another one with paths in its store, and neither reads that of the other.
- **Archives.** `nix_fetchers.unpack` reads tar files, compressed or not, and `zip_reader` zip files. The hash of an archive's files is in lock files, so they have to be exactly those that libarchive gives to Nix. It has rules for everything that two programs could understand differently: a name that comes twice, headers in an unusual order, a directory at the end of a zip file that says something else than the headers in front of the files, or no directory because the name of the archive does not end with `.zip`. Nothing is written outside of the directory, and a damaged archive is an error instead of a part of the files.
- **Pure and restricted evaluation.** `mounts` also knows which paths can be read then: inputs, and what something allowed before.
- **Lock files** are only read. If one is missing or does not fit to the `flake.nix`, the missing inputs are looked up and the result is forgotten afterwards, with the warning that Nix has for `--no-write-lock-file`.

## Builds

`bloody-nix-build` does what `nix-build` does, with a store of its own. [spec/builds.md](../spec/builds.md) says how well, and what differs.

| Step | Modules | What happens |
|---|---|---|
| Evaluate | `nix_cmd`, `nix_expr.vm` | Options and settings say what to evaluate, and `Vm.packages` finds the derivations in the value |
| Write | `bloody_nix_build.instantiate`, `nix_expr.vm.objects` | The derivations get into the store with everything that they need: other derivations, sources and texts |
| Plan | `nix_store_os.plan` | What binary caches have, and what is left to build |
| Fetch | `nix_store_os.substitute` | Store paths come from binary caches, after a look at their signatures and hashes |
| Build | `nix_store_os.realise`, `build_job`, `build_log`, `fetch_url` | One job for each derivation, those first that others need, and several next to each other |
| Run | `nix_builder.environment`, `linux_sandbox` | The builder gets its variables, its files and a sandbox |
| Register | `nix_store_os.realise`, `local_store`, `nix_util_os.store_files` | The outputs are compared with the rules of the derivation, and get into the store and its database |

- **The store** is a directory with the layout and the database of Nix, so Nix can use it too, with `--store 'local?root=<dir>'`. The store of the machine itself is refused: nobody should trust it to a program as young as this one. While `bloody-nix-build` uses a store it holds the lock `db/big-lock`, for which Nix waits.
- **One thread uses the database.** A job knows everything from the start, and gives back what it has made. Something is registered when its files are complete, so a program that is killed can leave files that nobody knows, but no path in the database without its files.
- **Only what is needed.** Nix writes every derivation that an evaluation sees. Here, those get into the store that the result needs.
- **The sandbox** is that of Nix, but Blood has no calls for namespaces and mounts, and this repository has no C. So the programs of util-linux do that part: `unshare`, `nsenter`, `mount`, `umount`, `pivot_root`, `setpriv`, `setsid`, `setarch` and `prlimit`. Between them the program starts itself again, with `__sandbox` as its first argument. Each step becomes the next one, until the builder is process 1 of its own namespaces. Nobody has to be root for that. If the program dies, so does everything in the sandbox.
- **Older parts.** `bloody-nix-store build` and the daemon still use `build_env`, `sandbox_plan`, `sandbox_runner` and `local_builder`, which came first and know less: no filter for system calls, no time limits, no rules for outputs, and only a part of `__structuredAttrs`.
- **Binary caches** are asked for all store paths at once that are equally far from the result, because each question takes its time. The files come through the service `Remote`, as for [flakes](#flakes-and-downloads). A NAR is unpacked straight from memory to files, without a tree in between.
- **`builtin:fetchurl`**, with which nixpkgs starts from nothing, is a build without a builder: `fetch_url` downloads the file. It sees no more of the machine than a builder.
- **Words.** The plan, the errors, the exit codes and the log files are those of Nix.

## Conventions

- One upstream unit maps to one snake_case `.blood` module with a sibling `*_tests.blood`.
- Every module header cites its upstream `src/libutil/` source and lists any deferred/C++-only items.
- Malformed input returns typed Blood errors instead of throwing exceptions or hitting `assert`.
- Shared wire helpers live in one module (e.g., `nar.blood` exports zero-copy readers reused by `nar_listing.blood`).
- Hashes, NARs, Git objects, Ed25519 signatures, and CLI outputs are cross-checked against `nix 2.35.6`, `git`, and RFC vectors.

## Intentional Differences from C++

| Module | C++ Behavior | Blood Behavior |
|---|---|---|
| `base16.decode` | `assert`s even length | Fails with `FormatErrorKind.OddLength` |
| `base_nix32.encoded_len(0)` | `size_t` underflow on `0 * 8 - 1` | Returns `0` |
| `base_nix32.encode` / `decode` | Unchecked `8 - j` shift when `j == 0` | Guards `j == 0` against `u8` shift-by-8 trap |
| `canon_path.pop` / `remove_prefix` | `assert` on root / non-prefix | Fails with `BadCanonPathKind.IsRoot` / `.NotWithin` |
| `canon_path.parse` / `parse_from` | Checks NUL bytes after canonicalizing | Checks NUL bytes first; reports exact byte index `at` |
| `canon_path` `canon_bytes` | Erases from `std::string` buffer | `(start, end)` slice stack (`O(1)` pop, single output alloc) |
| `suggestions` | ANSI-only `to_string` | Both `format_plain` and `format_ansi` (via `ansicolor` + `terminal`) |
| `table.format_table` | `assert`s uniform row widths | Fails with `TableError.RaggedRow` |
| `hilite.hilite_matches` | Takes `boost::smatch` regex matches | Takes byte `Span { start, len }` ranges |
| `xml_writer.XmlWriter` | `assert`s open/unclosed state | Fails with `XmlError.AlreadyClosed` / `.NoOpenElement` |
| `position.Origin.File` | Reads via `SourcePath::readFile()` | Carries optional inline content until FS accessors exist |
| `pos_table.PosTable` | `Sync<...>` mutex + `LRUCache`; empty origins collide on `emplace` | Single-threaded `Map<u64, Vec<u64>>`; empty origins advance offset by 1 with overflow guards |
| `strings` | `StringViewHash`, `basic*` templates | Omitted (C++-only) |
| `json_utils` | `ptrToOwned`, rvalue `= delete`, `adl_serializer<optional>` | Omitted (`std.Json` handles `Option<T>`) |
| `filename` | `FilenameView`, `""_filename`, `fromStringAsserting` | Omitted (`str` borrows natively; `parse` returns `BadFilename`) |
| `xml_writer` | `XMLOpenElement` RAII guard | Omitted (use `defer` in Blood) |
| `checked_arithmetic` | `Checked<T>` template wrapper | Free functions for `i64` / `u64` |
| `experimental_features` | `operator<<`, `json_avoids_null` | Omitted (C++-only; use `show_feature`) |
| `serialise` | `Fd*`/`Buffered*`/`Tee*`/`SizedSource`/`LengthSource`/`Lambda*`/`ChainSource`/coroutine adapters | Deferred (OS FDs / Boost.Coroutine2); wire framing + `FramedWriter`/`decode_framed` ported |
| `url` | Boost.URL errors, `operator<<`, Windows drive letters | Typed `BadUrlKind`; Unix paths; RFC 3986 parser + `fix_git_url` + `parse_url_relative` |
| `hash` | `HashSink` streaming, `Hash::random`, `xpSettings` gating | `std.crypto.{md5,sha1,sha256,sha512}` + `std.hash.Blake3` (zero FFI, infallible `hash_bytes`/`hash_str`); `:` before `-` precedence + `AlgoMismatch` |
| `nar` | macOS `use-case-hack` | Pure `nix-archive-1` dump/parse/hash over `NarNode` with shared zero-copy readers and `TrailingBytes` rejection |
| `file_content_address` | OS `SourcePath` / `FileSystemObjectSink` overloads | In-memory `NarNode` dispatch for `flat`, `nar`, and `git` |
| `nar_listing` | `SourceAccessor` overloads | Zero-copy `parse_nar_listing` reusing `nix_util.nar` helpers (`TrailingBytes` rejected), `list_nar_deep`/`shallow` |
| `merkle_files` | `DirectorySink` abstract class | `Mode`, `decode_mode`, `mode_octal`, `TreeEntry` |
| `git` | OS `SourcePath` / `DirectorySink` overloads | Blob/tree dump, parse (`DuplicateEntry` rejected), hash, `convert_mode`, `parse_ls_remote_line` |
| `environment_variables` | Mutates global `environ` | Reads via `std.sys.Env` capability; pure `EnvMap` helpers (`clear_env_map`, `replace_env_map`) |
| `terminal` | Static `cached[2]`, global `Sync<winsize>` cache, `ptsname_r`, full `widechar_width.h` | Live `should_ansi` evaluation; direct `std.sys.Tty.winsize(fd)`; `getPtsName` deferred; compact Unicode 16 ranges |
| `error` / `system-error` | `BaseError` exception hierarchy, `throwClone`, `handleExceptions`, `panic`, `unreachable`, `errno`/`WinError`, by-value `tracesSeen` bug | Typed `ErrorInfo`/`ErrorKind`/`SystemError` (`std.sys.IoKind`); `mut seen` clears duplicate set after `>5` omitted frames as documented; `ErrorFormatOpts` replaces env static |
| `source_accessor` | Virtual base class, atomic `number`, `enable_shared_from_this`, `OsCanonPath` errors | Shared value types (`FileType`, `Stat`, `DirEntry`, `AccessorError`, `PathDisplay`) |
| `memory_source_accessor` | Separate `fso::VariantT`, `MemorySink` callbacks, JSON characterization glue | Reuses sorted `nix_util.nar.NarNode` directly (zero-copy `hash_path`); `create_*_strict`; `resolve_symlinks` limit 1024 |
| `nar_accessor` | `seekableGetNarBytes(path \| fd)` OS wrappers | Backing NAR buffer + metadata-only modes; overflow-guarded bulk range reads; consistent `show_path` errors |
| `configuration` | `config-global.cc` singleton, `Args` bridge, FS `include` expansion, `created == 123` sentinel | `parse_config_directives` emits `Assign`/`Include`; `Config` handles aliases, `extra-` append, `experimental-features` first pass, `NIX_PATH` skip, `to_key_value` |
| `crypto` | OpenSSL `EVP_PKEY` virtual classes, nlohmann JSON | Blood `std.crypto.ed25519` (zero FFI); preserves seed/public-key mismatch check (arXiv:2308.15009) + named `name:base64` helpers |
| `fs_nar` / `bloody-nix-hash` | C++ `dumpPath(fs::path)` + `nix hash` | Recursive `std.sys.Fs` traversal + 376 KB pure-Blood CLI (`file`, `path`, `convert`; 13/13 vs `nix 2.35.6`) |
| `config_global` | Global static `GlobalConfig::Register`, `convertToArgs`, JSON | Explicit `GlobalConfig` multi-config registry; rejects `\n` in `to_key_value` instead of `assert` |
| `nar_cache` | On-disk `.ls`/`.nar` JSON cache + `Sync` | In-memory `Hash -> NarAccessor` cache (`get_or_insert<E>`, `insert_nar_bytes`) |
| `logging` / `tee-logger` | Global `logger` ptr, `Activity` RAII, `ProgressBar` TTY, `handleJSONLogMessage` | Exact `ActivityType`/`ResultType` wire IDs, `@nix` JSON encoders, `MemoryLogger`, `TeeLogger` (stdout to first logger only) |
| `args` | Virtual `Args`/`MultiCommand`/`RootArgs` dispatch, `glob`, `ifstream` shebang | Exact `parse_shebang_content` state machine, `expand_compound_flags`, `Completion`, `needs_completion` |
| `compression` | Compressing with `bzip2`, streaming `CompressionSink` | Pure-Blood `std.compress.gzip` + `std.compress.zstd` + `pkg/brotli` + `pkg/xz` (zero FFI) with `max_out` limit; `bzip2` is only unpacked; others fail `UnsupportedAlgo` |
| `bzip2` | `libbz2` C FFI | Only unpacks, block by block, for `nix_fetchers.unpack` and `compression`. "Randomised" blocks, which nothing has written since 1997, are refused |
| `fs_sink` | `*at`-FD traversal, `fchmod`, `RestoreSinkHooks`, `preallocate-contents`, virtual vtables | Zero-FFI `std.sys.Fs` (`OpenHow.CreateNew`, `create_dir_mode`, `symlink`, `sync`), `RegularFileSink`, `NullFileSystemObjectSink`, `MemorySink` |
| `file_descriptor` | `retryOnBlock`/`poll`, `fcntl`, `Pipe`/`SelfPipe`, `dupDescriptor`, `closeExtraFDs`, `copy_file_range`, `pty` `EIO` (deferred to Phase 6.2) | Zero-FFI `std.sys.Fs` (`read_full`, binary-safe `read_line`, `write_full`/`write_line`, `drain_fd`, `read_file`, 64 KiB `copy_fd_range`, `open_null_fd`, `sync_descriptor`) + shared `error.io_kind_label` |
| `file_system` | `chmod`/`chmodIfNeeded`/`chown`, `getcwd` fallback, `setWriteTime`, `O_TMPFILE`/`mkstemp`/`getpid`, `AutoDelete` RAII | Zero-FFI `std.sys.Fs` (`base_name_of`, `is_in_dir`, `canon_path` w/ symlink limit 1024, `abs_path`, `replace_symlink`, `recursive_sync`, `copy_file`, `delete_path`) |
| `posix_source_accessor` | `*at`-FD handle LRU cache (`RLIMIT_NOFILE`), `trackLastModified`, `FailedFSSourceAccessor`, `O_PATH` mode-`0111` fallback | Zero-FFI `std.sys.Fs` directory/file/symlink roots with explicit intermediate `SymlinkNotAllowed` checks |
| `tarfile` | `libarchive` C FFI, zip archives, `bzip2`/`xz`/`lzma`/`lz4`/`lzip`/`compress`, `mac-ext`, coroutine unwind | Pure-Blood USTAR / GNU `@LongLink` / PAX `path=` reader, checksum check, `..`/abs rejection, hardlinks, `.tar.gz`/`.tar.zst` via `compression` |
| `compression_settings` | `BaseSetting<T>` templates, `NLOHMANN_JSON_SERIALIZE_ENUM` | Typed `parse`/`show` helpers reusing `compression_algo` |
| `caching_source_accessor` | `boost::concurrent_flat_map`, virtual `SourceAccessor` | Positive `lstat`/`read_link` `Map` cache (`get_cloned`) over `PosixSourceAccessor` |
| `mounted_source_accessor` | `boost::concurrent_flat_map`, `assert` on root mount | Deepest-prefix mount table returning `AccessorError` when root missing |
| `union_source_accessor` | Virtual `ref<SourceAccessor>` | First-wins overlay over `Vec<MemorySourceAccessor>` with non-overriding `read_directory` |
| `source_path` | `assert` on `parent()` at root, virtual accessor ref | Pairs `PosixSourceAccessor` + `CanonPath`; `parent()` returns `Option<SourcePath>` |
| `alignment` | `assert` on non-power-of-two alignment | Typed `AlignmentError` (`NotPowerOfTwo`, `Overflow`) for `u8`/`u32`/`u64` |
| `split` | In-place `string_view&` mutation | Pure functions returning `Option<(str, str)>` / `Option<str>` |
| `topo_sort` | `std::set` / `std::variant` template | Deduplicated reverse-topological sort over `str` nodes with `Cycle { path, parent }` |
| `repair_flag` | `enum RepairFlag : bool` | Typed `RepairFlag { NoRepair, Repair }` |
| `compute_levels` | `libcpuid` feature detection | No-`libcpuid` `#else` branch returning empty `Vec<str>` |
| `lru_cache` | Doubly-linked list + hash map | Single-threaded `Vec<LruEntry<V>>` ordered oldest -> newest with `get`/`upsert` promotion |
| `memo` | Thread-safe `std::call_once` | Single-threaded `Memo<T>` cell (`call_once` variant deferred to Phase 6.3) |
| `os_canon_path` | `assert` on invalid input or empty `pop()` | Typed `OsCanonPathError` (`AbsolutePath`, `InvalidComponent`, `EmptyPath`) |
| `os_filename` | `std::wstring` on Windows | Reuses `nix_util.filename` directly over UTF-8 Unix strings |
| `sort` | C++ iterator/comparator templates | Generic PeekSort (`[T]`, `less` closure) plus insertion sort and monotonic run helpers |
| `util` | `initLibUtil`, `stringsToCharPtrs`, exception-ignore helpers, `string2Float` | Pure utilities ported; OpenSSL/Winsock init, C argv marshaling, exception unwinding, and `string2Float` omitted/deferred |
| `with_top` | `std::optional`-based `WithTop<T>` | Enum `WithTop<T> { Value { v }, Top }` with `cmp_i64`/`min_i64`/`cmp_u64`/`min_u64` |
| `chunked_vector` | Atomic `size_`, CAS `ensureChunk`, cache-line alignment | Single-threaded chunked storage with runtime checked `ChunkSize`/`MaxChunks` and typed `ChunkedVectorError` (concurrency deferred to Phase 6.3) |
| `pool` | `Sync<State>` mutex, `condition_variable` wait, RAII handle | Single-threaded pool with explicit `with_resource`/`release`/`is_quiescent` and `PoolError.Exhausted` (concurrency deferred to Phase 6.3) |
| `exit` | `Exit` subclass of `std::exception` | Typed `@derive(Copy, Eq, Show) pub struct Exit { status: i32 }` |
| `library_versions` | Global singleton / static constructor registration | Explicit `LibraryVersionRegistry` backed by `std.BTreeMap<str, str>` (`emplace` first-registration-wins) |
| `executable_path` | Windows `;`, `assert` on `/`, `lexically_normal()` | POSIX `:` only, fails `ContainsSlash`, predicate `is_executable`, returns `join_path(dir, exe)` |
| `library_versions_init` | Registers C/C++ libs (`libblake3`, `libcrypto`, `libarchive`, `boost`, etc.) | Registers pure-Blood zero-FFI equivalents (`blood_blake3`, `blood_crypto`, `blood_gzip`, `blood_zstd`, `blood_tar`) |
| `users` / `xdg-dirs` | `getpwuid_r` fallback, `getUserName`, `isRootUser`, `getEnvOs` empty-present, `path / "/foo"` escape | Zero-FFI `std.sys.Env` subset using `get_env_non_empty` (empty treated as unset); `expand_tilde` collapses extra `/` after `~/`; POSIX lookups deferred to `nix_util_os` |
| `cgroup` | `getmntent` wrapper, `destroyCgroup` (`kill`/`rmdir`/sleep) | Pure parsers (`parse_cgroup2_mount`, `parse_cgroups`, `parse_cgroup_stats`, `parse_cpu_max`; strict `[0-9]+`, rejects leading `+`) + `get_cgroup_stats`; `destroyCgroup` deferred to `nix_util_os` |
| `pos_idx` | `PosIdx` friend classes + `std::hash<PosIdx>` | `@derive(Copy, Eq, Ord, Hash, Show) pub struct PosIdx { pub id: u32 }` with `NO_POS`, `is_valid`, `hash_u64` |
| `signals` | Global `_isInterrupted`, `startSignalHandlerThread`, `sigprocmask` | Explicit `InterruptState` token table + `std.sys.Signals` watcher helpers (tested via `std.sys.Signals.Test`); signal thread/`sigprocmask` deferred to `nix_util_os` |
| `processes` | `Pid` (`killpg`/`killTimeout`), `startProcess` (`fork`/`clone`), `killUser`, `FdRedirection`, `uid`/`gid` | Zero-FFI `std.sys.Process` runner (`sh_program`, `status_ok`, `status_to_string`, `run_program`, `run_program_stdout`, typed `ExecError`); POSIX `Pid`/`fork` deferred to `nix_util_os` |
| `unix_domain_socket` | `SCM_RIGHTS` FD passing, `/proc/self/fd`/fork+chdir long-path fallback | Zero-FFI `std.sys.Unix` (`create_listening_socket`, `connect`, `accept`, `pair`, `pair_nonblocking`, `peer_credentials`) with `MAX_SUN_PATH = 107` check |
| `current_process` | `restoreProcessContext` (`restoreSignals`, `restoreMountNamespace`, `setrlimit`) | Zero-FFI `std.sys.Process` (`get_pid`, `get_self_exe`) and `get_max_cpu` reusing `nix_util.cgroup` parsers |
| `closure` | Boost.Asio coroutines/strands (`maxConcurrent = 1024`) | Synchronous iterative BFS worklist + `std.BTreeMap<str, bool>` returning sorted reachable closure (`compute_closure<E>`, `compute_closure_map`) |
| `async_util` | `std::exception_ptr` + Boost.Asio `error_code` | Typed `AsyncErrorKind` (`OperationAborted`, `ChannelCancelled`, `Interrupted`, `Cancelled`, `Other`) + `classify_signal_error` |
| `memory_source_accessor_json` | `nlohmann::adl_serializer` specializations | Explicit `nar_node_*`, `nar_listing_*`, `shallow_nar_listing_*` JSON codecs reusing `json_utils` + `filename.parse`; collapses `narOffset: 0` to `None` |
| `nix_util_os.file_system_at` | `openat2`, `fchmodat2`, `memfd_create` | Isolated in `nix_util_os` (`ffi: Ffi { symbols: [] }`) using linear `std.os.DirFd`; iterative `open_dir_at_nofollow` walk + `AT_SYMLINK_NOFOLLOW` `fstatat` check |
| `nix_util_os.stream_descriptor` | Boost.Asio `awaitable<void>` / cancellation | Isolated in `nix_util_os` using linear `AutoCloseStreamFd` wrapping `std.os.Fd`; synchronous `4096`-byte `drain_fd`, `read_exact_fd`, `write_all_fd`, `EINTR` retry, `max_bytes` guard |
| `nix_util_os.linux_namespaces` | `unshare(CLONE_NEWNS)`, `mount(2)`, `setns(2)`, live `CLONE_NEWUSER` fork probe | Linux namespace/mount constants (verified vs glibc), `statvfs -> mount(2)` flag translation, private-mount-ns remount guard, live `/proc` namespace probe (executed via `nix_builder.sandbox_runner`) |
| `nix_builder.sandbox_runner` | In-process `clone(2)` + `pivot_root(2)` syscalls | Executes `sandbox_plan.SandboxSpec` via `unshare` (`-r -U -m --propagation private -u -i -p -f`, `-n` for `HermeticOffline`), read-only `/nix/store` + declared inputs, writable `/build` + `/outputs`, minimal `/proc` & `/dev`, `pivot_root` + lazy unmount (or `chroot` fallback); fails closed with `SandboxError.Unavailable` |
| `nix_store_os.uds_remote_store` | `STDERR_READ` / `STDERR_WRITE` build-hook callbacks, `AddIndirectRoot` | Isolated in `nix_store_os` using `std.sys.Unix.connect` + linear `DaemonConn`; live `worker_protocol` v1.38 handshake, `STDERR_*` loop, `IsValidPath`, `QueryPathInfo`, `QueryValidPaths`, `AddTempRoot`, streaming `NarFromPath` verified vs `nix-daemon 2.35.6` |
| `nix_store_os.sqlite_helpers` | Repeated `sqlite3_column_*` calls | Shared typed `bsqlite.RowSet` cell decoders (`cell_str`, `cell_opt_str`, `cell_i64`, `cell_opt_i64`) reused by all 3 SQLite store modules |
| `nix_store_os.nar_info_disk_cache_sqlite` | `sqlite3` C FFI + `Sync<State>` | On-disk `binary-cache-v8.sqlite` (`BinaryCaches`, `NARs`, `BuildTrace`, `LastPurge`) powered by pure-Blood `bsqlite` (zero C FFI); reuses `nix_store.nar_info_disk_cache` TTLs and purge floors |
| `nix_store_os.eval_cache_sqlite` | `sqlite3` C FFI + `Sync<State>` | On-disk `eval-cache-v6` `Attributes` table powered by pure-Blood `bsqlite` (zero C FFI); exact `context` (`' '`) & `ListOfStrings` (`'\t'`) encodings, reuses `nix_expr.eval_cache` `AttrType`/`CachedValue` |
| `nix_store.store_path` | `StorePath::random` | Zero-FFI `nix_store` crate; exact `check_name`/`parse`/`from_hash`/`is_derivation` rules |
| `nix_store.content_address` | `Xp::GitHashing` gate | Zero-FFI `ContentAddressMethod`, `ContentAddress`, `StoreReferences`, `ContentAddressWithReferences` |
| `nix_store.store_dir_config` | `computeStorePath` FS overload | Zero-FFI store path hashing (`make_store_path`, `make_output_path`, `make_fixed_output_path_from_ca`); matches `nix 2.35.6` `builtins.toFile` |
| `nix_store.path_info` | JSON V1-V3 codecs | Zero-FFI `ValidPathInfo`, `fingerprint`, Ed25519 `sign`/`check_signatures` (reusing `nix_util.crypto`), `is_content_addressed` |
| `nix_store.nar_info` | JSON V1/V2 codecs | Full `.narinfo` parser/serializer with line-numbered errors, `bzip2` default, `unknown-deriver`, Ed25519 verification |
| `nix_store.derivations` | `DrvWithVersion("xp-dyn-drv")`, masked inputs, JSON codecs | Traditional `Derive(...)` ATerm parser/serializer (all 5 output kinds, monotonic/escape/trailing checks, `.drv` store path hash); matches real `nix 2.35.6` `.drv` byte-for-byte |
| `nix_store.outputs_spec` | nlohmann JSON serializers | `OutputsSpec` (`All`, sorted `Names`, `union_with`, `is_subset_of`) and `ExtendedOutputsSpec` (`^` caret parsing) |
| `nix_store.store_reference` | Unbracketed IPv6 ZoneID shim, JSON serializers | `Auto`/`Daemon`/`Local`/`Specified` URI + query parsing reusing `nix_util.url` |
| `nix_store.downstream_placeholder` | `DrvRef` JSON serializers | `DownstreamPlaceholder` (`unknown_ca_output`, `unknown_derivation`, `render`) |
| `nix_store.realisation` | JSON `fingerprint`/`sign`/`checkSignatures` | `DrvOutput` (`parse`, `render`, `to_str`), `Realisation`, `RealisedPath` |
| `nix_store.build_result` | nlohmann JSON serializers | `SuccessStatus`, `FailureStatus`, `ExitStatusFlags` exact bitmask (`1`/`100`/`101`/`102`/`104`), `BuildResult` |
| `nix_store.path_references` | Streaming `TeeSink` OS overload | Zero-FFI `scan_bytes`, `scan_nar` (reusing `nix_util.nar.dump_node_archive`), `scan_deep` |
| `nix_store.path_with_outputs` | `followLinksToStorePathWithOutputs` | Zero-FFI `StorePathWithOutputs` (`!` split, sorted dedup outputs, round-trip) |
| `nix_expr.search_path` | — | Zero-FFI `LookupPath` / `Prefix` (`NIX_PATH` parsing + `/` boundary matching) |
| `nix_expr.symbol_table` | `BumpMemoryResource` + `concurrent_flat_set` | Single-threaded interning `SymbolTable` with 1-based `Symbol` + `NO_SYMBOL` sentinel |
| `nix_expr.print_literal` | `*(i + 1)` without end check | Guards `i + 1 < bv.len()` on `\${` escaping; exact `is_reserved_keyword`/`is_var_name`/`print_identifier` |
| `nix_expr.attr_path` | `findAlongAttrPath` (needs `EvalState`) | `parse` (dotted + double-quoted segments, unclosed quote error) + `format` reusing `print_identifier` |
| `nix_expr.lexer` | `${...}` antiquotation, URI/path literals | Zero-FFI tokenizer with 1-based `(line, col)` spans, comments, keywords, ints/floats, strings, indented `''...''`, `<spath>`, ops |
| `nix_expr.value` | Thunks, closures, GC | Strict `Value` enum (`Null`/`Bool`/`Int`/`Float`/`Str`/`Path`/`List`/`Attrs`), `type_name`, `attr_get`, canonical `print` |
| `nix_expr.eval_core` | Lazy thunks, lambdas, `with`, `inherit`, primops | Strict reference oracle kept for dual-engine differential checks (`bloody-nix-eval` runs on `nix_expr.vm`) |
| `nix_expr.string_context` | `NixStringContextElem` raw variant + `xpSettings` global | Zero-FFI `Opaque`/`DrvDeep`/`Built` reusing `nix_store.derived_path.SingleDerivedPath` + sorted deduplicated `StringContext` |
| `nix_expr.ast` + `nix_expr.parser` | Bison `parser.y` + heap `Expr*` tree | Flat arena-indexed `Ast` (`ExprId = u32`) with exact `Span` per node; single-pass parse of `${...}` string interpolations & lambda bodies; shared `dedent_indented` |
| `nix_expr.thunk_eval` | `EvalState` | The interface of `nix_expr.vm` for the other crates: `eval_str_lazy`, `eval_str_lazy_fs`, `eval_file_lazy`, with the result as a `value.Value` |
| `nix_expr.vm` | Boehm-GC `Value` thunks & `Env*` linked list | The evaluator, see [below](#the-evaluator-nix_exprvm) |
| `nix_expr.json_value` | Store path copying context | `from_json`/`to_json` matching Nix `i64` range, NUL-byte rejection, and sorted keys |

## Toolchain Notes

- Verified with Blood `0.0.26 (#9278c48e)` on NixOS-WSL (parity ref `nix 2.35.6`, host `nix 2.36.1+1`, `clang 23.1.7`, `glibc 2.44`, `binutils 2.46`).
- Run `./scripts/check.sh` before finishing any change (`blood check && blood lint && BLOOD_TEST_VM=1 blood test --release && blood test --engine native --release`).
