/- Apache-2.0. Every simple even cycle of length at least four gives
   a four-port gadget. Remove its initial vertex and pad the remaining path. -/
import WireLongPad

namespace Erdos585.Wiring
open Router SimpleGraph Finset
variable {V : Type} [DecidableEq V] {H : SimpleGraph V} {a b x y v : V}

omit [DecidableEq V] in
private lemma peel (p : H.Walk a b) (hl : 2 ≤ p.length) :
    ∃ (x y : V) (h : H.Adj a x) (q : H.Walk x y) (e : H.Adj y b), p = .cons h (q.concat e) := by
  cases p with
  | nil => simp at hl
  | cons h q =>
    cases q with
    | nil => simp at hl
    | cons g r =>
      obtain ⟨y,q,e,he⟩ := Walk.exists_cons_eq_concat g r
      exact ⟨_,y,h,q,e,by rw [he]⟩

private lemma peel_sets (h : H.Adj a x) (q : H.Walk x y) (e : H.Adj y b) :
    (Walk.cons h (q.concat e)).support.toFinset = insert a (insert b q.support.toFinset) ∧
    (Walk.cons h (q.concat e)).edges.toFinset = insert s(a,x) (insert s(y,b) q.edges.toFinset) := by
  simp [Walk.edges_concat,List.concat_eq_append,union_comm]

private lemma path_pad (n : ℕ) (p : H.Walk a b) (hp : p.IsPath) (hl : p.length = 2*n+2) :
    ChainPad a b p.support.toFinset p.edges.toFinset := by
  induction n generalizing a b with
  | zero =>
    obtain ⟨x,y,h,q,e,rfl⟩ := peel p (by omega)
    rw [Walk.length_cons,Walk.length_concat] at hl
    obtain ⟨hq,ha⟩ := (Walk.cons_isPath_iff _ _).mp hp
    have hab : a ≠ b := fun h' => ha (h' ▸ (q.concat e).end_mem_support)
    obtain ⟨hu,hw⟩ := peel_sets h q e
    rw [hu,hw]
    cases q with
    | nil =>
      simp only [Walk.support_nil,List.toFinset_cons,List.toFinset_nil,Walk.edges_nil]
      exact ChainPad.base hab h.ne e.ne.symm
    | cons => simp only [Walk.length_cons] at hl; omega
  | succ n ih =>
    obtain ⟨x,y,h,q,e,rfl⟩ := peel p (by omega)
    rw [Walk.length_cons,Walk.length_concat] at hl
    obtain ⟨hq,ha⟩ := (Walk.cons_isPath_iff _ _).mp hp
    obtain ⟨hp',hb⟩ := (Walk.isPath_concat e).mp hq
    have hab : a ≠ b := fun h' => ha (h' ▸ (q.concat e).end_mem_support)
    obtain ⟨hu,hw⟩ := peel_sets h q e
    rw [hu,hw]
    exact (ih q hp' (by omega)).more
      (fun hh => ha ((q.support_subset_support_concat e) (List.mem_toFinset.mp hh)))
      (fun hh => hb (List.mem_toFinset.mp hh)) hab

theorem cycle_gadget (p : H.Walk v v) (hp : p.IsCycle) (he : Even p.length)
    (hl : 4 ≤ p.length) :
    ∃ (M E F : Ed V) (a b c d : V), Gadget p.support.toFinset p.edges.toFinset M E F a b c d := by
  obtain ⟨x,y,h,q,e,rfl⟩ := peel p (by omega)
  obtain ⟨k,hk⟩ := he
  rw [Walk.length_cons,Walk.length_concat] at hk hl
  obtain ⟨hpath,_⟩ := (Walk.cons_isCycle_iff _ _).mp hp
  obtain ⟨hq,hv⟩ := (Walk.isPath_concat e).mp hpath
  have hc := path_pad (k-2) q hq (by omega)
  obtain ⟨M,E,F,z,hz⟩ := hc.close (a:=v) (fun ht => hv (List.mem_toFinset.mp ht))
  obtain ⟨hu,hw⟩ := peel_sets h q e
  rw [hu,hw,insert_idem]
  exact ⟨M,E,F,v,y,x,z,hz⟩

#print axioms cycle_gadget
end Erdos585.Wiring
