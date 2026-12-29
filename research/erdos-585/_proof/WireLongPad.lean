/- Apache-2.0. Pad an even path by pairing vertices at equal distances
   from its midpoint. The two alternating choices swap roles at each layer. -/
import WireBase

namespace Erdos585.Wiring
open Router SimpleGraph Finset
variable {V : Type} [DecidableEq V] {x y z a b : V} {S T : Finset V} {M E F P : Ed V}

private lemma pair_more (h : Pairs S M) (hx : x ∉ S) (hy : y ∉ S) (hxy : x ≠ y) :
    Pairs (insert x (insert y S)) (insert s(x,y) M) := by
  have hd : Disjoint ({x,y} : Finset V) S := by simp [hx,hy]
  simpa using (Pairs.one hxy).union h hd

private lemma split_more (h : Disjoint E F) {u v : Sym2 V}
    (hu : u ∉ F) (hv : v ∉ E) (hne : u ≠ v) :
    Disjoint (insert u E) (insert v F) := by
  rw [disjoint_insert_left,disjoint_insert_right]
  exact ⟨by simp [hne,hu],hv,h⟩

private structure Side (S : Finset V) (x : V) (M E : Ed V) : Prop where
  ok : Pairs (insert x S) E
  same : ∀ p, Flat M p → Flat E p → ∀ i ∈ S, p x = p i

private lemma Side.more (h : Side S y M F) (hx : x ∉ S) (hxy : x ≠ y)
    (ha : a ∉ insert x (insert y S)) :
    Side (insert x (insert y S)) a (insert s(x,y) M) (insert s(a,x) F) := by
  simp only [mem_insert,not_or] at ha
  refine ⟨pair_more h.ok (by simp [ha]) (by simp [hxy,hx]) ha.1,?_⟩
  intro p hm hf i hi
  obtain ⟨hp,hm'⟩ := flat_insert.mp hm
  obtain ⟨ha',hf'⟩ := flat_insert.mp hf
  rw [ha']
  simp only [mem_insert] at hi
  rcases hi with rfl|rfl|hi
  · rfl
  · exact hp
  · exact hp.trans (h.same p hm' hf' i hi)

def ChainPad (x y : V) (T : Finset V) (P : Ed V) : Prop :=
  ∃ (S : Finset V) (z : V) (M E F : Ed V),
    T = insert x (insert y S) ∧ P = E ∪ F ∧ x ≠ y ∧ x ∉ S ∧ y ∉ S ∧ z ∈ S ∧
    Pairs (S.erase z) M ∧ Side S x M E ∧ Side S y M F ∧ Disjoint E F

lemma ChainPad.base (hxy : x ≠ y) (hx : x ≠ z) (hy : y ≠ z) :
    ChainPad x y {x,y,z} {s(x,z),s(z,y)} := by
  refine ⟨{z},z,∅,{s(x,z)},{s(y,z)},rfl,by simp [Sym2.eq_swap (a:=z) (b:=y)],
    hxy,by simp [hx],by simp [hy],mem_singleton_self _,by simpa using (Pairs.empty (V:=V)),
    ⟨Pairs.one hx,?_⟩,⟨Pairs.one hy,?_⟩,?_⟩
  · intro p _ he i hi
    rw [mem_singleton.mp hi]
    exact flat_one.mp he
  · intro p _ hf i hi
    rw [mem_singleton.mp hi]
    exact flat_one.mp hf
  · simp [hxy,hx]

lemma ChainPad.more (h : ChainPad x y T P)
    (ha : a ∉ T) (hb : b ∉ T) (hab : a ≠ b) :
    ChainPad a b (insert a (insert b T)) (insert s(a,x) (insert s(y,b) P)) := by
  obtain ⟨S,z,M,E,F,rfl,rfl,hxy,hx,hy,hz,hm,he,hf,hd⟩ := h
  have ha' : a ∉ insert x S := fun e => ha (by simp only [mem_insert] at *; tauto)
  have hb' : b ∉ insert y S := fun e => hb (mem_insert_of_mem e)
  have huz : x ≠ z := fun e => hx (e ▸ hz)
  have hvz : y ≠ z := fun e => hy (e ▸ hz)
  refine ⟨_,z,insert s(x,y) M,insert s(a,x) F,insert s(b,y) E,rfl,?_,hab,ha,hb,
    mem_insert_of_mem (mem_insert_of_mem hz),?_,hf.more hx hxy ha,?_,?_⟩
  · rw [insert_union,union_insert,union_comm F E,Sym2.eq_swap (a:=y) (b:=b)]
  · rw [erase_insert_of_ne huz,erase_insert_of_ne hvz]
    exact pair_more hm (by simp [hx]) (by simp [hy]) hxy
  · rw [insert_comm x y S,Sym2.eq_swap (a:=x) (b:=y)]
    exact he.more hy hxy.symm (by rw [insert_comm y x]; exact hb)
  · refine split_more hd.symm (fun e => ha' (he.ok.edge e).1)
      (fun e => hb' (hf.ok.edge e).1) ?_
    intro h
    rcases Sym2.eq_iff.mp h with h|h
    · exact hab h.1
    · exact ha (mem_insert_of_mem (mem_insert.mpr (.inl h.1)))

lemma ChainPad.close (h : ChainPad x y T P) (ha : a ∉ T) :
    ∃ (M E F : Ed V) (z : V),
    Gadget (insert a T) (insert s(a,x) (insert s(y,a) P)) M E F a y x z := by
  obtain ⟨S,z,M,E,F,rfl,rfl,hxy,hx,hy,hz,hm,he,hf,hd⟩ := h
  simp only [mem_insert,not_or] at ha
  obtain ⟨hax,hay,ha⟩ := ha
  have haz : a ≠ z := fun e => ha (e ▸ hz)
  have hxz : x ≠ z := fun e => hx (e ▸ hz)
  have hyz : y ≠ z := fun e => hy (e ▸ hz)
  refine ⟨M,insert s(a,y) E,insert s(a,x) F,z,?_,?_,?_,?_,?_,?_,?_,?_,?_,?_⟩
  · simp [hay,hax,haz,hxy.symm,hyz,hxz]
  · simp [insert_subset_iff,hz]
  · have e : insert a (insert x (insert y S)) \ ({a,y,x,z} : Finset V) = S.erase z := by
      ext i
      simp only [mem_sdiff,mem_insert,mem_singleton,mem_erase]
      grind
    rw [e]
    exact hm
  · rw [insert_comm x y S]
    exact pair_more he.ok (by simp [hax,ha]) (by simp [hxy.symm,hy]) hay
  · exact pair_more hf.ok (by simp [hay,ha]) (by simp [hxy,hx]) hax
  · rw [insert_union,union_insert,insert_comm,Sym2.eq_swap (a:=y) (b:=a)]
  · exact split_more hd (fun e => (show a ∉ insert y S by simp [hay,ha]) (hf.ok.edge e).1)
      (fun e => (show a ∉ insert x S by simp [hax,ha]) (he.ok.edge e).1)
      (fun e => (Sym2.eq_iff.mp e).elim (fun h => hxy h.2.symm) (fun h => hax h.1))
  · intro p hm' he'
    obtain ⟨h₁,h₂⟩ := flat_insert.mp he'
    exact ⟨h₁,he.same p hm' h₂ z hz⟩
  · intro p hm' hf'
    obtain ⟨h₁,h₂⟩ := flat_insert.mp hf'
    exact ⟨h₁,hf.same p hm' h₂ z hz⟩
  · intro p hm' h₀ h₁ h₂ _
    have eq (i : V) (hi : i ∈ insert a (insert x (insert y S))) : p a = p i := by
      simp only [mem_insert] at hi
      rcases hi with rfl | rfl | rfl | hi
      · rfl
      · exact h₂
      · exact h₁
      rcases h₀ with h₀|h₀
      · exact h₂.trans (he.same p hm' (flat_insert.mp h₀).2 i hi)
      · exact h₁.trans (hf.same p hm' (flat_insert.mp h₀).2 i hi)
    exact fun i hi j hj => (eq i hi).symm.trans (eq j hj)

#print axioms ChainPad.close
#print axioms ChainPad.base
#print axioms ChainPad.more
end Erdos585.Wiring
