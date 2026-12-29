/- Apache-2.0. Maximal use of the spare classes.
   Opposite-side obstructions after deleting a class or just one Hamilton cycle. -/
import AltEnds
import Endpoints

namespace Erdos585.Dense
open Finset SimpleGraph Common Energy Router Posa
noncomputable section
variable {V : Type} [Fintype V] [DecidableEq V] {G : SimpleGraph V}
    {h g : ℕ} {T : ℝ}

lemma thin_hamiltonian [Nontrivial V] {E : Ed V} (hh : (Split.sub E).IsHamiltonian) :
    ∃ Q ⊆ E, RegularEdges Q 2 ∧ (Split.sub Q).IsHamiltonian := by
  classical
  obtain ⟨w⟩ := (inferInstance : Nonempty V)
  obtain ⟨p,hp⟩ := hh.exists_isHamiltonianCycle w
  let Q := p.edges.toFinset
  have hQ : Q ⊆ E := by
    intro i hi
    have hu := p.edges_subset_edgeSet (List.mem_toFinset.mp hi)
    rw [Split.sub,edgeSet_fromEdgeSet] at hu
    exact hu.1
  have ha (i j : V) : (Split.sub Q).Adj i j ↔ p.toSubgraph.Adj i j := by
    rw [Walk.adj_toSubgraph_iff_mem_edges,Split.sub,fromEdgeSet_adj]
    exact ⟨fun hl => List.mem_toFinset.mp hl.1,fun he =>
      ⟨List.mem_toFinset.mpr he,(p.adj_of_mem_edges he).ne⟩⟩
  refine ⟨Q,hQ,?_,?_⟩
  · intro i
    have he : (Split.sub Q).neighborSet i = p.toSubgraph.neighborSet i := by
      ext j
      exact ha i j
    rw [← ncard_neighborSet,he]
    exact hp.isCycle.ncard_neighborSet_toSubgraph_eq_two (hp.mem_support i)
  · have hsub : ∀ e ∈ p.edges, e ∈ (Split.sub Q).edgeSet := by
      rintro e
      induction e using Sym2.inductionOn with
      | _ i j => exact fun hi => (ha i j).mpr (Walk.adj_toSubgraph_iff_mem_edges.mpr hi)
    exact (hp.transfer hsub).isHamiltonian

def Reserve (G : SimpleGraph V) (h : ℕ) (T : ℝ) (g : ℕ) : Prop :=
  ∃ (W : Type) (_ : Fintype W) (_ : DecidableEq W) (_ : Nontrivial W)
    (J : SimpleGraph W) (_ : DecidableRel J.Adj), J ⊑ G ∧
    (Fintype.card W : ℝ) ≤ Real.exp T ∧
    ∃ (p : W → Prop) (_ : DecidablePred p) (x y : Sym2 W → W)
      (L : Finset (Ed W)),
      (∀ i j, J.Adj i j → (p i ↔ ¬p j)) ∧
      L.card = 4 ∧ (∀ R ∈ L, ∀ S ∈ L, R ≠ S → Disjoint R S) ∧
      (∀ R ∈ L, Ready J x y (side p) R (gapCost*T^2) (target h) (tau (target h)) g) ∧
      ∀ R ∈ L,
        (Blocked L (J.edgeFinset \ R) g ∧ Across (Split.sub (J.edgeFinset \ R)) p g) ∨
        ∃ Q ⊆ J.edgeFinset \ R, RegularEdges Q 2 ∧ (Split.sub Q).IsHamiltonian ∧
          Blocked L (J.edgeFinset \ Q) g ∧ Across (Split.sub (J.edgeFinset \ Q)) p g

omit [Fintype V] [DecidableEq V] in
theorem Standoff.reserve (hs : Standoff G h T g) (hd : 2^3000 ≤ target h) :
    Reserve G h T g := by
  classical
  obtain ⟨W,_,_,_,J,_,hj,hw,p,_,x,y,L,hb,hl,hsep,hready,hblocked⟩ := hs
  refine ⟨W,inferInstance,inferInstance,inferInstance,J,inferInstance,hj,hw,p,inferInstance,
    x,y,L,hb,hl,hsep,fun R hr => (hready R hr).1,?_⟩
  intro R hr
  have alongside (S : Ed W) (hs : S ∈ L) (Q : Ed W) (dis : Disjoint S Q)
      (hn : ¬ (Split.sub (J.edgeFinset \ Q)).IsHamiltonian) :
      Across (Split.sub (J.edgeFinset \ Q)) p g := by
    have he : S ⊆ J.edgeFinset \ Q := fun e hse => mem_sdiff.mpr
      ⟨(hready S hs).1.1 hse,fun hqe => disjoint_left.mp dis hse hqe⟩
    exact across (hready S hs).1 hd hb (fun _ _ h => ⟨he h.1,h.2⟩) (Split.sub_le sdiff_subset) hn
  by_cases hh : (Split.sub (J.edgeFinset \ R)).IsHamiltonian
  · obtain ⟨Q,hQ,hreg,hham⟩ := thin_hamiltonian hh
    have hqj := hQ.trans (sdiff_subset (s:=J.edgeFinset) (t:=R))
    have hblock := (hblocked Q hqj (J.edgeFinset \ Q) sdiff_subset
      (disjoint_left.mpr (fun _ hi hj' => (mem_sdiff.mp hj').2 hi))).resolve_left
      (fun h => h.1 hham)
    have hd' : Disjoint R Q := disjoint_left.mpr (fun _ hi hj' => (mem_sdiff.mp (hQ hj')).2 hi)
    exact .inr ⟨Q,hQ,hreg,hham,hblock,alongside R hr Q hd' hblock.1⟩
  · obtain ⟨S,hs,hne⟩ := exists_mem_ne (show 1 < L.card by omega) R
    have hpr : Across (Split.sub (J.edgeFinset \ R)) p g := alongside S hs R (hsep S hs R hr hne) hh
    refine .inl ⟨⟨hh,fun hu => hh (hu.hamilton (G:=J) sdiff_subset),?_⟩,hpr⟩
    intro U hu hU
    have hm : Split.sub U ≤ Split.sub (J.edgeFinset \ R) := fun _ _ he => ⟨hU he.1,he.2⟩
    have hg := (hready U hu).1
    exact ⟨conflict hg hd (fun h => hh (IsHamiltonian.mono hm h)),holes hg hd hb hm hh⟩

#print axioms thin_hamiltonian
#print axioms Standoff.reserve
end
end Erdos585.Dense
