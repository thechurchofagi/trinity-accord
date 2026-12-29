/- Apache-2.0. Ambient row control for the deletion pool. -/
import PickTrimLocal
namespace Erdos585.Extra
open Common Energy Bands Finset SimpleGraph
noncomputable section
variable {V I : Type*} [Fintype I] [Fintype V] [DecidableEq V] {n : ℕ}

theorem ambient_buffer_mean (G : SimpleGraph V) [DecidableRel G.Adj] (right : V → Prop)
    [DecidablePred right] (hs : ∀ v u, G.Adj v u → (right v ↔ ¬right u))
    (N : I → Finset V) {R η : ℝ} (hlim : ∀ v, 1 - (G.degree v:ℝ)/R + 2/R ≤ 16*η)
    (X : ((V × Fin n) → Bool) → Finset V)
    (hm : ∀ v, |(∑ w, bit (X w) v) / (Fintype.card ((V × Fin n) → Bool):ℝ) -
      (G.degree v:ℝ)/R| ≤ 1/R)
    (hz : ∀ i, (∑ w, bit (patch G R N (X w)) i) ≤ (Fintype.card ((V × Fin n) → Bool):ℝ) / R)
    (f : V → ℝ) :
    (∑ w, zoneMass G (ambientZone G R N (X w)) f) / (Fintype.card ((V × Fin n) → Bool):ℝ) ≤
      32*η * baseEn G right f := by
  let size := (Fintype.card ((V × Fin n) → Bool):ℝ)
  have hN : 0 < size := by unfold size; positivity
  have hh (i : V) : (∑ w, bit (ambientZone G R N (X w)) i)/size ≤ 16*η := by
    have h₀ (w) : bit (ambientZone G R N (X w)) i ≤ 1 - bit (X w) i + bit (patch G R N (X w)) i := by
      by_cases hx : i ∈ X w <;> by_cases hu : i ∈ patch G R N (X w) <;>
        simp [ambientZone,bit,hx,hu]
    apply le_trans (div_le_div_of_nonneg_right (sum_le_sum (fun w _ => h₀ w)) hN.le)
    rw [sum_add_distrib,sum_sub_distrib,sum_const,card_univ,nsmul_eq_mul,mul_one,
      add_div,sub_div,show (Fintype.card ((V × Fin n) → Bool):ℝ) / size = 1 from div_self hN.ne']
    have h₁ := div_le_div_of_nonneg_right (hz i) hN.le
    rw [div_right_comm,show (Fintype.card ((V × Fin n) → Bool):ℝ) / size = 1 from div_self hN.ne'] at h₁
    unfold size at *
    have hi := hlim i
    rw [show (2:ℝ)/R = 1/R + 1/R by ring] at hi
    linarith only [h₁,(abs_le.mp (hm i)).1,hi]
  have ht : 32*η*baseEn G right f =
      16*η * ∑ v, ∑ u ∈ G.neighborFinset v, (f v - f u)^2 := by
    rw [energy_twice G right hs]; unfold baseEn; ring
  rw [ht]
  unfold zoneMass
  rw [sum_comm,sum_div,mul_sum]
  apply sum_le_sum
  intro v _
  rw [sum_comm,sum_div,mul_sum]
  apply sum_le_sum
  intro i _
  rw [← sum_mul,mul_div_right_comm]
  exact mul_le_mul_of_nonneg_right (hh i) (sq_nonneg _)

#print axioms ambient_buffer_mean
end
end Erdos585.Extra
