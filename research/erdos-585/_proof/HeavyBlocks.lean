/- Copyright 2026. Licensed under the Apache License, Version 2.0. -/
import DenseCount
import DenseBands

open Finset

namespace Erdos585.Dense

variable {V : Type*} [DecidableEq V] {X Y : Finset V} {N : V → Finset V} {q h c D : ℕ}

/-- All sets grown from a root in X by adding k successive neighbors.
Only sets of the correct size are allowed to grow further. -/
private def grown (X : Finset V) (F : V → Finset V) : ℕ → Finset (Finset V)
  | 0 => X.image (fun x => {x})
  | k + 1 => ((grown X F k).filter fun A => A.card = k+1).biUnion
      fun A => (A.biUnion F).image (fun x => insert x A)

private lemma grown_card (F : V → Finset V) (hF : ∀ x, (F x).card ≤ D) (k : ℕ) :
    (grown X F k).card ≤ X.card * k.factorial * D^k := by
  induction k with
  | zero =>
    rw [grown, Nat.factorial_zero, pow_zero, mul_one, mul_one]
    exact card_image_le
  | succ k ih =>
    rw [grown]
    refine (card_biUnion_le_card_mul _ _ ((k+1)*D) ?_).trans ?_
    · intro A hA
      refine card_image_le.trans ?_
      rw [← (mem_filter.mp hA).2]
      exact card_biUnion_le_card_mul A F D (fun x _ => hF x)
    · refine (Nat.mul_le_mul_right _ ((card_filter_le _ _).trans ih)).trans_eq ?_
      rw [Nat.factorial_succ, pow_succ]
      ac_rfl

/-- Vertices connected inside S by mutually allowed pairs share a label. -/
private def link (F : V → Finset V) (S : Finset V) (x z : V) : Prop :=
  x ∈ S ∧ z ∈ S ∧ z ∈ F x ∧ x ∈ F z

private noncomputable def label (F : V → Finset V) (S : Finset V) (x : V) : V :=
  (Quot.mk (link F S) x).out

private lemma exit_of_label {F : V → Finset V} {S A : Finset V} {a z : V}
    (ha : a ∈ A) (hz : z ∉ A) (he : label F S a = label F S z) :
    ∃ x ∈ A.biUnion F, x ∈ S ∧ x ∉ A := by
  by_contra! hn
  have step (x y : V) (h : link F S x y) : (x ∈ A) = (y ∈ A) := by
    obtain ⟨hx, hy, hxy, hyx⟩ := h
    exact propext ⟨fun hx' => hn y (mem_biUnion.mpr ⟨x,hx',hxy⟩) hy,
      fun hy' => hn x (mem_biUnion.mpr ⟨y,hy',hyx⟩) hx⟩
  have he' := congrArg (Quot.mk (link F S)) he
  unfold label at he'
  rw [Quot.out_eq, Quot.out_eq] at he'
  have hm : (a ∈ A) = (z ∈ A) := congrArg (Quot.lift (fun x => x ∈ A) step) he'
  exact hz (hm.mp ha)

private lemma grown_of_label (F : V → Finset V) {S : Finset V} (hs : S ⊆ X)
    {j : V} {k : ℕ} (hk : k < (S.filter fun x => label F S x = j).card) :
    ∃ A ∈ grown X F k, A ⊆ S ∧ A.card = k+1 ∧ ∃ a ∈ A, label F S a = j := by
  induction k with
  | zero =>
    obtain ⟨a, ha⟩ := card_pos.mp hk
    obtain ⟨has, he⟩ := mem_filter.mp ha
    rw [grown]
    exact ⟨{a}, mem_image.mpr ⟨a, hs has, rfl⟩, singleton_subset_iff.mpr has,
      card_singleton a, a, mem_singleton_self _, he⟩
  | succ k ih =>
    obtain ⟨A,hA,hsub,hcard,a,ha,he⟩ := ih (lt_trans (Nat.lt_succ_self _) hk)
    obtain ⟨z,hz,hza⟩ := exists_mem_notMem_of_card_lt_card (hcard.trans_lt hk)
    obtain ⟨x,hx,hxs,hxa⟩ := exit_of_label ha hza (he.trans (mem_filter.mp hz).2.symm)
    rw [grown]
    refine ⟨insert x A, mem_biUnion.mpr ⟨A, mem_filter.mpr ⟨hA,hcard⟩,
      mem_image.mpr ⟨x,hx,rfl⟩⟩, insert_subset hxs hsub, ?_, a, mem_insert_of_mem ha, he⟩
    rw [card_insert_of_notMem hxa, hcard]

private def heavy (X Y : Finset V) (N : V → Finset V) (c : ℕ) (a : V) : Finset V :=
  if a ∈ X then X.filter fun z => c < (Y.filter fun w => a ∈ N w ∧ z ∈ N w).card
  else ∅

private lemma heavy_card (hu : ∀ y ∈ Y, N y ⊆ X ∧ (N y).card = h)
    (hr : ∀ x ∈ X, load Y N x = q) (hc : 0 < c) (hd : q*h ≤ D*c) (a : V) :
    (heavy X Y N c a).card ≤ D := by
  rw [heavy]
  split
  · next ha =>
    let U := Y.filter (fun w => a ∈ N w)
    have hu' : ∀ y ∈ U, N y ⊆ X ∧ (N y).card = h :=
      fun y hy => hu y (mem_filter.mp hy).1
    have hU : U.card = q := hr a ha
    have ht : ∑ x ∈ X, load U N x = q * h := (load_total hu').trans (by rw [hU])
    apply Nat.le_of_mul_le_mul_right _ hc
    refine le_trans ?_ (ht.trans_le hd)
    rw [← smul_eq_mul, ← sum_const]
    refine (sum_le_sum ?_).trans (sum_le_sum_of_subset (filter_subset _ _))
    intro z hz
    have hh := (mem_filter.mp hz).2
    rw [load, show U = Y.filter (fun w => a ∈ N w) by rfl, filter_filter]
    exact hh.le
  · simp

/-- Remove labels containing a connected heavy four-set. The remaining labels
have blocks of size at most four, and pairs in distinct blocks have low codegree. -/
theorem petal_heavy_blocks (hu : ∀ y ∈ Y, N y ⊆ X ∧ (N y).card = h)
    (hr : ∀ x ∈ X, load Y N x = q) (hc : 0 < c) (hd : q*h ≤ D*c)
    (hk : ∀ A : Finset V, A.card = 4 → (Y.filter fun y => A ⊆ N y).card ≤ 3) :
    ∃ (b : V → V → V) (Z : Finset V), Z ⊆ Y ∧ Z.card ≤ 18*X.card*D^3 ∧
    (∀ y ∈ Y, y ∉ Z → ∀ j, #((N y).filter fun x => b y x = j) ≤ 4) ∧
    (∀ y ∈ Y, ∀ a ∈ N y, ∀ z ∈ N y, b y a ≠ b y z →
      (Y.filter fun w => a ∈ N w ∧ z ∈ N w).card ≤ c) := by
  let F := heavy X Y N c
  let Q := (grown X F 3).filter (fun A => A.card = 4)
  let Z := Q.biUnion fun A => Y.filter (fun y => A ⊆ N y)
  refine ⟨fun y => label F (N y), Z, ?_, ?_, ?_, ?_⟩
  · intro y hy
    obtain ⟨A,_,hA⟩ := mem_biUnion.mp hy
    exact (mem_filter.mp hA).1
  · have hQ : Q.card ≤ X.card * Nat.factorial 3 * D^3 :=
      (card_filter_le _ _).trans (grown_card F (heavy_card hu hr hc hd) 3)
    refine (card_biUnion_le_card_mul Q _ 3 (fun A hA => hk A (mem_filter.mp hA).2)).trans ?_
    refine (Nat.mul_le_mul_right _ hQ).trans_eq ?_
    rw [show Nat.factorial 3 = 6 by decide, show 18 = 6 * 3 by rfl]
    ac_rfl
  · intro y hy hz j
    by_contra! hbig
    obtain ⟨A,hA,hsub,hcard,_⟩ := grown_of_label F (hu y hy).1
      (lt_trans (show 3 < 4 by decide) hbig)
    exact hz (mem_biUnion.mpr ⟨A,mem_filter.mpr ⟨hA,hcard⟩,mem_filter.mpr ⟨hy,hsub⟩⟩)
  · intro y hy a ha z hz hne
    by_contra! hh
    have ha' := (hu y hy).1 ha
    have hz' := (hu y hy).1 hz
    apply hne
    apply congrArg Quot.out
    apply Quot.sound
    refine ⟨ha,hz,?_,?_⟩
    · rw [show F = heavy X Y N c by rfl, heavy, ite_eq_left ha']
      exact mem_filter.mpr ⟨hz',hh⟩
    · rw [show F = heavy X Y N c by rfl, heavy, ite_eq_left hz']
      exact mem_filter.mpr ⟨ha',by simpa only [and_comm] using hh⟩

#print axioms petal_heavy_blocks
end Erdos585.Dense
