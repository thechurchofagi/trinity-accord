/- Apache-2.0. Select a prescribed number of disjoint blocks while
   controlling all vertex loads simultaneously. -/
import ExpCutOptional
import Lemma72

namespace Erdos585.Wiring
open Finset Link

theorem select_blocks {V I : Type} [Fintype V] [Fintype I] [DecidableEq V] [DecidableEq I]
    (D : I → Finset V) (hd : (Set.univ : Set I).PairwiseDisjoint D)
    (w : V → V → ℝ) (hw : ∀ i v, 0 ≤ w i v) (hs : ∀ i, ∑ v, w i v ≤ 1)
    {b a : ℝ} (hb : 0 ≤ b) (hc : ∀ i j, load (w i) (D j) ≤ b)
    (ha : (Fintype.card V:ℝ)*Real.exp (-a) < 1) {s m : ℕ} (hm : 0 < m)
    (hn : s*m ≤ Fintype.card I) :
    ∃ F : Finset I, #F = s ∧ ∀ i, load (w i) (F.biUnion D) ≤ 2 / (m:ℝ) + a*b := by
  obtain ⟨e⟩ := Function.Embedding.nonempty_of_card_le (α := Fin s × Fin m) (β := I)
    (by simpa using hn)
  let A (i : Fin s) := univ.image (fun k : Fin m => e (i,k))
  have hm' (i) : m ≤ #(A i) := by
    have hi : Function.Injective (fun k : Fin m => e (i,k)) :=
      fun _ _ h => (Prod.mk.inj (e.injective h)).2
    unfold A
    rw [card_image_of_injective _ hi,card_univ,Fintype.card_fin]
  have hdA : (↑(univ : Finset (Fin s)) : Set (Fin s)).PairwiseDisjoint A := by
    intro i _ j _ h
    refine disjoint_left.mpr fun v hv hv' => ?_
    obtain ⟨k,_,rfl⟩ := mem_image.mp hv
    obtain ⟨l,_,he⟩ := mem_image.mp hv'
    exact h (Prod.mk.inj (e.injective he.symm)).1
  let W (i : V) (j : I) := load (w i) (D j)
  have htest (i : V) (_ : i ∈ univ) (j : Fin s) (k : I) (_ : k ∈ A j) :
      0 ≤ W i k ∧ W i k ≤ b := ⟨sum_nonneg fun v _ => hw i v,hc i k⟩
  obtain ⟨x,hx,hwt⟩ := ExpCut.group_choice hm hm' univ W (fun _ => b)
    (fun _ _ => hb) htest (a:=a) (by simpa only [card_univ] using ha)
  have hi : Function.Injective x := by
    intro i j h
    by_contra hne
    exact disjoint_left.mp (hdA (mem_univ i) (mem_univ j) hne) (hx i) (h.symm ▸ hx j)
  have hd' (B : Finset I) : (B : Set I).PairwiseDisjoint D :=
    fun i _ j _ h => hd (Set.mem_univ i) (Set.mem_univ j) h
  refine ⟨univ.image x,by rw [card_image_of_injective _ hi,card_univ,Fintype.card_fin],?_⟩
  intro i
  have htot : (∑ j, ∑ k ∈ A j, W i k) ≤ 1 := by
    rw [← sum_biUnion hdA]
    unfold W load
    rw [← sum_biUnion (hd' _)]
    exact (sum_le_univ_sum_of_nonneg (hw i)).trans (hs i)
  rw [load,sum_biUnion (hd' _),sum_image hi.injOn]
  apply (hwt i (mem_univ _)).trans
  apply add_le_add_left
  apply div_le_div_of_nonneg_right _ (by positivity)
  exact (mul_le_mul_of_nonneg_left htot (by norm_num : (0:ℝ) ≤ 2)).trans_eq (mul_one _)

#print axioms select_blocks
end Erdos585.Wiring
