/- Apache-2.0. Thin marginals by deleting a frequent label until no label is frequent. -/
import PetalCount
import SparsePick
open Finset
namespace Erdos585.Dense.Petal
variable {V : Type*} [DecidableEq V] {X Y : Finset V} {N : V → Finset V}
  {h D j k l : ℕ}
noncomputable section

def ThinFamily (Y : Finset V) (N : V → Finset V) (k : ℕ) : Prop :=
  ∃ (B : Finset V) (M : Finset (Finset V)) (j : ℕ), 0 < j ∧ M.Nonempty ∧
    (∀ A ∈ M, A ∈ mats Y N j ∧ A.biUnion N = B) ∧
    ∀ y : V, k * #(M.filter (fun A => y ∈ A)) ≤ #M

lemma shrink (neg : ¬ThinFamily Y N k)
    (B : Finset V) (M : Finset (Finset V))
    (hm : ∀ A ∈ M, A ∈ mats Y N j ∧ A.biUnion N = B) :
    #M ≤ k^j := by
  induction j generalizing B M with
  | zero =>
    rw [pow_zero]
    apply card_le_one.mpr
    intro A ha C hc
    rw [card_eq_zero.mp (mat_iff.mp (hm A ha).1).2.1,
        card_eq_zero.mp (mat_iff.mp (hm C hc).1).2.1]
  | succ j ih =>
    by_cases hM : M.Nonempty
    · obtain ⟨y,hy⟩ : ∃ y : V, #M < k * #(M.filter (fun A => y ∈ A)) := by
        by_contra! h
        exact neg ⟨B,M,_,Nat.succ_pos j,hM,hm,h⟩
      let L := M.filter fun A => y ∈ A
      let f := fun A : Finset V => A.erase y
      have hi : Set.InjOn f (↑L : Set (Finset V)) := by
        intro A ha C hc he
        simpa only [f,insert_erase (mem_filter.mp ha).2,insert_erase (mem_filter.mp hc).2]
          using congrArg (insert y) he
      have hh : #(L.image f) ≤ k^j := by
        apply ih (B \ N y)
        intro A ha
        obtain ⟨C,hc,rfl⟩ := mem_image.mp ha
        obtain ⟨hc,hyc⟩ := mem_filter.mp hc
        obtain ⟨ht,he⟩ := hm C hc
        obtain ⟨hs,hj,hp⟩ := mat_iff.mp ht
        refine ⟨mat_iff.mpr ⟨(erase_subset _ _).trans hs,by
          unfold f
          rw [card_erase_of_mem hyc,hj,Nat.succ_sub_one],
          hp.subset (show (↑(C.erase y) : Set V) ⊆ ↑C from erase_subset _ _)⟩,?_⟩
        have hd := disj_erase hp hyc
        have eq : B = N y ∪ (C.erase y).biUnion N := by
          rw [← biUnion_insert, insert_erase hyc, he]
        rw [eq]
        ext z
        simp only [f,mem_sdiff,mem_union]
        exact ⟨fun hz => ⟨Or.inr hz,fun h => disjoint_left.mp hd h hz⟩,
          fun h => h.1.resolve_left h.2⟩
      rw [card_image_of_injOn hi] at hh
      rw [pow_succ']
      exact hy.le.trans (Nat.mul_le_mul_left _ hh)
    · simp [not_nonempty_iff_eq_empty.mp hM]

lemma ceiling (hN : ∀ y ∈ Y, N y ⊆ X ∧ #(N y) = h)
    (neg : ¬ThinFamily Y N k) :
    #(mats Y N j) ≤ k^j * (#X).choose (j*h) := by
  rw [← card_powersetCard]
  apply card_le_mul_card_image_of_maps_to (f:=fun A => A.biUnion N) _
  · intro B _
    apply shrink neg B
    exact fun _ ha => mem_filter.mp ha
  · exact fun _ ha => mem_powersetCard.mpr (support hN ha)

theorem greedy (hN : ∀ y ∈ Y, N y ⊆ X ∧ #(N y) = h)
    (hh : 0 < h) (hD : ∀ x ∈ X, load Y N x ≤ D) (hl : 0 < l)
    (hj : ∀ i < l, 2 * (i*h) * D < #Y) (j : ℕ) (hle : j ≤ l) :
    ((#Y:ℝ)/(2*l))^j ≤ (#(mats Y N j):ℝ) := by
  have hl' : (0:ℝ) < l := by exact_mod_cast hl
  induction j with
  | zero =>
    have h0 : ∅ ∈ mats Y N 0 := mat_iff.mpr ⟨empty_subset _,rfl,by simp⟩
    rw [pow_zero]
    exact_mod_cast (card_pos.mpr ⟨_,h0⟩)
  | succ j ih =>
    rw [pow_succ]
    apply le_trans (mul_le_mul_of_nonneg_right (ih (by omega)) (by positivity))
    rw [← mul_div_assoc,div_le_iff₀ (by positivity)]
    have hb := extensions hN hh hD (hj j hle)
    have hc := hb.trans (Nat.mul_le_mul_left 2 (Nat.mul_le_mul_left _ hle))
    have hd : #(mats Y N j) * #Y ≤ #(mats Y N (j+1)) * (2*l) := by
      rw [mul_left_comm]
      exact hc
    exact_mod_cast hd

#print axioms greedy
#print axioms ceiling
end
end Erdos585.Dense.Petal
