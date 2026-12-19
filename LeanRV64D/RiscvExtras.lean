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

-- Platform definitions (sys/platform.sail, core/sys_regs.sail, prelude/prelude.sail), over the
-- model's own effects. The LR/SC reservation is defined in Sail (sys/sys_reservation.sail).

/-- A byte written to the console: one character on the model's output (print) effect. -/
def plat_term_write (c : BitVec 8) : SailM Unit :=
  PreSail.print_effect (Char.ofNat c.toNat).toString

/-- A byte read from the console: supplied by the environment, a finite choice over its 256 values. -/
def plat_term_read (_ : Unit) : SailM (BitVec 8) :=
  PreSail.undefined_bitvector 8

/-- Entropy for the Zkr `seed` CSR: a finite choice over the 2^16 values. -/
def get_16_random_bits (_ : Unit) : SailM (BitVec 16) :=
  PreSail.undefined_bitvector 16

/-- Experimental extensions are not enabled in this model. -/
def sys_enable_experimental_extensions (_ : Unit) : Bool := false

-- The softfloat functions (riscv_f16Add ... riscv_f64roundToInt) are not declared: this model
-- has no floating-point instructions, and nothing in it refers to them.

-- Termination of currentlyEnabled
instance : SizeOf extension where
  sizeOf := extension.ctorIdx

macro_rules | `(tactic| decreasing_trivial) => `(tactic| decide)
