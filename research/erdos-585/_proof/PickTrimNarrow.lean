/- Apache-2.0. Adapted for the wider tolerance of the Hamiltonian input. -/
import PickTrimUniform
/- Adapted from the Apache-2.0 implementation. A failed balance forces an explicit load excess
on a cut having small boundary relative to both sides. -/

namespace Erdos585.Common
open Energy Rademacher Finset
noncomputable section
variable {V : Type*} [Fintype V] [DecidableEq V]
    {F : Finset (Sym2 V)} {x y : Sym2 V → V}
    {right : V → Prop} [DecidablePred right] {Z : Finset V} {D : ℝ}

def TrimNarrow (F : Finset (Sym2 V)) (x y : Sym2 V → V) (right : V → Prop)
    [DecidablePred right] (Z : Finset V) (D : ℝ) (S : Finset V) : Prop :=
  400 * trim_slack D * cut F x y S < |load F x y (eraseSource F x y right Z D) (bit S)| ∧
  100 * trim_slack D * cut F x y S < trim_sparse D *
    min (vol F x y (bit S)) (vol F x y (bit (univ \ S)))

omit [Fintype V] in
private lemma narrow_flux {E : Finset (Sym2 V)} {u : V → ℝ} {b : ℝ}
    (h : ∀ i ∈ E, |grad x y u i| ≤ b) (T : Finset V) :
    |∑ i ∈ E, grad x y (bit T) i * grad x y u i| ≤ b * cut E x y T := by
  apply (abs_sum_le_sum_abs _ _).trans
  rw [cut,mul_sum]
  apply sum_le_sum
  intro i hi
  rw [abs_mul,mul_comm]
  exact mul_le_mul_of_nonneg_right (h i hi) (abs_nonneg _)

private lemma load_both (hz : TrimLocalChoice F x y right Z D) (S : Finset V) :
    |load F x y (eraseSource F x y right Z D) (bit S)| ≤ 4 * trim_sparse D *
      min (vol F x y (bit S)) (vol F x y (bit (univ \ S))) := by
  let z := eraseSource F x y right Z D
  have h (T : Finset V) : |load F x y z (bit T)| ≤ 4*trim_sparse D * vol F x y (bit T) := by
    have he := load_bound F x y z (bit T) (bit T) (4*trim_sparse D) 1 hz.2.source
      (fun v => by unfold bit; split <;> norm_num)
    simpa only [mul_one] using he
  have hc : bit (univ \ S) = fun v => 1 - bit S v := by
    funext v
    by_cases hv : v ∈ S <;> simp [bit,hv]
  have h' := h (univ \ S)
  have e : load F x y z (bit (univ \ S)) = - load F x y z (bit S) := by
    rw [hc,load_sub F x y z (fun _ => 1) (bit S),hz.2.zero,zero_sub]
  rw [e,abs_neg] at h'
  rw [mul_min_of_nonneg _ _ (mul_nonneg (by norm_num) hz.2.nonneg)]
  exact le_min (h _) h'

theorem trim_narrow_cut (hd : (2:ℝ)^6000 ≤ D) (hz : TrimLocalChoice F x y right Z D)
    (he : EraseControl F x y Z (trim_slack D))
    (hn : ¬Balance (kept F x y Z) x y (univ \ Z) (side right) D (trim_tau D)) :
    ∃ S, TrimNarrow F x y right Z D S := by
  obtain ⟨h₀,h₁,h₂,h₃⟩ := trim_slack_rate hd
  have hpos := h₀.trans h₁
  by_contra h
  have hh (T : Finset V) : |load F x y (eraseSource F x y right Z D) (bit T)| ≤
      400 * trim_slack D * cut F x y T := by
    apply le_of_not_gt
    intro ht
    exact h ⟨T,ht,by linarith only [ht,load_both hz T]⟩
  have hd' : EraseDemand F x y Z (side right) D (101*(4*trim_slack D)) := by
    intro T
    let R := kept F x y Z
    have hR : R ⊆ F := filter_subset _ _
    have hsub : cut R x y T ≤ cut F x y T :=
      sum_le_sum_of_subset_of_nonneg hR (fun _ _ _ => abs_nonneg _)
    have hk := narrow_flux hz.2.keep T
    have hr := narrow_flux (E:=F \ R) (fun i _ => hz.2.removed i) T
    rw [hz.2.cut_identity, ← sum_sdiff (f := fun i =>
      grad x y (bit T) i * grad x y (erasePotential F x y right Z D) i) hR]
    apply (abs_add_le _ _).trans
    apply (add_le_add (hh T) ((abs_add_le _ _).trans (add_le_add hr hk))).trans
    have hv : 0 ≤ cut R x y T := sum_nonneg fun _ _ => abs_nonneg _
    change 400 * trim_slack D * cut F x y T + (5 * cut (F \ R) x y T + 4*trim_sparse D * cut R x y T) ≤
      101 * (4*trim_slack D) * cut F x y T + 5 * cut (F \ R) x y T
    linarith only [mul_le_mul_of_nonneg_left hsub hpos,mul_le_mul_of_nonneg_right h₁ hv]
  apply hn
  intro T hT
  exact (he.balance h₂ (by positivity) hd' T hT).trans
    (mul_le_mul_of_nonneg_right h₃ (sum_nonneg fun _ _ => abs_nonneg _))

#print axioms trim_narrow_cut
end
end Erdos585.Common
