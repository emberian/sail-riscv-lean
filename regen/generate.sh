#!/bin/bash
# Regenerate LeanRV64D from the Sail RISC-V model.
#
#   regen/generate.sh <workdir>
#
# Clones rems-project/sail and riscv/sail-riscv at the revisions in regen/PINS into
# <workdir>, builds Sail in a local opam switch there (OCaml >= 4.14 from the system,
# opam, gmp, z3, cmake, jq), applies regen/sail-riscv.patch to the model, renders the
# configuration (regen/config.jq over sail-riscv's rv64d_v256_e64.json), runs the Lean
# backend on the modules in regen/modules, replaces LeanRV64D/, LeanRV64D.lean,
# lakefile.toml and lean-toolchain in this repository with the output, then applies
# patches/*.patch in order.
set -euo pipefail
here=$(cd "$(dirname "$0")/.." && pwd)
work=${1:?usage: regen/generate.sh <workdir>}
mkdir -p "$work"
work=$(cd "$work" && pwd)
. "$here/regen/PINS"

fetch() { # repo rev dir
  if [ ! -d "$3/.git" ]; then git clone -q "$1" "$3"; fi
  git -C "$3" fetch -q origin
  git -C "$3" checkout -q --detach "$2"
}
fetch "$SAIL_REPO" "$SAIL_REV" "$work/sail"
fetch "$SAIL_RISCV_REPO" "$SAIL_RISCV_REV" "$work/sail-riscv"

if [ ! -x "$work/sw/_opam/bin/sail" ] || ! "$work/sw/_opam/bin/sail" --version | grep -q "$SAIL_REV"; then
  [ -d "$work/sw/_opam" ] || opam switch create "$work/sw" ocaml-system --no-install -y
  eval "$(opam env --switch="$work/sw" --set-switch)"
  (cd "$work/sail" && opam install --deps-only -y . && dune build --release && dune install)
fi
eval "$(opam env --switch="$work/sw" --set-switch)"
sail=$work/sw/_opam/bin/sail

git -C "$work/sail-riscv" checkout -q -- .
git -C "$work/sail-riscv" apply "$here/regen/sail-riscv.patch"

cmake -S "$work/sail-riscv" -B "$work/build" -DCMAKE_BUILD_TYPE=RelWithDebInfo -DSAIL_BIN="$sail" > "$work/cmake.log"
out=$work/out
rm -rf "$out"; mkdir -p "$out"
sed 's#^ *//.*##' "$work/build/config/rv64d_v256_e64.json" | jq -f "$here/regen/config.jq" > "$here/regen/config.json"

cd "$work/sail-riscv/model"
"$sail" --strict-var --strict-bitvector --strict-exponentials --require-version "$(cat ../cmake/sail_required_version.txt)" \
  --memo-z3-path "$work/sail_smt_cache" --config "$here/regen/config.json" \
  --lean --memo-z3 --lean-output-dir "$out" --lean-force-output \
  --lean-non-beq-type instruction --lean-non-beq-type instr_info --lean-non-beq-type HartState \
  --lean-non-beq-type ExecutionResult --lean-non-beq-type Step \
  --lean-noncomputable \
  --lean-noncomputable-function encdec_forwards --lean-noncomputable-function encdec_backwards \
  --lean-noncomputable-function encdec_forwards_matches --lean-noncomputable-function encdec_backwards_matches \
  --lean-noncomputable-function encdec_compressed_forwards --lean-noncomputable-function encdec_compressed_backwards \
  --lean-noncomputable-function encdec_compressed_forwards_matches --lean-noncomputable-function encdec_compressed_backwards_matches \
  --lean-import-file ../handwritten_support/RiscvExtras.lean \
  -o Lean_RV64D \
  riscv.sail_project $(grep -v '^#' "$here/regen/modules")

cd "$here"
rm -rf LeanRV64D LeanRV64D.lean
cp -r "$out/Lean_RV64D/LeanRV64D" "$out/Lean_RV64D/LeanRV64D.lean" "$out/Lean_RV64D/lakefile.toml" "$out/Lean_RV64D/lean-toolchain" .
for p in patches/*.patch; do
  [ -e "$p" ] || continue
  git apply "$p"
done
