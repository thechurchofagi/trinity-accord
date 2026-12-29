/- Apache-2.0. Pósa rotations for actual graph paths. A new chord can
   only join two points of the closed neighborhood on the original path. -/
import Router
namespace Erdos585.Posa
open Finset SimpleGraph
variable {V : Type*} {G : SimpleGraph V} {u v x y z : V}
  {p : G.Walk u v} {q : G.Walk u x}

/-- Keep the left endpoint fixed. Each step may replace an edge through
    the pivot by a chord to the old endpoint, preserving the support. -/
inductive Turn (p : G.Walk u v) : {x : V} → G.Walk u x → Prop
  | start : p.IsPath → Turn p p
  | step {x y z : V} {q : G.Walk u x} {r : G.Walk u z} (prior : Turn p q)
    (path : r.IsPath) (same : ∀ i, i ∈ r.support ↔ i ∈ q.support)
    (cut : s(y,z) ∈ q.edges) (add : ∀ e ∈ r.edges, e ∈ q.edges ∨ e = s(y,x)) :
    Turn p r

lemma Turn.path (h : Turn p q) : q.IsPath := by cases h <;> assumption

lemma Turn.same (h : Turn p q) (i : V) : i ∈ q.support ↔ i ∈ p.support := by
  induction h with
  | start => rfl
  | step _ _ hs _ _ ih => exact (hs i).trans ih

lemma Turn.rotate (h : Turn p q) (ha : G.Adj y x) (hy : y ∈ q.support) :
    ∃ z : V, ∃ r : G.Walk u z, Turn p r ∧ s(y,z) ∈ q.edges := by
  obtain ⟨a,b,_,_,rfl⟩ := h.path.mem_support_iff_exists_append.mp hy
  cases b with
  | nil => exact (ha.ne rfl).elim
  | @cons _ z _ he b =>
    refine ⟨z,a.append (.cons ha b.reverse),?_,by simp⟩
    refine Turn.step (y:=y) h ?_ ?_ (by simp) ?_
    · have hp := h.path
      rw [Walk.isPath_def, Walk.support_append, Walk.support_cons, List.tail_cons,
        List.nodup_append'] at hp ⊢
      rw [Walk.support_reverse]
      exact ⟨hp.1,List.nodup_reverse.mpr hp.2.1,fun _ h₁ h₂ => hp.2.2 h₁ (List.mem_reverse.mp h₂)⟩
    · intro i
      simp [Walk.support_append]
    · intro e he'
      simp only [Walk.edges_append,Walk.edges_cons,Walk.edges_reverse,List.mem_append,
        List.mem_cons,List.mem_reverse] at he' ⊢
      tauto

variable [Fintype V] [DecidableEq V]

def along (p : G.Walk u v) (z : V) := univ.filter fun y => s(y,z) ∈ p.edges

lemma along_bound (hp : p.IsPath) (t : V) : #(along p t) ≤ if t = u then 1 else 2 := by
  induction p with
  | nil => simp [along]
  | @cons a b c hab w ih =>
    obtain ⟨hw,ha⟩ := (Walk.cons_isPath_iff _ _).mp hp
    have he (y : V) (hy : y ∈ along (.cons hab w) t) :
        (y = a ∧ t = b ∨ y = b ∧ t = a) ∨ y ∈ along w t := by
      simpa only [along,mem_filter,mem_univ,true_and,Walk.edges_cons,List.mem_cons,
        Sym2.eq_iff] using hy
    split
    next ht =>
      subst t
      have hs : along (.cons hab w) a ⊆ {b} := by
        intro y hy
        rcases he y hy with (⟨_,h⟩ | ⟨h,_⟩) | h
        · exact (hab.ne h).elim
        · exact mem_singleton.mpr h
        · exact (ha (w.snd_mem_support_of_mem_edges (mem_filter.mp h).2)).elim
      simpa using card_le_card hs
    next ht =>
      by_cases h : t = b
      · have hs : along (.cons hab w) t ⊆ insert a (along w t) := by
          intro y hy
          apply mem_insert.mpr
          rcases he y hy with (⟨h',_⟩ | ⟨_,h'⟩) | h'
          · exact .inl h'
          · exact (ht h').elim
          · exact .inr h'
        have hi := ih hw
        rw [ite_eq_left h] at hi
        exact (card_le_card hs).trans ((card_insert_le _ _).trans (by omega))
      · have hs : along (.cons hab w) t ⊆ along w t := by
          intro y hy
          exact (he y hy).resolve_left (by tauto)
        exact (card_le_card hs).trans ((ih hw).trans (by split <;> decide))


noncomputable def ends (p : G.Walk u v) : Finset V := by
  classical
  exact univ.filter fun z => ∃ r : G.Walk u z, Turn p r

omit [DecidableEq V] in
lemma mem_ends : z ∈ ends p ↔ ∃ r : G.Walk u z, Turn p r := by
  classical
  simp [ends]

noncomputable def zone (p : G.Walk u v) := ends p ∪ (ends p).biUnion (along p)

lemma end_zone (hz : z ∈ ends p) : z ∈ zone p := mem_union_left _ hz

lemma old_zone (hz : z ∈ ends p) (he : s(y,z) ∈ p.edges) : y ∈ zone p :=
  mem_union_right _ (mem_biUnion.mpr ⟨z,hz,mem_filter.mpr ⟨mem_univ _,he⟩⟩)

/-- At the first use of a pivot, either the removed edge is original
    or its endpoints were both covered at an earlier step. -/
lemma Turn.cover (h : Turn p q) {a b : V} (e : s(a,b) ∈ q.edges) :
    s(a,b) ∈ p.edges ∨ a ∈ zone p ∧ b ∈ zone p := by
  induction h generalizing a b with
  | start => exact .inl e
  | @step x y z q r h hr hs hc he ih =>
    rcases he _ e with hold|hnew
    · exact ih hold
    have hx := end_zone (mem_ends.mpr ⟨q,h⟩)
    have hz : z ∈ ends p := mem_ends.mpr ⟨r,.step h hr hs hc he⟩
    have hy : y ∈ zone p := (ih hc).elim (old_zone hz) And.left
    right
    rcases Sym2.eq_iff.mp hnew with ⟨rfl,rfl⟩ | ⟨rfl,rfl⟩
    · exact ⟨hy,hx⟩
    · exact ⟨hx,hy⟩

def Longest (p : G.Walk u v) : Prop := p.IsPath ∧
  ∀ a b (q : G.Walk a b), q.IsPath → q.length ≤ p.length

omit [DecidableEq V] [Fintype V] in
lemma Turn.len (h : Turn p q) : q.length = p.length := by
  have hp : p.IsPath := by
    induction h with
    | start ha => exact ha
    | step _ _ _ _ _ ih => exact ih
  classical
  have hh : q.support.toFinset = p.support.toFinset := by
    ext i
    simp only [List.mem_toFinset,h.same i]
  have he := congrArg card hh
  rw [List.toFinset_card_of_nodup h.path.support_nodup,
    List.toFinset_card_of_nodup hp.support_nodup,Walk.length_support,Walk.length_support] at he
  omega

lemma neighbors (hp : Longest p) (hx : x ∈ ends p) (ha : G.Adj x y) : y ∈ zone p := by
  obtain ⟨q,hq⟩ := mem_ends.mp hx
  have hy : y ∈ q.support := by
    by_contra hn
    have hh := hp.2 _ _ _ (hq.path.concat hn ha)
    rw [Walk.length_concat,hq.len] at hh
    omega
  obtain ⟨z,r,hr,he⟩ := hq.rotate ha.symm hy
  exact (hq.cover he).elim (old_zone (mem_ends.mpr ⟨r,hr⟩)) And.left

lemma zone_bound (hp : p.IsPath) : #(zone p) ≤ 3 * #(ends p) := by
  have h : #((ends p).biUnion (along p)) ≤ ∑ _i ∈ ends p, 2 :=
    card_biUnion_le.trans (sum_le_sum fun i _ => (along_bound hp i).trans (by split <;> decide))
  rw [sum_const,nsmul_eq_mul,Nat.cast_id] at h
  unfold zone
  exact (card_union_le _ _).trans (by omega)

#print axioms Turn.rotate
#print axioms Turn.cover
#print axioms neighbors
#print axioms zone_bound
end Erdos585.Posa
