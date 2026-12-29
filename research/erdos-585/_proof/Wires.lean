/- Apache-2.0. Four-port switches with arbitrary padding. Wang and Yu, 7.2. -/
import ConnectedFactor
namespace Erdos585.Router
open SimpleGraph Finset Energy Common
variable {V : Type*} [DecidableEq V]
abbrev Ed (V : Type*) := Finset (Sym2 V)

def Flat (E : Ed V) (p : V → Bool) : Prop := ∀ u v, s(u,v) ∈ E → p u = p v

variable {E F D : Ed V} {p q : V → Bool} {l x r z w : V}

omit [DecidableEq V] in
lemma Flat.restrict (h : Flat E p) (hD : D ⊆ E) : Flat D p :=
  fun u v he => h u v (hD he)

omit [DecidableEq V] in
lemma Flat.wire (h : Flat E p) (hr : (Split.sub E).Reachable z w) : p z = p w := by
  obtain ⟨path⟩ := hr
  induction path with
  | nil => rfl
  | cons ha _ ih => exact (h _ _ ha.1).trans ih

noncomputable def weight (E : Ed V) (p : V → Bool) :=
  ∑ e ∈ E, ((p (firstEnd e)).toNat + (p (lastEnd e)).toNat)

lemma weight_add (h : s(l,x) ∉ E) :
    weight (insert s(l,x) E) p = (p l).toNat + (p x).toNat + weight E p := by
  unfold weight
  rw [sum_insert h]
  rcases Sym2.eq_iff.mp (ends_eq s(l,x)) with ⟨ha,hb⟩ | ⟨ha,hb⟩
  · rw [ha,hb]
  · rw [ha,hb,add_comm (p x).toNat]

omit [DecidableEq V] in
lemma weight_one (l x : V) (p : V → Bool) :
    weight {s(l,x)} p = (p l).toNat + (p x).toNat := by
  rw [weight,sum_singleton]
  rcases Sym2.eq_iff.mp (ends_eq s(l,x)) with ⟨ha,hb⟩ | ⟨ha,hb⟩
  · rw [ha,hb]
  · rw [ha,hb,add_comm]

inductive Segment (D : Ed V) : V → V → V → Ed V → Ed V → Prop
  | tip (l x r : V) : Segment D l x r {s(l,x)} {s(x,r)}
  | wrap {l x r z w : V} {E F : Ed V} (h : Segment D w x z E F)
    (wire : (Split.sub D).Reachable z w) (e : s(l,z) ∉ E) (f : s(w,r) ∉ F) :
    Segment D l x r (insert s(l,z) E) (insert s(w,r) F)

lemma flat_insert : Flat (insert s(l,x) E) p ↔ p l = p x ∧ Flat E p := by
  refine ⟨fun h => ⟨h l x (mem_insert_self ..),h.restrict (subset_insert ..)⟩,?_⟩
  rintro ⟨ha,h⟩ u v hv
  rcases mem_insert.mp hv with hu|hu
  · rcases Sym2.eq_iff.mp hu with ⟨rfl,rfl⟩|⟨rfl,rfl⟩
    · exact ha
    · exact ha.symm
  · exact h u v hu

omit [DecidableEq V] in
lemma flat_one : Flat {s(l,x)} p ↔ p l = p x := by
  refine ⟨fun h => h _ _ (mem_singleton_self _),fun h u v hv => ?_⟩
  rcases Sym2.eq_iff.mp (mem_singleton.mp hv) with ⟨rfl,rfl⟩|⟨rfl,rfl⟩
  · exact h
  · exact h.symm

lemma Segment.ends (h : Segment D l x r E F) (hd : Flat D p) :
    (Flat E p → p l = p x) ∧ (Flat F p → p x = p r) ∧
    (p l = p x → p x = p r → (Flat E p ↔ Flat F p)) := by
  induction h with
  | tip => simp only [flat_one]; grind
  | @wrap l x r z w E F h wire _ _ ih =>
    have hzw := hd.wire wire
    rw [flat_insert,flat_insert]
    grind

lemma Segment.count (h : Segment D l x r E F) (hd : Flat D p) :
    ∃ k : ℕ, weight E p = (p l).toNat + (p x).toNat + 2*k ∧
      weight F p = (p x).toNat + (p r).toNat + 2*k := by
  induction h with
  | tip => exact ⟨0,by simp [weight_one]⟩
  | @wrap l x r z w E F h wire e f ih =>
    obtain ⟨k,h₁,h₂⟩ := ih
    refine ⟨k + (p w).toNat,?_⟩
    rw [weight_add e,weight_add f,h₁,h₂,hd.wire wire]
    omega

def Switch (D E F : Ed V) : Prop :=
  ∃ l x r b : V, ∃ A B : Ed V, Segment D l x r A B ∧
    s(r,b) ∉ A ∧ s(l,b) ∉ B ∧ E = insert s(r,b) A ∧ F = insert s(l,b) B

lemma Switch.equal (h : Switch D E F) (hd : Flat D p) : weight E p = weight F p := by
  obtain ⟨l,x,r,b,A,B,hs,he,hf,rfl,rfl⟩ := h
  obtain ⟨k,h₁,h₂⟩ := hs.count hd
  rw [weight_add he,weight_add hf,h₁,h₂]
  omega

lemma Switch.exclusion (h : Switch D E F) (hp : Flat D p) (hq : Flat D q)
    (he : Flat E p) (hf : Flat F q) (hn : ¬Flat F p)
    (hpar : Even (weight E (fun i => p i && q i))) : Flat E q := by
  obtain ⟨l,x,r,b,A,B,hs,hu,_,rfl,rfl⟩ := h
  have hi : Flat D (fun i => p i && q i) := by
    intro i j h
    simp only [hp _ _ h,hq _ _ h]
  obtain ⟨k,hk,_⟩ := hs.count hi
  rw [weight_add hu,hk] at hpar
  rw [flat_insert] at he hf hn ⊢
  obtain ⟨ha,_,hc⟩ := hs.ends hp
  obtain ⟨_,hd,hh⟩ := hs.ends hq
  have hl := ha he.2
  have hr := hd hf.2
  have hne : p x ≠ p r := by
    intro h'
    exact hn ⟨hl.trans (h'.trans he.1),(hc hl h').mp he.2⟩
  have heq : q l = q x := by
    rw [hl,← he.1,← hr,← hf.1] at hpar
    obtain ⟨t,ht⟩ := hpar
    revert ht hne
    cases p x <;> cases p r <;> cases q l <;> cases q x <;> simp <;> omega
  exact ⟨hr.symm.trans (heq.symm.trans hf.1),(hh heq hr).mpr hf.2⟩

#print axioms Segment.ends
#print axioms Switch.exclusion
end Erdos585.Router
