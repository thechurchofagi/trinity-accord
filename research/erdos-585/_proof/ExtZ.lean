/- Apache-2.0. A patch reaching a coordinate can be traced back to one
   bad ambient row meeting its co-graph ball. No independence of rows is used. -/
import ExtZLocal
import ExtZTail
namespace Erdos585.Extra
open Energy Finset SimpleGraph
open Common (invRate zone_ball_cap)
noncomputable section
variable {V R : Type*} [Fintype V] [DecidableEq V] [Fintype R] [DecidableEq R]

private lemma patch_sum {W : Type*} [Fintype W] (G : SimpleGraph V) [DecidableRel G.Adj]
    (N : R → Finset V) (B : W → Finset R) (k : ℕ) (i : V) :
    (∑ w, bit (zone N (B w) k) i) ≤
      ∑ r ∈ (ball (coGraph G N) i k).biUnion (through N), ∑ w, bit (B w) r := by
  rw [sum_comm]
  apply sum_le_sum
  intro w _
  let F := (ball (coGraph G N) i k).biUnion (through N)
  have hp (r : R) (_ : r ∈ F) : 0 ≤ bit (B w) r := by
    unfold bit
    split <;> norm_num
  by_cases h : i ∈ zone N (B w) k
  · obtain ⟨r,hr,⟨v,hv,hb⟩,_⟩ := culprit G N _ _ _ h
    have hf : r ∈ F := mem_biUnion.mpr ⟨v,hb,mem_filter.mpr ⟨mem_univ _,hv⟩⟩
    apply le_trans _ (single_le_sum hp hf)
    simp [bit,h,hr]
  · rw [bit,ite_eq_right h]
    exact sum_nonneg hp

private lemma patch_size (G : SimpleGraph V) [DecidableRel G.Adj] {D : ℝ}
    (hd : (2:ℝ)^2000 ≤ D) (hdeg : ∀ v, D/3 ≤ (G.degree v:ℝ) ∧ (G.degree v:ℝ) ≤ D)
    (N : R → Finset V) (hrow : ∀ r, D/3 ≤ (#(N r):ℝ) ∧ (#(N r):ℝ) ≤ D)
    (hcol : ∀ i, (#(univ.filter fun r => i ∈ N r):ℝ) ≤ D^2)
    (k : ℕ) (i : V) :
    (#((ball (coGraph G N) i k).biUnion (through N)):ℝ)*D ≤ D^(8*(k+1)) := by
  have hd₂ : 2 ≤ D := (le_self_pow₀ (by norm_num : (1:ℝ) ≤ 2)
    (by decide : (2000:ℕ) ≠ 0)).trans hd
  have hd₁ : 1 ≤ D := by linarith only [hd₂]
  have hd₀ : 0 ≤ D := zero_le_one.trans hd₁
  have hN : (↑(⌈D^4⌉₊+1:ℕ):ℝ) ≤ D^5 := by
    have h₁ := Nat.ceil_lt_add_one (pow_nonneg hd₀ 4)
    have h₂ : 2 ≤ D^4 := hd₂.trans (le_self_pow₀ hd₁ (by decide))
    push_cast
    rw [pow_succ D 4]
    linarith only [h₁,h₂,mul_le_mul_of_nonneg_left hd₂ (pow_nonneg hd₀ 4)]
  let A := ball (coGraph G N) i k
  have hb : (#A:ℝ) ≤ (↑(⌈D^4⌉₊+1:ℕ):ℝ)^k := by
    exact_mod_cast zone_ball_cap (coGraph G N) _ (co_bound G hd hdeg N hrow hcol) i k
  have ha := hb.trans (pow_le_pow_left₀ (by positivity) hN k)
  have hr : (#(A.biUnion (through N)):ℝ) ≤ (#A:ℝ)*D^2 := by
    refine (Nat.cast_le.mpr card_biUnion_le).trans ?_
    rw [Nat.cast_sum]
    exact (sum_le_sum (fun v _ => hcol v)).trans_eq (by rw [sum_const,nsmul_eq_mul])
  refine (mul_le_mul_of_nonneg_right
    (hr.trans (mul_le_mul_of_nonneg_right ha (sq_nonneg D))) hd₀).trans ?_
  rw [← pow_mul,← pow_add,← pow_succ]
  exact pow_le_pow_right₀ hd₁ (by omega)

theorem patch_bound (G : SimpleGraph V) [DecidableRel G.Adj] {D : ℝ}
    (hd : (2:ℝ)^2000 ≤ D) (hdeg : ∀ v, D/3 ≤ (G.degree v:ℝ) ∧ (G.degree v:ℝ) ≤ D)
    (N : R → Finset V) (hrow : ∀ r, D/3 ≤ (#(N r):ℝ) ∧ (#(N r):ℝ) ≤ D)
    (hcol : ∀ i, (#(univ.filter fun r => i ∈ N r):ℝ) ≤ D^2)
    {n : ℕ} (X : ((V × Fin n) → Bool) → Finset V)
    (hx : ∀ w w' v, (∀ j, w (v,j)=w' (v,j)) → bit (X w) v = bit (X w') v)
    (hm : ∀ v, |(∑ w, bit (X w) v) / (Fintype.card ((V × Fin n) → Bool):ℝ) -
      (G.degree v:ℝ)/D| ≤ 1/D) (i : V) :
    (∑ w, bit (patch G D N (X w)) i) ≤ (Fintype.card ((V × Fin n) → Bool):ℝ) / D := by
  let k := ⌈16/D^(-(1:ℝ)/16)⌉₊
  let B := fun w => badRows N (invRate G D) (X w) (D^(-(1:ℝ)/16))
  let M : ℝ := Fintype.card ((V × Fin n) → Bool)
  have hM : 0 ≤ M := Nat.cast_nonneg _
  have hD : 0 < D := lt_of_lt_of_le (by positivity) hd
  have hsize := patch_size G hd hdeg N hrow hcol k i
  apply (patch_sum G N B k i).trans
  apply (sum_le_sum (fun r _ => row_tail G hd hdeg N hrow X hx hm r)).trans
  rw [sum_const,nsmul_eq_mul]
  change (#((ball (coGraph G N) i k).biUnion (through N)):ℝ)*(M / D^(8*(k+1))) ≤ M / D
  rw [← mul_div_assoc,div_le_div_iff₀ (by positivity) hD]
  linarith only [mul_le_mul_of_nonneg_left hsize hM]

#print axioms co_bound
#print axioms patch_local
#print axioms patch_bound
end
end Erdos585.Extra
