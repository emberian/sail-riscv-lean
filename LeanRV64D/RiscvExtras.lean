-- =======================================================================================
--   This Sail RISC-V architecture model, comprising all files and
--   directories except where otherwise noted is subject the BSD
--   two-clause license in the LICENSE file.
--
--   SPDX-License-Identifier: BSD-2-Clause
-- =======================================================================================

import Sail.Sail
import LeanRV64D.Defs

open Sail
open Sail.ArchSem
open LeanRV64D

def print_bits (_ : String) (_ : BitVec n) : Unit := ()
def print_string (_ : String) (_ : String) : Unit := ()
def prerr_string (_: String) : Unit := ()
def putchar {T} (_: T ) : Unit := ()
def string_of_int (z : Int) := s!"{z}"

-- Platform definitions (sys/platform.sail, sys/sys_reservation.sail, core/sys_regs.sail,
-- prelude/prelude.sail), over the model's own effects.

/-- A byte written to the console: one character on the model's output (print) effect. -/
def plat_term_write (c : BitVec 8) : SailM Unit :=
  PreSail.print_effect (Char.ofNat c.toNat).toString

/-- A byte read from the console: supplied by the environment, a finite choice over its 256 values. -/
def plat_term_read (_ : Unit) : SailM (BitVec 8) :=
  PreSail.undefined_bitvector 8

-- Reservations. `match_reservation` and `valid_reservation` are pure functions in the Sail
-- source, so they cannot read a reservation cell. This hart keeps no reservation: LR records
-- nothing, no reservation is ever valid, and every SC fails without writing memory.

/-- LR's reservation: not recorded. -/
def load_reservation (_ : physaddrbits) (_ : Nat) : SailM Unit := pure ()
/-- Whether an SC's address holds the reservation: never. -/
def match_reservation (_ : physaddrbits) : Bool := false
/-- Dropping the reservation: there is none to drop. -/
def cancel_reservation (_ : Unit) : SailM Unit := pure ()
/-- Whether a reservation is held (WRS.NTO / WRS.STO wait on it): never. -/
def valid_reservation (_ : Unit) : Bool := false

/-- Entropy for the Zkr `seed` CSR: a finite choice over the 2^16 values. -/
def get_16_random_bits (_ : Unit) : SailM (BitVec 16) :=
  PreSail.undefined_bitvector 16

/-- Experimental extensions are not enabled in this model. -/
def sys_enable_experimental_extensions (_ : Unit) : Bool := false

section defs

variable [Arch]

-- Floats
axiom riscv_f16Add : BitVec 3 → BitVec 16 → BitVec 16 → (BitVec 5 × BitVec 16)
axiom riscv_f16Sub : BitVec 3 → BitVec 16 → BitVec 16 → (BitVec 5 × BitVec 16)
axiom riscv_f16Mul : BitVec 3 → BitVec 16 → BitVec 16 → (BitVec 5 × BitVec 16)
axiom riscv_f16Div : BitVec 3 → BitVec 16 → BitVec 16 → (BitVec 5 × BitVec 16)
axiom riscv_f32Add : BitVec 3 → BitVec 32 → BitVec 32 → (BitVec 5 × BitVec 32)
axiom riscv_f32Sub : BitVec 3 → BitVec 32 → BitVec 32 → (BitVec 5 × BitVec 32)
axiom riscv_f32Mul : BitVec 3 → BitVec 32 → BitVec 32 → (BitVec 5 × BitVec 32)
axiom riscv_f32Div : BitVec 3 → BitVec 32 → BitVec 32 → (BitVec 5 × BitVec 32)
axiom riscv_f64Add : BitVec 3 → BitVec 64 → BitVec 64 → (BitVec 5 × BitVec 64)
axiom riscv_f64Sub : BitVec 3 → BitVec 64 → BitVec 64 → (BitVec 5 × BitVec 64)
axiom riscv_f64Mul : BitVec 3 → BitVec 64 → BitVec 64 → (BitVec 5 × BitVec 64)
axiom riscv_f64Div : BitVec 3 → BitVec 64 → BitVec 64 → (BitVec 5 × BitVec 64)
axiom riscv_f16MulAdd : BitVec 3 → BitVec 16 → BitVec 16 → BitVec 16 → (BitVec 5 × BitVec 16)
axiom riscv_f32MulAdd : BitVec 3 → BitVec 32 → BitVec 32 → BitVec 32 → (BitVec 5 × BitVec 32)
axiom riscv_f64MulAdd : BitVec 3 → BitVec 64 → BitVec 64 → BitVec 64 → (BitVec 5 × BitVec 64)
axiom riscv_f16Sqrt : BitVec 3 → BitVec 16 → (BitVec 5 × BitVec 16)
axiom riscv_f32Sqrt : BitVec 3 → BitVec 32 → (BitVec 5 × BitVec 32)
axiom riscv_f64Sqrt : BitVec 3 → BitVec 64 → (BitVec 5 × BitVec 64)
axiom riscv_f16ToI32 : BitVec 3 → BitVec 16 → (BitVec 5 × BitVec 32)
axiom riscv_f16ToUi32 : BitVec 3 → BitVec 16 → (BitVec 5 × BitVec 32)
axiom riscv_i32ToF16 : BitVec 3 → BitVec 32 → (BitVec 5 × BitVec 16)
axiom riscv_ui32ToF16 : BitVec 3 → BitVec 32 → (BitVec 5 × BitVec 16)
axiom riscv_f16ToI64 : BitVec 3 → BitVec 16 → (BitVec 5 × BitVec 64)
axiom riscv_f16ToUi64 : BitVec 3 → BitVec 16 → (BitVec 5 × BitVec 64)
axiom riscv_i64ToF16 : BitVec 3 → BitVec 64 → (BitVec 5 × BitVec 16)
axiom riscv_ui64ToF16 : BitVec 3 → BitVec 64 → (BitVec 5 × BitVec 16)
axiom riscv_f32ToI32 : BitVec 3 → BitVec 32 → (BitVec 5 × BitVec 32)
axiom riscv_f32ToUi32 : BitVec 3 → BitVec 32 → (BitVec 5 × BitVec 32)
axiom riscv_i32ToF32 : BitVec 3 → BitVec 32 → (BitVec 5 × BitVec 32)
axiom riscv_ui32ToF32 : BitVec 3 → BitVec 32 → (BitVec 5 × BitVec 32)
axiom riscv_f32ToI64 : BitVec 3 → BitVec 32 → (BitVec 5 × BitVec 64)
axiom riscv_f32ToUi64 : BitVec 3 → BitVec 32 → (BitVec 5 × BitVec 64)
axiom riscv_i64ToF32 : BitVec 3 → BitVec 64 → (BitVec 5 × BitVec 32)
axiom riscv_ui64ToF32 : BitVec 3 → BitVec 64 → (BitVec 5 × BitVec 32)
axiom riscv_f64ToI32 : BitVec 3 → BitVec 64 → (BitVec 5 × BitVec 32)
axiom riscv_f64ToUi32 : BitVec 3 → BitVec 64 → (BitVec 5 × BitVec 32)
axiom riscv_i32ToF64 : BitVec 3 → BitVec 32 → (BitVec 5 × BitVec 64)
axiom riscv_ui32ToF64 : BitVec 3 → BitVec 32 → (BitVec 5 × BitVec 64)
axiom riscv_f64ToI64 : BitVec 3 → BitVec 64 → (BitVec 5 × BitVec 64)
axiom riscv_f64ToUi64 : BitVec 3 → BitVec 64 → (BitVec 5 × BitVec 64)
axiom riscv_i64ToF64 : BitVec 3 → BitVec 64 → (BitVec 5 × BitVec 64)
axiom riscv_ui64ToF64 : BitVec 3 → BitVec 64 → (BitVec 5 × BitVec 64)
axiom riscv_f16ToF32 : BitVec 3 → BitVec 16 → (BitVec 5 × BitVec 32)
axiom riscv_f16ToF64 : BitVec 3 → BitVec 16 → (BitVec 5 × BitVec 64)
axiom riscv_f32ToF64 : BitVec 3 → BitVec 32 → (BitVec 5 × BitVec 64)
axiom riscv_f32ToF16 : BitVec 3 → BitVec 32 → (BitVec 5 × BitVec 16)
axiom riscv_f64ToF16 : BitVec 3 → BitVec 64 → (BitVec 5 × BitVec 16)
axiom riscv_f64ToF32 : BitVec 3 → BitVec 64 → (BitVec 5 × BitVec 32)
axiom riscv_f32ToBF16 : BitVec 3 → BitVec 32 → (BitVec 5 × BitVec 16)
axiom riscv_f16Lt : BitVec 16 → BitVec 16 → (BitVec 5 × Bool)
axiom riscv_f16Lt_quiet : BitVec 16 → BitVec 16 → (BitVec 5 × Bool)
axiom riscv_f16Le : BitVec 16 → BitVec 16 → (BitVec 5 × Bool)
axiom riscv_f16Le_quiet : BitVec 16 → BitVec 16 → (BitVec 5 × Bool)
axiom riscv_f16Eq : BitVec 16 → BitVec 16 → (BitVec 5 × Bool)
axiom riscv_f32Lt : BitVec 32 → BitVec 32 → (BitVec 5 × Bool)
axiom riscv_f32Lt_quiet : BitVec 32 → BitVec 32 → (BitVec 5 × Bool)
axiom riscv_f32Le : BitVec 32 → BitVec 32 → (BitVec 5 × Bool)
axiom riscv_f32Le_quiet : BitVec 32 → BitVec 32 → (BitVec 5 × Bool)
axiom riscv_f32Eq : BitVec 32 → BitVec 32 → (BitVec 5 × Bool)
axiom riscv_f64Lt : BitVec 64 → BitVec 64 → (BitVec 5 × Bool)
axiom riscv_f64Lt_quiet : BitVec 64 → BitVec 64 → (BitVec 5 × Bool)
axiom riscv_f64Le : BitVec 64 → BitVec 64 → (BitVec 5 × Bool)
axiom riscv_f64Le_quiet : BitVec 64 → BitVec 64 → (BitVec 5 × Bool)
axiom riscv_f64Eq : BitVec 64 → BitVec 64 → (BitVec 5 × Bool)
axiom riscv_f16roundToInt : BitVec 3 → BitVec 16 → Bool → (BitVec 5 × BitVec 16)
axiom riscv_f32roundToInt : BitVec 3 → BitVec 32 → Bool → (BitVec 5 × BitVec 32)
axiom riscv_f64roundToInt : BitVec 3 → BitVec 64 → Bool → (BitVec 5 × BitVec 64)

-- Termination of currentlyEnabled
instance : SizeOf extension where
  sizeOf := extension.ctorIdx

macro_rules | `(tactic| decreasing_trivial) => `(tactic| decide)
