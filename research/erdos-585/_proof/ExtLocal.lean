/- Apache-2.0. Matrix tests remain local after adding ambient rows. -/
import ExtSArrays
import ExtZ
namespace Erdos585.Extra
open Common Energy Bands Rademacher Finset SimpleGraph Matrix
noncomputable section
variable {V R : Type*} [Fintype R] [Fintype V] [DecidableEq V] {G : SimpleGraph V}
    [DecidableRel G.Adj] {right : V → Prop} [DecidablePred right]

def patchRadius (D : ℝ) : ℕ := ⌈16/D^(-(1:ℝ)/16)⌉₊+3
def width (D : ℝ) (n : ℕ) := ((⌈D^4⌉₊+1)^(patchRadius D+1))^2 * (n+1)

private lemma centre_mem (G : SimpleGraph V) [DecidableRel G.Adj] (v : V) (r : ℕ) :
    v ∈ ball G v r := by
  induction r with
  | zero => simp [ball]
  | succ r ih => exact grow G v r ih

omit [DecidablePred right] in
private lemma fixed_row (N : R → Finset V) (q : V → ℝ) (X Y : Finset V) {u v : V} {r : ℕ}
    (hv : v ∈ ball (coGraph G N) u r) (hh : ∀ a ∈ ball (coGraph G N) u (r+1), bit X a = bit Y a)
    (i : Links G right) : sampleRow q X v i = sampleRow q Y v i := by
  have ha : G.Adj (leftEnd i) (rightEnd i) := i.property.1
  unfold sampleRow
  congr 1
  · by_cases hl : leftEnd i = v
    · rw [← hl] at hv
      rw [hh _ (near (coGraph G N) hv (Or.inl ha.symm))]
    · simp only [ite_eq_right hl]
  · by_cases hr : rightEnd i = v
    · rw [← hr] at hv
      rw [hh _ (near (coGraph G N) hv (Or.inl ha))]
    · simp only [ite_eq_right hr]

private lemma sample_local_entry (D : ℝ) (N : R → Finset V) {n : ℕ} (X : ((V × Fin n) → Bool) → Finset V)
    (hx : ∀ w w' v, (∀ j, w (v,j)=w' (v,j)) → bit (X w) v = bit (X w') v)
    (l : Fin 3) (i z : Links G right) (w w' : (V × Fin n) → Bool)
    (hw : ∀ v ∈ ball (coGraph G N) (leftEnd z) (patchRadius D), ∀ j, w (v,j)=w' (v,j)) :
    sampleArray G right D N l (X w) i z = sampleArray G right D N l (X w') i z := by
  let k := ⌈16/D^(-(1:ℝ)/16)⌉₊
  have ha : G.Adj (leftEnd z) (rightEnd z) := z.property.1
  have hl := centre_mem (coGraph G N) (leftEnd z) (k+2)
  have hr : rightEnd z ∈ ball (coGraph G N) (leftEnd z) (k+2) :=
    near (coGraph G N) (centre_mem (coGraph G N) _ (k+1)) (Or.inl ha.symm)
  have hb (v) (hv : v ∈ ball (coGraph G N) (leftEnd z) (k+3)) := hx w w' v (hw v hv)
  unfold sampleArray
  split_ifs
  · by_cases h : i = z
    · subst i
      rw [diagonal_apply_eq,diagonal_apply_eq]
      rw [hb _ (grow (coGraph G N) _ _ hl),hb _ (grow (coGraph G N) _ _ hr)]
    · simp [diagonal_apply_ne _ h]
  · by_cases h : i = z
    · subst i
      rw [diagonal_apply_eq,diagonal_apply_eq]
      rw [patch_local G D N X hx _ w w' (fun v hv => hw v (grow (coGraph G N) _ _ (grow (coGraph G N) _ _ hv))),
        patch_local G D N X hx (rightEnd z) w w' (fun v hv =>
          hw v (grow (coGraph G N) _ _ (zone_ball_reverse (near (coGraph G N) (zone_ball_reverse hv) (Or.inl ha)))))]
    · simp [diagonal_apply_ne _ h]
  · rw [of_apply,of_apply]
    apply sum_congr rfl
    intro v _
    by_cases h : leftEnd z = v ∨ rightEnd z = v
    · have hv : v ∈ ball (coGraph G N) (leftEnd z) (k+2) := by
        rcases h with rfl|rfl
        · exact hl
        · exact hr
      rw [fixed_row N _ _ _ hv hb i,fixed_row N _ _ _ hv hb z]
    · obtain ⟨h₁,h₂⟩ := not_or.mp h
      simp [sampleRow,h₁,h₂]

theorem array_local (G : SimpleGraph V) [DecidableRel G.Adj]
    (right : V → Prop) [DecidablePred right]
    (hs : ∀ v u, G.Adj v u → (right v ↔ ¬right u)) {D:ℝ}
    (hd : (2:ℝ)^2000 ≤ D)
    (hdeg : ∀ v, D/3 ≤ (G.degree v:ℝ) ∧ (G.degree v:ℝ) ≤ D)
    (N : R → Finset V) (hrow : ∀ r, D/3 ≤ (#(N r):ℝ) ∧ (#(N r):ℝ) ≤ D)
    (hcol : ∀ i, (#(univ.filter fun r => i ∈ N r):ℝ) ≤ D^2)
    {n:ℕ} (X : ((V × Fin n) → Bool) → Finset V)
    (hx : ∀ w w' v, (∀ j, w (v,j)=w' (v,j)) → bit (X w) v = bit (X w') v) :
    ∃ Q : V × Fin n → Finset (Links G right), (∀ j, (Q j).card ≤ width D n) ∧
      ∀ l, LocalMatrix (fun w => sampleArray G right D N l (X w)) Q (width D n) 32 := by
  let r := patchRadius D
  let m := (⌈D^4⌉₊+1)^(r+1)
  let Q (j : V × Fin n) := univ.filter fun z : Links G right => j.1 ∈ ball (coGraph G N) (leftEnd z) r
  have hD : 0 < D := lt_of_lt_of_le (by positivity) hd
  have hp (v : V) : 0 < G.degree v := by
    exact_mod_cast (lt_of_lt_of_le (by positivity) (hdeg v).1 : 0 < (G.degree v:ℝ))
  have hu := co_bound G hd hdeg N hrow hcol
  have hm (v : V) : #(ball (coGraph G N) v (r+1)) ≤ m :=
    zone_ball_cap (coGraph G N) _ hu v (r+1)
  have hm' : 1 ≤ m := one_le_pow₀ (by omega)
  refine ⟨Q,?_,?_⟩
  · intro j
    let S := ball (coGraph G N) j.1 (r+1)
    have hle : #(Q j) ≤ #(S ×ˢ S) := by
      apply card_le_card_of_injOn Subtype.val _ Subtype.val_injective.injOn
      intro z hz
      have h := zone_ball_reverse (mem_filter.mp hz).2
      exact mem_product.mpr ⟨grow (coGraph G N) _ _ h,near (coGraph G N) h (Or.inl z.property.1.symm)⟩
    apply hle.trans
    rw [card_product]
    change #S * #S ≤ m^2 * (n+1)
    rw [sq]
    exact (Nat.mul_le_mul (hm j.1) (hm j.1)).trans (Nat.le_mul_of_pos_right _ (by omega))
  · intro l
    refine ⟨fun w => sample_symm G right D N l (X w),?_,?_,fun w =>
      sample_col G right hs hp D N (fun v => (inv_bounds G hd hdeg v).2) l (X w)⟩
    · intro z
      apply le_trans (b := #(ball (coGraph G N) (leftEnd z) (r+1) ×ˢ (univ : Finset (Fin n))))
      · apply card_le_card
        intro j hj
        exact mem_product.mpr ⟨grow (coGraph G N) _ _ (mem_filter.mp (mem_filter.mp hj).2).2,mem_univ _⟩
      · rw [card_product, card_univ, Fintype.card_fin]
        change #(ball (coGraph G N) (leftEnd z) (r+1)) * n ≤ m^2 * (n+1)
        exact Nat.mul_le_mul ((hm _).trans (by rw [sq]; exact Nat.le_mul_of_pos_right _ hm'))
          (Nat.le_succ n)
    · intro w j i z hz
      apply sample_local_entry D N X hx
      intro v hv a
      have h : (v,a) ≠ j := by
        rintro rfl
        exact hz (mem_filter.mpr ⟨mem_univ _,hv⟩)
      exact ite_eq_right h

#print axioms array_local
end
end Erdos585.Extra

