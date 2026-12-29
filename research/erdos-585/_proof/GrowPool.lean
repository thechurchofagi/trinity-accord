/- Apache-2.0. Complete the second pool and uniform kernel given a single
   thin induced graph with Poincaré bound and sufficiently many neighbours. -/
import GrowPoolSample
namespace Erdos585.Link
open Finset SimpleGraph Common Bands
noncomputable section
variable {V : Type} [Fintype V] [DecidableEq V]
    {H : SimpleGraph V} [DecidableRel H.Adj] {d C T δ C' : ℝ} {g : ℕ} {B J : Finset V}

theorem pool_scale (hδ : 0 < δ) (hd : (32/δ)^16 ≤ d) :
    (2*d)^(-(1:ℝ)/16) ≤ δ/32 := by
  have h : 0 < d := lt_of_lt_of_le (by positivity) hd
  have hf : 32/δ ≤ (2*d)^((1:ℝ)/16) := by
    refine le_trans ?_ (Real.rpow_le_rpow (by positivity)
      (hd.trans (by linarith only [h] : d ≤ 2*d)) (by norm_num : (0:ℝ) ≤ 1/16))
    rw [← Real.rpow_natCast_mul (by positivity)]
    norm_num
  rw [neg_div,Real.rpow_neg (by positivity),← one_div]
  refine (one_div_le_one_div_of_le (by positivity) hf).trans_eq ?_
  rw [one_div,inv_div]

theorem PoolRows.nonempty [Nonempty V] (a : PoolRows H d δ J) (hd : 0 < d) (hδ : 0 < δ) :
    J.Nonempty := by
  obtain ⟨v⟩ := ‹Nonempty V›
  have h := lt_of_lt_of_le (by positivity : 0 < δ/32*d) (a v).1
  exact (card_pos.mp (Nat.cast_pos.mp h)).mono inter_subset_right

theorem complete_pool (a : HamInput H d C T g)
    (hd : max (2^2000) ((32/δ)^16) ≤ d) (hδ : 0 < δ) (hδ' : δ ≤ 1/4)
    (hb : ∀ v, load (W H v) B ≤ 1/8) (hJ : Disjoint B J) (hj : PoolRows H d δ J)
    {p : ↥J → Prop} [DecidablePred p] (hbi : ∀ i j : ↥J, H.Adj i.val j.val → (p i ↔ ¬p j))
    (hp : Gap (H.induce (↑J : Set V)) p (C'*T^2))
    (hc : 0 < C') (ht : 4 ≤ T) (hct : 320*C'+4 ≤ T) (hlt : 1/C' ≤ T) :
    ∃ (D : Finset V) (Q : Matrix ↥J ↥J ℝ) (k : ℕ), Disjoint B D ∧ Disjoint D J ∧
      (∀ v, δ/32*d ≤ (#(H.neighborFinset v ∩ D):ℝ)) ∧
      (∀ v, δ/32*d ≤ (#(H.neighborFinset v ∩ J):ℝ)) ∧
      (∀ v, load (W H v) (D ∪ J) ≤ δ) ∧
      (∀ i j, 0 ≤ Q i j) ∧ (∀ i, ∑ j, Q i j = 1) ∧ (∀ j, ∑ i, Q i j = 1) ∧
      (∀ i j, 0 < Q i j → i = j ∨ H.Adj i.val j.val) ∧ (((2*(k+1)+1:ℕ):ℝ) ≤ T^4) ∧
      ∀ i j, 1/(4*(Fintype.card ↥J:ℝ)) ≤ (Q^(k+1)) i j ∧
        (Q^(k+1)) i j ≤ 4/(Fintype.card ↥J:ℝ) := by
  obtain ⟨hd₀,hd₁⟩ := max_le_iff.mp hd
  have hd' : 0 < d := lt_of_lt_of_le (by positivity) hd₀
  have hb' (v : V) : load (W H v) (B ∪ J) ≤ 1/4 := by
    rw [load,sum_union hJ]
    exact (add_le_add (hb v) (hj v).2.2).trans (by linarith only [hδ'])
  obtain ⟨D,hD,hs⟩ := sample_pool a hd₀ hδ (hδ'.trans (by norm_num)) (pool_scale hδ hd₁) hb'
  obtain ⟨hbD,hjD⟩ := disjoint_union_left.mp hD
  obtain ⟨Q,k,hq⟩ := induced_mixing hbi (by positivity) hj.degrees hp a.1 hc ht hct hlt
  refine ⟨D,Q,k,hbD,hjD.symm,fun v => (hs v).1,fun v => (hj v).1,?_,hq⟩
  intro v
  rw [load,sum_union hjD.symm]
  exact (add_le_add (hs v).2.2 (hj v).2.2).trans_eq (by ring)

#print axioms pool_scale
#print axioms complete_pool
end
end Erdos585.Link
