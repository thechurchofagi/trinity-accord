/- Apache-2.0. Balance after deletion when the Poincaré constant times
the local deletion fraction is small. -/
import SmoothChoice

namespace Erdos585.Common
open Energy Rademacher Finset
variable {V I : Type*} [Fintype V] [DecidableEq V] [DecidableEq I]
  {E : Finset I} {u v : I → V} {right : V → Prop} [DecidablePred right]
  {Z : Finset V} {ρ D C : ℝ}

omit [Fintype V] [DecidableEq I] in
private lemma smaller_volume (hp : Poincare E u v C) (S T : Finset V)
    (hd : Disjoint S T) (hs : vol E u v (bit S) ≤ vol E u v (bit T)) :
    vol E u v (bit S) ≤ 4 * (C * cut E u v S) := by
  obtain ⟨a, ha⟩ := hp (bit S)
  rw [cut_bit] at ha
  have hm (X : Finset V) (hx : ∀ z, (bit X z)^2 ≤ 4 * (bit S z - a)^2) :
      vol E u v (bit X) ≤ 4 * (C * cut E u v S) := by
    apply le_trans _ (mul_le_mul_of_nonneg_left ha (by norm_num : (0:ℝ) ≤ 4))
    rw [vol, vol, mul_sum]
    apply sum_le_sum
    intro i _
    rw [mul_add]
    exact add_le_add (hx _) (hx _)
  by_cases h : a ≤ 1/2
  · apply hm S
    intro z
    by_cases hz : z ∈ S
    · simp only [bit, ite_eq_left hz]
      nlinarith only [h, sq_nonneg (a-1/2)]
    · simp only [bit, ite_eq_right hz]
      norm_num
      positivity
  · apply hs.trans (hm T ?_)
    intro z
    by_cases hz : z ∈ T
    · have h' : z ∉ S := fun he => disjoint_left.mp hd he hz
      simp only [bit, ite_eq_left hz, ite_eq_right h']
      nlinarith only [h, sq_nonneg (a-1/2)]
    · rw [show bit T z = 0 from ite_eq_right hz, show (0:ℝ)^2 = 0 by norm_num]
      positivity

omit [Fintype V] [DecidableEq I] in
private lemma bounded_flux (S : Finset V) (f : V → ℝ) (b : ℝ)
    (hf : ∀ i ∈ E, |grad u v f i| ≤ b) :
    |∑ i ∈ E, grad u v (bit S) i * grad u v f i| ≤ b * cut E u v S := by
  apply (abs_sum_le_sum_abs _ _).trans
  rw [cut, mul_sum]
  apply sum_le_sum
  intro i hi
  rw [abs_mul, mul_comm]
  exact mul_le_mul_of_nonneg_right (hf i hi) (abs_nonneg _)

namespace DemandData
variable (H : DemandData E u v right Z D ρ)
include H

/-- A deleted edge crosses a retained set only at a retained endpoint
with a deleted neighbor. Count such neighbors with multiplicities. -/
private lemma lost_bound (S : Finset V) (hS : S ⊆ univ \ Z) :
    cut (E \ kept E u v Z) u v S ≤ ρ * vol E u v (bit S) := by
  let f (i : I) := bit Z (v i) * (bit S (u i))^2 + bit Z (u i) * (bit S (v i))^2
  have hsum : ∑ i ∈ E, f i = ∑ z, neighborSum E u v (bit Z) z * (bit S z)^2 := by
    simp only [neighborSum, sum_mul]
    rw [sum_comm]
    apply sum_congr rfl
    intro i _
    simp [f, add_mul, ite_mul, sum_add_distrib]
  have hzero (z : V) (hz : z ∈ Z) : z ∉ S := fun h => (mem_sdiff.mp (hS h)).2 hz
  calc
    _ ≤ ∑ i ∈ E \ kept E u v Z, f i := by
      apply sum_le_sum
      intro i hi
      obtain ⟨hi,hn⟩ := mem_sdiff.mp hi
      by_cases hx : u i ∈ Z
      · by_cases hy : v i ∈ S <;> simp [bit, f, hx, hzero _ hx, hy]
      · have hy : v i ∈ Z := by
          by_contra hh
          exact hn (mem_filter.mpr ⟨hi,mem_sdiff.mpr ⟨mem_univ _,hx⟩,
            mem_sdiff.mpr ⟨mem_univ _,hh⟩⟩)
        by_cases ht : u i ∈ S <;> simp [bit, f, hy, hzero _ hy, ht]
    _ ≤ ∑ i ∈ E, f i := by
      apply sum_le_sum_of_subset_of_nonneg sdiff_subset
      intro i _ _
      unfold f bit
      split_ifs <;> positivity
    _ ≤ _ := by
      rw [hsum, vol, ← degree_sum E u v (fun z => (bit S z)^2), mul_sum]
      apply sum_le_sum
      intro z _
      rw [← mul_assoc]
      exact mul_le_mul_of_nonneg_right (H.neighbors z) (sq_nonneg _)

private lemma small_balance (hp : Poincare E u v C) (hc : 0 ≤ C) (h : ρ*C ≤ 1/8)
    (S T : Finset V) (hS : S ⊆ univ \ Z) (hd : Disjoint S T)
    (hs : vol E u v (bit S) ≤ vol E u v (bit T)) :
    |flow (kept E u v Z) u v S - D * ∑ z ∈ S, side right z| ≤
      100*(1+C)*ρ * cut (kept E u v Z) u v S := by
  let K := kept E u v Z
  let L := E \ K
  let a := erasePotential E u v right Z D
  let g (i : I) := grad u v (bit S) i * grad u v a i
  have hk : K ⊆ E := filter_subset _ _
  have hf : flow L u v S + flow K u v S = flow E u v S := sum_sdiff hk
  have hcut : cut L u v S + cut K u v S = cut E u v S := sum_sdiff hk
  have hn : 0 ≤ cut E u v S := sum_nonneg fun _ _ => abs_nonneg _
  have hρ := H.nonneg
  have hL : cut L u v S ≤ ρ * (4 * (C * cut E u v S)) :=
    (H.lost_bound S hS).trans (mul_le_mul_of_nonneg_left (smaller_volume hp S T hd hs) hρ)
  have hE : cut E u v S ≤ 2 * cut K u v S := by
    linarith only [hcut, hL, mul_le_mul_of_nonneg_right h hn]
  have hload := centered_load E u v (eraseSource E u v right Z D) (bit S) C (4*ρ)
    (by positivity) hp H.source H.zero (fun z => by by_cases hh : z ∈ S <;> simp [bit,hh])
  rw [cut_bit] at hload
  have hG : |∑ i ∈ E, g i| ≤ 5 * cut L u v S + 4*ρ * cut K u v S := by
    rw [← sum_sdiff (f := g) hk]
    exact (abs_add_le _ _).trans (add_le_add
      (bounded_flux S a 5 (fun i _ => H.removed i)) (bounded_flux S a (4*ρ) H.keep))
  have hset : S \ Z = S := by
    ext z
    exact ⟨fun hh => (mem_sdiff.mp hh).1, fun hh => mem_sdiff.mpr ⟨hh, (mem_sdiff.mp (hS hh)).2⟩⟩
  have hid := H.cut_identity S
  rw [hset, ← hf, add_sub_assoc] at hid
  have hdel : |flow L u v S| ≤ cut L u v S := abs_sum_le_sum_abs _ _
  rw [eq_sub_iff_add_eq'.mpr hid]
  apply (abs_sub _ _).trans
  apply (add_le_add ((abs_add_le _ _).trans (add_le_add hload hG)) hdel).trans
  have hnk : 0 ≤ cut K u v S := sum_nonneg fun _ _ => abs_nonneg _
  change _ ≤ 100*(1+C)*ρ * cut K u v S
  linarith only [hL, mul_le_mul_of_nonneg_left hE (show 0 ≤ ρ*C by positivity),
    mul_nonneg hρ hnk, mul_nonneg (mul_nonneg hρ hc) hnk]

/-- If the deletion fraction times the Poincaré constant is small, the
smaller retained side of each cut controls the imbalance directly. -/
theorem growing_balance (hp : Poincare E u v C) (hc : 0 ≤ C) (h : ρ*C ≤ 1/8) :
    Balance (kept E u v Z) u v (univ \ Z) (side right) D (100*(1+C)*ρ) := by
  intro S hS
  let T := (univ \ Z) \ S
  let K := kept E u v Z
  have hd : Disjoint S T := disjoint_left.mpr fun _ h₁ h₂ => (mem_sdiff.mp h₂).2 h₁
  rcases _root_.le_total (vol E u v (bit S)) (vol E u v (bit T)) with hs | ht
  · exact H.small_balance hp hc h S T hS hd hs
  have hh := H.small_balance hp hc h T S sdiff_subset hd.symm ht
  have hsum : (∑ z ∈ T, side right z) = -(∑ z ∈ S, side right z) :=
    eq_neg_of_add_eq_zero_left ((sum_sdiff hS).trans H.parity)
  have hflip (z : V) (hz : z ∈ univ \ Z) : bit T z = 1 - bit S z := by
    by_cases h' : z ∈ S <;> simp [T,bit,hz,h']
  have he (i : I) (hi : i ∈ K) : bit T (u i) - bit T (v i) = -(bit S (u i) - bit S (v i)) := by
    rw [hflip _ (mem_filter.mp hi).2.1, hflip _ (mem_filter.mp hi).2.2]
    ring
  have hfl : flow K u v T = -flow K u v S := by
    rw [flow, flow, ← sum_neg_distrib]
    exact sum_congr rfl he
  have hct : cut K u v T = cut K u v S := by
    apply sum_congr rfl
    intro i hi
    rw [he i hi, abs_neg]
  rw [hsum, hfl, hct, mul_neg, neg_sub_neg, abs_sub_comm] at hh
  exact hh

#print axioms growing_balance
end DemandData
end Erdos585.Common
