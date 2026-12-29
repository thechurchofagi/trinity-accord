/- Apache-2.0. Apply the balanced partition to actual SimpleGraph cycles. -/
import Bridge
import Split

open Finset SimpleGraph
namespace Erdos585.Split
variable {V X Y B : Type*} [Fintype V] [DecidableEq V] {G : SimpleGraph V}
  [DecidableRel G.Adj] {U W : Finset (Sym2 V)}

def sub (U : Finset (Sym2 V)) := SimpleGraph.fromEdgeSet (↑U : Set (Sym2 V))

omit [DecidableEq V] in
lemma sub_le (h : U ⊆ G.edgeFinset) : sub U ≤ G :=
  (G.fromEdgeSet_le).mpr (fun _ he => mem_edgeFinset.mp (h he.1))

def NoShort (H : SimpleGraph V) (l : ℕ) : Prop :=
  ∀ (v : V) (p : H.Walk v v), p.IsCycle → l < p.length

/-- The block condition only requires a single repeated block on each short cycle. -/
def Repeats (G : SimpleGraph V) (b : Sym2 V → B) (l : ℕ) : Prop :=
  ∀ (v : V) (p : G.Walk v v), p.IsCycle → p.length ≤ l →
    ∃ i ∈ p.edges, ∃ j ∈ p.edges, i ≠ j ∧ b i = b j

omit [DecidableEq V] in
lemma no_short_of_blocks [DecidableEq B] {b : Sym2 V → B} {l : ℕ}
    (h : U ⊆ G.edgeFinset) (hr : Repeats G b l) (hu : ∀ c, deg U b c ≤ 1) :
    NoShort (sub U) l := by
  intro v p hp
  by_contra! hl
  have hf := hr v (p.mapLe (sub_le h)) (hp.mapLe (sub_le h)) (by simpa using hl)
  rw [Walk.edges_mapLe_eq_edges] at hf
  obtain ⟨i,hi,j,hj,hn,he⟩ := hf
  have hm : ∀ e ∈ p.edges, e ∈ U := by
    intro e h'
    have hh := p.edges_subset_edgeSet h'
    rw [sub,edgeSet_fromEdgeSet] at hh
    exact hh.1
  exact hn (card_le_one_iff.mp (hu (b i)) (mem_filter.mpr ⟨hm i hi,rfl⟩)
    (mem_filter.mpr ⟨hm j hj,he.symm⟩))

/-- x and y encode the left and right incidence labels. Only the block
    refinement of y is needed for the splitting argument. -/
theorem graph_split [DecidableEq X] [DecidableEq Y] [DecidableEq B]
    {x : Sym2 V → X} {y : Sym2 V → Y} {b : Sym2 V → B} {d l : ℕ}
    (refines : ∀ i j, b i = b j → y i = y j)
    (reg : Balanced G.edgeFinset x y b (4*d) 3)
    (hr : Repeats G b l) :
    ∃ U A W Z, Partition4 G.edgeFinset U A W Z ∧
      ∀ T ∈ ({U,A,W,Z} : Finset (Finset (Sym2 V))),
        Balanced T x y b d 1 ∧ sub T ≤ G ∧ NoShort (sub T) l := by
  obtain ⟨U,A,W,Z,hp,hu,ha,hw,hz⟩ := four_way refines reg
  refine ⟨U,A,W,Z,hp,?_⟩
  intro T ht
  simp only [mem_insert,mem_singleton] at ht
  have ht' : T ⊆ G.edgeFinset := by
    rw [← hp.1]
    rcases ht with rfl|rfl|rfl|rfl <;> intro e he <;> simp [he]
  have h : Balanced T x y b d 1 := by rcases ht with rfl|rfl|rfl|rfl <;> assumption
  exact ⟨h,sub_le ht',no_short_of_blocks ht' hr h.2.2⟩

theorem finish_of_hamiltonian [Nontrivial V] (hu : U ⊆ G.edgeFinset) (hw : W ⊆ G.edgeFinset)
    (hd : Disjoint U W) (h₁ : (sub U).IsHamiltonian) (h₂ : (sub W).IsHamiltonian) :
    HasTwoEdgeDisjointCyclesSameVertexSet G := by
  apply pair_of_hamiltonian h₁ h₂ _ (IsContained.of_le (sup_le (sub_le hu) (sub_le hw)))
  rw [← disjoint_edgeSet,sub,sub,edgeSet_fromEdgeSet,edgeSet_fromEdgeSet]
  exact Set.disjoint_left.mpr (fun _ h h' => Finset.disjoint_left.mp hd h.1 h'.1)

#print axioms graph_split
#print axioms finish_of_hamiltonian
end Erdos585.Split
