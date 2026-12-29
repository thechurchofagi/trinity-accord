/- Apache-2.0. Interpret the r slots at v as distinct edges directed out of v.
   Strict density of the full set forces a crossing at every proper cut. -/
import TightSet
namespace Erdos585.Dense
open Finset
variable {V : Type*} [DecidableEq V] {A : Finset V} {F : Finset (V × V)} {r : ℕ}

def Oriented (A : Finset V) (F : Finset (V × V)) (r : ℕ) : Prop :=
  ∃ f : ↥A × Fin r → V × V, Function.Injective f ∧ univ.image f = F ∧
    (∀ i, i.1.val = (f i).1 ∨ i.1.val = (f i).2) ∧
    ∀ B ⊆ A, B.Nonempty → B.card < A.card →
      ∃ i, i.1.val ∈ B ∧ ¬ ((f i).1 ∈ B ∧ (f i).2 ∈ B)

theorem Tight.orient (h : Tight A F r) : Oriented A F r := by
  classical
  let t (i : ↥A × Fin r) := F.filter fun e => i.1.val = e.1 ∨ i.1.val = e.2
  have hall (S : Finset (↥A × Fin r)) : S.card ≤ (S.biUnion t).card := by
    let B := S.image fun i => i.1.val
    have hs : B ⊆ A := by
      intro v hv
      obtain ⟨i,_,rfl⟩ := mem_image.mp hv
      exact i.1.property
    have hslots : S.card ≤ B.card*r := by
      refine le_trans (b := (B ×ˢ (univ : Finset (Fin r))).card) ?_ (by simp)
      refine card_le_card_of_injOn (fun i : ↥A × Fin r => (i.1.val,i.2)) ?_ ?_
      · exact fun i hi => mem_product.mpr ⟨mem_image_of_mem _ hi,mem_univ _⟩
      · exact fun i _ j _ he => Prod.ext (Subtype.ext (congrArg Prod.fst he)) (congrArg (fun i : V × Fin r => i.2) he)
    have hrest : F \ S.biUnion t ⊆ both F (A \ B) := by
      intro e he
      obtain ⟨hf,hn⟩ := mem_sdiff.mp he
      obtain ⟨hl,hr⟩ := h.ends e hf
      refine mem_filter.mpr ⟨hf,mem_sdiff.mpr ⟨hl,?_⟩,mem_sdiff.mpr ⟨hr,?_⟩⟩
      · intro hb
        obtain ⟨i,hi,he'⟩ := mem_image.mp hb
        exact hn (mem_biUnion.mpr ⟨i,hi,mem_filter.mpr ⟨hf,.inl he'⟩⟩)
      · intro hb
        obtain ⟨i,hi,he'⟩ := mem_image.mp hb
        exact hn (mem_biUnion.mpr ⟨i,hi,mem_filter.mpr ⟨hf,.inr he'⟩⟩)
    have hsmall := (card_le_card hrest).trans (h.bound sdiff_subset)
    have heq := congrArg (fun z : ℕ => z*r) (card_sdiff_add_card_eq_card hs)
    simp only [Nat.add_mul] at heq
    have H : F.card ≤ (F \ S.biUnion t).card + (S.biUnion t).card := card_le_card_sdiff_add_card
    rw [h.size] at H
    omega
  obtain ⟨f,hf,hm⟩ := (all_card_le_biUnion_card_iff_existsInjective' t).mp hall
  have hmem (i) := (mem_filter.mp (hm i)).1
  have him : univ.image f = F := by
    apply eq_of_subset_of_card_le (image_subset_iff.mpr fun i _ => hmem i)
    rw [card_image_of_injective _ hf,h.size]
    simp
  refine ⟨f,hf,him,fun i => (mem_filter.mp (hm i)).2,?_⟩
  intro B hb hne hlt
  by_contra! hn
  let liftB : ↥B × Fin r → ↥A × Fin r := fun i => (⟨i.1.val,hb i.1.property⟩,i.2)
  have hinj : Function.Injective liftB := fun _ _ he =>
    Prod.ext (Subtype.ext (congrArg (fun i : ↥A × Fin r => i.1.val) he)) (congrArg (fun i : ↥A × Fin r => i.2) he)
  have hc : (univ : Finset (↥B × Fin r)).card ≤ (both F B).card := by
    apply card_le_card_of_injOn (f ∘ liftB) _ (hf.comp hinj).injOn
    exact fun i _ => mem_filter.mpr ⟨hmem _,hn (liftB i) i.1.property⟩
  exact (h.proper B hb hne hlt).not_ge (by simpa using hc)

#print axioms Tight.orient
end Erdos585.Dense
