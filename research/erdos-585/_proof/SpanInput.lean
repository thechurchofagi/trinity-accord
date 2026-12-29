/- Apache-2.0. Convert the Poincare and cut assumptions on the unused
   subgraph to the weights required in the alternating walk. -/
import Lemma82
namespace Erdos585.Weave
open Finset SimpleGraph Switching Wiring Separate Common
noncomputable section
variable {I V : Type} [Fintype V] [DecidableEq V]
    {H : SimpleGraph V} [DecidableRel H.Adj] {d C T η δ : ℝ} {u g : ℕ}
    {l r : I ↪ V} {σ : Equiv.Perm I} {Z : Finset I} {U W B : Finset V}
    {p : V → Prop} [DecidablePred p]
open Energy Bands

def Unused (H : SimpleGraph V) (U : Finset V) (p : V → Prop) [DecidablePred p]
    (l r : I ↪ V) (σ : Equiv.Perm I) (Z : Finset I) (d T : ℝ) :=
  ∃ (G : SimpleGraph ↥U) (_ : DecidableRel G.Adj) (x y : Sym2 ↥U → ↥U) (D A : ℝ),
    0 < D ∧ (2/D)^4*d^3 ≤ 1 ∧ 1 ≤ 4*A ∧ 4*A ≤ T^4 ∧
    (∀ i j : ↥U, G.Adj i j → H.Adj i.val j.val ∧
      (∀ z, s(i.val,j.val) ≠ s(l z,r z)) ∧
      (∀ z ∉ Z, s(i.val,j.val) ≠ s(l z,r (σ z)))) ∧
    (∀ e ∈ G.edgeFinset, s(x e,y e) = e) ∧
    Sides G.edgeFinset x y (side (fun i => p i.val)) ∧
    Poincare G.edgeFinset x y A ∧ Balance G.edgeFinset x y univ (side (fun i => p i.val)) D (1/2)

omit [Fintype V] [DecidableRel H.Adj] in
theorem reserve_of_cuts (hb : ∀ i j, H.Adj i j → (p i ↔ ¬p j))
    (h : Unused H U p l r σ Z d T) : Reserve H U p l r σ Z d T := by
  obtain ⟨G,_,x,y,D,A,hD,hd,ha,ha',hle,hxy,hside,hgap,hbal⟩ := h
  obtain ⟨w,hw,hs⟩ := weight_flow hside hbal (by norm_num)
  have hcol (i j : ↥U) (h : G.Adj i j) : ¬p i.val ↔ ¬¬p j.val :=
    not_congr (hb _ _ (hle i j h).1)
  refine ⟨G,inferInstance,w,D,A,hD,hd,ha,ha',hle,
    (gap_links_iff G (fun i => ¬p i.val) hcol x y hxy).mp hgap,hw,?_⟩
  intro v
  rw [← incident_weight G x y hxy w v,← hs v,sum_filter]
  apply sum_congr rfl
  intro i hi
  have hnxy : x i ≠ y i := by
    have hh := hside _ hi
    intro hh'
    rw [hh'] at hh
    linarith only [hh.1,hh.2]
  by_cases hx : x i = v
  · have hy : y i ≠ v := fun h => hnxy (hx.trans h.symm)
    simp [grad,bit,hx,hy]
  · by_cases hy : y i = v <;> simp [grad,bit,hx,hy]

#print axioms reserve_of_cuts

end
end Erdos585.Weave
