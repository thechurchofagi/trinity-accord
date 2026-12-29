/- Apache-2.0. A balanced remainder after deleting the installed cables
   and a disjoint balanced region. -/
import WireGenerate

namespace Erdos585.Wiring
open Finset Link Common Bands Switching
variable {V : Type} [Fintype V] [DecidableEq V] {H : SimpleGraph V}
    [DecidableRel H.Adj] {U B : Finset V} {η δ d C T : ℝ} {g : ℕ}

omit [DecidableEq V] in
lemma level_total (a : HamInput H d C T g) (hd : 0 < d)
    (p : V → Prop) [DecidablePred p] (hb : ∀ i j, H.Adj i j → (p i ↔ ¬p j)) :
    Level univ p := by
  obtain ⟨w,_,hs⟩ := a.2.2.2
  have hrow (q : V → Prop) [DecidablePred q] (i : V) (hi : ∀ j, H.Adj i j → q j) :
      ∑ j ∈ univ.filter q, (if H.Adj i j then w s(i,j) else 0) = d := by
    have he : (univ.filter q).filter (H.Adj i) = H.neighborFinset i := by
      ext j
      simp only [mem_filter,mem_univ,true_and,SimpleGraph.mem_neighborFinset]
      exact ⟨And.right,fun h => ⟨hi j h,h⟩⟩
    rw [← sum_filter,he,hs]
  let A := univ.filter p
  let D := univ.filter (fun i => ¬ p i)
  have hh : (#A:ℝ)*d = (#D:ℝ)*d := by
    calc
      _ = ∑ i ∈ A, ∑ j ∈ D, if H.Adj i j then w s(i,j) else 0 := by
        rw [← nsmul_eq_mul,← sum_const]
        exact sum_congr rfl fun i hi => (hrow (fun j => ¬ p j) i
          (fun j h => (hb i j h).mp (mem_filter.mp hi).2)).symm
      _ = ∑ j ∈ D, ∑ i ∈ A, if H.Adj j i then w s(j,i) else 0 := by
        rw [sum_comm]
        apply sum_congr rfl
        intro j _
        apply sum_congr rfl
        intro i _
        simp only [H.adj_comm i j,Sym2.eq_swap (a:=i) (b:=j)]
      _ = _ := by
        rw [← nsmul_eq_mul,← sum_const]
        exact sum_congr rfl fun j hj => hrow p j
          (fun i h => (hb i j h.symm).mpr (mem_filter.mp hj).2)
  exact Nat.cast_injective (R:=ℝ) (mul_right_cancel₀ hd.ne' hh)

private lemma level_subtract (p : V → Prop) [DecidablePred p]
    (ht : Level univ p) (hu : Level U p) (hl : Level B p) (hd : Disjoint B U) :
    Level (univ \ (U ∪ B)) p := by
  have h (q : V → Prop) [DecidablePred q] :
      #((univ \ (U ∪ B)).filter q) =
        #(univ.filter q) - (#(U.filter q) + #(B.filter q)) := by
    have he : (univ \ (U ∪ B)).filter q = univ.filter q \ (U ∪ B).filter q := by
      ext v
      simp
      tauto
    rw [he,card_sdiff_of_subset (filter_subset_filter q (subset_univ _)),filter_union,
      card_union_of_disjoint (hd.symm.mono (filter_subset _ _) (filter_subset _ _))]
  unfold Level at *
  rw [h,h,ht,hu,hl]

theorem remainder [Nonempty V] (a : HamInput H d C T g) (hd : 2^400 ≤ d)
    (p : V → Prop) [DecidablePred p] (hb : ∀ i j, H.Adj i j → (p i ↔ ¬ p j))
    (hu : Level U p) (hl : Level B p) (hsep : Disjoint B U)
    (he : η ≤ 1/4) (hδ : δ ≤ 1/4)
    (h₁ : ∀ i, load (W H i) U ≤ η/2) (h₂ : ∀ i, load (W H i) B ≤ η/2+δ) :
    Level (univ \ (U ∪ B)) p ∧ (univ \ (U ∪ B) : Finset V).Nonempty ∧
      ∀ i, d/4 ≤ (#(H.neighborFinset i ∩ (univ \ (U ∪ B))):ℝ) := by
  have hd' : 0 < d := lt_of_lt_of_le (by positivity) hd
  have hrem (i : V) : d/4 ≤ (#(H.neighborFinset i ∩ (univ \ (U ∪ B))):ℝ) := by
    have hw (j) : 0 ≤ W H i j := by simpa using walk_nonneg H 1 i j
    have h : load (W H i) (U ∪ B) ≤ 1/2 :=
      (load_sub U B hw).trans ((add_le_add (h₁ i) (h₂ i)).trans (by linarith only [he,hδ]))
    have hdeg := (ham_degrees a hd i).1
    have hpos : 0 < (H.degree i:ℝ) := lt_of_lt_of_le (by positivity) hdeg
    rw [pool_load,div_le_iff₀ hpos] at h
    have heq : H.neighborFinset i ∩ (univ \ (U ∪ B)) = H.neighborFinset i \ (U ∪ B) := by
      ext; simp
    rw [heq]
    have hc := card_sdiff_add_card_inter (H.neighborFinset i) (U ∪ B)
    rw [SimpleGraph.card_neighborFinset_eq_degree] at hc
    have hc' := congrArg (Nat.cast : ℕ → ℝ) hc
    rw [Nat.cast_add] at hc'
    linarith only [h,hc',hdeg]
  refine ⟨level_subtract p (level_total a hd' p hb) hu hl hsep,?_,hrem⟩
  obtain ⟨i⟩ := ‹Nonempty V›
  have hpos := lt_of_lt_of_le (by positivity : 0 < d/4) (hrem i)
  exact (card_pos.mp (Nat.cast_pos.mp hpos)).mono inter_subset_right

#print axioms level_total
#print axioms remainder
end Erdos585.Wiring
