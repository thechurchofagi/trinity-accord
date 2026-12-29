/- Apache-2.0. Transport of the selected Poincare inequality and final cut tolerance. -/
import PickCutBase
import PickTrimScale
namespace Erdos585.Weave
open Common Finset Energy SimpleGraph Separate
noncomputable section
variable {V : Type} [Fintype V] [DecidableEq V]
    {H : SimpleGraph V} [DecidableRel H.Adj] {d C : ℝ} {A : Finset V}
    {x y : Sym2 V → V} {p : V → Prop} [DecidablePred p]

theorem trim_gap (hb : ∀ i j, H.Adj i j → (p i ↔ ¬p j))
    (he : ∀ i ∈ H.edgeFinset, s(x i,y i) = i)
    (hp : Poincare (inside H.edgeFinset x y A) x y C) :
    Gap (H.induce (↑A : Set V)) (fun i => p i.val) C := by
  have hxy (i) (hi : i ∈ H.edgeFinset) :
      (firstEnd i = x i ∧ lastEnd i = y i) ∨ (firstEnd i = y i ∧ lastEnd i = x i) :=
    Sym2.eq_iff.mp ((ends_eq i).trans (he i hi).symm)
  have hed : edgesOn H A = inside H.edgeFinset x y A := by
    ext i
    by_cases hi : i ∈ H.edgeFinset
    · rcases hxy i hi with ⟨h₁,h₂⟩|⟨h₁,h₂⟩ <;>
        simp only [edgesOn,inside,mem_filter,h₁,h₂]
      tauto
    · simp [edgesOn,inside,hi]
  apply induced_gap H p A hb
  rw [hed]
  intro f
  obtain ⟨a,ha⟩ := hp f
  refine ⟨a,?_⟩
  have hs (g : V → V → ℝ) (hg : ∀ i j, g i j = g j i) :
      (∑ i ∈ inside H.edgeFinset x y A, g (firstEnd i) (lastEnd i)) =
       ∑ i ∈ inside H.edgeFinset x y A, g (x i) (y i) := by
    apply sum_congr rfl
    intro i hi
    rcases hxy i (mem_filter.mp hi).1 with ⟨h₁,h₂⟩|⟨h₁,h₂⟩ <;> rw [h₁,h₂]
    exact hg _ _
  rw [vol,en,hs (fun i j => (f i-a)^2+(f j-a)^2) (fun _ _ => add_comm _ _),
    hs (fun i j => (f i-f j)^2) (fun _ _ => sub_sq_comm _ _)]
  exact ha

theorem trim_cut (hd : (2:ℝ)^6000 ≤ d)
    (he : ∀ i ∈ H.edgeFinset, s(x i,y i) = i)
    (hp : ∀ i ∈ H.edgeFinset, ¬p (x i) ∧ p (y i))
    (h : Balance (inside H.edgeFinset x y A) x y A (side p) d (trim_tau d)) :
    CutOK (H.induce (↑A : Set V)) d := by
  apply (inside_cut_iff A he hp).mpr
  have hd' : 0 < d := lt_of_lt_of_le (by positivity) hd
  have ht : trim_tau d ≤ 1/20 := by
    rw [trim_tau,neg_div,Real.rpow_neg hd'.le,← one_div]
    apply one_div_le_one_div_of_le (by norm_num)
    apply le_trans _ (Real.rpow_le_rpow (by norm_num) hd (by norm_num : (0:ℝ) ≤ 1/80))
    rw [← Real.rpow_natCast_mul (by norm_num)]
    apply le_trans (show (20:ℝ) ≤ (2:ℝ)^((5:ℕ):ℝ) by norm_num)
    exact Real.rpow_le_rpow_of_exponent_le (by norm_num) (by norm_num)
  intro T hT
  exact (h T hT).trans (mul_le_mul_of_nonneg_right ht (sum_nonneg fun _ _ => abs_nonneg _))

#print axioms trim_gap
#print axioms trim_cut
end
end Erdos585.Weave
