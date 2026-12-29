/- Apache-2.0. Join each ambient row into a clique. A propagation layer
   in the repair region costs a single step in the resulting graph. -/
import ExtraBase
namespace Erdos585.Extra
open Energy Finset SimpleGraph
open Common (invRate zone_ball_reverse)
noncomputable section
variable {V R : Type*} [Fintype V] [DecidableEq V] [Fintype R] [DecidableEq R]

abbrev through (N : R → Finset V) (i : V) := univ.filter fun r => i ∈ N r

omit [Fintype V] [DecidableEq R] in
theorem row_cloud {D : ℝ} (N : R → Finset V)
    (hrow : ∀ r, D/3 ≤ (#(N r):ℝ) ∧ (#(N r):ℝ) ≤ D)
    (hcol : ∀ i, (#(univ.filter fun r => i ∈ N r):ℝ) ≤ D^2)
    (hd : 0 ≤ D) (i : V) : (#((through N i).biUnion N):ℝ) ≤ D^3 := by
  refine (Nat.cast_le.mpr card_biUnion_le).trans ?_
  rw [Nat.cast_sum]
  refine (sum_le_sum (fun r _ => (hrow r).2)).trans ?_
  rw [sum_const,nsmul_eq_mul,pow_succ]
  exact mul_le_mul_of_nonneg_right (hcol i) hd

omit [DecidableEq R] in
theorem co_bound (G : SimpleGraph V) [DecidableRel G.Adj] {D : ℝ}
    (hd : (2:ℝ)^2000 ≤ D) (hdeg : ∀ v, D/3 ≤ (G.degree v:ℝ) ∧ (G.degree v:ℝ) ≤ D)
    (N : R → Finset V) (hrow : ∀ r, D/3 ≤ (#(N r):ℝ) ∧ (#(N r):ℝ) ≤ D)
    (hcol : ∀ i, (#(univ.filter fun r => i ∈ N r):ℝ) ≤ D^2) (i : V) :
    (coGraph G N).degree i ≤ ⌈D^4⌉₊ := by
  have hd₂ : 2 ≤ D := (le_self_pow₀ (by norm_num : (1:ℝ) ≤ 2)
    (by decide : (2000:ℕ) ≠ 0)).trans hd
  have hd₁ : 1 ≤ D := by linarith only [hd₂]
  have hd₀ : 0 ≤ D := zero_le_one.trans hd₁
  have hs : (coGraph G N).neighborFinset i ⊆ G.neighborFinset i ∪ (through N i).biUnion N := by
    intro j hj
    rcases ((coGraph G N).mem_neighborFinset _ _).mp hj with h|⟨_,r,hi,hj⟩
    · exact mem_union_left _ ((G.mem_neighborFinset _ _).mpr h)
    exact mem_union_right _ (mem_biUnion.mpr ⟨r,mem_filter.mpr ⟨mem_univ _,hi⟩,hj⟩)
  rw [← card_neighborFinset_eq_degree]
  refine ((card_le_card hs).trans (card_union_le _ _)).trans ?_
  apply Nat.cast_le (α:=ℝ) |>.mp
  rw [card_neighborFinset_eq_degree,Nat.cast_add]
  refine (add_le_add (hdeg i).2 (row_cloud N hrow hcol hd₀ i)).trans (le_trans ?_ (Nat.le_ceil _))
  calc
    D+D^3 ≤ D^3+D^3 := add_le_add (le_self_pow₀ hd₁ (by decide)) le_rfl
    _ = 2*D^3 := (two_mul _).symm
    _ ≤ D*D^3 := mul_le_mul_of_nonneg_right hd₂ (pow_nonneg hd₀ 3)
    _ = D^4 := (pow_succ' D 3).symm

omit [DecidableEq R] in
lemma same_row (G : SimpleGraph V) [DecidableRel G.Adj] (N : R → Finset V)
    {i j t : V} {r : R} {k : ℕ} (hi : i ∈ N r) (hj : j ∈ N r)
    (hh : i ∈ ball (coGraph G N) t k) : j ∈ ball (coGraph G N) t (k+1) := by
  by_cases he : j = i
  · exact he.symm ▸ grow _ _ _ hh
  exact near _ hh (Or.inr ⟨he,r,hj,hi⟩)

omit [DecidableEq R] in
lemma culprit (G : SimpleGraph V) [DecidableRel G.Adj] (N : R → Finset V)
    (B : Finset R) (k : ℕ) (i : V) (hi : i ∈ zone N B k) :
    ∃ r ∈ B, (∃ j ∈ N r, j ∈ ball (coGraph G N) i k) ∧
      ∀ B' : Finset R, r ∈ B' → i ∈ zone N B' k := by
  induction k generalizing i with
  | zero =>
    rw [zone] at hi
    obtain ⟨r,hr,hj⟩ := mem_biUnion.mp hi
    refine ⟨r,hr,⟨i,hj,by simp [ball]⟩,?_⟩
    intro B' hr'
    rw [zone]
    exact mem_biUnion.mpr ⟨r,hr',hj⟩
  | succ k ih =>
    rw [zone] at hi
    rcases mem_union.mp hi with hi|hi
    · obtain ⟨r,hr,⟨j,hj,hb⟩,ht⟩ := ih i hi
      refine ⟨r,hr,⟨j,hj,grow _ _ _ hb⟩,?_⟩
      intro B' hr'
      rw [zone]
      exact mem_union_left _ (ht B' hr')
    · obtain ⟨t,ht,hit⟩ := mem_biUnion.mp hi
      obtain ⟨z,hzt,hz⟩ := (mem_filter.mp ht).2
      obtain ⟨r,hr,⟨j,hj,hb⟩,hu⟩ := ih z hz
      have hb' := same_row G N hzt hit (zone_ball_reverse hb)
      refine ⟨r,hr,⟨j,hj,zone_ball_reverse hb'⟩,?_⟩
      intro B' hr'
      rw [zone]
      exact mem_union_right _ (mem_biUnion.mpr
        ⟨t,mem_filter.mpr ⟨mem_univ _,z,hzt,hu B' hr'⟩,hit⟩)

omit [DecidableEq R] in
theorem patch_local (G : SimpleGraph V) [DecidableRel G.Adj] (D : ℝ)
    (N : R → Finset V) {n : ℕ} (X : ((V × Fin n) → Bool) → Finset V)
    (hx : ∀ w w' v, (∀ j, w (v,j)=w' (v,j)) → bit (X w) v = bit (X w') v)
    (i : V) (w w' : (V × Fin n) → Bool)
    (hw : ∀ v ∈ ball (coGraph G N) i (⌈16/D^(-(1:ℝ)/16)⌉₊+1), ∀ j, w (v,j)=w' (v,j)) :
    bit (patch G D N (X w)) i = bit (patch G D N (X w')) i := by
  let k := ⌈16/D^(-(1:ℝ)/16)⌉₊
  let B := fun u => badRows N (invRate G D) (X u) (D^(-(1:ℝ)/16))
  have he (r : R) (hz : ∃ j ∈ N r, j ∈ ball (coGraph G N) i k) :
      r ∈ B w ↔ r ∈ B w' := by
    obtain ⟨j,hj,hb⟩ := hz
    have hh : (∑ v ∈ N r, (bit (X w) v * invRate G D v - 1)) =
        ∑ v ∈ N r, (bit (X w') v * invRate G D v - 1) := by
      apply sum_congr rfl
      intro v hv
      rw [hx w w' v (hw v (same_row G N hj hv hb))]
    simp only [B,badRows,mem_filter,hh]
  have hs : i ∈ patch G D N (X w) ↔ i ∈ patch G D N (X w') := by
    constructor
    · intro hi
      obtain ⟨r,hr,hz,hh⟩ := culprit G N (B w) k i hi
      exact hh _ ((he r hz).mp hr)
    · intro hi
      obtain ⟨r,hr,hz,hh⟩ := culprit G N (B w') k i hi
      exact hh _ ((he r hz).mpr hr)
  simp only [bit,hs]

#print axioms co_bound
#print axioms patch_local
end
end Erdos585.Extra
