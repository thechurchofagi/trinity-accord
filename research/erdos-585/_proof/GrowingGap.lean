/- Apache-2.0. Preserve the Poincaré bound by extending at the mean
   whenever the fraction of deleted neighbors is small relative to the gap. -/
import SmoothChoice

namespace Erdos585.Common
open Energy Finset
noncomputable section
variable {V I : Type*} [Fintype V] [DecidableEq V] [DecidableEq I]
    {E : Finset I} {u v : I → V} {Z : Finset V} {ρ C : ℝ}

/-- Center on surviving vertices using their original degrees, then put zero
    on the deleted vertices. This extension loses at most ρ times its mass. -/
private lemma preserve_gap {k : ℝ} (hk0 : 0 ≤ k) (hp : Poincare E u v C) (hc : 0 ≤ C) (h : ρ*C*k ≤ k-1)
    (houter : ∀ f : V → ℝ, (∑ i ∈ E \ kept E u v Z,
      ((if u i ∈ Z then 0 else (f (u i))^2) + (if v i ∈ Z then 0 else (f (v i))^2))) ≤
      ρ * vol E u v f) : Poincare (kept E u v Z) u v (k*C) := by
  intro f
  let B := univ \ Z
  let d := degAt E u v
  let m := (∑ w ∈ B, d w * f w) / ∑ w ∈ B, d w
  let g := fun w => if w ∈ Z then (0 : ℝ) else f w - m
  refine ⟨m,?_⟩
  have hz : ∑ i ∈ E, (g (u i) + g (v i)) = 0 := by
    rw [← degree_sum E u v g]
    have hs : (∑ w, d w * g w) = ∑ w ∈ B, d w * (f w - m) := by
      rw [show B = univ.filter (fun w => w ∉ Z) by ext; simp [B],sum_filter]
      apply sum_congr rfl
      intro w _
      by_cases hw : w ∈ Z <;> simp [g,hw]
    change (∑ w, d w * g w) = 0
    rw [hs]
    by_cases he : (∑ w ∈ B, d w) = 0
    · have hd (w : V) (_ : w ∈ B) : 0 ≤ d w :=
        sum_nonneg fun _ _ => add_nonneg (sq_nonneg _) (sq_nonneg _)
      apply sum_eq_zero
      intro w hw
      rw [(sum_eq_zero_iff_of_nonneg hd).mp he w hw,zero_mul]
    · simp only [mul_sub,sum_sub_distrib,← sum_mul]
      exact sub_eq_zero.mpr (mul_div_cancel₀ _ he).symm
  obtain ⟨a,ha⟩ := hp g
  have hmin : vol E u v g ≤ vol E u v (fun w => g w - a) := by
    have ht : vol E u v g = vol E u v (fun w => g w - a) +
        2*a*(∑ i ∈ E, (g (u i) + g (v i))) - ∑ _i ∈ E, 2*a^2 := by
      unfold vol
      rw [mul_sum,← sum_add_distrib,← sum_sub_distrib]
      apply sum_congr rfl
      intro i _
      ring
    rw [hz,mul_zero,add_zero] at ht
    exact ht.le.trans (sub_le_self _ (sum_nonneg (fun _ _ => by positivity)))
  have hk : kept E u v Z ⊆ E := filter_subset _ _
  have hcost : en (E \ kept E u v Z) u v g ≤ ρ * vol E u v g := by
    apply le_trans _ (houter g)
    apply sum_le_sum
    intro i hi
    obtain ⟨hi,hn⟩ := mem_sdiff.mp hi
    by_cases hu : u i ∈ Z
    · by_cases hv : v i ∈ Z <;> simp [g,hu,hv]
      exact (sub_sq_comm _ _).le
    · by_cases hv : v i ∈ Z
      · simp [g,hu,hv]
      · exact (hn (mem_filter.mpr ⟨hi,mem_sdiff.mpr ⟨mem_univ _,hu⟩,
          mem_sdiff.mpr ⟨mem_univ _,hv⟩⟩)).elim
  have hv : vol (kept E u v Z) u v (fun w => f w - m) ≤ vol E u v g := by
    apply le_trans _ (sum_le_sum_of_subset_of_nonneg hk
      (fun _ _ _ => add_nonneg (sq_nonneg _) (sq_nonneg _)))
    apply le_of_eq
    apply sum_congr rfl
    intro i hi
    obtain ⟨hu,hv⟩ := (mem_filter.mp hi).2
    simp only [g,ite_eq_right (mem_sdiff.mp hu).2,ite_eq_right (mem_sdiff.mp hv).2]
  have hsplit : en (E \ kept E u v Z) u v g + en (kept E u v Z) u v f = en E u v g := by
    have he : en (kept E u v Z) u v f = en (kept E u v Z) u v g := by
      apply sum_congr rfl
      intro i hi
      obtain ⟨hu,hv⟩ := (mem_filter.mp hi).2
      simp only [g,ite_eq_right (mem_sdiff.mp hu).2,ite_eq_right (mem_sdiff.mp hv).2]
      ring
    rw [he]
    exact sum_sdiff hk
  have hn : 0 ≤ vol E u v g := sum_nonneg fun _ _ => add_nonneg (sq_nonneg _) (sq_nonneg _)
  apply hv.trans
  rw [← hsplit] at ha
  have hh : vol E u v g ≤ C * (ρ * vol E u v g + en (kept E u v Z) u v f) :=
    (hmin.trans ha).trans (mul_le_mul_of_nonneg_left (add_le_add_left hcost _) hc)
  linarith only [mul_le_mul_of_nonneg_left hh hk0,mul_le_mul_of_nonneg_right h hn]

theorem growing_gap_aux (hp : Poincare E u v C) (hc : 0 ≤ C) (h : ρ*C ≤ 7/8)
    (houter : ∀ f : V → ℝ, (∑ i ∈ E \ kept E u v Z,
      ((if u i ∈ Z then 0 else (f (u i))^2) + (if v i ∈ Z then 0 else (f (v i))^2))) ≤
      ρ * vol E u v f) : Poincare (kept E u v Z) u v (8*C) := by
  exact preserve_gap (by norm_num : (0:ℝ) ≤ 8) hp hc (by linarith only [h]) houter

/-- In the presence of a local deleted-neighbor bound one may incur only
    a factor of two if the deleted fraction times C is at most a half. -/
theorem DemandData.growing_gap {right : V → Prop} [DecidablePred right] {D : ℝ}
    (H : DemandData E u v right Z D ρ) (hp : Poincare E u v C)
    (hc : 0 ≤ C) (h : ρ*C ≤ 1/2) : Poincare (kept E u v Z) u v (2*C) := by
  apply preserve_gap (ρ := ρ) (by norm_num : (0:ℝ) ≤ 2) hp hc (by linarith only [h])
  intro f
  let cost (i : I) := bit Z (v i) * (f (u i))^2 + bit Z (u i) * (f (v i))^2
  have hsum : (∑ w, neighborSum E u v (bit Z) w * (f w)^2) = ∑ i ∈ E, cost i := by
    simp_rw [neighborSum,sum_mul]
    rw [sum_comm]
    apply sum_congr rfl
    intro i _
    simp only [cost,add_mul,ite_mul,zero_mul,sum_add_distrib,sum_ite_eq,mem_univ,ite_true]
  have hbound : (∑ i ∈ E, cost i) ≤ ρ * vol E u v f := by
    rw [← hsum,vol,← degree_sum E u v (fun w => (f w)^2),mul_sum]
    apply sum_le_sum
    intro w _
    rw [← mul_assoc]
    exact mul_le_mul_of_nonneg_right (H.neighbors w) (sq_nonneg _)
  have hnn (i : I) : 0 ≤ cost i := by
    unfold cost bit
    split_ifs <;> positivity
  apply le_trans _ hbound
  apply le_trans _ (sum_le_sum_of_subset_of_nonneg
    (show E \ kept E u v Z ⊆ E from sdiff_subset) (fun i _ _ => hnn i))
  apply sum_le_sum
  intro i hi
  obtain ⟨hi,hn⟩ := mem_sdiff.mp hi
  by_cases hu : u i ∈ Z
  · by_cases hv : v i ∈ Z
    · rw [ite_eq_left hu,ite_eq_left hv,zero_add]
      exact hnn i
    · simp [cost,bit,hu,hv]
  · have hv : v i ∈ Z := by
      by_contra h
      exact hn (mem_filter.mpr ⟨hi,mem_sdiff.mpr ⟨mem_univ _,hu⟩,
        mem_sdiff.mpr ⟨mem_univ _,h⟩⟩)
    simp [cost,bit,hu,hv]

#print axioms growing_gap_aux
#print axioms DemandData.growing_gap
end
end Erdos585.Common
