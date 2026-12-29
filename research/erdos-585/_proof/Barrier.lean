/- Apache-2.0. A two-edge balanced cut blocks simultaneous expansion of
   exact positive-degree spanning factors, regardless of the Poincaré constant. -/
import Obstruction
open Finset
namespace Erdos585.Energy
noncomputable section
variable {X Y I : Type*} [DecidableEq X] [DecidableEq Y] [Fintype X] [Fintype Y]
  {F U W : Finset I} {x : I → X} {y : I → Y} {L : Finset X} {R : Finset Y} {m : ℕ} {C : ℝ}

lemma regular_volume (hx : ∀ u, Split.deg F x u = m) (hy : ∀ v, Split.deg F y v = m)
    (f : X ⊕ Y → ℝ) :
    vol F (leftEnd x Y) (rightEnd X y) f = (m:ℝ) * mass univ f := by
  rw [vol,sum_add_distrib,mass,Fintype.sum_sum_type,mul_add]
  exact congrArg₂ (· + ·)
    (sumByEnd hx (fun i => (f (Sum.inl i))^2)) (sumByEnd hy (fun i => (f (Sum.inr i))^2))

omit [Fintype X] [Fintype Y] in
lemma box_count (F : Finset I) (x : I → X) (y : I → Y) (L : Finset X) (R : Finset Y) :
    box F x y L R = ((F.filter (fun i => x i ∈ L ∧ y i ∈ R)).card:ℝ) := by
  rw [box,← sum_boole]
  apply sum_congr rfl
  intro i _
  by_cases h : x i ∈ L <;> by_cases g : y i ∈ R <;> simp [bit,h,g]

/-- A positive regular factor with finite Poincaré constant crosses every
    nontrivial balanced cut at least twice. -/
theorem balanced_cut_two (hx : ∀ u, Split.deg F x u = m) (hy : ∀ v, Split.deg F y v = m)
    (hm : 0 < m) (hp : Poincare F (leftEnd x Y) (rightEnd X y) C)
    (he : #L = #R) (hin : L.Nonempty) (hout : ∃ u, u ∉ L) :
    2 ≤ cut F (leftEnd x Y) (rightEnd X y) (L.disjSum R) := by
  let A := L.disjSum R
  have hpos : 0 < cut F (leftEnd x Y) (rightEnd X y) A := by
    by_contra! h
    have hz : cut F (leftEnd x Y) (rightEnd X y) A = 0 :=
      le_antisymm h (sum_nonneg fun _ _ => abs_nonneg _)
    obtain ⟨t,ht⟩ := hp (bit A)
    rw [regular_volume hx hy,cut_bit,hz,mul_zero] at ht
    have hh := nonpos_of_mul_nonpos_right ht (show 0 < (m:ℝ) by exact_mod_cast hm)
    have eq : ∀ v : X ⊕ Y, bit A v = t := by
      intro v
      have hs : (bit A v - t)^2 ≤ mass univ (fun u => bit A u - t) :=
        single_le_sum (f := fun u => (bit A u - t)^2) (fun _ _ => sq_nonneg _) (mem_univ v)
      exact sub_eq_zero.mp (sq_eq_zero_iff.mp (le_antisymm (hs.trans hh) (sq_nonneg _)))
    obtain ⟨i,hi⟩ := hin
    obtain ⟨j,hj⟩ := hout
    have hne := (eq (Sum.inl i)).trans (eq (Sum.inl j)).symm
    simp [bit,A,hi,hj] at hne
  unfold A at hpos
  rw [box_cut hx hy,← he,box_count] at hpos ⊢
  have hreal : ((F.filter (fun i => x i ∈ L ∧ y i ∈ R)).card:ℝ) < (m:ℝ) * #L := by
    linarith only [hpos]
  have hnat : #(F.filter (fun i => x i ∈ L ∧ y i ∈ R)) + 1 ≤ m * #L := by
    exact Nat.succ_le_of_lt (by exact_mod_cast hreal)
  have hh : ((F.filter (fun i => x i ∈ L ∧ y i ∈ R)).card:ℝ) + 1 ≤ (m:ℝ) * #L :=
    by exact_mod_cast hnat
  linarith only [hh]

variable [DecidableEq I]
/-- Any two disjoint such factors require at least four edges of the host cut. -/
theorem two_need_four {m' : ℕ} {C' : ℝ}
    (hs : U ⊆ F) (ht : W ⊆ F) (hd : Disjoint U W)
    (hx : ∀ u, Split.deg U x u = m) (hy : ∀ v, Split.deg U y v = m) (hm : 0 < m)
    (hx' : ∀ u, Split.deg W x u = m') (hy' : ∀ v, Split.deg W y v = m') (hm' : 0 < m')
    (hp : Poincare U (leftEnd x Y) (rightEnd X y) C)
    (hq : Poincare W (leftEnd x Y) (rightEnd X y) C')
    (he : #L = #R) (hin : L.Nonempty) (hout : ∃ u, u ∉ L) :
    4 ≤ cut F (leftEnd x Y) (rightEnd X y) (L.disjSum R) := by
  have h₁ := balanced_cut_two hx hy hm hp he hin hout
  have h₂ := balanced_cut_two hx' hy' hm' hq he hin hout
  calc
    _ ≤ cut (U ∪ W) (leftEnd x Y) (rightEnd X y) (L.disjSum R) := by
      rw [cut,sum_union hd]
      unfold cut at h₁ h₂
      linarith only [h₁,h₂]
    _ ≤ _ := sum_le_sum_of_subset_of_nonneg (union_subset hs ht) fun _ _ _ => abs_nonneg _

#print axioms balanced_cut_two
#print axioms two_need_four
end
end Erdos585.Energy
