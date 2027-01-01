#!/usr/bin/env python3
"""Builds the same thing with nix-build and with bloody-nix-build, each in an empty store, and compares the stores.

Usage:
  python3 ./scripts/build_parity.py '<nixpkgs>' -A hello
  python3 ./scripts/build_parity.py --bin ./bloody_nix_build ./default.nix --arg x 1 -j8
  python3 ./scripts/build_parity.py --dir ~/parity '<nixpkgs/nixos>' -A vm --arg configuration ./configuration.nix

Everything else on the command line goes to both programs. Compared are the exit codes, the store paths that both print,
the rows of both databases, and every file with its contents, permissions and time. A package that does not come out the
same twice is different here, too.
"""
import argparse
import hashlib
import os
import shutil
import sqlite3
import stat
import subprocess
import sys
import tempfile
import time

COLUMNS = ("hash", "narSize", "deriver", "ultimate", "sigs", "ca")


def build(command, store, args):
    """Runs one of the programs. Its messages go to the terminal."""
    os.makedirs(store)
    start = time.monotonic()
    done = subprocess.run([*command, *args, "--no-out-link"], stdin=subprocess.DEVNULL, stdout=subprocess.PIPE, text=True)
    print(f"{os.path.basename(command[0])}: exit code {done.returncode} after {time.monotonic() - start:.1f} s", file=sys.stderr)
    return done.returncode, done.stdout


def registered(store):
    """What the database of a store says about each path."""
    db = sqlite3.connect(f"file:{store}/nix/var/nix/db/db.sqlite?mode=ro", uri=True)
    names, paths = {}, {}
    for number, path, *values in db.execute(f"select id, path, {', '.join(COLUMNS)} from ValidPaths"):
        row = {column: value or None for column, value in zip(COLUMNS, values)}
        row["sigs"] = sorted((row["sigs"] or "").split())
        names[number], paths[path] = path, row | {"references": [], "outputs": []}
    for path, other in db.execute("select referrer, reference from Refs"):
        paths[names[path]]["references"].append(names[other])
    for path, name, output in db.execute("select drv, id, path from DerivationOutputs"):
        paths[names[path]]["outputs"].append((name, output))
    db.close()
    for row in paths.values():
        row["references"].sort()
        row["outputs"].sort()
    return paths


def files(top):
    """Everything in a store path: its kind, permissions, time and contents."""
    found, todo = {}, [top]
    while todo:
        path = todo.pop()
        info = os.lstat(path)
        rest = [int(info.st_mtime), oct(info.st_mode)]
        if stat.S_ISLNK(info.st_mode):
            rest.append(os.readlink(path))
        elif stat.S_ISDIR(info.st_mode):
            todo += (os.path.join(path, name) for name in os.listdir(path))
        else:
            with open(path, "rb") as f:
                rest.append(hashlib.sha256(f.read()).hexdigest())
        found[path[len(top):]] = rest
    return found


def only_seen(nix, this):
    """The derivations and sources that Nix has written, but that nothing in both stores needs: it writes all that an
    evaluation sees, and bloody-nix-build writes what the result needs."""
    spare = {path for path in nix if path not in this and nix[path]["ca"]}
    kept = [row for path, row in nix.items() if path not in spare]
    return spare - {other for row in kept for other in row["references"]} - {o for row in nix.values() for _, o in row["outputs"]}


def unregistered(store, paths):
    """What is in the store, but not in its database. Nix leaves empty lock files behind, those do not count."""
    top = f"{store}/nix/store"
    there = {f"/nix/store/{name}" for name in os.listdir(top) if name != ".links"} - set(paths)
    return {path for path in there if not (path.endswith(".lock") and os.path.getsize(f"{store}{path}") == 0)}


def compare(a, b):
    """The differences between two stores, and what to say about the rest."""
    nix, this = registered(a), registered(b)
    spare = only_seen(nix, this)
    count, bad = 0, []
    for path in sorted((set(nix) | set(this)) - spare):
        if path not in nix or path not in this:
            bad.append(f"{path}: only in the store of {'nix-build' if path in nix else 'bloody-nix-build'}")
            continue
        bad += [f"{path}: {key} is {nix[path][key]} in Nix, and {this[path][key]} here"
                for key in nix[path] if nix[path][key] != this[path][key]]
        one, two = files(a + path), files(b + path)
        count += len(one)
        bad += [f"{path}{name}: {one.get(name)} in Nix, and {two.get(name)} here"
                for name in sorted(set(one) | set(two)) if one.get(name) != two.get(name)]
    bad += [f"{path}: not registered, and only in one of the stores"
            for path in sorted(unregistered(a, nix) ^ unregistered(b, this))]
    return bad, f"{len(set(nix) & set(this))} store paths with {count} files compared, {len(spare)} that only an evaluation needs"


def remove(directory):
    """Store paths are read-only, so this has to change that first."""
    for path, names, _ in os.walk(directory):
        for name in names:
            if not os.path.islink(os.path.join(path, name)):
                os.chmod(os.path.join(path, name), 0o755)
    shutil.rmtree(directory)


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter, allow_abbrev=False)
    ap.add_argument("--bin", default=os.environ.get("BLOODY_NIX_BUILD", "./bloody_nix_build"), help="the bloody-nix-build to test")
    ap.add_argument("--nix", default="nix-build", help="the nix-build to compare it with, best from 2.35.6")
    ap.add_argument("--dir", help="a new directory for the stores, which stay there")
    opts, args = ap.parse_known_args()
    if not args:
        ap.error("nothing to build")
    if opts.dir and os.path.exists(opts.dir):
        ap.error(f"{opts.dir} is there already")
    top = os.path.realpath(opts.dir or tempfile.mkdtemp(prefix="build-parity-"))
    nix, this = f"{top}/nix", f"{top}/this"
    try:
        one = build([opts.nix, "--store", f"local?root={nix}"], nix, args)
        two = build([os.path.realpath(opts.bin), "--store", this], this, args)
        bad, summary = compare(nix, this)
        if one != two:
            bad.insert(0, f"exit code and store paths: {one} from nix-build, and {two} from bloody-nix-build")
    finally:
        if not opts.dir:
            remove(top)
    for line in bad[:20]:
        print(f"DIFFERENT {line}")
    print(f"{summary}, {len(bad)} differences")
    sys.exit(1 if bad else 0)


if __name__ == "__main__":
    main()
