/- Apache-2.0. A smallest set meeting a density threshold.
   All proper nonempty induced sets are strictly below it. -/
import DenseBands
import Mathlib.Combinatorics.Hall.Finite

namespace Erdos585.Dense
open Finset
variable {V : Type*} [DecidableEq V] {A : Finset V} {F : Finset (V × V)} {r : ℕ}

def both (F : Finset (V × V)) (B : Finset V) : Finset (V × V) :=
  F.filter fun e => e.1 ∈ B ∧ e.2 ∈ B

structure Tight (A : Finset V) (F : Finset (V × V)) (r : ℕ) : Prop where
  ne : A.Nonempty
  ends : ∀ e ∈ F, e.1 ∈ A ∧ e.2 ∈ A
  size : F.card = A.card*r
  proper : ∀ B ⊆ A, B.Nonempty → B.card < A.card → (both F B).card < B.card*r

theorem tight_subset (ha : A.Nonempty) (he : ∀ e ∈ F, e.1 ∈ A ∧ e.2 ∈ A)
    (hc : A.card*r ≤ F.card) :
    ∃ B ⊆ A, ∃ E ⊆ F, Tight B E r := by
  let C := A.powerset.filter fun B => B.Nonempty ∧ B.card*r ≤ (both F B).card
  have hall : both F A = F := filter_true_of_mem he
  have hC : C.Nonempty := ⟨A,mem_filter.mpr ⟨mem_powerset.mpr Subset.rfl,ha,by rwa [hall]⟩⟩
  obtain ⟨B,hb,hmin⟩ := exists_min_image C Finset.card hC
  obtain ⟨hs,hne,hc'⟩ := mem_filter.mp hb
  obtain ⟨E,het,heq⟩ := exists_subset_card_eq hc'
  have hef := het.trans (filter_subset _ _)
  refine ⟨B,mem_powerset.mp hs,E,hef,hne,fun e h => (mem_filter.mp (het h)).2,heq,?_⟩
  intro Z hz hne' hlt
  by_contra! hd
  have hz' : both E Z ⊆ both F Z := filter_subset_filter _ hef
  exact hlt.not_ge (hmin Z (mem_filter.mpr ⟨mem_powerset.mpr (hz.trans (mem_powerset.mp hs)),
    hne',hd.trans (card_le_card hz')⟩))

lemma Tight.bound (h : Tight A F r) {B : Finset V} (hs : B ⊆ A) :
    (both F B).card ≤ B.card*r := by
  by_cases hne : B.Nonempty
  · rcases (card_le_card hs).eq_or_lt with he|hl
    · exact (card_le_card (filter_subset _ _)).trans_eq (h.size.trans (by rw [he]))
    · exact (h.proper B hs hne hl).le
  · simp [not_nonempty_iff_eq_empty.mp hne,both]

#print axioms tight_subset
end Erdos585.Dense
