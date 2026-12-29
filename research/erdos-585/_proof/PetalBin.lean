/- Copyright 2026. Licensed under the Apache License, Version 2.0. -/
import Diffuse

open Finset
namespace Erdos585.Dense

variable {V I : Type*} [DecidableEq V] [DecidableEq I] {J L : Finset I}
  {F R : I → Finset V} {d k : ℕ}

/-- Possible pairs of a label and a subset of its residual set, indexed
by an overlap of more than half the current size bound. -/
def bin (L : Finset I) (R : I → Finset V) (k : ℕ) (P : Finset V) :=
  (P.powerset.filter fun B => k < 2*B.card).biUnion fun B =>
    (L.filter fun i => B ⊆ R i).biUnion fun i =>
      (R i).powerset.image fun D => (i,D)

/-- Diffuseness pays for both subset choices and leaves a factor of d^(k+1). -/
theorem bin_bound (hd : 0 < d) (hk : 0 < k) (hf : Diffuse J F ((4*d^2)^2))
    (hl : L ⊆ J) (hr : ∀ i ∈ L, R i ⊆ F i) (hs : ∀ i ∈ L, (R i).card ≤ k)
    (P : Finset V) (hp : P.card ≤ k) :
    (bin L R k P).card * d^(k+1) ≤ J.card := by
  let S := P.powerset.filter fun B => k < 2*B.card
  let t := J.card / (4*d^2)^k
  have hS : S.card ≤ 2^k := by
    refine (card_filter_le _ _).trans ?_
    rw [card_powerset]
    exact Nat.pow_le_pow_right (by decide) hp
  have hfreq (B : Finset V) (hb : B ∈ S) :
      (L.filter fun i => B ⊆ R i).card ≤ t := by
    have hsub : (L.filter fun i => B ⊆ R i) ⊆ J.filter fun i => B ⊆ F i := by
      intro i hi
      obtain ⟨hi,hbi⟩ := mem_filter.mp hi
      exact mem_filter.mpr ⟨hl hi,hbi.trans (hr i hi)⟩
    apply (Nat.le_div_iff_mul_le (by positivity : 0 < (4*d^2)^k)).mpr
    refine (Nat.mul_le_mul (card_le_card hsub) ?_).trans (hf B)
    rw [← Nat.pow_mul]
    exact Nat.pow_le_pow_right (by positivity) (mem_filter.mp hb).2.le
  have hbin : (bin L R k P).card ≤ 2^k * (t * 2^k) := by
    refine (card_biUnion_le_card_mul S _ (t * 2^k) ?_).trans (Nat.mul_le_mul_right _ hS)
    intro B hb
    refine (card_biUnion_le_card_mul _ _ (2^k) ?_).trans (Nat.mul_le_mul_right _ (hfreq B hb))
    intro i hi
    refine card_image_le.trans ?_
    rw [card_powerset]
    exact Nat.pow_le_pow_right (by decide) (hs i (mem_filter.mp hi).1)
  calc
    _ ≤ 2^k * (t * 2^k) * d^(2*k) :=
      Nat.mul_le_mul hbin (Nat.pow_le_pow_right hd (by omega))
    _ = t * (4*d^2)^k := by
      rw [Nat.mul_pow, show (4 : ℕ) = 2 * 2 by rfl, Nat.mul_pow, Nat.pow_mul]
      ac_rfl
    _ ≤ J.card := Nat.div_mul_le_self _ _

#print axioms bin_bound
end Erdos585.Dense
