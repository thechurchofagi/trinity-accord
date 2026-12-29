/- Apache-2.0. A matching is equivalent to an indexing by pairs. -/
import WireBase

namespace Erdos585.Wiring
open Energy Router Finset
variable {V : Type} [DecidableEq V]

omit [DecidableEq V] in
theorem Pairs.index {S : Finset V} {M : Ed V} (h : Pairs S M) :
    ∃ z : ↥M × Bool ≃ ↥S, ∀ a b, s(a,b) ∈ M ↔ ∃ i, s(a,b) = s((z (i,false)).val,(z (i,true)).val) := by
  have he (i : ↥M) : firstEnd i.val ∈ S ∧ lastEnd i.val ∈ S ∧ firstEnd i.val ≠ lastEnd i.val :=
    h.edge (by rw [ends_eq]; exact i.property)
  let f : ↥M × Bool → ↥S := fun t =>
    if t.2 then ⟨lastEnd t.1.val,(he _).2.1⟩ else ⟨firstEnd t.1.val,(he _).1⟩
  have hf (i : ↥M) (u : Bool) : s((f (i,u)).val,(f (i,!u)).val) = i.val := by
    cases u
    · exact ends_eq _
    · rw [Sym2.eq_swap]; exact ends_eq _
  have hm (i : ↥M) (u : Bool) : s((f (i,u)).val,(f (i,!u)).val) ∈ M :=
    (hf i u).symm ▸ i.property
  have hinj : Function.Injective f := by
    rintro ⟨i,u⟩ ⟨j,v⟩ e
    have hij : i = j := by
      have h₁ := hm i u
      rw [e] at h₁
      have h₂ := (h.mate _ (f (j,v)).property).unique h₁ (hm j v)
      apply Subtype.ext
      rw [← hf i u,← hf j v,e,h₂]
    subst j
    have hh := congrArg Subtype.val e
    cases u <;> cases v
    · rfl
    · exact ((he i).2.2 hh).elim
    · exact ((he i).2.2 hh.symm).elim
    · rfl
  have hsur : Function.Surjective f := by
    intro a
    obtain ⟨b,hb,_⟩ := h.mate a.val a.property
    let i : ↥M := ⟨s(a.val,b),hb⟩
    have he' : s((f (i,false)).val,(f (i,true)).val) = s(a.val,b) := hf i false
    rcases Sym2.eq_iff.mp he' with e|e
    · exact ⟨(i,false),Subtype.ext e.1⟩
    · exact ⟨(i,true),Subtype.ext e.2⟩
  refine ⟨Equiv.ofBijective f ⟨hinj,hsur⟩,fun a b => ⟨?_,?_⟩⟩
  · intro hab
    exact ⟨⟨s(a,b),hab⟩,(hf ⟨s(a,b),hab⟩ false).symm⟩
  · rintro ⟨i,hi⟩
    rw [hi]
    exact hm i false

theorem index_pairs {I : Type} {S : Finset V} (z : I × Bool ≃ ↥S) [Fintype I] :
    ∃ M : Ed V, Pairs S M ∧ ∀ a b, s(a,b) ∈ M ↔ ∃ i, s(a,b) = s((z (i,false)).val,(z (i,true)).val) := by
  let f := fun t => (z t).val
  let next := fun t : I × Bool => (t.1,!t.2)
  let M := univ.image fun i => s(f (i,false),f (i,true))
  have hi : Function.Injective f := fun _ _ e => z.injective (Subtype.ext e)
  have he (a b : V) : s(a,b) ∈ M ↔ ∃ i, s(a,b) = s(f (i,false),f (i,true)) := by
    simp only [M,mem_image,mem_univ,true_and,eq_comm]
  have hf (a b : V) : s(a,b) ∈ M ↔ ∃ t, a = f t ∧ b = f (next t) := by
    rw [he]
    constructor
    · rintro ⟨i,h⟩
      rcases Sym2.eq_iff.mp h with h|h
      · exact ⟨(i,false),h.1,h.2⟩
      · exact ⟨(i,true),h.1,h.2⟩
    · rintro ⟨⟨i,u⟩,rfl,rfl⟩
      refine ⟨i,?_⟩
      cases u
      · rfl
      · exact Sym2.eq_swap
  refine ⟨M,⟨?_,?_⟩,he⟩
  · intro a b hab
    obtain ⟨t,rfl,rfl⟩ := (hf a b).mp hab
    refine ⟨(z t).property,(z (next t)).property,?_⟩
    intro h
    have e := congrArg Prod.snd (hi h)
    cases t with
    | mk i u => cases u <;> contradiction
  · intro a ha
    obtain ⟨t,ht⟩ := z.surjective ⟨a,ha⟩
    have heq : a = f t := (congrArg Subtype.val ht).symm
    refine ⟨f (next t),(hf _ _).mpr ⟨t,heq,rfl⟩,?_⟩
    intro b hb
    obtain ⟨s,hs,hb'⟩ := (hf _ _).mp hb
    rw [hb',hi (hs.symm.trans heq)]

#print axioms Pairs.index
#print axioms index_pairs
end Erdos585.Wiring
