/- Apache-2.0. For any outside matching, choose a setting by eliminating
   two terminals. The permanent matching is independent of this choice. -/
import WirePin
import WireCompress

namespace Erdos585.Wiring
open Router Finset
variable {V : Type} [DecidableEq V] {T A R S : Finset V} {L : Cells V}
    {D M E F X : Ed V} {t x y a b c d : V}

omit [DecidableEq V] in
lemma MonoOn.sub {p : V → Bool} (h : MonoOn S p) (hs : T ⊆ S) : MonoOn T p :=
  fun i hi j hj => h i (hs hi) j (hs hj)

lemma MonoOn.glue {p : V → Bool} (h : MonoOn S p) (h' : MonoOn T p) {i : V}
    (hs : i ∈ S) (ht : i ∈ T) : MonoOn (S ∪ T) p := by
  have he (j) (hj : j ∈ S ∪ T) : p j = p i :=
    (mem_union.mp hj).elim (fun u => h _ u _ hs) (fun v => h' _ v _ ht)
  exact fun j hj k hk => (he j hj).trans (he k hk).symm

lemma Gadget.mode (h : Gadget A D M E F a b c d) (s : Bool) {p : V → Bool}
    (hp : Flat (pin t x y a c d) p) (hm : Flat M p) (hs : Flat (if s then F else E) p) :
    if s then p b = p y ∧ p t = p x else p b = p t ∧ p x = p y := by
  obtain ⟨ht,hx,hy⟩ := flat_pin.mp hp
  cases s with
  | false =>
    obtain ⟨hab,hcd⟩ := h.straight p hm hs
    exact ⟨hab.symm.trans ht.symm,hx.trans (hcd.trans hy.symm)⟩
  | true =>
    obtain ⟨hac,hbd⟩ := h.cross p hm hs
    exact ⟨hbd.trans hy.symm,ht.trans (hac.trans hx.symm)⟩

lemma Gadget.restore (h : Gadget A D M E F a b c d) {p : V → Bool}
    (hp : Flat (pin t x y a c d) p) (hm : Flat M p) (hs : Flat E p ∨ Flat F p)
    (h₁ : MonoOn (insert b T ∪ R) p) (h₂ : MonoOn (T ∪ {t,x,y,b}) p) :
    MonoOn (T ∪ {t,x,y} ∪ (A ∪ R)) p := by
  obtain ⟨ht,hx,hy⟩ := flat_pin.mp hp
  have ht' := h₂ t (by simp) b (by simp)
  have hx' := h₂ t (by simp) x (by simp)
  have hy' := h₂ t (by simp) y (by simp)
  have hm' := h.fill p hm hs (ht.symm.trans ht') (ht.symm.trans (hx'.trans hx))
    (ht.symm.trans (hy'.trans hy))
  have he := (h₁.glue h₂ (i:=b) (by simp) (by simp)).glue hm'
    (i:=b) (by simp) (ports_in h).2.1
  apply he.sub
  intro i hi
  simp only [mem_union,mem_insert,mem_singleton] at hi ⊢
  tauto

theorem Plan.extend (h : Gadget A D M E F a b c d)
    (ht : [t,x,y].Nodup) (hT : Disjoint T {t,x,y})
    (hd : Disjoint (T ∪ {t,x,y}) (A ∪ sites L)) (ha : Disjoint A (sites L))
    (hx : Plan (insert b T) L X) :
    Plan (T ∪ {t,x,y}) ((A,D)::L) (pin t x y a c d ∪ (M ∪ X)) := by
  refine ⟨pin_extend h ht hT hd ha hx.1,?_⟩
  intro N hn
  have hb := (ports_in h).2.1
  have hd' : b ∉ T ∪ {t,x,y} :=
    fun e => disjoint_left.mp hd e (mem_union_left _ hb)
  have h₁ : [t,x,y,b].Nodup := by simp at hd' ht ⊢;grind
  have h₂ : Disjoint T {t,x,y,b} := by
    simp only [disjoint_left,mem_insert,mem_singleton,mem_union] at hd' hT ⊢
    grind
  obtain ⟨N',s,hn',hc⟩ := compress h₁ h₂ hn
  obtain ⟨Y,hy,hy'⟩ := hx.2 N' hn'
  refine ⟨(if s then F else E) ∪ Y,?_,?_⟩
  · cases s with
    | false => exact Setting.add h.first h.second h.edges h.separate ha hy
    | true =>
      exact Setting.add h.second h.first ((union_comm ..).trans h.edges)
        h.separate.symm ha hy
  · intro p hm hp he
    obtain ⟨hpin,hw⟩ := flat_union.mp hm
    obtain ⟨hm',hx'⟩ := flat_union.mp hw
    obtain ⟨hs,hy₀⟩ := flat_union.mp he
    obtain ⟨hn₀,hr⟩ := hc p hp (h.mode s hpin hm' hs)
    have hall := hy' p hx' hn₀ hy₀
    apply h.restore hpin hm' _ hall (hr (hall.sub subset_union_left))
    cases s
    · exact .inl hs
    · exact .inr hs

#print axioms Plan.extend
end Erdos585.Wiring
