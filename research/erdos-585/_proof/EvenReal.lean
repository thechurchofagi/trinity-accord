/- Apache-2.0. Exact real rounding from signs of even subsets.
   A finite set of outputs suffices, without a uniform lower bound on cut size. -/
import EvenRound
import SignedGrid
namespace Erdos585.Common
open Finset
variable {V J : Type*}

theorem even_real {U : Finset V} {p : V → ℝ} {g : J → V → ℝ} {b : J → ℝ}
    (h : EvenSign U p g b) (hp : ∀ i, p i = 1 ∨ p i = -1)
    (w : V → ℝ) (hw : ∀ i ∈ U, 0 ≤ w i ∧ w i ≤ 1)
    (k : ℤ) (hk : (∑ i ∈ U, w i * p i) = (k:ℝ)) :
    ∃ R ⊆ U, (∑ i ∈ R, p i) = (k:ℝ) ∧
      ∀ j, |(∑ i ∈ R, g j i) - ∑ i ∈ U, w i * g j i| ≤ b j := by
  classical
  let err (R : Finset V) (j : J) :=
    |(∑ i ∈ R, g j i) - ∑ i ∈ U, w i * g j i| - b j
  let scale (j : J) := (∑ i ∈ U, |g j i|) - b j
  by_contra hh
  have hbound (R : Finset V) : ∃ n : ℕ, R ⊆ U → (∑ i ∈ R, p i) = (k:ℝ) →
      ∀ m ≥ n, ∃ j, scale j < (2:ℝ)^m * err R j := by
    by_cases hv : R ⊆ U ∧ (∑ i ∈ R, p i) = (k:ℝ)
    · have hf : ¬ ∀ j, |(∑ i ∈ R, g j i) - ∑ i ∈ U, w i * g j i| ≤ b j :=
        fun ha => hh ⟨R,hv.1,hv.2,ha⟩
      obtain ⟨j,hj⟩ := not_forall.mp hf
      have he : 0 < err R j := sub_pos.mpr (lt_of_not_ge hj)
      obtain ⟨n,hn⟩ := pow_unbounded_of_one_lt (scale j/err R j) (by norm_num : (1:ℝ)<2)
      exact ⟨n,fun _ _ m hm => ⟨j,(div_lt_iff₀ he).mp
        (hn.trans_le (pow_le_pow_right₀ (by norm_num) hm))⟩⟩
    · exact ⟨0,fun hu he => (hv ⟨hu,he⟩).elim⟩
  choose N hn using hbound
  let m := U.powerset.sup N
  obtain ⟨a,ha,hk',hcl⟩ := signed_grid hp hw k hk m
  obtain ⟨R,hR,ht,hr⟩ := even_round h hp m a ha k hk'
  obtain ⟨j,hj⟩ := hn R hR ht m (le_sup (f:=N) (mem_powerset.mpr hR))
  have ht' : |(∑ i ∈ U, (a i:ℝ)*g j i) - (2:ℝ)^m * ∑ i ∈ U, w i * g j i| ≤
      ∑ i ∈ U, |g j i| := by
    rw [mul_sum,← sum_sub_distrib]
    apply (abs_sum_le_sum_abs _ _).trans
    apply sum_le_sum
    intro i hi
    rw [← mul_assoc,← sub_mul,abs_mul]
    exact mul_le_of_le_one_left (abs_nonneg _) (hcl i hi)
  have hh' := (abs_sub_le ((2:ℝ)^m * ∑ i ∈ R, g j i)
    (∑ i ∈ U, (a i:ℝ)*g j i) ((2:ℝ)^m * ∑ i ∈ U, w i * g j i)).trans
      (add_le_add (hr j) ht')
  rw [← mul_sub,abs_mul,abs_of_pos (by positivity : (0:ℝ) < 2^m)] at hh'
  unfold scale err at hj
  linarith only [hj,hh']

#print axioms even_real
end Erdos585.Common
