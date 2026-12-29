/- Apache-2.0. Joint obstruction inside the input graph.
   A counterexample would have to support many disjoint non-Hamiltonian
   graphs on one vertex set, each with spanning integral factors. -/
import CycleCovers

namespace Erdos585.Common
open Energy Bands Finset SimpleGraph
noncomputable section
universe u w
variable {V : Type u} [Fintype V] [DecidableEq V] {G : SimpleGraph V} [DecidableRel G.Adj]
    {right : V → Prop} [DecidablePred right] {g₀ a : ℕ} {d C T : ℝ}
    {x y : Sym2 V → V} {F : Finset (Sym2 V)} {Z : Finset V}

def Packed (G : SimpleGraph V) [DecidableRel G.Adj] (d C T : ℝ) (a g₀ : ℕ) : Prop :=
  ∃ (W : Type u) (_ : Fintype W) (_ : DecidableEq W) (_ : Nontrivial W)
      (J : SimpleGraph W) (_ : DecidableRel J.Adj), J ⊑ G ∧
    (Fintype.card W:ℝ) ≤ Real.exp T ∧
    ∃ (p : W → Prop) (_ : DecidablePred p) (u v : Sym2 W → W)
      (L : Finset (Finset (Sym2 W))),
      (∀ i j, J.Adj i j → (p i ↔ ¬p j)) ∧
      #L + 1 = 2^a ∧
      (∀ R ∈ L, ∀ S ∈ L, R ≠ S → Disjoint R S) ∧
      ∀ R ∈ L, R.Nonempty ∧ Ready J u v (side p) R (C*T^2) d (tau d) g₀ ∧
        (∃ w : Sym2 W → ℝ, (∀ i ∈ R, |w i - 1| ≤ tau d) ∧
          ∀ z, (∑ i ∈ R.filter (fun i => u i = z ∨ v i = z), w i) = d) ∧
        (∀ k : ℕ, (2:ℝ)*k ≤ d → ∃ E ⊆ R, RegularEdges E k) ∧
        (∃ E ⊆ R, RegularEdges E 2 ∧ ∃ M ⊆ E,
          RegularEdges M 1 ∧ RegularEdges (E \ M) 1) ∧
        ¬ (Split.sub R).IsHamiltonian

omit [Fintype V] [DecidableEq V] in
theorem Packed.lift {H : SimpleGraph V} [DecidableRel H.Adj]
    {V' : Type u} [Fintype V'] [DecidableEq V'] {G' : SimpleGraph V'} [DecidableRel G'.Adj]
    (h : Packed H d C T a g₀) (hs : H ⊑ G') : Packed G' d C T a g₀ := by
  obtain ⟨W,hf,he,hn,J,hj,hsub,hr⟩ := h
  exact ⟨W,hf,he,hn,J,hj,hsub.trans hs,hr⟩

theorem Finish.packed (h : Finish G right x y F Z d (C*T^2) a g₀)
    (hs : (Fintype.card V:ℝ) ≤ Real.exp T)
    (hb : ∀ i j, G.Adj i j → (right i ↔ ¬right j))
    (hd : (2:ℝ)^3000 ≤ d) (hn : ¬HasTwoEdgeDisjointCyclesSameVertexSet G) :
    Packed G d C T a g₀ := by
  classical
  let A := univ \ Z
  let J := G.induce (↑A : Set V)
  let p := fun v : ↥A => right v.val
  obtain ⟨u,v,U,L,_,hp⟩ := h
  obtain ⟨R,hr⟩ := card_pos.mp (show 0 < #L by rw [hp.card]; positivity)
  obtain ⟨hneR,hR,_⟩ := hp.good R hr
  obtain ⟨i,hi⟩ := hneR
  have had : J.Adj (u i) (v i) := by
    rw [← J.mem_edgeSet,hR.2.1 i hi]
    exact mem_edgeFinset.mp (hR.1 hi)
  let _ : Nontrivial ↥A := ⟨_,_,had.ne⟩
  have hJ : J ⊑ G := ⟨SimpleGraph.Copy.induce G (↑A : Set V)⟩
  have exception : ∃ S ∈ L, ∀ W ∈ L, W ≠ S → ¬ (Split.sub W).IsHamiltonian := by
    by_cases hh : ∃ S ∈ L, (Split.sub S).IsHamiltonian
    · obtain ⟨S,hS,hhS⟩ := hh
      refine ⟨S,hS,?_⟩
      intro W hW hne hhW
      exact hn (transfer_pair (Split.finish_of_hamiltonian (hp.good W hW).2.1.1
        (hp.good S hS).2.1.1 (hp.sep W hW S hS hne) hhW hhS) hJ)
    · exact ⟨R,hr,fun W hW _ hhW => hh ⟨W,hW,hhW⟩⟩
  obtain ⟨S,hS,hex⟩ := exception
  refine ⟨↥A,inferInstance,inferInstance,inferInstance,J,inferInstance,hJ,?_,
    p,inferInstance,u,v,L.erase S,fun i j hh => hb _ _ hh,?_,?_,?_⟩
  · apply le_trans _ hs
    exact_mod_cast Fintype.card_le_of_injective (fun i : ↥A => i.val) Subtype.val_injective
  · rw [card_erase_add_one hS,hp.card]
  · exact fun P hP Q hQ => hp.sep P (mem_of_mem_erase hP) Q (mem_of_mem_erase hQ)
  · intro W hW
    obtain ⟨hne,hWL⟩ := mem_erase.mp hW
    obtain ⟨hw,hw',hwt⟩ := hp.good W hWL
    exact ⟨hw,hw',hwt,regular_factor hw' hd,cycle_cover hw' hd,hex W hWL hne⟩

theorem regular_packing :
    ∃ M : ℝ, 2^3000 ≤ M ∧ ∀ d : ℝ, M ≤ d → ∀ a : ℕ, 1 < (2:ℕ)^a →
    ∃ A T₀ : ℝ, 0 < A ∧ 1 ≤ T₀ ∧
    ∀ T : ℝ, T₀ ≤ T → ∀ g₀ : ℕ, A * Real.log T ≤ (g₀:ℝ) →
    ∀ {V : Type u} {B : Type w} [Fintype V] [DecidableEq V] [Nonempty V] [DecidableEq B]
    (G : SimpleGraph V) [DecidableRel G.Adj] (right : V → Prop) [DecidablePred right]
    (b : V → V → B), Context G right b (2^a) g₀ T →
    ∀ n : ℕ, (n:ℝ) = d*2^a*16 → G.IsRegularOfDegree n →
    HasTwoEdgeDisjointCyclesSameVertexSet G ∨
      Packed G d (stretch a (2*(32*1080000))) T a g₀ := by
  obtain ⟨M,hM,hm⟩ := regular_common.{u,w}
  refine ⟨M,hM,?_⟩
  intro d hd a _
  obtain ⟨A,L,hA,hL,h⟩ := hm d hd a
  refine ⟨A,L,hA,hL,?_⟩
  intro T ht g₀ hg V B _ _ _ _ G _ right _ b H n hn hreg
  by_cases hp : HasTwoEdgeDisjointCyclesSameVertexSet G
  · exact .inl hp
  obtain ⟨W,_,_,_,_,S,_,_,hs,_,_,_,_,_,_,_,_,_,hf⟩ := h T ht g₀ hg G right b H n hn hreg
  have hW := SimpleGraph.Copy.induce G (↑W : Set V)
  have hS := SimpleGraph.Copy.induce (G.induce (↑W : Set V)) (↑S : Set ↥W)
  have hsub : (G.induce (↑W : Set V)).induce (↑S : Set ↥W) ⊑ G := ⟨hW.comp hS⟩
  exact .inr ((hf.packed hs.size hs.sides (hM.trans hd)
    (fun hh => hp (transfer_pair hh hsub))).lift hsub)

#print axioms Finish.packed
#print axioms regular_packing
end
end Erdos585.Common
