# RISC-V ISA Semantics for Lean

## This branch

This branch holds the Lean output of the official [Sail RISC-V
model](https://github.com/riscv/sail-riscv/) in one configuration:
RV64IMA, Zicsr, Zifencei, Zicntr, the S and U modes, the hypervisor extension H
(two-stage translation with Sv39 and Sv39x4), Svade and PMP, built with Lean
v4.37.0-rc2.

It is regenerated, never edited by hand:

    regen/generate.sh <workdir>

clones Sail and sail-riscv at the revisions in `regen/PINS`, builds Sail in a
local opam switch, applies `regen/sail-riscv.patch` to the model (two
termination-measure entries the Lean backend needs at that revision, and the
platform definitions below), renders
`regen/config.json` from sail-riscv's RV64 configuration with `regen/config.jq`,
runs the Lean backend on the project modules in `regen/modules`, copies the
output here and applies `patches/*.patch` in order. Lean-side changes to the
generated output live only in `patches/`.

The model's `instruction` type also carries the instructions of modules that
sail-riscv's postlude requires (F, D, Zfh, Zfa, Zicfiss, Zicfilp, Zicbom,
Zicboz); `regen/config.json` reports those extensions unsupported.

### Platform definitions

sail-riscv leaves the platform's externs to each backend; for Lean they are in
`handwritten_support/RiscvExtras.lean`, copied into `LeanRV64D/RiscvExtras.lean`.
Upstream declares them as axioms. Here they are definitions over the model's
own effects:

- `plat_term_write`: the byte goes to the output (print) effect.
- `plat_term_read`, `get_16_random_bits`: a finite choice over all values
  (console input and entropy come from the environment).
- `sys_enable_experimental_extensions`: `false`.
- Reservations: `match_reservation` and `valid_reservation` are pure in the
  Sail source (`model/sys/sys_reservation.sail`), so they cannot read a
  reservation cell. The hart keeps no reservation: `load_reservation` and
  `cancel_reservation` do nothing, `match_reservation` and `valid_reservation`
  are `false`, so every SC fails without writing memory. Each step of this is
  allowed behaviour; the ISA's eventual-success guarantee for constrained
  LR/SC loops is not met. A reservation kept in machine state needs those two
  functions declared `impure` in the Sail source.

The 67 floating-point functions (`riscv_f*`) remain axioms.

The rest of this README describes the upstream build.


This translation of the official [SAIL RISC-V
SPEC](https://github.com/riscv/sail-riscv/) into the [Lean Theorem
Prover](https://lean-lang.org) covers the full RISC-V SPEC and passes the Lean
type-checkers without errors.

⚠️ However, our Lean backend for sail is still work-in-progress.  This means,
this resulting Lean code is neither executable nor polished in any way. ⚠️

## How to build this model

This repository generates automatically the RISC-V Lean model from the official Sail model. To generate it locally, follow the following steps.

### Build Sail

The released version of Sail does not support Lean output, so we need to build
Sail from its git repository. All the details are given in the [official
instructions](https://github.com/rems-project/sail/blob/sail2/INSTALL.md#installing-development-versions-of-sail).
What follows here is a summary:

#### 1. Install `OCaml`'s opam using your package manager
#### 2. Install the depdencies

On Debian/Ubuntu
```
sudo apt-get install build-essential libgmp-dev z3 pkg-config
```
or on MacOS
```
brew install gmp z3 pkgconf
```

#### 3. Install sail
```
git clone https://github.com/rems-project/sail.git
```

Using opam:
```
opam pin add sail
```

With dune, inside the Sail root directory:
```
opam install . --deps-only
dune build --release
dune install
```

### Build the RISC-V model

To build the RISC-V model, first clone the repository
```
git clone https://github.com/riscv/sail-riscv.git
```

and then build it using the cmake:
```
cmake -S . -B build -DCMAKE_BUILD_TYPE=RelWithDebInfo
cmake --build build/ --target generated_lean_rv64d
```

The resulting Lean model will be in `build/model/Lean_RV64D` and can be built using `lake build`

# Development & Support

This project is developed by
[Tobias Grosser](https://grosser.science) and
[Leo Stefanesco](https://stefanesco.com/) at the
[University of Cambridge](http://cam.ac.uk/),
[James Parker](https://www.galois.com/team/james-parker),
[Lee Newcomb](https://www.galois.com/team/julie-newcomb),
[Ben Selfridge](https://www.galois.com/team/ben-selfridge),
and [Ben Hamlin](https://www.galois.com/team/ben-hamlin)
at
[Galois Inc.](https://www.galois.com/), and
[Jakob von Raumer](https://von-raumer.de/)
and [Ryan Lahfa](https://github.com/RaitoBezarius) at
[LindyLabs](https://lindylabs.net/).
[Peter Sewell](https://www.cl.cam.ac.uk/~pes20/),
[Alasdair Armstrong](https://www.cst.cam.ac.uk/people/aa2019) (both
[Cambridge](https://cam.ac.uk)) and
[Brian Campbell](https://people.inf.ed.ac.uk/Brian_Campbell.html) ([University of
Edinburgh](https://ed.ac.uk)) supported through consulting and code.

[Luisa Cicolini](https://github.com/luisacicolini),
[Leo Stefanesco](https://stefanesco.com/),
[Siddharth Bhat](https://pixel-druid.com/),
[Sarah Kuhn](https://ch.linkedin.com/in/sarah-kuhn-9b64b1226) and
[Tobias Grosser](https://grosser.science) (all Cambridge) also polish Lean's BitVector library (maintained by the [Lean FRO](https://lean-fro.org)),
develop further proof
automation, and work on manually improving the bitvector level statements of these
SAIL semantics in support of this project.

We also thank [Arthur Adjedj](https://github.com/arthur-adjedj) for support and code.

This work was funded by a grant provided by the [Ethereum Foundation](https://ethereum.foundation/) and its [Verified zkEVM Project](https://verified-zkevm.org) led by
[Alexander Hicks](http://verified-zkevm.org/).

# Statistics

Lines: 171,385  
Definitions: 4,616  
Inductive definitions: 194  
Abbreviations: 188  

## Warnings and Errors

Errors found: 0  
Warnings found: 0  
