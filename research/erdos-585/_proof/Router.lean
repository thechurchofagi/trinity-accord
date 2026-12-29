/- Apache-2.0. A connectivity theorem for independently wired even cycles.
   The initial 2-factor can have arbitrarily many components. -/
import Exchange
namespace Erdos585.Router
open SimpleGraph Finset Energy Common
variable {V : Type*} [DecidableEq V] {E F R P D X : Ed V}

/-- D contains permanent wires. R consists of the initially selected edges.
    P contains both alternatives of each switch. -/
inductive Panel (D : Ed V) : Ed V → Ed V → Prop
  | empty : Panel D ∅ ∅
  | add {R P E F : Ed V} (prev : Panel D R P) (sw : Switch D E F)
    (ne : Disjoint P (E ∪ F)) (ef : Disjoint E F) : Panel D (R ∪ E) (P ∪ (E ∪ F))

lemma Panel.sub (h : Panel D R P) : R ⊆ P := by
  induction h with
  | empty => exact Subset.rfl
  | add _ _ _ _ ih => exact union_subset_union ih subset_union_left

variable [Fintype V] {G : SimpleGraph V} [DecidableRel G.Adj]

/-- Every connected component of the union remains intact in the output. -/
theorem Panel.select (h : Panel D R P) (hd : D ⊆ X) (hx : Disjoint X P)
    (hs : X ∪ P ⊆ G.edgeFinset) (hr : RegularEdges (X ∪ R) 2) :
    ∃ U ⊆ X ∪ P, X ⊆ U ∧ RegularEdges U 2 ∧ ∀ p, Flat U p → Flat (X ∪ P) p := by
  induction h generalizing X with
  | empty => exact ⟨_,Subset.rfl,subset_union_left,hr,fun _ h => h⟩
  | @add R P E F prev sw ne ef ih =>
    have hxp := disjoint_union_right.mp hx
    have hdis : Disjoint (X ∪ R) (E ∪ F) :=
      disjoint_union_left.mpr ⟨hxp.2,ne.mono_left prev.sub⟩
    have hleft : X ∪ R ∪ (E ∪ F) ⊆ G.edgeFinset := by
      rw [union_assoc]
      exact (union_subset_union Subset.rfl (union_subset_union prev.sub Subset.rfl)).trans hs
    rw [← union_assoc] at hr
    obtain ⟨B,hB,hreg,hcuts⟩ := sw.choose (hd.trans subset_union_left)
      (disjoint_union_right.mp hdis).1 (disjoint_union_right.mp hdis).2 ef
      ((union_subset_union Subset.rfl subset_union_left).trans hleft)
      ((union_subset_union Subset.rfl subset_union_right).trans hleft) hr
    have hb : B ⊆ E ∪ F := by
      rcases hB with rfl | rfl
      · exact subset_union_left
      · exact subset_union_right
    have hsub : X ∪ B ∪ P ⊆ X ∪ (P ∪ (E ∪ F)) := by
      rw [union_assoc,union_comm B P]
      exact union_subset_union Subset.rfl (union_subset_union Subset.rfl hb)
    rw [union_right_comm] at hreg
    obtain ⟨U,hu,hxu,hrU,hp⟩ := ih (hd.trans subset_union_left)
      (disjoint_union_left.mpr ⟨hxp.1,(ne.mono_right hb).symm⟩)
      (hsub.trans hs) hreg
    refine ⟨U,hu.trans hsub,subset_union_left.trans hxu,hrU,?_⟩
    intro p h
    obtain ⟨hxb,hP⟩ := flat_union.mp (hp p h)
    have hf : Flat (X ∪ R ∪ B) p := by
      rw [union_right_comm]
      exact flat_union.mpr ⟨hxb,hP.restrict prev.sub⟩
    obtain ⟨he,hf'⟩ := hcuts p hf
    exact flat_union.mpr ⟨hxb.restrict subset_union_left,flat_union.mpr ⟨hP,
      flat_union.mpr ⟨he.restrict subset_union_right,hf'⟩⟩⟩

omit [Fintype V] [DecidableEq V] in
theorem connected_of_cuts [Nonempty V] (h : ∀ p, Flat E p → ∀ u v, p u = p v) :
    (Split.sub E).Connected := by
  classical
  refine ⟨?_⟩
  intro u v
  let p (w : V) := decide ((Split.sub E).Reachable u w)
  have hp : Flat E p := by
    intro i j he
    by_cases hij : i = j
    · rw [hij]
    have ha : (Split.sub E).Adj i j := ⟨he,hij⟩
    have hi : (Split.sub E).Reachable u i ↔ (Split.sub E).Reachable u j :=
      ⟨fun a => a.trans ha.reachable,fun a => a.trans ha.reachable.symm⟩
    simp only [p,hi]
  have hh : p v = true := (h p hp v u).trans (decide_eq_true (Reachable.refl _))
  exact of_decide_eq_true hh

theorem Panel.hamilton (h : Panel D R P) (hd : D ⊆ X) (hx : Disjoint X P)
    (hs : X ∪ P ⊆ G.edgeFinset) (hr : RegularEdges (X ∪ R) 2)
    (hc : (Split.sub (X ∪ P)).Connected) : G.IsHamiltonian := by
  have := hc.nonempty
  obtain ⟨U,hu,_,hreg,hflat⟩ := h.select hd hx hs hr
  exact hamiltonian_of_connected_factor (hu.trans hs) hreg
    (connected_of_cuts fun p hp u v => (hflat p hp).wire (hc u v))

#print axioms Panel.select
#print axioms connected_of_cuts
#print axioms Panel.hamilton
end Erdos585.Router
