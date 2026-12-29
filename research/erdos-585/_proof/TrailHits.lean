/- Apache-2.0. A forbidden transition on an incidence cycle closes
   a trail whose other labels are distinct and belong to the cycle. -/
import LabelTrails
import Mathlib.Combinatorics.SimpleGraph.Connectivity.Subgraph

namespace Erdos585.Dense
open Finset SimpleGraph
variable {V : Type*} [DecidableEq V] {X Y : Finset V} {N : V → Finset V}
  {b : V → V → V}

/-- Read a simple left-to-left path two edges at a time. The path condition
ensures that the right-hand label just read never occurs again. -/
private lemma path_trail (a z : ↥X)
    (p : (incidence X Y (labels Y N)).Walk (.inl a) (.inl z)) (hp : p.IsPath) :
    ∃ S, Trail Y N a.val z.val S ∧ S.card ≤ p.length ∧
      ∀ y ∈ S, ∃ hy : y ∈ Y, Sum.inr (⟨y,hy⟩ : ↥Y) ∈ p.support := by
  induction n : p.length using Nat.strong_induction_on generalizing a with
  | _ n ih =>
    cases p with
    | nil => exact ⟨∅,.nil _,by simp,by simp⟩
    | @cons _ u _ hu q =>
      cases u with
      | inl _ => exact False.elim hu
      | inr y =>
        cases q with
        | @cons _ v _ hv r =>
          cases v with
          | inr _ => exact False.elim hv
          | inl x =>
            obtain ⟨hr,hn⟩ := (Walk.cons_isPath_iff ..).mp hp.of_cons
            simp only [Walk.length_cons] at *
            obtain ⟨S,ht,hle,hs⟩ := ih r.length (by omega) x r hr rfl
            have hnew : y.val ∉ S := by
              intro hy
              obtain ⟨_,h⟩ := hs _ hy
              exact hn h
            refine ⟨insert y.val S, .cons y.property (mem_filter.mp hu).2
              (mem_filter.mp hv).2 hnew ht,?_,?_⟩
            · rw [card_insert_of_notMem hnew]
              omega
            · intro w hw
              rcases mem_insert.mp hw with rfl|hw
              · exact ⟨y.property,by simp⟩
              · obtain ⟨hw',hw''⟩ := hs w hw
                exact ⟨hw',by simp [hw'']⟩

private lemma left_of_adj {y : ↥Y} {v : ↥X ⊕ ↥Y}
    (ha : (incidence X Y (labels Y N)).Adj (.inr y) v) :
    ∃ x : ↥X, v = .inl x ∧ x.val ∈ N y.val := by
  cases v with
  | inl x => exact ⟨x,rfl,(mem_filter.mp ha).2⟩
  | inr _ => exact False.elim ha

/-- Every forbidden pair of edges at a right vertex determines an enumerated
label set contained in the support of the original cycle. -/
theorem trail_hits {bad : Finset (Finset V)} {g : ℕ}
    (ht : ∀ y ∈ Y, ∀ a ∈ N y, ∀ z ∈ N y, b y a ≠ b y z →
      ∀ S, Trail Y N a z S → y ∉ S → S.card ≤ g → insert y S ∈ bad) :
    ∀ v, isRight X Y v →
    ∀ p : (incidence X Y (labels Y N)).Walk v v, p.IsCycle → p.length ≤ g →
    ∀ a z, s(v,a) ∈ p.edges → s(v,z) ∈ p.edges → tag X Y b v a ≠ tag X Y b v z →
    ∃ S ∈ bad, ∀ y ∈ S, ∃ hy : y ∈ Y, Sum.inr (⟨y,hy⟩ : ↥Y) ∈ p.support := by
  rintro (x|y) hy
  · exact False.elim hy
  intro p hp hl a z ha hz hne
  have ends (u) (hu : s(Sum.inr y,u) ∈ p.edges) : u = p.snd ∨ u = p.penultimate := by
    have hh : u ∈ p.toSubgraph.neighborSet (.inr y) := Walk.adj_toSubgraph_iff_mem_edges.mpr hu
    rwa [hp.neighborSet_toSubgraph_endpoint,Set.mem_insert_iff,Set.mem_singleton_iff] at hh
  have htag : tag X Y b (.inr y) p.snd ≠ tag X Y b (.inr y) p.penultimate := by
    rcases ends a ha with rfl|rfl <;> rcases ends z hz with rfl|rfl <;>
      first | exact hne | exact Ne.symm hne | exact False.elim (hne rfl)
  obtain ⟨u,hu,hyu⟩ := left_of_adj (p.adj_snd hp.not_nil)
  obtain ⟨w,hw,hyw⟩ := left_of_adj (p.adj_penultimate hp.not_nil).symm
  rw [hu,hw] at htag
  have hlen := hp.three_le_length
  have hstart : p.dropLast.snd = .inl u :=
    (Walk.snd_dropLast_eq_snd (by omega)).trans hu
  have hpos : ¬p.dropLast.Nil := Walk.not_nil_iff_lt_length.mpr (by rw [Walk.length_dropLast]; omega)
  have hnd := hp.isPath_dropLast.support_nodup
  rw [← Walk.cons_support_tail hpos,List.nodup_cons] at hnd
  obtain ⟨S,htrail,hlenS,hs⟩ := path_trail u w (p.dropLast.tail.copy hstart hw)
    (Walk.IsPath.mk' (by rw [Walk.support_copy]; exact hnd.2))
  rw [Walk.length_copy,Walk.length_tail,Walk.length_dropLast] at hlenS
  simp only [Walk.support_copy] at hs
  have hnew : y.val ∉ S := by
    intro h
    obtain ⟨_,hh⟩ := hs _ h
    exact hnd.1 hh
  refine ⟨insert y.val S,ht y.val y.property u.val hyu w.val hyw htag S htrail hnew (by omega),?_⟩
  intro t h
  rcases mem_insert.mp h with rfl|h
  · exact ⟨y.property,p.start_mem_support⟩
  obtain ⟨ht',hm⟩ := hs _ h
  refine ⟨ht',?_⟩
  rw [← Walk.support_dropLast_concat hp.not_nil,← Walk.cons_support_tail hpos]
  exact List.mem_append_left _ (List.mem_cons_of_mem _ hm)

#print axioms trail_hits
end Erdos585.Dense
