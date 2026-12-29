/- Apache-2.0. An unconditional obstruction on a single finite simple graph.
   Its statement has no reference to blocks, the signing lemmas or the core. -/
import RegularCommon

namespace Erdos585.Common
open Energy Bands Finset SimpleGraph
noncomputable section
universe u w
variable {V : Type u} [Fintype V] [DecidableEq V] {G : SimpleGraph V} [DecidableRel G.Adj]
    {right : V → Prop} [DecidablePred right] {g₀ : ℕ} {d C T : ℝ}

def HamInput (G : SimpleGraph V) [DecidableRel G.Adj] (d C T : ℝ) (g₀ : ℕ) :=
  (Fintype.card V:ℝ) ≤ Real.exp T ∧ Split.NoShort G g₀ ∧
  (∃ (right : V → Prop) (_ : DecidablePred right),
    (∀ i j, G.Adj i j → (right i ↔ ¬right j)) ∧ Gap G right (C*T^2)) ∧
  ∃ w : Sym2 V → ℝ, (∀ i∈G.edgeFinset, |w i - 1| ≤ d^(-(1:ℝ)/40)) ∧
    ∀ v, ∑ u ∈ G.neighborFinset v, w s(v,u) = d

def HamFailure (d C T : ℝ) (g₀ : ℕ) : Prop :=
  ∃ (V : Type u) (_ : Fintype V) (_ : DecidableEq V) (_ : Nonempty V)
    (G : SimpleGraph V) (_ : DecidableRel G.Adj),
      HamInput G d C T g₀ ∧ ¬G.IsHamiltonian

theorem Stuck.failure (h : Stuck G right (C*T^2) d g₀)
    (hs : (Fintype.card V:ℝ) ≤ Real.exp T)
    (hb : ∀ i j, G.Adj i j → (right i ↔ ¬right j)) :
    HamFailure.{u} d C T g₀ := by
  classical
  obtain ⟨A,hA,x,y,U,_,hr,⟨w,hw,hD⟩,hn⟩ := h
  let J := G.induce (↑A : Set V)
  let K := Split.sub U
  let p := fun v : ↥A => right v.val
  have hle : K ≤ J := Split.sub_le hr.1
  have hk (i j : ↥A) (ha : K.Adj i j) : p i ↔ ¬p j := hb _ _ (hle ha)
  have he : K.edgeFinset = U := by
    ext i
    induction i using Sym2.inductionOn with
    | _ v u =>
      rw [mem_edgeFinset,mem_edgeSet]
      change (Split.sub U).Adj v u ↔ _
      rw [Split.sub,fromEdgeSet_adj]
      exact ⟨And.left,fun hi => ⟨hi,(J.mem_edgeSet.mp (mem_edgeFinset.mp (hr.1 hi))).ne⟩⟩
  have hxy : ∀ i∈K.edgeFinset, s(x i,y i)=i := by rw [he]; exact hr.2.1
  refine ⟨↥A,inferInstance,inferInstance,hA.to_subtype,K,inferInstance,⟨?_,hr.2.2.2.2.2,⟨p,inferInstance,hk,?_⟩,w,?_,?_⟩,hn⟩
  · apply le_trans _ hs
    exact_mod_cast Fintype.card_le_of_injective (fun i : ↥A => i.val) Subtype.val_injective
  · apply (gap_links_iff K p hk x y hxy).mp
    rw [he]
    exact hr.2.2.2.1
  · rw [he]
    exact hw
  · intro v
    rw [← incident_weight K x y hxy w v,he,← hD v,sum_filter]
    apply sum_congr rfl
    intro i hi
    have hne : x i ≠ y i := by
      have hh := hr.2.2.1 _ hi
      intro hh'
      rw [hh'] at hh
      linarith only [hh.1,hh.2]
    by_cases hx : x i = v
    · have hy : y i ≠ v := fun h => hne (hx.trans h.symm)
      simp [grad,bit,hx,hy]
    · by_cases hy : y i = v <;> simp [grad,bit,hx,hy]

#print axioms Stuck.failure
end
end Erdos585.Common
