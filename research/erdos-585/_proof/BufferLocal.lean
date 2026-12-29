/- Apache-2.0. Buffer including the complement of the provisional sample
and every site that row repair can change. -/
import SampleLocal

namespace Erdos585.Common
open Energy Bands Rademacher Finset SimpleGraph Matrix
noncomputable section
variable {V : Type*} [Fintype V] [DecidableEq V] {G : SimpleGraph V}
    [DecidableRel G.Adj] {right : V → Prop} [DecidablePred right]

def bufferZone (G : SimpleGraph V) [DecidableRel G.Adj] (R:ℝ) (X:Finset V) :=
  (univ \ X) ∪ repairZone G R X

def bufferArray (G : SimpleGraph V) [DecidableRel G.Adj]
    (right : V → Prop) [DecidablePred right] (R : ℝ) (X : Finset V) :
    Matrix (Links G right) (Links G right) ℝ :=
  diagonal fun e => bit (bufferZone G R X) (leftEnd e) + bit (bufferZone G R X) (rightEnd e)

theorem buffer_subset {R : ℝ} {X S : Finset V} (h : Repaired G R X S) :
    univ \ S ⊆ bufferZone G R X := by
  intro i hi
  by_cases hz : i ∈ repairZone G R X
  · exact mem_union.mpr (.inr hz)
  have hs := (mem_sdiff.mp hi).2
  have hx : i ∉ X := by
    intro ha
    have hv := h.fixed i hz
    simp [bit,hs,ha] at hv
  exact mem_union.mpr (.inl (mem_sdiff.mpr ⟨mem_univ _,hx⟩))

section
variable (hs : ∀ v u, G.Adj v u → (right v ↔ ¬right u))
include hs

private lemma buffer_links (g : V → V → ℝ) :
    (∑ v, ∑ i ∈ G.neighborFinset v, g v i) =
      ∑ e : Links G right, (g (leftEnd e) (rightEnd e) + g (rightEnd e) (leftEnd e)) := by
  have he (v : V) : G.neighborFinset v = univ.filter (G.Adj v) := by ext; simp
  simp_rw [he,sum_filter]
  obtain ⟨h₁,h₂⟩ := links_exact hs
  exact sum_oriented G leftEnd rightEnd h₁ h₂ (fun i => i.property.1.ne) g

end

theorem buffer_eval (G : SimpleGraph V) [DecidableRel G.Adj]
    (right : V → Prop) [DecidablePred right]
    (hs : ∀ v u, G.Adj v u → (right v ↔ ¬right u))
    (_hpos : ∀ v, 0 < G.degree v) (R : ℝ) (X : Finset V) (f : V → ℝ) :
    let h := grad (leftEnd (G:=G) (right:=right)) rightEnd f
    h ⬝ᵥ (bufferArray G right R X *ᵥ h) = zoneMass G (bufferZone G R X) f := by
  intro h
  rw [zoneMass,buffer_links hs (fun v i => bit (bufferZone G R X) i*(f v-f i)^2)]
  apply sum_congr rfl
  intro e _
  rw [bufferArray,mulVec_diagonal]
  dsimp only [h,grad]
  ring

lemma buffer_bit (G : SimpleGraph V) [DecidableRel G.Adj] (R : ℝ) (X : Finset V) (v : V) :
    bit (bufferZone G R X) v = 1 - bit X v + bit X v * bit (repairZone G R X) v := by
  by_cases hx : v ∈ X <;> by_cases hz : v ∈ repairZone G R X <;>
    simp [bit,bufferZone,hx,hz]

private lemma buffer_col (G : SimpleGraph V) [DecidableRel G.Adj]
    (right : V → Prop) [DecidablePred right] (R : ℝ) (X : Finset V) (z : Links G right) :
    (∑ i, |bufferArray G right R X i z|) ≤ 32 := by
  rw [sum_eq_single z]
  · rw [bufferArray,diagonal_apply_eq]
    dsimp only [bit]
    split_ifs <;> norm_num
  · intro i _ h
    simp [bufferArray,diagonal_apply_ne _ h]
  · simp

private lemma buffer_centre (G : SimpleGraph V) [DecidableRel G.Adj] (v : V) (r : ℕ) :
    v ∈ ball G v r := by
  induction r with
  | zero => simp [ball]
  | succ r ih => exact grow G v r ih

private lemma buffer_entry (D : ℝ) {n : ℕ} (X : ((V × Fin n) → Bool) → Finset V)
    (hx : ∀ w w' v, (∀ j, w (v,j)=w' (v,j)) → bit (X w) v = bit (X w') v)
    (i z : Links G right) (w w' : (V × Fin n) → Bool)
    (hw : ∀ v ∈ ball G (leftEnd z) (patchRadius D), ∀ j, w (v,j)=w' (v,j)) :
    bufferArray G right D (X w) i z = bufferArray G right D (X w') i z := by
  let k := 2*⌈16/D^(-(1:ℝ)/16)⌉₊
  have ha : G.Adj (leftEnd z) (rightEnd z) := z.property.1
  have hl := buffer_centre G (leftEnd z) (k+3)
  have hr : rightEnd z ∈ ball G (leftEnd z) (k+3) :=
    near G (buffer_centre G _ (k+2)) ha.symm
  have hb (v) (hv : v ∈ ball G (leftEnd z) (k+4)) := hx w w' v (hw v hv)
  unfold bufferArray
  by_cases h : i = z
  · subst i
    rw [diagonal_apply_eq,diagonal_apply_eq]
    simp only [buffer_bit]
    rw [hb _ (grow G _ _ hl),hb _ (grow G _ _ hr)]
    rw [zone_local G D X hx _ w w' (fun v hv => hw v (grow G _ _ (grow G _ _ hv))),
      zone_local G D X hx (rightEnd z) w w' (fun v hv =>
        hw v (grow G _ _ (zone_ball_reverse (near G (zone_ball_reverse hv) ha))))]
  · simp [diagonal_apply_ne _ h]

theorem buffer_local (G : SimpleGraph V) [DecidableRel G.Adj]
    (right : V → Prop) [DecidablePred right]
    (_hs : ∀ v u, G.Adj v u → (right v ↔ ¬right u)) {R:ℝ}
    (_hd : (2:ℝ)^2000 ≤ R)
    (hdeg : ∀ v, R/3 ≤ (G.degree v:ℝ) ∧ (G.degree v:ℝ) ≤ R)
    {n:ℕ} (X : ((V × Fin n) → Bool) → Finset V)
    (hx : ∀ w w' v, (∀ j, w (v,j)=w' (v,j)) → bit (X w) v = bit (X w') v) :
    ∃ Q : V × Fin n → Finset (Links G right), (∀ j, (Q j).card ≤ width R n) ∧
      LocalMatrix (fun w => bufferArray G right R (X w)) Q (width R n) 32 := by
  let r := patchRadius R
  let m := (⌈R⌉₊+1)^(r+1)
  let Q (j : V × Fin n) := univ.filter fun z : Links G right => j.1 ∈ ball G (leftEnd z) r
  have hu (v : V) : G.degree v ≤ ⌈R⌉₊ := by
    exact_mod_cast ((hdeg v).2.trans (Nat.le_ceil R))
  have hm (v : V) : #(ball G v (r+1)) ≤ m := zone_ball_cap G _ hu v (r+1)
  have hm' : 1 ≤ m := one_le_pow₀ (by omega)
  refine ⟨Q,?_,?_⟩
  · intro j
    let S := ball G j.1 (r+1)
    have hle : #(Q j) ≤ #(S ×ˢ S) := by
      apply card_le_card_of_injOn Subtype.val _ Subtype.val_injective.injOn
      intro z hz
      have h := zone_ball_reverse (mem_filter.mp hz).2
      exact mem_product.mpr ⟨grow G _ _ h,near G h z.property.1.symm⟩
    apply hle.trans
    rw [card_product]
    change #S * #S ≤ m^2 * (n+1)
    rw [sq]
    exact (Nat.mul_le_mul (hm j.1) (hm j.1)).trans (Nat.le_mul_of_pos_right _ (by omega))
  · refine ⟨fun w => diagonal_transpose _,?_,?_,fun w => buffer_col G right R (X w)⟩
    · intro z
      apply le_trans (b := #(ball G (leftEnd z) (r+1) ×ˢ (univ : Finset (Fin n))))
      · apply card_le_card
        intro j hj
        exact mem_product.mpr ⟨grow G _ _ (mem_filter.mp (mem_filter.mp hj).2).2,mem_univ _⟩
      · rw [card_product, card_univ, Fintype.card_fin]
        change #(ball G (leftEnd z) (r+1)) * n ≤ m^2 * (n+1)
        exact Nat.mul_le_mul ((hm _).trans (by rw [sq]; exact Nat.le_mul_of_pos_right _ hm'))
          (Nat.le_succ n)
    · intro w j i z hz
      apply buffer_entry R X hx
      intro v hv a
      have h : (v,a) ≠ j := by
        rintro rfl
        exact hz (mem_filter.mpr ⟨mem_univ _,hv⟩)
      exact ite_eq_right h

#print axioms buffer_subset
#print axioms buffer_eval
#print axioms buffer_local
end
end Erdos585.Common
