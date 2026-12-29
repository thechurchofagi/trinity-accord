/- Apache-2.0. Incidence counts and propagation along one wire. -/
import WireBase

namespace Erdos585.Wiring
open Router Finset SimpleGraph
variable {V : Type} [DecidableEq V] {H : SimpleGraph V} {a b : V}

lemma wire_incidence (P : H.Walk a b) (hp : P.IsPath) (v : V) :
    #(P.edges.toFinset.filter fun e => v ∈ e) + (if v = a then 1 else 0) +
      (if v = b then 1 else 0) = if v ∈ P.support then 2 else 0 := by
  induction P with
  | @nil a => by_cases h : v = a <;> simp [h]
  | @cons a c b e P ih =>
    obtain ⟨hp',hn⟩ := (Walk.cons_isPath_iff ..).mp hp
    have he : s(a,c) ∉ P.edges := fun h => hn (P.fst_mem_support_of_mem_edges h)
    have he' : s(a,c) ∉ P.edges.toFinset.filter (fun i => v ∈ i) :=
      fun h => he (List.mem_toFinset.mp (mem_filter.mp h).1)
    specialize ih hp'
    simp only [Walk.edges_cons,List.toFinset_cons,filter_insert,Sym2.mem_iff,
      Walk.support_cons,List.mem_cons]
    have ha := e.ne
    by_cases hv : v = a
    · subst v
      simp only [ite_true,true_or,card_insert_of_notMem he',ha,ite_false,
        hn] at ih ⊢
      omega
    · simp only [hv,false_or,ite_false]
      split <;> rename_i h
      · rw [card_insert_of_notMem he']
        rw [ite_eq_left h] at ih
        omega
      · rw [ite_eq_right h] at ih
        omega

lemma wire_flat (P : H.Walk a b) {p : V → Bool} (hf : Flat P.edges.toFinset p)
    {v : V} (hv : v ∈ P.support) : p a = p v := by
  induction P with
  | nil => simpa using congrArg p (List.mem_singleton.mp hv).symm
  | @cons a c b e P ih =>
    rw [Walk.edges_cons,List.toFinset_cons,flat_insert] at hf
    rcases List.mem_cons.mp hv with h|h
    · rw [h]
    exact hf.1.trans (ih hf.2 h)

lemma wire_support (P : H.Walk a b) {v : V} (hv : v ∈ P.support) :
    v = a ∨ v = b ∨ v ∈ Link.interior P := by
  by_cases h : v = a ∨ v = b
  · exact h.imp_right Or.inl
  exact .inr (.inr (mem_sdiff.mpr ⟨List.mem_toFinset.mpr hv,by simpa using h⟩))

lemma wire_edge_interior (P : H.Walk a b) (hp : P.IsPath)
    {x y : V} (he : s(x,y) ∈ P.edges) (hne : (Link.interior P).Nonempty) :
    x ∈ Link.interior P ∨ y ∈ Link.interior P := by
  have hne' := (P.adj_of_mem_edges he).ne
  have h : s(a,b) ∉ P.edges := by
    intro h'
    obtain ⟨v,hv⟩ := hne
    rw [hp.eq_adj_toWalk_of_mem_edges h'] at hv
    simp [Link.interior,Adj.toWalk] at hv
  rcases wire_support P (P.fst_mem_support_of_mem_edges he) with rfl|rfl|h1
  · rcases wire_support P (P.snd_mem_support_of_mem_edges he) with rfl|rfl|h2
    · exact (hne' rfl).elim
    · exact (h he).elim
    exact .inr h2
  · rcases wire_support P (P.snd_mem_support_of_mem_edges he) with rfl|rfl|h2
    · exact (h (Sym2.eq_swap ▸ he)).elim
    · exact (hne' rfl).elim
    exact .inr h2
  exact .inl h1

#print axioms wire_incidence
#print axioms wire_flat
#print axioms wire_edge_interior
end Erdos585.Wiring
