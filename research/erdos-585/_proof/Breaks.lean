/- Apache-2.0. The capacity assignment in Wang and Yu, Lemma 5.4.
   The groups of eligible pairings are inputs to this argument. -/
import Split

namespace Erdos585.Breaks
open Finset Erdos585.Split
variable {J I V : Type*} [Fintype J] [DecidableEq I] [DecidableEq V]
  (P : J → Finset I) (owner : I → V) {L d : ℕ}

/-- Choose one pairing in each group while respecting the capacity of every
    vertex. A group can use any slot of a vertex owning one of its pairings. -/
theorem capacity_assignment (capacity : V → ℕ) (hL : 0 < L)
    (hd : Set.PairwiseDisjoint Set.univ P) (hs : ∀ j, L ≤ #(P j))
    (hc : ∀ v, deg (univ.biUnion P) owner v ≤ L * capacity v) :
    ∃ pick : J → I, (∀ j, pick j ∈ P j) ∧ Function.Injective pick ∧
      ∀ v, deg univ (fun j => owner (pick j)) v ≤ capacity v := by
  let slots (v : V) := ({v} : Finset V) ×ˢ range (capacity v)
  let t (j : J) := (P j).biUnion fun i => slots (owner i)
  have hall : ∀ U : Finset J, #U ≤ #(U.biUnion t) := by
    intro U
    let A := U.biUnion P
    let T := A.image owner
    have hA : A ⊆ univ.biUnion P :=
      biUnion_subset_biUnion_of_subset_left P (subset_univ U)
    have hU : (U : Set J).PairwiseDisjoint P :=
      fun _ _ _ _ h => hd (Set.mem_univ _) (Set.mem_univ _) h
    have hT : (T : Set V).PairwiseDisjoint slots := by
      apply pairwiseDisjoint_iff.mpr
      rintro v _ w _ ⟨s,he⟩
      obtain ⟨hv,hw⟩ := mem_inter.mp he
      exact (mem_singleton.mp (mem_product.mp hv).1).symm.trans
        (mem_singleton.mp (mem_product.mp hw).1)
    have ht : T.biUnion slots ⊆ U.biUnion t := by
      intro s h
      obtain ⟨v,hv,hsv⟩ := mem_biUnion.mp h
      obtain ⟨i,hi,rfl⟩ := mem_image.mp hv
      obtain ⟨j,hj,hij⟩ := mem_biUnion.mp hi
      exact mem_biUnion.mpr ⟨j,hj,mem_biUnion.mpr ⟨i,hij,hsv⟩⟩
    apply Nat.le_of_mul_le_mul_left _ hL
    calc
      L * #U = ∑ _j ∈ U, L := by rw [sum_const,smul_eq_mul,mul_comm]
      _ ≤ ∑ j ∈ U, #(P j) := sum_le_sum fun j _ => hs j
      _ = #A := (card_biUnion hU).symm
      _ = ∑ v ∈ T, deg A owner v :=
        card_eq_sum_card_fiberwise (f := owner) (fun _ hi => mem_image_of_mem owner hi)
      _ ≤ ∑ v ∈ T, L * capacity v :=
        sum_le_sum fun v _ => (mono_deg hA owner v).trans (hc v)
      _ = L * #(T.biUnion slots) := by
        rw [card_biUnion hT, mul_sum]
        simp only [slots,card_product,card_singleton,one_mul,card_range]
      _ ≤ L * #(U.biUnion t) := Nat.mul_le_mul_left L (card_le_card ht)
  obtain ⟨f,hf,hm⟩ := (all_card_le_biUnion_card_iff_existsInjective' t).mp hall
  choose pick hp hfslot using fun j => mem_biUnion.mp (hm j)
  have hfst (j : J) : (f j).1 = owner (pick j) :=
    mem_singleton.mp (mem_product.mp (hfslot j)).1
  refine ⟨pick,hp,?_,?_⟩
  · intro j k he
    exact pairwiseDisjoint_iff.mp hd (Set.mem_univ j) (Set.mem_univ k)
      ⟨pick j,mem_inter.mpr ⟨hp j,he.symm ▸ hp k⟩⟩
  · intro v
    unfold deg
    apply le_trans _ (card_range (capacity v)).le
    apply card_le_card_of_injOn (fun j => (f j).2)
    · intro j hj
      rw [← (mem_filter.mp hj).2]
      exact (mem_product.mp (hfslot j)).2
    · intro j hj k hk he
      apply hf
      exact Prod.ext (((hfst j).trans (mem_filter.mp hj).2).trans
        ((hfst k).trans (mem_filter.mp hk).2).symm) he

/-- With at most ⌊d/2⌋ pairings at each vertex, the uniform capacity
    ⌈d/(2L)⌉ suffices, including when the quotient is not integral. -/
theorem bounded_breaks (hL : 0 < L)
    (hd : Set.PairwiseDisjoint Set.univ P) (hs : ∀ j, L ≤ #(P j))
    (hc : ∀ v, deg (univ.biUnion P) owner v ≤ d / 2) :
    ∃ pick : J → I, (∀ j, pick j ∈ P j) ∧ Function.Injective pick ∧
      ∀ v, deg univ (fun j => owner (pick j)) v ≤ (d + 2 * L - 1) / (2 * L) := by
  apply capacity_assignment P owner (fun _ => (d + 2 * L - 1) / (2 * L)) hL hd hs
  intro v
  apply (hc v).trans
  have hm := Nat.mod_lt (d + 2 * L - 1) (show 0 < 2 * L by omega)
  have he := Nat.mod_add_div (d + 2 * L - 1) (2 * L)
  rw [mul_assoc] at he
  omega

#print axioms capacity_assignment
#print axioms bounded_breaks
end Erdos585.Breaks
