/- Apache-2.0. Two disjoint small regions with lower bounds on every
   ambient vertex, including the forbidden vertices. No gap assertion here. -/
import GrowPoolRows
namespace Erdos585.Link
open Finset SimpleGraph Common Bands Switching
noncomputable section
variable {V : Type} [Fintype V] [DecidableEq V]
    {H : SimpleGraph V} [DecidableRel H.Adj] {d C T δ : ℝ} {g : ℕ} {B J D : Finset V}

def PoolRows (H : SimpleGraph V) [DecidableRel H.Adj] (d δ : ℝ) (J : Finset V) : Prop :=
  ∀ v, δ/32*d ≤ (#(H.neighborFinset v ∩ J):ℝ) ∧
    (#(H.neighborFinset v ∩ J):ℝ) ≤ δ/4*d ∧ load (W H v) J ≤ δ/2

theorem sample_pool (a : HamInput H d C T g) (hd : 2^2000 ≤ d)
    (hδ : 0 < δ) (hδ' : δ ≤ 1) (he : (2*d)^(-(1:ℝ)/16) ≤ δ/32)
    (hb : ∀ v, load (W H v) B ≤ 1/4) : ∃ J, Disjoint B J ∧ PoolRows H d δ J := by
  have hd' : 0 < d := lt_of_lt_of_le (by positivity) hd
  have hg := pool_degrees a ((pow_le_pow_right₀ (by norm_num : (1:ℝ) ≤ 2)
    (by decide : 400 ≤ 2000)).trans hd)
  obtain ⟨J,hj,hh⟩ := pool_rows H hd hg hδ hδ' he B
  refine ⟨J,hj,?_⟩
  intro v
  obtain ⟨hl,hu⟩ := hg v
  have hp : 0 < (H.degree v:ℝ) := lt_of_lt_of_le (by positivity) hl
  have hs := hb v
  rw [pool_load,div_le_iff₀ hp] at hs
  rw [pool_load,div_le_iff₀ hp]
  obtain ⟨h₁,h₂⟩ := hh v
  have h₃ := mul_le_mul_of_nonneg_left hs hδ.le
  have h₄ := mul_le_mul_of_nonneg_left hl hδ.le
  have h₅ := mul_le_mul_of_nonneg_left hu hδ.le
  have h₆ : 0 ≤ δ*(#(H.neighborFinset v ∩ B):ℝ) := by positivity
  have h₇ : 0 ≤ δ*d := by positivity
  have h₈ : 0 ≤ δ*H.degree v := by positivity
  refine ⟨?_,?_,?_⟩ <;> linarith only [h₁,h₂,h₃,h₄,h₅,h₆,h₇,h₈]

theorem two_pools (a : HamInput H d C T g) (hd : 2^2000 ≤ d)
    (hδ : 0 < δ) (hδ' : δ ≤ 1/4) (he : (2*d)^(-(1:ℝ)/16) ≤ δ/32)
    (hb : ∀ v, load (W H v) B ≤ 1/8) :
    ∃ D J, Disjoint B D ∧ Disjoint B J ∧ Disjoint D J ∧ PoolRows H d δ D ∧
      PoolRows H d δ J ∧ ∀ v, load (W H v) (D ∪ J) ≤ δ := by
  have hd₁ : δ ≤ 1 := hδ'.trans (by norm_num)
  obtain ⟨J,hJ,hj⟩ := sample_pool a hd hδ hd₁ he (B:=B) (fun v => (hb v).trans (by norm_num))
  have hb' (v : V) : load (W H v) (B ∪ J) ≤ 1/4 := by
    rw [load,sum_union hJ]
    exact (add_le_add (hb v) (hj v).2.2).trans (by linarith only [hδ'])
  obtain ⟨D,hD,hd'⟩ := sample_pool a hd hδ hd₁ he hb'
  obtain ⟨hbD,hjD⟩ := disjoint_union_left.mp hD
  refine ⟨D,J,hbD,hJ,hjD.symm,hd',hj,?_⟩
  intro v
  rw [load,sum_union hjD.symm]
  exact (add_le_add (hd' v).2.2 (hj v).2.2).trans_eq (by ring)

lemma pool_induced_degree (H : SimpleGraph V) [DecidableRel H.Adj] (J : Finset V)
    (x : ↥J) : (H.induce (↑J : Set V)).degree x = #(H.neighborFinset x.val ∩ J) := by
  let G := H.induce (↑J : Set V)
  let e : ↥J ↪ V := Function.Embedding.subtype (· ∈ J)
  have he : (G.neighborFinset x).map e = H.neighborFinset x.val ∩ J := by
    ext y
    rw [mem_map,mem_inter]
    constructor
    · rintro ⟨z,hz,rfl⟩
      exact ⟨(H.mem_neighborFinset _ _).mpr ((G.mem_neighborFinset _ _).mp hz),z.property⟩
    · rintro ⟨hy,hJ⟩
      exact ⟨⟨y,hJ⟩,(G.mem_neighborFinset _ _).mpr ((H.mem_neighborFinset _ _).mp hy),rfl⟩
  rw [← he,card_map,card_neighborFinset_eq_degree]

theorem PoolRows.degrees (a : PoolRows H d δ J) (v : ↥J) :
    (δ/4*d)/8 ≤ ((H.induce (↑J : Set V)).degree v:ℝ) ∧
    ((H.induce (↑J : Set V)).degree v:ℝ) ≤ δ/4*d := by
  rw [pool_induced_degree,show δ/4*d/8 = δ/32*d by ring]
  exact ⟨(a v.val).1,(a v.val).2.1⟩

#print axioms sample_pool
#print axioms two_pools
#print axioms PoolRows.degrees
end
end Erdos585.Link
