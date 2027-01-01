# Nix Syntax Specification (`bloody-nix`)

Reference specification of the Nix expression language implemented in [`crates/nix-expr/`](../crates/nix-expr/). Grounded in upstream `NixOS/nix` (`1e58ec10a440517a3ff81decac8d501f369ac3d6`) `src/libexpr/parser/lexer.cc`, `parser.y`, and verified differentially against `nix 2.35.6`.

## 1. Lexical Rules (`crates/nix-expr/vm/lexer.blood`)

- **Whitespace:** space (`' '`), tab (`'\t'`), LF (`'\n'`), CR (`'\r'`).
- **Comments:** `# ... \n` line comments and `/* ... */` block comments.
- **Positions:** Every node has the byte offset where it starts. The 1-based line and column are only computed for a message.
- **Identifiers & Keywords:** `[A-Za-z_][A-Za-z0-9_'-]*`; keywords `if`, `then`, `else`, `assert`, `with`, `let`, `in`, `rec`, `inherit`. `or` is only a keyword after a selection, elsewhere it is a name.
- **Numbers:** Signed `i64` integers (an error on overflow) and floats (`1.5`, `1.`, `.5`, each with an optional `e-7`).
- **Strings:**
  - Double-quoted `"..."` with `\n`, `\r`, `\t`, `\\`, `\"`, `\${` escapes and `${expr}` interpolation.
  - Indented `''...''` with `''$`, `'''`, `''\n`, `''\r`, `''\t`, `${expr}` interpolation, and the common indentation taken off as in `nix 2.35.6`.
- **Paths & Search Paths:** `./foo`, `../foo`, `/abs/path`, `foo/bar`, `~/foo`, all with `${expr}` in them, and `<nixpkgs>`.
- **URIs:** `https://example.org/x` is a string. `--lint-url-literals`, `--lint-short-path-literals` and `--lint-absolute-path-literals` complain about such literals.
- **Operators & Punctuation:** `==`, `!=`, `<=`, `>=`, `&&`, `||`, `->`, `//`, `++`, `...`, `${`, `(`, `)`, `[`, `]`, `{`, `}`, `:`, `;`, `=`, `.`, `,`, `@`, `!`, `?`, `+`, `-`, `*`, `/`, `<`, `>`, `|>`, `<|`.

## 2. Grammar & Precedence (`crates/nix-expr/vm/parser.blood`, `scope.blood`)

Single-pass recursive-descent parser that writes one array of nodes. `scope.blood` then replaces the names in it by the places of their values. From the lowest to the highest precedence, as in `parser.y`:

| Level | Form | Associativity | Status |
|---|---|---|---|
| 1 | `x: body`, `{ a, b ? d, ... } @ args: body`, `args @ { ... }: body` | right | Supported (closures + recursive `let`/`rec`) |
| 2 | `if c then a else b`, `assert c; body`, `with s; body`, `let ... in body` | prefix | Supported (short-circuit `if`, lexical shadows `with`) |
| 3 | `a -> b` | right | Supported (short-circuit) |
| 4 | `a \|\| b` | left | Supported (short-circuit) |
| 5 | `a && b` | left | Supported (short-circuit) |
| 6 | `a == b`, `a != b` | non-assoc | Supported |
| 7 | `a < b`, `a <= b`, `a > b`, `a >= b` | non-assoc | Supported |
| 8 | `a // b` | right | Supported |
| 9 | `!a` | prefix | Supported |
| 10 | `a ++ b` | right | Supported |
| 11 | `a + b`, `a - b` | left | Supported (checked `i64` + string concat w/ context merge) |
| 12 | `a * b`, `a / b` | left | Supported (checked `i64`) |
| 13 | `-a` | prefix | Supported |
| 14 | `s ? a.b` | left | Supported |
| 15 | `f x y` (curried application) | left | Supported |
| 16 | `s.a.${expr}.b`, `s.a or default` | left | Supported |
| 17 | Literals, paths, identifiers, `(e)`, `[ e... ]`, `{ inherit ...; k = v; }`, `rec { ... }` | atom | Supported |

With `--extra-experimental-features pipe-operators` there are also `x |> f` (left) and `f <| x` (right), weaker than `->`.

## 3. Runtime, Values & Builtins (`crates/nix-expr/vm/`)

How the evaluator works is in [docs/architecture.md](../docs/architecture.md#the-evaluator-nix_exprvm).

- **Values:** 64-bit integers, IEEE 754 floats, byte strings with contexts, paths, lists, sets and functions, all of them lazy. A value is evaluated once: afterwards it is its result, or the error it failed with. A value that needs itself is `infinite recursion encountered`.
- **String contexts:** `<path>`, `=<drvPath>` and `!<out>!<drvPath>`, kept by every operation on strings that keeps them in Nix.
- **Output:** as `nix-instantiate --eval` prints values, JSON (`--json`), XML (`--xml`) and plain text (`--raw`). `--parse` prints an expression the way Nix understands it.
- **Errors:** the message, the place in the source and the hints of Nix, with `--show-trace` also what led to the error.
- **Builtins (`118` total + global aliases):**
  - Types, predicates & constants: `typeOf`, `isNull`, `isBool`, `isInt`, `isFloat`, `isString`, `isPath`, `isList`, `isAttrs`, `isFunction`, `functionArgs`, `true`, `false`, `null`, `builtins`, `langVersion`, `nixVersion`, `currentSystem`, `currentTime`, `nixPath`.
  - Arithmetic & bitwise: `add`, `sub`, `mul`, `div`, `floor`, `ceil`, `lessThan`, `bitAnd`, `bitOr`, `bitXor`.
  - Lists & attrsets: `length`, `head`, `tail`, `elem`, `elemAt`, `concatLists`, `concatMap`, `genList`, `foldl'`, `map`, `filter`, `all`, `any`, `sort`, `partition`, `groupBy`, `genericClosure`, `attrNames`, `attrValues`, `hasAttr`, `getAttr`, `listToAttrs`, `removeAttrs`, `intersectAttrs`, `catAttrs`, `mapAttrs`, `zipAttrsWith`.
  - Strings, paths & contexts: `toString`, `toPath`, `stringLength`, `substring`, `concatStringsSep`, `replaceStrings`, `match`, `split`, `baseNameOf`, `dirOf`, `compareVersions`, `parseDrvName`, `splitVersion`, `hashString`, `hashFile`, `convertHash`, `placeholder`, `hasContext`, `getContext`, `appendContext`, `unsafeDiscardStringContext`, `unsafeDiscardOutputDependency`, `addDrvOutputDependencies`, `storeDir`.
  - Serialization, evaluation & derivations: `toJSON`, `fromJSON`, `fromTOML`, `toXML`, `toFile`, `derivation` (multi-output + transitive `inputMaskDerivation` + `__structuredAttrs`), `derivationStrict`, `unsafeGetAttrPos`, `seq`, `deepSeq`, `tryEval`, `addErrorContext`, `trace`, `traceVerbose`, `warn`, `break`, `throw`, `abort`, `getEnv`.
  - Filesystem (refused in `eval_str_lazy`, except for `<nix/fetchurl.nix>`): `import`, `scopedImport`, `findFile`, `readFile`, `readFileType`, `pathExists`, `readDir`, `path`, `filterSource`, `storePath`.
  - Sources: `fetchurl`, `fetchTarball`, `fetchGit`, `fetchMercurial` (always an error), and with the experimental feature `flakes` also `fetchTree`, `getFlake`, `parseFlakeRef`, `flakeRefToString`.
- **Flakes:** `getFlake`, and `--flake` for an output such as `nixpkgs#hello.drvPath`, which is looked up as in `nix eval`. Inputs can be `path:`, `git+..:`, `github:`, `gitlab:`, `sourcehut:`, `tarball+..:` and `file+..:`, names from a registry, and relative paths. Lock files of the versions 5 to 7, `follows`, `--override-input` and `--override-flake` work.
- **`lib/*.nix`:** `lib/trivial.nix`, `lib/lists.nix`, and `lib/attrsets.nix` all evaluate natively via `bloody-nix-eval --file`.

## 4. Conformance

- **Nix's own language tests** (`scripts/lang_suite.sh NIX_SOURCE`, with the tests of Nix 2.37, which has some that 2.35.6 fails): 

  | Tests | `bloody-nix-eval` | `nix 2.35.6` itself |
  |---|---:|---:|
  | `parse-okay` | 13 / 13 | 13 / 13 |
  | `parse-fail` | 45 / 45 | 45 / 45 |
  | `eval-okay` | 151 / 153 | 147 / 153 |
  | `eval-fail` | 297 / 297 | 294 / 297 |
  | the same error message | 336 / 342 | 329 / 342 |

  The other two `eval-okay` tests, `derivation-legacy` and `warn-indentation2`, want warnings that 2.35.6 does not print that way.
- **nixpkgs** (`scripts/nixpkgs_parity.sh NIXPKGS ./bloody_nix_eval --json --expr`): all 26,075 top-level attributes of nixpkgs 27.05pre have the same `drvPath`, and with `WHAT='nested = true;'` all 117,164 attributes and 93,816 packages, those in `python3Packages`, `haskellPackages` and so on included. The packages for `aarch64-linux` and `aarch64-darwin` are the same too, and so are three NixOS systems (a server, a Plasma desktop and an initrd) and 144 NixOS tests picked at random.
- **Flakes and downloads:** about 3,200 expressions with repositories, archives, lock files, registries, servers and what is cached give the same results and messages, except for what is listed below. The NixOS configuration of a real laptop, a flake with inputs from GitHub and from Git repositories, has the same `drvPath`.

## 5. Known Differences

Not there yet:

- `bloody-nix-eval` writes nothing to the store, as `nix-instantiate --eval`, but not with `--read-write-mode` either. `bloody-nix-build --instantiate` writes derivations and what they need ([builds](builds.md)).
- Import from derivation, unless the result is in the store already, and importing a `.drv` file.
- The references of a store path, which only the database of the store knows. Nix adds those that a text in the store mentions to its context: here, there is a warning when that could be the case. It also has them in the name of a copy that `path` or `filterSource` make of a built package. Sources have no references.
- `--show-trace`: the message is that of Nix, and so are the frames for functions, attributes, files and `addErrorContext`. For the operand of an operator or a builtin, Nix adds a frame such as "while evaluating a branch condition", and here the error has the place of that operand.

Flakes and downloads. What is missing is an error that says so:

- Mercurial, Git LFS, the signatures of commits (`verifyCommit`), and `s3://`.
- Archives that are compressed with lz4, lzma, lzip or compress, and those in other formats than tar and zip. In a tar file: sparse files and the access rights of Solaris. In a zip file: contents that are packed with lzma, xz or PPMd. In both: names that are not UTF-8, and links that lead nowhere.
- Lock files are never written. `--inputs-from`, `--no-update-lock-file`, and outputs after a `^` as in `nixpkgs#hello^dev`, are not known.
- An input is not looked for in a binary cache, only where its URL says. If it is gone there, Nix can still have it from `cache.nixos.org`.
- A `nixConfig` can change what an evaluation depends on. For the other settings in it there is a warning that they change nothing.
- `curl` and `git` have to be installed to reach other machines.

Different on purpose:

- Two bugs of 2.35.6 that later versions do not have: `~/.` stays `/home/me/.`, and an error in the message of `addErrorContext` hides the first error.
- `"%s"` in some parse warnings makes Nix fail, and so does an `include` with two names in `nix.conf`.
- Messages show bytes that are not UTF-8 as U+FFFD.
- The words for syntax errors in `fromTOML` are different, and `-nan` in it is a plain `nan`.
- `--verbose` is accepted, but says nothing more.
- Of all the ways in which a value can need itself, four have another place in the message, or say "infinite recursion" instead of "stack overflow": a set that is its own `__functor`, a `__toString` or an `outPath` that needs its own set, and a function for `mapAttrs` that needs the result.

And in downloads:

- The global registry is only fetched if no other registry has the name. Nix always asks for it, and has a warning when that fails.
- The cache is not that of Nix. The same file is downloaded once if only its name or the order of the query is different, but once more if only a redirect led to it before.
- An archive that breaks off is downloaded again, as other files are. Nix gives up at once.
- Submodules with a relative URL work in a repository with a `file:` URL, where 2.35.6 has a bug.
- Names in a zip file that are marked as UTF-8 work. Nix has an error for them if not all characters are ASCII, because it never sets a locale.
- The times of a zip file without a time zone are in UTC, not in the time zone of the machine.
- If an archive has a path twice, the last file counts, as in Nix. But if only links, directories or the first file of the archive have that path, it can be luck in Nix 2.35.6 which one counts, because it writes them with several threads. That is an error here. So is a file below a file, and one without a name, for which Nix crashes most of the time.
- The words for damaged files in a zip file, and for damaged xz files, are different.
- The warnings of Nix about headers in an archive that it does not understand, or that say something twice, are missing. What it makes of them is the same.
- `core.attributesFile`, the attributes that a user has for all repositories, is not looked at.
- Settings for Git that matter for the question if a work tree is changed are only read from the repository itself, not from `~/.gitconfig`.
- A file with the size that it had when Git wrote it, and with line ends or an `$Id$` that Git could have written, is not a change. Nix asks `.gitattributes` and `core.autocrlf` if Git would write it like that now, so the answer can be another one if those were changed since.
- For two odd work trees, Nix has an error when the directory is listed, and here there is none: a file in the place of a submodule, and a file with a conflict that was deleted.
