/- Apache-2.0. Shrinking a spread family while retaining original indices.
   Based on the spread method of Alweiss, Lovett, Wu, Zhang and Rao. -/
import Diffuse
namespace Erdos585.Dense
open Finset
noncomputable section
variable {V I : Type*} [DecidableEq V] {U X T : Finset V}
  {L : Finset I} {R : I → Finset V} {d k : ℕ}

def pick (L : Finset I) (R : I → Finset V) (T : Finset V) :=
  if h : ∃ i ∈ L, R i ⊆ T then R h.choose else ∅

lemma pick_eq (h : ∃ i ∈ L, R i ⊆ T) :
    (∃ i ∈ L, R i = pick L R T) ∧ pick L R T ⊆ T := by
  unfold pick
  rw [dite_eq_left h]
  exact ⟨⟨h.choose,h.choose_spec.1,rfl⟩,h.choose_spec.2⟩

lemma pick_size (h : ∀ i ∈ L, (R i).card ≤ k) (T : Finset V) :
    (pick L R T).card ≤ k := by
  unfold pick
  split
  next he => exact h _ he.choose_spec.1
  next => simp

def scraps (L : Finset I) (R : I → Finset V) (X : Finset V) (i : I) :=
  pick L R (X ∪ R i) \ X

lemma scraps_sub {i : I} (hi : i ∈ L) : scraps L R X i ⊆ R i := by
  have hp := (pick_eq (show ∃ j ∈ L, R j ⊆ X ∪ R i from ⟨i,hi,subset_union_right⟩)).2
  intro z hz
  obtain ⟨hz,hn⟩ := mem_sdiff.mp hz
  exact (mem_union.mp (hp hz)).resolve_left hn

def waste (L : Finset I) (R : I → Finset V) (k : ℕ) (X : Finset V) :=
  L.filter fun i => k < 2 * (scraps L R X i).card

lemma law_enlarge (hd : 0 < d) (hx : X ⊆ T) (hh : T.card ≤ X.card+k) :
    law U (1/(d:ℝ)) X ≤ (d:ℝ)^k * law U (1/(d:ℝ)) T := by
  have hd' : (1:ℝ) ≤ d := by exact_mod_cast hd
  have hq : 0 ≤ 1 - 1/(d:ℝ) := sub_nonneg.mpr ((one_div_le_one_div_of_le
    (by norm_num : (0:ℝ) < 1) hd').trans (by norm_num))
  unfold law
  rw [← mul_assoc]
  apply mul_le_mul _ (pow_le_pow_of_le_one hq (by simp)
    (Nat.sub_le_sub_left (card_le_card hx) _)) (by positivity) (by positivity)
  rw [one_div,inv_pow,inv_pow,← div_eq_mul_inv,← one_div,div_le_div_iff₀ (by positivity) (by positivity),
    one_mul,mul_comm,← pow_add]
  exact pow_le_pow_right₀ hd' hh

#print axioms law_enlarge
end
end Erdos585.Dense
