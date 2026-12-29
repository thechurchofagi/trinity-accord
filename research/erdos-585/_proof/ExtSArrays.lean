/- Apache-2.0. The expanded patch changes only the second sampling test. -/
import ExtSGap

namespace Erdos585.Extra
open Common Energy Bands Finset SimpleGraph Matrix
noncomputable section
variable {V R : Type*} [Fintype V] [DecidableEq V] [Fintype R] {n : ℕ}

def sampleArray (G : SimpleGraph V) [DecidableRel G.Adj]
    (right : V → Prop) [DecidablePred right] (D : ℝ) (N : R → Finset V) (l : Fin 3) (X : Finset V) :
    Matrix (Links G right) (Links G right) ℝ :=
  if l = 0 then diagonal fun e =>
    bit X (leftEnd e) * invRate G D (leftEnd e) * bit X (rightEnd e) * invRate G D (rightEnd e)
  else if l = 1 then diagonal fun e =>
    bit (patch G D N X) (leftEnd e) + bit (patch G D N X) (rightEnd e)
  else Matrix.of fun i z => ∑ v, 1/(G.degree v:ℝ) *
    sampleRow (invRate G D) X v i * sampleRow (invRate G D) X v z

theorem sample_symm (G : SimpleGraph V) [DecidableRel G.Adj]
    (right : V → Prop) [DecidablePred right] (D : ℝ) (N : R → Finset V) (l : Fin 3) (X : Finset V) :
    (sampleArray G right D N l X)ᵀ = sampleArray G right D N l X := by
  unfold sampleArray
  split_ifs
  · exact diagonal_transpose _
  · exact diagonal_transpose _
  · ext i z
    rw [transpose_apply,of_apply,of_apply]
    exact sum_congr rfl fun _ _ => mul_right_comm _ _ _


theorem sampleArray_eq (G : SimpleGraph V) [DecidableRel G.Adj]
    (right : V → Prop) [DecidablePred right] (D : ℝ) (N : R → Finset V)
    (l : Fin 3) (X : Finset V) (hl : l ≠ 1) :
    sampleArray G right D N l X = Common.sampleArray G right D l X := by
  simp [sampleArray,Common.sampleArray,hl]

theorem sample_eval (G : SimpleGraph V) [DecidableRel G.Adj]
    (right : V → Prop) [DecidablePred right]
    (hs : ∀ v u, G.Adj v u → (right v ↔ ¬right u))
    (hp : ∀ v, 0 < G.degree v) (D : ℝ) (N : R → Finset V) (X : Finset V) (f : V → ℝ) (l : Fin 3) :
    let h := grad (leftEnd (G:=G) (right:=right)) rightEnd f
    h ⬝ᵥ (sampleArray G right D N l X *ᵥ h) =
      if l=0 then trialEnergy G (invRate G D) X f
      else if l=1 then zoneMass G (patch G D N X) f else driftCost G (invRate G D) X f := by
  by_cases hl : l = 1
  · subst l
    let f' := fun v i => bit (patch G D N X) i * (f v - f i)^2
    have hz : zoneMass G (patch G D N X) f =
        ∑ e : Links G right, (f' (leftEnd e) (rightEnd e) + f' (rightEnd e) (leftEnd e)) := by
      have hh (v : V) : G.neighborFinset v = univ.filter (G.Adj v) := by ext; simp
      obtain ⟨h₁,h₂⟩ := links_exact hs
      unfold zoneMass
      simp_rw [hh,sum_filter]
      exact sum_oriented G leftEnd rightEnd h₁ h₂ (fun i => i.property.1.ne) f'
    intro h
    simp only [sampleArray,show (1:Fin 3) ≠ 0 by decide,ite_false,ite_true,hz]
    apply sum_congr rfl
    intro e _
    rw [mulVec_diagonal]
    dsimp only [h,grad,f']
    ring
  · rw [sampleArray_eq G right D N l X hl]
    simpa only [hl,ite_false] using Common.sample_eval G right hs hp D X f l

theorem sample_col (G : SimpleGraph V) [DecidableRel G.Adj]
    (right : V → Prop) [DecidablePred right]
    (hs : ∀ v u, G.Adj v u → (right v ↔ ¬right u))
    (hp : ∀ v, 0 < G.degree v) (D : ℝ) (N : R → Finset V)
    (hq : ∀ v, 0 ≤ invRate G D v ∧ invRate G D v ≤ 3)
    (l : Fin 3) (X : Finset V) (z : Links G right) :
    (∑ i, |sampleArray G right D N l X i z|) ≤ 32 := by
  by_cases hl : l = 1
  · subst l
    simp only [sampleArray,show (1:Fin 3) ≠ 0 by decide,ite_false,ite_true]
    rw [sum_eq_single z]
    · rw [diagonal_apply_eq]
      dsimp only [bit]
      split_ifs <;> norm_num
    · intro i _ h
      rw [diagonal_apply_ne _ h,abs_zero]
    · simp
  · rw [sampleArray_eq G right D N l X hl]
    exact Common.sample_col G right hs hp D hq l X z

theorem zone_mean (G : SimpleGraph V) [DecidableRel G.Adj] (right : V → Prop)
    [DecidablePred right] (hs : ∀ v u, G.Adj v u → (right v ↔ ¬right u))
    {D : ℝ} (hd : (2:ℝ)^2000 ≤ D) (N : R → Finset V) (X : ((V × Fin n) → Bool) → Finset V)
    (hz : ∀ i, (∑ w, bit (patch G D N (X w)) i) ≤ (Fintype.card ((V × Fin n) → Bool):ℝ) / D)
    (f : V → ℝ) :
    (∑ w, zoneMass G (patch G D N (X w)) f) / (Fintype.card ((V × Fin n) → Bool):ℝ) ≤
      1/8192 * ∑ i : Links G right, (f (leftEnd i)-f (rightEnd i))^2 := by
  have hD : 16384 ≤ D := le_trans (b := (2:ℝ)^14) (by norm_num)
    ((pow_le_pow_right₀ (by norm_num) (by decide)).trans hd)
  rw [show (1:ℝ)/8192 * ∑ i : Links G right, (f (leftEnd i)-f (rightEnd i))^2 =
    1/16384 * ∑ v, ∑ u ∈ G.neighborFinset v, (f v - f u)^2 by
      rw [energy_twice G right hs]; ring]
  unfold zoneMass
  rw [sum_comm,sum_div,mul_sum]
  apply sum_le_sum
  intro v _
  rw [sum_comm,sum_div,mul_sum]
  apply sum_le_sum
  intro i _
  rw [← sum_mul,← div_mul_eq_mul_div]
  apply mul_le_mul_of_nonneg_right _ (sq_nonneg _)
  apply (div_le_div_of_nonneg_right (hz i) (by positivity)).trans
  rw [div_right_comm,div_self (by positivity)]
  exact one_div_le_one_div_of_le (by norm_num) hD

#print axioms sample_symm
#print axioms sample_eval
#print axioms sample_col
#print axioms zone_mean
end
end Erdos585.Extra
