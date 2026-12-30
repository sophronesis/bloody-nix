#!/usr/bin/env bash
# Compares the derivation paths of all top-level packages of a nixpkgs checkout
# between real Nix and another evaluator.
#
#   scripts/nixpkgs_parity.sh NIXPKGS EVALUATOR [ARGS..]
#
# The evaluator gets an expression as its last argument and has to print the value as JSON,
# for example `./bloody_nix_eval --json --expr`. Real Nix is `nix-instantiate`, or $REFERENCE.
#
#   WHAT='..'    more arguments for nixpkgs_parity.nix, for example
#                  nested = true;               everything in the package sets too, four times as much
#                  system = "aarch64-darwin";   the packages for another system
#                  set = "pkgsCross.riscv64";   the packages in this set
#   OUT=dir      where the results go (default dist/nixpkgs-parity). The results of
#                Nix are kept there and used again.
#   SLICES=25    parts to split the packages into, each is evaluated by one process
#   JOBS=8       processes at a time, about 2 GB each
#   ONLY='3 7'   only these slices
set -u
[ $# -ge 2 ] || { sed -n '2,19s/^# \{0,1\}//p' "$0"; exit 2; }
HERE=$(cd "$(dirname "$0")" && pwd)
NIXPKGS=$(realpath "$1"); shift
OUT=${OUT:-$HERE/../dist/nixpkgs-parity}
SLICES=${SLICES:-25} JOBS=${JOBS:-8} WHAT=${WHAT:-}
read -r -a REFERENCE <<< "${REFERENCE:-nix-instantiate --eval --strict --json --expr}"
KEY=$(basename "$NIXPKGS" | cut -c1-32)-$SLICES${WHAT:+-$(cksum <<< "$WHAT" | cut -d' ' -f1)}
mkdir -p "$OUT/$KEY"

expr() { echo "import $HERE/nixpkgs_parity.nix { nixpkgs = $NIXPKGS; slice = $1; slices = $SLICES; $WHAT }"; }
# run NAME SLICE COMMAND..: the values of one slice, one line for each package
run() {
  local to=$OUT/$KEY/$1.$2 name=$1 slice=$2; shift 2
  if ! "$@" "$(expr "$slice")" > "$to.json" 2> "$to.err"; then
    echo "slice $slice, $name: $(grep 'error: ' "$to.err" | tail -1 | cut -c1-200)"; rm -f "$to.txt"; return
  fi
  tr -d '\n' < "$to.json" | sed 's/^{"//; s/"}$//; s/","/\n/g; s/":"/ /g' | sort > "$to.txt"
}
slices=${ONLY:-$(seq 0 $((SLICES - 1)))}
# all NAME COMMAND..: all slices, JOBS at a time
all() {
  local name=$1 start=$SECONDS; shift
  for i in $slices; do
    while [ "$(jobs -rp | wc -l)" -ge "$JOBS" ]; do wait -n; done
    [ "$name" = nix ] && [ -s "$OUT/$KEY/nix.$i.txt" ] || run "$name" "$i" "$@" &
  done
  wait
  echo "$name: $((SECONDS - start)) s"
}
all nix "${REFERENCE[@]}"
all this "$@"
: > "$OUT/$KEY/diff.txt"
same=0 total=0 drvs=0
for i in $slices; do
  a=$OUT/$KEY/nix.$i.txt b=$OUT/$KEY/this.$i.txt
  [ -s "$a" ] && [ -s "$b" ] || continue
  total=$((total + $(wc -l < "$a")))
  drvs=$((drvs + $(grep -c ' /nix/store/' "$a")))
  same=$((same + $(comm -12 "$a" "$b" | wc -l)))
  diff "$a" "$b" >> "$OUT/$KEY/diff.txt"
done
echo "$same of $total attributes are the same, $drvs of them are packages"
[ -s "$OUT/$KEY/diff.txt" ] && { echo "differences: $OUT/$KEY/diff.txt"; exit 1; }
[ "$total" -gt 0 ]
