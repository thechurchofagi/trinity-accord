/- Apache-2.0. Two-path rotation with one protected endpoint.
   The second path starts at an extra vertex. A cross-pivot exchanges
   the roles of the two free tails. -/
import Holes

namespace Erdos585.Posa
open Finset SimpleGraph
variable {V : Type*} {H : SimpleGraph V} {x y a b w t : V}
  {p : H.Walk x y} {q : H.Walk x a} {r : H.Walk b w}

structure Duo (p : H.Walk x y) (q : H.Walk x a) (r : H.Walk b w) : Prop where
  left : q.IsPath
  right : r.IsPath
  sep : q.support.Disjoint r.support
  cover : ∀ i ∈ p.support, i ∈ q.support ∨ i ∈ r.support
  len : q.length + r.length = p.length

lemma join_path {i j u v : V} {f : H.Walk i j} {s : H.Walk u v}
    (hf : f.IsPath) (hs : s.IsPath) (hd : f.support.Disjoint s.support) (ha : H.Adj j u) :
    (f.append (.cons ha s)).IsPath := by
  rw [Walk.isPath_def,Walk.support_append,Walk.support_cons,List.tail_cons,List.nodup_append']
  exact ⟨hf.support_nodup,hs.support_nodup,hd⟩

lemma Duo.open_right (h : Duo p q r) (hp : Longest p) : ¬ H.Adj a w := by
  intro ha
  have hs := join_path h.left h.right.reverse (by simpa using h.sep) ha
  have hl := hp.2 _ _ _ hs
  rw [Walk.length_append,Walk.length_cons,Walk.length_reverse] at hl
  have := h.len
  omega

lemma Duo.open_left (h : Duo p q r) (hp : Longest p) : ¬ H.Adj x w := by
  intro ha
  have hs := join_path h.left.reverse h.right.reverse (by simpa using h.sep) ha
  have hl := hp.2 _ _ _ hs
  rw [Walk.length_append,Walk.length_cons,Walk.length_reverse,Walk.length_reverse] at hl
  have := h.len
  omega

inductive Move (p : H.Walk x y) : {a b w : V} → H.Walk x a → H.Walk b w → Prop
  | start {z : V} (hp : p.IsPath) (hz : z ∉ p.support) : Move p p (.nil (u:=z))
  | step {a b w a' b' z t : V} {q : H.Walk x a} {r : H.Walk b w}
      {q' : H.Walk x a'} {r' : H.Walk b' z} (before : Move p q r) (chord : H.Adj t w)
      (ok : Duo p q' r') (cut : s(t,z) ∈ q.edges ∨ s(t,z) ∈ r.edges)
      (add : ∀ e, e ∈ q'.edges ∨ e ∈ r'.edges →
        e ∈ q.edges ∨ e ∈ r.edges ∨ e = s(t,w)) : Move p q' r'

lemma Move.duo (h : Move p q r) : Duo p q r := by
  cases h with
  | start hp hz =>
    exact ⟨hp,.nil,by simpa using hz,fun _ hi => .inl hi,by simp⟩
  | step _ _ ok => exact ok

lemma Move.pivot (h : Move p q r) (hp : Longest p) (ha : H.Adj t w)
    (ht : t ∈ p.support) :
    ∃ z a' b' : V, ∃ q' : H.Walk x a', ∃ r' : H.Walk b' z,
      Move p q' r' ∧ (s(t,z) ∈ q.edges ∨ s(t,z) ∈ r.edges) := by
  rcases h.duo.cover t ht with hl | hr
  · obtain ⟨s,f,hs,hf,rfl⟩ := h.duo.left.mem_support_iff_exists_append.mp hl
    cases f with
    | nil => exact (h.duo.open_right hp ha).elim
    | @cons _ z _ he f =>
      have hu := h.duo
      have hsf := hu.left
      rw [Walk.isPath_def,Walk.support_append,Walk.support_cons,List.tail_cons,
        List.nodup_append'] at hsf
      have hsep := hu.sep
      rw [Walk.support_append,Walk.support_cons,List.tail_cons,List.disjoint_append_left] at hsep
      have hdis : s.support.Disjoint r.reverse.support := by simpa using hsep.1
      have hnew := join_path hs hu.right.reverse hdis ha
      have hcut : s(t,z) ∈ (s.append (.cons he f)).edges ∨ s(t,z) ∈ r.edges := by simp
      refine ⟨z,b,a,_,_,Move.step h ha (q':=s.append (.cons ha r.reverse)) (r':=f.reverse)
        ⟨hnew,hf.of_cons.reverse,?_,?_,?_⟩ hcut ?_,hcut⟩
      · simp only [Walk.support_append,Walk.support_cons,List.tail_cons,Walk.support_reverse]
        intro i hi hj
        rcases List.mem_append.mp hi with hi | hi
        · exact hsf.2.2 hi (List.mem_reverse.mp hj)
        · exact hsep.2 (List.mem_reverse.mp hj) (List.mem_reverse.mp hi)
      · intro i hi
        have he' := hu.cover i hi
        simp only [Walk.support_append,Walk.support_cons,List.tail_cons,List.mem_append,
          Walk.support_reverse,List.mem_reverse] at he' ⊢
        tauto
      · have := hu.len
        simp only [Walk.length_append,Walk.length_cons,Walk.length_reverse] at this ⊢
        omega
      · intro e hmem
        simp only [Walk.edges_append,Walk.edges_cons,Walk.edges_reverse,List.mem_append,
          List.mem_cons,List.mem_reverse] at hmem ⊢
        tauto
  · obtain ⟨u,f,_,_,rfl⟩ := h.duo.right.mem_support_iff_exists_append.mp hr
    cases f with
    | nil => exact (ha.ne rfl).elim
    | @cons _ v _ huv f =>
      have hnew := h.duo
      have hpath := hnew.right
      rw [Walk.isPath_def,Walk.support_append,Walk.support_cons,List.tail_cons,
        List.nodup_append'] at hpath
      have hremove : s(t,v) ∈ q.edges ∨ s(t,v) ∈ (u.append (.cons huv f)).edges := by simp
      refine ⟨v,a,b,q,u.append (.cons ha f.reverse),Move.step h ha
        ⟨hnew.left,?_,?_,?_,?_⟩ hremove ?_,hremove⟩
      · rw [Walk.isPath_def,Walk.support_append,Walk.support_cons,List.tail_cons,
          List.nodup_append',Walk.support_reverse]
        exact ⟨hpath.1,List.nodup_reverse.mpr hpath.2.1,
          fun _ h₁ h₂ => hpath.2.2 h₁ (List.mem_reverse.mp h₂)⟩
      · intro i hi hj
        apply hnew.sep hi
        simpa [Walk.support_append] using hj
      · intro i hi
        simpa [Walk.support_append] using hnew.cover i hi
      · simpa using hnew.len
      · intro e hmem
        simp only [Walk.edges_append,Walk.edges_cons,Walk.edges_reverse,List.mem_append,
          List.mem_cons,List.mem_reverse] at hmem ⊢
        tauto

#print axioms Move.pivot
#print axioms Duo.open_left
end Erdos585.Posa
