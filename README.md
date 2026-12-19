# RISC-V ISA Semantics for Lean

## This branch

This branch holds the Lean output of the official [Sail RISC-V
model](https://github.com/riscv/sail-riscv/) in one configuration:
RV64IMAC (C as Zca), Zicsr, Zifencei, Zicntr, the S and U modes, the hypervisor
extension H (two-stage translation with Sv39 and Sv39x4), Sstc, Svade and PMP,
built with Lean v4.37.0-rc2.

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

### Postlude without floating-point, CFI and cache-block instructions

Upstream's postlude requires the modules of F, D, Zfh, Zfa, Zicfilp, Zicfiss,
Zicbom and Zicboz, so their instructions would be in `instruction` whatever the
configuration. `regen/sail-riscv.patch` drops `FD_instructions`, `FD_core`,
`Zicfilp_insts`, `Zicfiss_insts`, `Zicbom_insts`, `Zicbom_types` and `Zicboz`
from postlude's requires (it adds `CFI_types`, a module of types only), and
makes two edits that do not change the model's behaviour while those
extensions are off. A configuration that turns one of them on must revert the
corresponding edit:

- `postlude/transformed_inst.sail`: the arms for `LOAD_FP`, `STORE_FP`,
  `SSAMOSWAP`, `ZICBOM` and `ZICBOZ` are removed. Those instructions are no
  longer in the model; with F, D, Zfhmin, Zfbfmin, Zicfiss, Zicbom and Zicboz
  unsupported their encodings never decoded (each guard starts with
  `hartSupports`, false), and the compressed forms that expand to
  `LOAD_FP`/`STORE_FP` need Zcf or Zcd, also unsupported.
- `postlude/step.sail`: the landing-pad check of a 32-bit instruction drops
  `not(is_lpad_instruction(fetched_instruction))`, which is true for every
  instruction but `LPAD`; `LPAD` decodes only when Zicfilp is enabled, and
  Zicfilp is unsupported. Both landing-pad checks build their exception with
  the body of `make_landing_pad_exception` (from `Zicfilp_insts`) written in
  place. The checks themselves stay: `is_landing_pad_expected()` reads the
  `elp` register, which reset sets to `NO_LP_EXPECTED` and nothing else writes
  while Zicfilp is unsupported (`update_elp_state` needs `currentlyEnabled`,
  trap entry and xRET need `hartSupports`).

`instruction` has 72 constructors, and no generated function refers to a
softfloat function, so `RiscvExtras.lean` declares none.

With Sdtrig off the trigger checks on the fetch and memory paths are dead by
computation: `match_memory_trigger_before`, `match_memory_trigger_after` and
`find_highest_priority_pending_trigger` return at once on
`currentlyEnabled(Ext_Sdtrig) = hartSupports(Ext_Sdtrig) = false`; their
arguments are still evaluated at the call sites, which read `cur_privilege`
(and `PC` on fetch) but no trigger register. One read is not guarded by
Sdtrig: each step computes `fetch_trigger_reentrance` with
`prevent_reentrance(TA_Breakpoint, cur_privilege)`, which with
`Use_interrupt_enables` reads `mstatus.MIE` in M-mode, `medeleg` and
`mstatus.SIE` in S-mode, `medeleg`, `hedeleg` and `vsstatus.SIE` in VS-mode
(nothing in U and VU), and stores the result in `instr_info`.

### Configuration

Pins (`regen/PINS`): Sail `e2275f8877e82c6d9ca1039d8ee1559603ea80a7` (0.20.3),
sail-riscv `63268e3e764eba0fb5b2ae508a1ef15f25d35b33`, lean-sail `v10` (in
`lake-manifest.json`), Lean `v4.37.0-rc2` (`patches/0001-lean-v4.37.0-rc2.patch`;
the backend at that Sail revision targets v4.34.1).

`regen/config.jq` edits sail-riscv's default configuration
(`config/rv64d_v256_e64.json`). Against that default:

| Setting | Upstream default | Here | Why |
|---|---|---|---|
| I, M, A (Zaamo, Zalrsc), Zicsr, Zifencei, Zicntr | on | on | the integer machine |
| C | Zca, Zcb, Zcd | Zca only | compressed integer instructions; Zcd needs D, Zcb is not used |
| S, U | on | on | supervisor and user modes |
| H | on, GEILEN 63, all x4 modes | on, GEILEN 0, x4 modes of the paging setting | a hypervisor host; no guest external interrupt files (no AIA) |
| Paging | Sv39, Sv48, Sv57 | `def paging` in `regen/config.jq` (now `"Sv39"`) | one line selects Sv39, Sv48 or Sv57; every smaller mode stays on, `vsatp` takes the same modes and `hgatp` their x4 forms |
| Sstc | on | on | `stimecmp` / `vstimecmp`, enabled per level by `menvcfg.STCE` and `henvcfg.STCE` |
| Svade, Svbare, Smstateen, Ssstateen, PMP, Zicclsm, Ziccif | on | on | as upstream |
| F, D, Zfh, Zfhmin, Zfa, Zfbfmin, V and every Zv* | on (V full) | off (V disabled) | no floating point or vector state |
| B's parts, Zicond, the scalar crypto extensions (Zbk*, Zk*) | on | off | not in this configuration |
| Zicbom, Zicbop, Zicboz, Zic64b, Zicfilp, Zicfiss, Zimop, Zcmop | on | off | no cache-block or control-flow-integrity instructions |
| Zabha, Zacas, Zawrs, Zihintntl, Zihintpause, Zihpm, Zibi, Zilx | on | off | not in this configuration |
| Sdtrig, Sscofpmf, Smcntrpmf, Smcdeleg, Ssccfg, Smcsrind, Sscsrind, Ssqosid | on | off | no triggers, counter filtering or indirect CSRs |
| Svadu, Svinval, Svnapot, Svpbmt, Svvptc, Svrsw60t59b, Svukte, Ssccptr | on | off | page-table entries without hardware A/D updates or extra PTE bits |
| Ssnpm, Smnpm, Smmpm | on | off | no pointer masking |

Every field outside `extensions` is upstream's. `misa` bits stay writable
(`mutable_misa`) as upstream has them, so compressed instructions are enabled
while `misa.C = 1`.

### Platform definitions

sail-riscv leaves the platform's externs to each backend; for Lean they are in
`handwritten_support/RiscvExtras.lean`, copied into `LeanRV64D/RiscvExtras.lean`.
Upstream declares them as axioms. Here they are definitions over the model's
own effects:

- `plat_term_write`: the byte goes to the output (print) effect.
- `plat_term_read`, `get_16_random_bits`: a finite choice over all values
  (console input and entropy come from the environment).
- `sys_enable_experimental_extensions`: `false`.

The LR/SC reservation is not an extern here: `regen/sail-riscv.patch` makes it
state of the hart in `model/sys/sys_reservation.sail`, two registers
(`reservation_valid`, `reservation_addr`) with `load_reservation`,
`match_reservation`, `cancel_reservation` and `valid_reservation` written in
Sail over them, following sail-riscv's C emulator (`riscv_model_impl.cpp`):

- LR records its physical address and makes the reservation valid.
- An SC succeeds when the reservation is valid and its address lies in the
  reservation set: the naturally aligned 2^`reservation_set_size_exp` bytes
  (8 here) around the reserved address, or that address alone when
  `require_exact_reservation_addr` is set. Every SC, successful or not,
  cancels the reservation; an SC to another address fails without writing.
- Reset cancels it. An xRET cancels it when `invalidate_on_xret` is set; a
  store of this hart that hits the reservation set cancels it when
  `invalidate_on_same_hart_store` is set (both are off here, as upstream).
  Traps leave it.

These are the platform's choices where the ISA leaves one. The model has one
hart: nothing else invalidates the reservation. LR/SC sequences that the ISA
guarantees to succeed eventually succeed here on their first try.

The model declares no axioms.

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

Lines: 81,124 (this configuration)  
Definitions: 4,616  
Inductive definitions: 194  
Abbreviations: 188  

## Warnings and Errors

Errors found: 0  
Warnings found: 0  
