/- Apache-2.0. The cut imbalance hypothesis supplies the weights, including
   at the error endpoint 1/2. The subgraph need not span the ambient H. -/
import Lemma61
namespace Erdos585.Switching
open SimpleGraph Finset Common
noncomputable section
variable {V W : Type} [Fintype V] [DecidableEq V] [Fintype W] [DecidableEq W]
  [Nonempty W] {H : SimpleGraph V} [DecidableRel H.Adj]
  {J : SimpleGraph W} [DecidableRel J.Adj] {T C D d : ℝ} {g : ℕ}

open Energy
variable {x y : Sym2 W → W} {U : Finset (Sym2 W)} {p : W → Prop} [DecidablePred p]
    {γ : ℝ}

omit [Nonempty W] in
theorem weighted_of_ready (hb : ∀ i j, J.Adj i j → (p i ↔ ¬p j))
    (hr : Ready J x y (side p) U (C*T^2) D γ g) (hγ : 0 ≤ γ) (hγ' : γ ≤ 1/2)
    [DecidableRel (Split.sub U).Adj] : WeightedGraph (Split.sub U) D C T := by
  obtain ⟨w,hw',hD⟩ := weight_flow hr.2.2.1 hr.2.2.2.2.1 hγ
  let K := Split.sub U
  have hle : K ≤ J := Split.sub_le hr.1
  have hk (i j : W) (ha : K.Adj i j) : p i ↔ ¬p j := hb _ _ (hle ha)
  have he : K.edgeFinset = U := by
    ext i
    induction i using Sym2.inductionOn with
    | _ v u =>
      rw [mem_edgeFinset,mem_edgeSet]
      change (Split.sub U).Adj v u ↔ _
      rw [Split.sub,fromEdgeSet_adj]
      exact ⟨And.left,fun hi => ⟨hi,(J.mem_edgeSet.mp (mem_edgeFinset.mp (hr.1 hi))).ne⟩⟩
  have hxy : ∀ i∈K.edgeFinset, s(x i,y i)=i := by rw [he]; exact hr.2.1
  refine ⟨⟨p,inferInstance,hk,?_⟩,w,?_,?_⟩
  · apply (gap_links_iff K p hk x y hxy).mp
    rw [he]
    exact hr.2.2.2.1
  · rw [he]
    exact fun i hi => (hw' i hi).trans hγ'
  · intro v
    rw [← incident_weight K x y hxy w v,he,← hD v,sum_filter]
    apply sum_congr rfl
    intro i hi
    have hnxy : x i ≠ y i := by
      have hh := hr.2.2.1 _ hi
      intro hh'
      rw [hh'] at hh
      linarith only [hh.1,hh.2]
    by_cases hx : x i = v
    · have hy : y i ≠ v := fun h => hnxy (hx.trans h.symm)
      simp [grad,bit,hx,hy]
    · by_cases hy : y i = v <;> simp [grad,bit,hx,hy]


theorem lemma61_of_ready (e : W ↪ V) (he : ∀ i j, J.Adj i j → H.Adj (e i) (e j))
    (hb : ∀ i j, J.Adj i j → (p i ↔ ¬p j))
    (hr : Ready J x y (side p) U (C*T^2) D γ g) (hγ : 0 ≤ γ) (hγ' : γ ≤ 1/2)
    (hn : (Fintype.card V:ℝ) ≤ Real.exp T) (hg : Split.NoShort H g)
    (hd : 16 ≤ d) (hD : 4000000 ≤ D) (hdT : d ≤ T)
    (hcomp : 16*d ≤ D^2) (hc : 0 < C)
    (hT : max (10^16) (max (160*C+1) (1/C)) ≤ T)
    (hg' : (40000/Real.log d + 16) * Real.log T ≤ (g:ℝ)) :
    MatchingLaw H e (Split.sub U) (pairRadius d T) (640/D) := by
  classical
  exact lemma61 e (fun i j h => he i j (Split.sub_le hr.1 h))
    (weighted_of_ready hb hr hγ hγ') hn hg hd hD hdT hcomp hc hT hg'

#print axioms weighted_of_ready
#print axioms lemma61_of_ready
end
end Erdos585.Switching
