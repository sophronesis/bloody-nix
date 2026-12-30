#!/usr/bin/env bash
# Runs the language tests of Nix itself against an evaluator, the way Nix runs them:
#
#   scripts/lang_suite.sh NIX_SOURCE [EVALUATOR [ARGS..]]
#
# NIX_SOURCE is a checkout of https://github.com/NixOS/nix. The evaluator takes the options
# of `nix-instantiate`, which works here too. The default is `./bloody_nix_eval`.
#
# A test passes if the exit status and the output are right. For tests that have to fail
# the error message counts separately: `text` is how many of them are the same as Nix's
# last line of the error, and `full` the same up to the last byte, trace included.
#
#   OUT=dir    keep what the evaluator printed there
#   ONLY=text  only run tests with this text in their name
set -euo pipefail

if [[ $# -lt 1 || ! -d $1/tests/functional/lang ]]; then
  sed -n '2,/^set /{/^set /d;s/^# \{0,1\}//;p}' "$0" >&2
  exit 2
fi
tests=$(cd "$1/tests/functional" && pwd -P)
shift
here=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
[[ $# -gt 0 ]] || set -- "$here/bloody_nix_eval"
# The tests run in their own directory.
[[ $1 != */* || $1 == /* ]] || set -- "$PWD/$1" "${@:2}"

out=${OUT:-}
if [[ -z $out ]]; then
  out=$(mktemp -d)
  trap 'rm -rf "$out"' EXIT
fi
mkdir -p "$out"
out=$(cd "$out" && pwd)

# The message without the trace before it and the source after it.
message() { sed -n 's/^ *error: \(..*\)$/\1/p' "$1" | tail -n 1; }

run_test() {
  local name=$1 status=0 verdict="wrong output" flags=() expected=lang/$1.exp
  shift
  [[ ! -e lang/$name.flags ]] || read -r -a flags < <(sed 's/#.*//' "lang/$name.flags" | tr '\n' ' ') || true
  case $name in
    parse-*) flags=(--parse -) ;;
    eval-fail-*) [[ -e lang/$name.flags ]] || flags=(--eval --strict --show-trace) ;;
    *)
      if [[ -e lang/$name.exp.xml ]]; then
        flags=(--eval --xml --no-location --strict)
        expected=lang/$name.exp.xml
      else
        flags+=(--eval --strict)
      fi
      ;;
  esac
  [[ $name == parse-* ]] || flags+=("lang/$name.nix")
  timeout 20 "$@" "${flags[@]}" <"lang/$name.nix" >"$out/$name.out" 2>"$out/$name.err" || status=$?
  sed -i "s!$PWD!/pwd!g" "$out/$name.out" "$out/$name.err"
  if [[ -e lang/$name.postprocess ]]; then bash "lang/$name.postprocess" "$out/$name"; fi

  if ((status >= 124)); then
    verdict="crashed or ran too long"
  elif [[ $name == *-fail-* ]]; then
    if ((status == 0)); then
      verdict="did not fail"
    elif cmp -s "lang/$name.err.exp" "$out/$name.err"; then
      verdict="ok full"
    elif [[ $(message "lang/$name.err.exp") == "$(message "$out/$name.err")" ]]; then
      verdict="ok text"
    else
      verdict="ok other"
    fi
  elif ((status)); then
    verdict="error"
  elif cmp -s "$expected" "$out/$name.out"; then
    verdict=ok
    [[ ! -e lang/$name.err.exp ]] || cmp -s "lang/$name.err.exp" "$out/$name.err" || verdict="wrong messages"
  fi
  printf '%s\t%s\n' "$name" "$verdict"
}
export -f run_test message
export out

cd "$tests"
export TEST_VAR=foo NIX_REMOTE=dummy:// NIX_STORE_DIR=/nix/store HOME=/fake-home NIX_PATH=lang/dir3:lang/dir4 NO_COLOR=1
# Nix's tests have settings of their own, with these features.
export NIX_CONF_DIR=/fake-conf NIX_CONFIG="experimental-features = nix-command flakes"
for kind in parse-okay parse-fail eval-okay eval-fail; do
  names=()
  for f in lang/$kind-*.nix; do
    name=$(basename "$f" .nix)
    [[ $name == *"${ONLY:-}"* && ! -e lang/$name.exp-disabled ]] || continue
    names+=("$name")
  done
  ((${#names[@]})) || continue
  printf '%s\n' "${names[@]}" |
    xargs -P "$(nproc)" -I{} bash -c 'run_test "$@"' _ {} "$@" | sort >"$out/$kind.txt"
  passed=$(grep -c $'\tok' "$out/$kind.txt" || true)
  more=
  if [[ $kind == *-fail ]]; then
    full=$(grep -c $'\tok full$' "$out/$kind.txt" || true)
    text=$(grep -c $'\tok text$' "$out/$kind.txt" || true)
    more=" (message: $((full + text)) text, $full full)"
  fi
  echo "$kind: $passed of ${#names[@]} passed$more"
  grep -v $'\tok' "$out/$kind.txt" | sed 's/^/  /' || true
done
