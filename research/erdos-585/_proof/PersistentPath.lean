/- Apache-2.0. Combine the two endpoint arguments. A single path of
   maximum degree two works for every intermediate supergraph. -/
import OrderCritical
import WalkSequence
open Finset SimpleGraph Filter Asymptotics
namespace Erdos585.Dense
open Common Energy Router Posa
noncomputable section

theorem core_to_host : CoreToHost := by
  filter_upwards [eventually_ge_atTop 256] with h hh
  intro A L ha hl
  filter_upwards [dense_host hh A L ha hl] with n hn
  intro G he hk _ _ _
  exact hn G he hk

variable {V : Type} [Fintype V] [DecidableEq V] [Nonempty V]
    {G : SimpleGraph V} [DecidableRel G.Adj] {U : Ed V} {g : ℕ}
    {p : V → Prop} [DecidablePred p] {C d : ℝ}

def Persistent (U : Ed V) (p : V → Prop) (g : ℕ) : Prop :=
  ∃ P ⊆ U, P.card < Fintype.card V ∧
    (∃ a b, ∃ q : (Split.sub U).Walk a b, Longest q ∧ P = q.edges.toFinset) ∧
    (∀ v, (univ.filter (fun w => s(w,v) ∈ P)).card ≤ 2) ∧
    (∀ E, P ⊆ E → E ⊆ U → Posa.Stuck E U) ∧
    ∀ R ⊆ U, ∀ (x y : Sym2 V → V) (J : SimpleGraph V) [DecidableRel J.Adj]
      (c d' : ℝ) [DecidablePred p], U ⊆ J.edgeFinset →
      (∀ i j, J.Adj i j → (p i ↔ ¬p j)) →
      Ready J x y (side p) R c d' (tau d') g → 2^3000 ≤ d' →
      ∀ E, P ∪ R ⊆ E → E ⊆ U → Opposite (Split.sub E) (side p) g ∧
        Across (Split.sub E) p g

omit [DecidablePred p] in
theorem persistent_path (hn : ¬(Split.sub U).IsHamiltonian) :
    Persistent U p g := by
  classical
  obtain ⟨a,b,q,hq,hm⟩ := Walk.exists_isPath_forall_isPath_length_le_length (Split.sub U)
  let P := q.edges.toFinset
  have hu : P ⊆ U := by
    intro e he
    have ht := q.edges_subset_edgeSet (List.mem_toFinset.mp he)
    rw [Split.sub,edgeSet_fromEdgeSet] at ht
    exact ht.1
  have stuck (E : Ed V) (hP : P ⊆ E) (he : E ⊆ U) : Posa.Stuck E U := by
    have sub : Split.sub E ≤ Split.sub U := fun _ _ h => ⟨he h.1,h.2⟩
    refine ⟨fun h => hn (IsHamiltonian.mono sub h),?_⟩
    intro i j h ha
    obtain h'|⟨s,t,r,hr,ht⟩ := h.2 _ sub ha
    · exact hn h'
    have hw : ∀ e ∈ q.edges, e ∈ (Split.sub E).edgeSet := by
      intro e hen
      have hv := q.edges_subset_edgeSet hen
      rw [Split.sub,edgeSet_fromEdgeSet] at hv ⊢
      exact ⟨hP (List.mem_toFinset.mpr hen),hv.2⟩
    have hh := ht _ _ (q.transfer _ hw) (hq.transfer hw)
    rw [Walk.length_transfer] at hh
    exact hh.not_ge (hm _ _ r hr)
  refine ⟨P,hu,?_,⟨a,b,q,⟨hq,hm⟩,rfl⟩,?_,stuck,?_⟩
  · exact lt_of_le_of_lt (List.toFinset_card_le q.edges) (by rw [Walk.length_edges]; exact hq.length_lt)
  · intro v
    have hs : (univ.filter (fun w => s(w,v) ∈ P)) = along q v := by
      ext
      simp [along,P]
    rw [hs]
    exact (along_bound hq v).trans (by split <;> decide)
  · intro R _ x y J _ c d' _ hu' hb hr hd E hpe he
    have hr' : Split.sub R ≤ Split.sub E :=
      fun _ _ h => ⟨hpe (mem_union_right _ h.1),h.2⟩
    have hn' := (stuck E (union_subset_iff.mp hpe).1 he).1
    exact ⟨boosters hr hd hb hr' (Split.sub_le (he.trans hu')) hn',
      across hr hd hb hr' (Split.sub_le (he.trans hu')) hn'⟩

/- For a given protected edge class, either reserve it in full,
    or reserve just two incident edges per vertex. The obstructed residual
    admits one path working simultaneously for every extension inside it. -/
omit [Nonempty V] [DecidablePred p] in
theorem path_alternative [Nontrivial V] {R : Ed V}
    (hr : R ⊆ G.edgeFinset)
    (hn : ∀ E ⊆ G.edgeFinset, ∀ F ⊆ G.edgeFinset, Disjoint E F →
      ¬((Split.sub E).IsHamiltonian ∧ (Split.sub F).IsHamiltonian)) :
    Persistent (G.edgeFinset \ R) p g ∨
      ∃ Q ⊆ G.edgeFinset \ R, RegularEdges Q 2 ∧ (Split.sub Q).IsHamiltonian ∧
      R ⊆ G.edgeFinset \ Q ∧ Persistent (G.edgeFinset \ Q) p g := by
  by_cases hh : (Split.sub (G.edgeFinset \ R)).IsHamiltonian
  · obtain ⟨Q,hQ,hreg,hham⟩ := thin_hamiltonian hh
    refine .inr ⟨Q,hQ,hreg,hham,?_,persistent_path ?_⟩
    · intro i hi
      exact mem_sdiff.mpr ⟨hr hi,fun h => (mem_sdiff.mp (hQ h)).2 hi⟩
    · exact fun h => hn Q (hQ.trans sdiff_subset) _ sdiff_subset
        (disjoint_left.mpr (fun _ h₁ h₂ => (mem_sdiff.mp h₂).2 h₁)) ⟨hham,h⟩
  · exact .inl (persistent_path hh)

#print axioms path_alternative
#print axioms core_to_host
#print axioms persistent_path
end
end Erdos585.Dense

namespace Erdos585
open Erdos585.Dense

theorem order_of_no_sparse_trap (ham : NoSparseTrap) : SharpOrder :=
  order_of_core core_to_host ham

#print axioms order_of_no_sparse_trap
end Erdos585
