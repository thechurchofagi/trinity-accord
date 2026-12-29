/- Apache-2.0. A sample with accurate inverse-degree rows retains at least
   one quarter of the neighborhood of every surviving vertex. -/
import LocalDemand
import SmoothChoice

namespace Erdos585.Common
open Energy Bands SimpleGraph Finset

variable {V : Type*} [Fintype V] [DecidableEq V]

lemma Rows.retained {D : ℝ} {G : SimpleGraph V} [DecidableRel G.Adj]
    {S : Finset V} (hrow : Rows G S D) (hd : (2:ℝ)^2000 ≤ D)
    (hdeg : ∀ v, D/3 ≤ (G.degree v:ℝ) ∧ (G.degree v:ℝ) ≤ D) (v : V) :
    (G.degree v:ℝ)/4 ≤ (#((G.neighborFinset v).filter (· ∈ S)) : ℝ) := by
  have hD : 0 < D := lt_of_lt_of_le (by positivity) hd
  have he : D^(-(1:ℝ)/16) ≤ 1/4 := by
    have hl : (2:ℝ)^32 ≤ D :=
      (pow_le_pow_right₀ (by norm_num : (1:ℝ) ≤ 2) (by decide : 32 ≤ 2000)).trans hd
    rw [neg_div, Real.rpow_neg hD.le, ← one_div]
    apply one_div_le_one_div_of_le (by norm_num)
    apply le_trans _ (Real.rpow_le_rpow (by positivity) hl (by norm_num : (0:ℝ) ≤ 1/16))
    rw [← Real.rpow_natCast_mul (by norm_num)]
    norm_num
  have h₁ := (abs_le.mp ((hrow v).trans
      (mul_le_mul_of_nonneg_right he (Nat.cast_nonneg _)))).1
  have h₂ : (∑ u ∈ (G.neighborFinset v).filter (· ∈ S), 1 / ((G.degree u:ℝ)/D)) ≤
      ∑ _u ∈ (G.neighborFinset v).filter (· ∈ S), (3:ℝ) := by
    apply sum_le_sum
    intro u _
    have hp : 0 < (G.degree u:ℝ) := lt_of_lt_of_le (by positivity) (hdeg u).1
    rw [div_div_eq_mul_div, one_mul, div_le_iff₀ hp]
    linarith only [(hdeg u).1]
  rw [sum_const,nsmul_eq_mul] at h₂
  dsimp only at h₁
  linarith only [h₁,h₂]

theorem rows_lost {D : ℝ} (G : SimpleGraph V) [DecidableRel G.Adj]
    (right : V → Prop) [DecidablePred right]
    (hs : ∀ v u, G.Adj v u → (right v ↔ ¬right u)) (x y : Sym2 V → V)
    (he : ∀ i∈G.edgeFinset, s(x i,y i)=i) (hd : (2:ℝ)^2000 ≤ D)
    (hdeg : ∀ v, D/3 ≤ (G.degree v:ℝ) ∧ (G.degree v:ℝ) ≤ D)
    (S : Finset V) (hrow : Rows G S D) :
    ∀ f : V → ℝ, (∑ i ∈ G.edgeFinset \ kept G.edgeFinset x y (univ \ S),
      ((if x i ∈ univ \ S then 0 else (f (x i))^2) +
        (if y i ∈ univ \ S then 0 else (f (y i))^2))) ≤
      3/4 * vol G.edgeFinset x y f := by
  intro f
  let R := kept G.edgeFinset x y (univ \ S)
  let E := G.edgeFinset.filter (· ∉ R)
  have heq : G.edgeFinset \ R = E := by ext; simp [E]
  rw [heq, ← degree_sum E x y (fun v => if v ∈ univ \ S then 0 else (f v)^2),
    link_volume G right hs x y he,mul_sum]
  apply sum_le_sum
  intro v _
  by_cases hv : v ∈ S
  · have hE : degAt E x y v = (#((G.neighborFinset v).filter (· ∉ S)) : ℝ) := by
      let w (i : Sym2 V) : ℝ := if i ∉ R then 1 else 0
      calc
        _ = ∑ i ∈ G.edgeFinset, w i * (grad x y (bit {v}) i)^2 := by
          rw [degAt,vol,show E = G.edgeFinset.filter (· ∉ R) from rfl,sum_filter]
          apply sum_congr rfl
          intro i hi
          have ha : G.Adj (x i) (y i) := by
            rw [← G.mem_edgeSet,he i hi]
            exact mem_edgeFinset.mp hi
          by_cases hx : x i = v
          · have hy : y i ≠ v := fun h => ha.ne (hx.trans h.symm)
            simp [w,grad,bit,hx,hy]
          · by_cases hy : y i = v <;> simp [w,grad,bit,hx,hy]
        _ = ∑ u ∈ G.neighborFinset v, w s(v,u) := incident_weight G x y he w v
        _ = ∑ u ∈ G.neighborFinset v, (if u ∉ S then (1:ℝ) else 0) := by
          apply sum_congr rfl
          intro u hu
          have hi := mem_edgeFinset.mpr (G.mem_edgeSet.mpr ((G.mem_neighborFinset _ _).mp hu))
          rcases Sym2.eq_iff.mp (he _ hi) with ⟨hx,hy⟩ | ⟨hx,hy⟩ <;>
            simp [w,R,kept,inside,(G.mem_neighborFinset _ _).mp hu,hx,hy,hv]
        _ = _ := sum_boole _ _
    have hcard := card_filter_add_card_filter_not (s := G.neighborFinset v) (· ∈ S)
    rw [card_neighborFinset_eq_degree] at hcard
    have hc := congrArg Nat.cast (α := ℕ) (β := ℝ) hcard
    rw [Nat.cast_add] at hc
    simp only [mem_sdiff,mem_univ,hv,not_true_eq_false,and_false,ite_false,hE]
    rw [← mul_assoc]
    exact mul_le_mul_of_nonneg_right
      (by linarith only [hc,hrow.retained hd hdeg v]) (sq_nonneg _)
  · rw [ite_eq_left (mem_sdiff.mpr ⟨mem_univ _,hv⟩),mul_zero]
    positivity

#print axioms Rows.retained
#print axioms rows_lost
end Erdos585.Common
