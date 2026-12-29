/- Apache-2.0. Join two weighted walks meeting in the reservoir and
   erase loops while retaining a nonempty interior. -/
import MeetVisits

namespace Erdos585.Coupling
open Finset SimpleGraph Switching
noncomputable section
variable {V : Type} [DecidableEq V] {H : SimpleGraph V}
    {J B X : Finset V} {x y : V} {P : Matrix ↥J ↥J ℝ}
    {a b c : ↥J} {s t : List ↥J}

omit [DecidableEq V] in
private lemma extend_one (U : Finset V) (p : H.Walk x a.val)
    (hp : ∀ v ∈ p.support, v ∈ U) (hc : c.val ∈ U)
    (he : a = c ∨ H.Adj a.val c.val) :
    ∃ w : H.Walk x c.val, ∀ v ∈ w.support, v ∈ U := by
  rcases he with rfl | h
  · exact ⟨p,hp⟩
  refine ⟨p.concat h,?_⟩
  intro v hv
  rw [Walk.support_concat,List.mem_append,List.mem_singleton] at hv
  rcases hv with h | rfl
  · exact hp _ h
  · exact hc

private lemma extend_visits (hp : ∀ i j, 0 ≤ P i j)
    (he : ∀ i j, 0 < P i j → i = j ∨ H.Adj i.val j.val)
    (h1 : 0 < pathWt P a s c) (p : H.Walk x a.val) (U : Finset V)
    (hU : ∀ v ∈ p.support, v ∈ U) (hV : ∀ i ∈ visits a c s, i.val ∈ U) :
    ∃ w : H.Walk x c.val, ∀ v ∈ w.support, v ∈ U := by
  induction s generalizing a with
  | nil =>
    exact extend_one U p hU (hV c (by simp [visits])) (he a c h1)
  | cons j s ih =>
    rw [pathWt] at h1
    have ha : 0 < P a j := pos_of_mul_pos_left h1 (pathWt_nonneg hp _ _ _)
    have hs : 0 < pathWt P j s c := pos_of_mul_pos_right h1 (hp _ _)
    obtain ⟨q,hq⟩ := extend_one U p hU (hV j (by simp [visits])) (he a j ha)
    refine ih hs q hq ?_
    intro v hv
    apply hV
    simp only [visits,mem_insert,List.mem_toFinset,List.mem_cons] at hv ⊢
    tauto

private lemma has_inside (w : H.Walk x y) (hne : x ≠ y) (he : s(x,y) ∉ w.edges) :
    (Link.interior w).Nonempty := by
  cases w with
  | nil => exact (hne rfl).elim
  | @cons _ z _ hz p =>
    have hzy : z ≠ y := by
      intro h
      apply he
      subst z
      exact List.mem_cons_self
    refine ⟨z,mem_sdiff.mpr ⟨List.mem_toFinset.mpr ?_,?_⟩⟩
    · rw [Walk.support_cons]
      exact List.mem_cons_of_mem _ p.start_mem_support
    · simp [hz.ne.symm,hzy]

theorem meet_walk (hne : x ≠ y) (hx : x ∈ B) (hy : y ∈ B)
    (hX : Disjoint X B) (hJ : Disjoint J B)
    (hp : ∀ i j, 0 ≤ P i j)
    (he : ∀ i j, 0 < P i j → i = j ∨ H.Adj i.val j.val)
    (h1 : 0 < pathWt P a s c) (h2 : 0 < pathWt P b t c)
    (p : H.Walk x a.val) (q : H.Walk y b.val)
    (hp' : ∀ v ∈ p.support, v = x ∨ v = a.val ∨ v ∈ X)
    (hq' : ∀ v ∈ q.support, v = y ∨ v = b.val ∨ v ∈ X) :
    ∃ w : H.Walk x y, w.IsPath ∧ (Link.interior w).Nonempty ∧
      Link.interior w ⊆ X ∪ (visits a c s ∪ visits b c t).image Subtype.val := by
  let U := X ∪ (visits a c s ∪ visits b c t).image Subtype.val
  have ha (i) (hi : i ∈ visits a c s) : i.val ∈ U :=
    mem_union_right _ (mem_image_of_mem _ (mem_union_left _ hi))
  have hb (i) (hi : i ∈ visits b c t) : i.val ∈ U :=
    mem_union_right _ (mem_image_of_mem _ (mem_union_right _ hi))
  have hd : Disjoint U B := by
    refine disjoint_union_left.mpr ⟨hX,hJ.mono_left ?_⟩
    intro v hv
    obtain ⟨i,_,rfl⟩ := mem_image.mp hv
    exact i.property
  have hpu (v) (hv : v ∈ p.support) : v ∈ insert x U := by
    rcases hp' v hv with rfl | rfl | h
    · exact mem_insert_self ..
    · exact mem_insert_of_mem (ha a (by simp [visits]))
    · exact mem_insert_of_mem (mem_union_left _ h)
  have hqu (v) (hv : v ∈ q.support) : v ∈ insert y U := by
    rcases hq' v hv with rfl | rfl | h
    · exact mem_insert_self ..
    · exact mem_insert_of_mem (hb b (by simp [visits]))
    · exact mem_insert_of_mem (mem_union_left _ h)
  obtain ⟨l,hl⟩ := extend_visits hp he h1 p _ hpu (fun i hi => mem_insert_of_mem (ha i hi))
  obtain ⟨r,hr⟩ := extend_visits hp he h2 q _ hqu (fun i hi => mem_insert_of_mem (hb i hi))
  let w := l.append r.reverse
  have hed : s(x,y) ∉ w.edges := by
    simp only [w,Walk.edges_append,Walk.edges_reverse,List.mem_append,List.mem_reverse]
    rintro (e|e)
    · exact disjoint_left.mp hd ((mem_insert.mp
        (hl _ (l.snd_mem_support_of_mem_edges e))).resolve_left hne.symm) hy
    · exact disjoint_left.mp hd ((mem_insert.mp
        (hr _ (r.fst_mem_support_of_mem_edges e))).resolve_left hne) hx
  refine ⟨w.bypass,w.bypass_isPath,has_inside _ hne
    (fun e => hed (w.edges_bypass_subset_edges e)),?_⟩
  intro v hv
  obtain ⟨hs,hn⟩ := mem_sdiff.mp hv
  have hvw := w.support_bypass_subset_support (List.mem_toFinset.mp hs)
  simp only [w,Walk.mem_support_append_iff,Walk.support_reverse,List.mem_reverse] at hvw
  rcases hvw with hv|hv
  · exact (mem_insert.mp (hl _ hv)).resolve_left fun h => hn (mem_insert.mpr (.inl h))
  · exact (mem_insert.mp (hr _ hv)).resolve_left fun h =>
      hn (mem_insert.mpr (.inr (mem_singleton.mpr h)))

#print axioms meet_walk
end
end Erdos585.Coupling
