/- Apache-2.0. Eliminate one edge of a matching, splice two distinct
   edges together, or replace one exterior vertex by a fresh port. -/
import WireBase

namespace Erdos585.Wiring
open Router Finset
variable {V : Type} [DecidableEq V]
variable {S T : Finset V} {N : Ed V} {x y z u v t b : V}

omit [DecidableEq V] in
private lemma mate_unique (h : Pairs S N) (hx : s(x,y) ∈ N) (hy : s(x,z) ∈ N) :
    y = z := (h.mate x (h.edge hx).1).unique hx hy

omit [DecidableEq V] in
private lemma mate_rev (h : s(x,y) ∈ N) : s(y,x) ∈ N := by rw [Sym2.eq_swap]; exact h

private lemma trim_matching (h : Pairs S N) (he : s(x,y) ∈ N) :
    Pairs (S \ {x,y}) (N.erase s(x,y)) := by
  have away (u v : V) (hv : s(u,v) ∈ N.erase s(x,y)) : u ∈ S \ {x,y} := by
    obtain ⟨hne,hu⟩ := mem_erase.mp hv
    refine mem_sdiff.mpr ⟨(h.edge hu).1,?_⟩
    simp only [mem_insert,mem_singleton]
    rintro (rfl|rfl)
    · exact hne (Sym2.eq_iff.mpr (.inl ⟨rfl,mate_unique h hu he⟩))
    · exact hne (Sym2.eq_iff.mpr (.inr ⟨rfl,mate_unique h hu (mate_rev he)⟩))
  constructor
  · intro i j hij
    exact ⟨away _ _ hij,away _ _ (mate_rev hij),(h.edge (mem_erase.mp hij).2).2.2⟩
  · intro i hi
    obtain ⟨hi,hout⟩ := mem_sdiff.mp hi
    obtain ⟨j,hj,huniq⟩ := h.mate i hi
    refine ⟨j,mem_erase.mpr ⟨?_,hj⟩,fun k hk => huniq k (mem_erase.mp hk).2⟩
    intro hh
    simp only [mem_insert,mem_singleton] at hout
    exact hout ((Sym2.eq_iff.mp hh).imp And.left And.left)

private lemma put_pair (h : Pairs (T \ {u,v}) N) (hu : u ∈ T) (hv : v ∈ T) (he : u ≠ v) :
    Pairs T (insert s(u,v) N) := by
  have hs : ({u,v} : Finset V) ⊆ T := by
    intro z hz
    simp only [mem_insert,mem_singleton] at hz
    rcases hz with rfl|rfl
    · exact hu
    · exact hv
  have hd : Disjoint ({u,v} : Finset V) (T \ {u,v}) := disjoint_sdiff
  simpa only [union_sdiff_of_subset hs,singleton_union] using (Pairs.one he).union h hd

private lemma splice (hn : Pairs (T ∪ {x,y}) N) (hx : x ∉ T) (hy : y ∉ T)
    (he : x ≠ y) (hne : s(x,y) ∉ N) :
    ∃ N' : Ed V, Pairs T N' ∧ ∀ p : V → Bool, Flat N p → p x = p y →
      Flat N' p ∧ (MonoOn T p → MonoOn (T ∪ {x,y}) p) := by
  obtain ⟨u,hu,_⟩ := hn.mate x (by simp)
  obtain ⟨v,hv,_⟩ := hn.mate y (by simp)
  have hxu := (hn.edge hu).2.2
  have hyv := (hn.edge hv).2.2
  have hyu : y ≠ u := fun h => hne (h.symm ▸ hu)
  have hxv : x ≠ v := fun h => hne (mate_rev (h.symm ▸ hv))
  have huv : u ≠ v := by
    intro h
    subst v
    exact he (mate_unique hn (mate_rev hu) (mate_rev hv))
  have hut : u ∈ T := by
    rcases mem_union.mp (hn.edge hu).2.1 with h|h
    · exact h
    · simp [Ne.symm hxu,Ne.symm hyu] at h
  have hvt : v ∈ T := by
    rcases mem_union.mp (hn.edge hv).2.1 with h|h
    · exact h
    · simp [Ne.symm hxv,Ne.symm hyv] at h
  have ht := trim_matching hn hu
  have hv' : s(y,v) ∈ N.erase s(x,u) :=
    mem_erase.mpr ⟨fun eq => (Sym2.eq_iff.mp eq).elim
      (fun h => he h.1.symm) (fun h => hyu h.1),hv⟩
  have ht' := trim_matching ht hv'
  have heq : ((T ∪ {x,y}) \ {x,u}) \ {y,v} = T \ {u,v} := by
    ext z
    simp only [mem_union,mem_sdiff,mem_insert,mem_singleton]
    grind
  rw [heq] at ht'
  refine ⟨_,put_pair ht' hut hvt huv,?_⟩
  intro p hp hxy
  have h₁ := hp x u hu
  have h₂ := hp y v hv
  refine ⟨flat_insert.mpr ⟨h₁.symm.trans (hxy.trans h₂),
    hp.restrict ((erase_subset _ _).trans (erase_subset _ _))⟩,?_⟩
  intro hm
  have same (z : V) (hz : z ∈ T ∪ {x,y}) : p z = p u := by
    simp only [mem_union,mem_insert,mem_singleton] at hz
    rcases hz with h|rfl|rfl
    · exact hm z h u hut
    · exact h₁
    · exact hxy.symm.trans h₁
  exact fun i hi j hj => (same i hi).trans (same j hj).symm

private lemma replace_port (hn : Pairs (insert t T) N) (ht : t ∉ T) (hb : b ∉ T) :
    ∃ N' : Ed V, Pairs (insert b T) N' ∧ ∀ p : V → Bool, Flat N p → p b = p t →
      Flat N' p ∧ (MonoOn (insert b T) p → MonoOn (insert t T) p) := by
  obtain ⟨u,hu,_⟩ := hn.mate t (mem_insert_self ..)
  have hut : u ∈ T := (mem_insert.mp (hn.edge hu).2.1).resolve_left (hn.edge hu).2.2.symm
  have hbu : b ≠ u := fun h => hb (h.symm ▸ hut)
  have hm := trim_matching hn hu
  have he : insert t T \ {t,u} = insert b T \ {b,u} := by
    ext z
    simp only [mem_sdiff,mem_insert,mem_singleton]
    grind
  rw [he] at hm
  refine ⟨_,put_pair hm (mem_insert_self ..) (mem_insert_of_mem hut) hbu,?_⟩
  intro p hp heq
  refine ⟨flat_insert.mpr ⟨heq.trans (hp _ _ hu),hp.restrict (erase_subset _ _)⟩,?_⟩
  intro h
  have same (z : V) (hz : z ∈ insert t T) : p z = p b := by
    rcases mem_insert.mp hz with rfl|hh
    · exact heq.symm
    · exact h z (mem_insert_of_mem hh) b (mem_insert_self ..)
  exact fun i hi j hj => (same i hi).trans (same j hj).symm

private lemma compress_with (hn : Pairs (T ∪ {t,x,y}) N) (ht : t ∉ T) (hb : b ∉ T)
    (hx : x ∉ insert t T) (hy : y ∉ insert t T) (he : x ≠ y) (hne : s(x,y) ∉ N) :
    ∃ N' : Ed V, Pairs (insert b T) N' ∧ ∀ p : V → Bool, Flat N p →
      p b = p t ∧ p x = p y →
      Flat N' p ∧ (MonoOn (insert b T) p → MonoOn (T ∪ {t,x,y,b}) p) := by
  have hs : T ∪ {t,x,y} = insert t T ∪ {x,y} := by ext; simp [or_left_comm]
  rw [hs] at hn
  obtain ⟨M,hm,hm'⟩ := splice hn hx hy he hne
  obtain ⟨M',hm₁,hm₂⟩ := replace_port hm ht hb
  refine ⟨M',hm₁,?_⟩
  rintro p hp ⟨hbt,hxy⟩
  obtain ⟨hflat,hmono⟩ := hm' p hp hxy
  obtain ⟨hflat',hmono'⟩ := hm₂ p hflat hbt
  refine ⟨hflat',?_⟩
  intro h
  have h₁ := hmono (hmono' h)
  have same (z : V) (hz : z ∈ T ∪ {t,x,y,b}) : p z = p t := by
    by_cases heq : z = b
    · exact heq ▸ hbt
    refine h₁ z ?_ t (mem_union_left _ (mem_insert_self ..))
    simp only [mem_union,mem_insert,mem_singleton] at hz ⊢
    grind
  exact fun i hi j hj => (same i hi).trans (same j hj).symm

/-- Choose the orientation that splices distinct edges of the exterior
    matching. Any labelling respecting both the old matching and the chosen
    orientation descends to the compressed matching. Constancy lifts back. -/
theorem compress (hp : [t,x,y,b].Nodup) (hd : Disjoint T {t,x,y,b})
    (hn : Pairs (T ∪ {t,x,y}) N) :
    ∃ (N' : Ed V) (s : Bool), Pairs (insert b T) N' ∧
      ∀ p : V → Bool, Flat N p →
        (if s then p b = p y ∧ p t = p x else p b = p t ∧ p x = p y) →
        Flat N' p ∧ (MonoOn (insert b T) p → MonoOn (T ∪ {t,x,y,b}) p) := by
  have ht : t ∉ T := fun h => disjoint_left.mp hd h (by simp)
  have hx : x ∉ T := fun h => disjoint_left.mp hd h (by simp)
  have hy : y ∉ T := fun h => disjoint_left.mp hd h (by simp)
  have hb : b ∉ T := fun h => disjoint_left.mp hd h (by simp)
  simp at hp
  by_cases hxy : s(x,y) ∈ N
  · have htx : s(t,x) ∉ N := by
      intro h
      have he := mate_unique hn (mate_rev h) hxy
      grind
    have hs : T ∪ {t,x,y} = T ∪ {y,t,x} := by ext; simp only [mem_union,mem_insert,mem_singleton]; tauto
    have hs' : T ∪ {t,x,y,b} = T ∪ {y,t,x,b} := by ext; simp only [mem_union,mem_insert,mem_singleton]; tauto
    rw [hs] at hn
    obtain ⟨M,hM,h⟩ := compress_with hn hy hb
      (fun hh => (mem_insert.mp hh).elim (by grind) ht)
      (fun hh => (mem_insert.mp hh).elim (by grind) hx) (by grind) htx
    rw [hs']
    exact ⟨M,true,hM,h⟩
  · obtain ⟨M,hM,h⟩ := compress_with hn ht hb
      (fun hh => (mem_insert.mp hh).elim (by grind) hx)
      (fun hh => (mem_insert.mp hh).elim (by grind) hy) (by grind) hxy
    exact ⟨M,false,hM,h⟩

#print axioms compress
end Erdos585.Wiring
