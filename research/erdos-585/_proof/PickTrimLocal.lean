/- Apache-2.0. Ambient row control for the deletion pool. -/
import OrderWeave
namespace Erdos585.Extra
open Common Energy Bands Rademacher Finset SimpleGraph Matrix
noncomputable section
variable {V I : Type*} [Fintype I] [Fintype V] [DecidableEq V] {G : SimpleGraph V}
    [DecidableRel G.Adj] {right : V → Prop} [DecidablePred right]

def ambientZone (G : SimpleGraph V) [DecidableRel G.Adj] (R:ℝ) (N : I → Finset V) (X:Finset V) :=
  (univ \ X) ∪ patch G R N X

def ambientArray (G : SimpleGraph V) [DecidableRel G.Adj]
    (right : V → Prop) [DecidablePred right] (R : ℝ) (N : I → Finset V) (X : Finset V) :
    Matrix (Links G right) (Links G right) ℝ :=
  diagonal fun e => bit (ambientZone G R N X) (leftEnd e) + bit (ambientZone G R N X) (rightEnd e)


theorem ambient_buffer_subset {R : ℝ} {X S : Finset V} {N : I → Finset V}
    (h : ∀ i, i ∉ patch G R N X → bit S i = bit X i) :
    univ \ S ⊆ ambientZone G R N X := by
  intro i hi
  by_cases hz : i ∈ patch G R N X
  · exact mem_union.mpr (.inr hz)
  have hs := (mem_sdiff.mp hi).2
  have hx : i ∉ X := by
    intro ha
    have hv := h i hz
    simp [bit,hs,ha] at hv
  exact mem_union.mpr (.inl (mem_sdiff.mpr ⟨mem_univ _,hx⟩))

section
variable (hs : ∀ v u, G.Adj v u → (right v ↔ ¬right u))
include hs

private lemma ambient_buffer_links (g : V → V → ℝ) :
    (∑ v, ∑ i ∈ G.neighborFinset v, g v i) =
      ∑ e : Links G right, (g (leftEnd e) (rightEnd e) + g (rightEnd e) (leftEnd e)) := by
  have he (v : V) : G.neighborFinset v = univ.filter (G.Adj v) := by ext; simp
  simp_rw [he,sum_filter]
  obtain ⟨h₁,h₂⟩ := links_exact hs
  exact sum_oriented G leftEnd rightEnd h₁ h₂ (fun i => i.property.1.ne) g

end

theorem ambient_buffer_eval (G : SimpleGraph V) [DecidableRel G.Adj]
    (right : V → Prop) [DecidablePred right]
    (hs : ∀ v u, G.Adj v u → (right v ↔ ¬right u))
    (_hpos : ∀ v, 0 < G.degree v) (R : ℝ) (N : I → Finset V) (X : Finset V) (f : V → ℝ) :
    let h := grad (leftEnd (G:=G) (right:=right)) rightEnd f
    h ⬝ᵥ (ambientArray G right R N X *ᵥ h) = zoneMass G (ambientZone G R N X) f := by
  intro h
  rw [zoneMass,ambient_buffer_links hs (fun v i => bit (ambientZone G R N X) i*(f v-f i)^2)]
  apply sum_congr rfl
  intro e _
  rw [ambientArray,mulVec_diagonal]
  dsimp only [h,grad]
  ring

lemma ambient_buffer_bit (G : SimpleGraph V) [DecidableRel G.Adj] (R : ℝ) (N : I → Finset V) (X : Finset V) (v : V) :
    bit (ambientZone G R N X) v = 1 - bit X v + bit X v * bit (patch G R N X) v := by
  by_cases hx : v ∈ X <;> by_cases hz : v ∈ patch G R N X <;>
    simp [bit,ambientZone,hx,hz]

private lemma ambient_buffer_col (G : SimpleGraph V) [DecidableRel G.Adj]
    (right : V → Prop) [DecidablePred right] (R : ℝ) (N : I → Finset V) (X : Finset V) (z : Links G right) :
    (∑ i, |ambientArray G right R N X i z|) ≤ 32 := by
  rw [sum_eq_single z]
  · rw [ambientArray,diagonal_apply_eq]
    dsimp only [bit]
    split_ifs <;> norm_num
  · intro i _ h
    simp [ambientArray,diagonal_apply_ne _ h]
  · simp

private lemma centre_trim (G : SimpleGraph V) [DecidableRel G.Adj] (v : V) (r : ℕ) :
    v ∈ ball G v r := by
  induction r with
  | zero => simp [ball]
  | succ r ih => exact grow G v r ih



private lemma ambient_buffer_entry (D : ℝ) (N : I → Finset V) {n : ℕ} (X : ((V × Fin n) → Bool) → Finset V)
    (hx : ∀ w w' v, (∀ j, w (v,j)=w' (v,j)) → bit (X w) v = bit (X w') v)
    (i z : Links G right) (w w' : (V × Fin n) → Bool)
    (hw : ∀ v ∈ ball (coGraph G N) (leftEnd z) (patchRadius D), ∀ j, w (v,j)=w' (v,j)) :
    ambientArray G right D N (X w) i z = ambientArray G right D N (X w') i z := by
  let k := ⌈16/D^(-(1:ℝ)/16)⌉₊
  have ha : G.Adj (leftEnd z) (rightEnd z) := z.property.1
  have hl := centre_trim (coGraph G N) (leftEnd z) (k+2)
  have hr : rightEnd z ∈ ball (coGraph G N) (leftEnd z) (k+2) :=
    near (coGraph G N) (centre_trim (coGraph G N) _ (k+1)) (Or.inl ha.symm)
  have hb (v) (hv : v ∈ ball (coGraph G N) (leftEnd z) (k+3)) := hx w w' v (hw v hv)

  unfold ambientArray
  by_cases h : i = z
  · subst i
    rw [diagonal_apply_eq,diagonal_apply_eq]
    simp only [ambient_buffer_bit]
    rw [hb _ (grow (coGraph G N) _ _ hl),hb _ (grow (coGraph G N) _ _ hr)]
    rw [patch_local G D N X hx _ w w' (fun v hv => hw v (grow (coGraph G N) _ _ (grow (coGraph G N) _ _ hv))),
      patch_local G D N X hx (rightEnd z) w w' (fun v hv =>
        hw v (grow (coGraph G N) _ _ (zone_ball_reverse (near (coGraph G N) (zone_ball_reverse hv) (Or.inl ha)))))]
  · simp [diagonal_apply_ne _ h]


theorem ambient_buffer_local (G : SimpleGraph V) [DecidableRel G.Adj]
    (right : V → Prop) [DecidablePred right]
    (_hs : ∀ v u, G.Adj v u → (right v ↔ ¬right u)) {D:ℝ}
    (hd : (2:ℝ)^2000 ≤ D)
    (hdeg : ∀ v, D/3 ≤ (G.degree v:ℝ) ∧ (G.degree v:ℝ) ≤ D)
    (N : I → Finset V) (hrow : ∀ r, D/3 ≤ (#(N r):ℝ) ∧ (#(N r):ℝ) ≤ D)
    (hcol : ∀ i, (#(univ.filter fun r => i ∈ N r):ℝ) ≤ D^2)
    {n:ℕ} (X : ((V × Fin n) → Bool) → Finset V)
    (hx : ∀ w w' v, (∀ j, w (v,j)=w' (v,j)) → bit (X w) v = bit (X w') v) :
    ∃ Q : V × Fin n → Finset (Links G right), (∀ j, (Q j).card ≤ width D n) ∧
      LocalMatrix (fun w => ambientArray G right D N (X w)) Q (width D n) 32 := by
  let r := patchRadius D
  let m := (⌈D^4⌉₊+1)^(r+1)
  let Q (j : V × Fin n) := univ.filter fun z : Links G right => j.1 ∈ ball (coGraph G N) (leftEnd z) r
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

  · refine ⟨fun w => diagonal_transpose _,?_,?_,fun w => ambient_buffer_col G right D N (X w)⟩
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
      apply ambient_buffer_entry D N X hx
      intro v hv a
      have h : (v,a) ≠ j := by
        rintro rfl
        exact hz (mem_filter.mpr ⟨mem_univ _,hv⟩)
      exact ite_eq_right h

#print axioms ambient_buffer_local
#print axioms ambient_buffer_eval
#print axioms ambient_buffer_subset
end
end Erdos585.Extra

