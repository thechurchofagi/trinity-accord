/- Apache-2.0. Merge active sign coordinates in pairs at each vertex. -/
import PairAtoms

namespace Erdos585.Bands
open Finset Rademacher
variable {I V : Type*} [Fintype I] [DecidableEq I] [DecidableEq V]

/-- In addition to the surviving coordinates, every coordinate outside the
active image is still fixed and has a singleton fiber. This lets us put back
a removed pair without colliding with any previous merger. -/
private theorem merge_aux (U : Finset I) (x : I → V) (t : I → I) (a : I → ℝ)
    (ht : Set.InjOn t U) (ha : ∀ i ∈ U, |a i| = 1) :
    ∃ (m : I → I) (s : I → ℝ) (W : Finset I), W ⊆ U ∧ (∀ j, |s j| = 1) ∧
      (∀ j, #(univ.filter (fun h => m h = j)) ≤ 2) ∧
      (∀ i ∈ W, ∀ j, m j = m (t i) → j = t i) ∧
      (∀ v, #(W.filter (fun i => x i = v)) ≤ 1) ∧
      (∀ j, j ∉ U.image t → m j = j ∧ ∀ u, m u = j → u = j) ∧
      ∀ (w : I → Bool) v,
        (∑ i ∈ U.filter (fun i => x i = v), a i * s (t i) * sgn w (m (t i))) =
        ∑ i ∈ W.filter (fun i => x i = v), a i * s (t i) * sgn w (m (t i)) := by
  induction U using Finset.strongInductionOn with
  | _ U ih =>
    by_cases h : ∀ v, #(U.filter (fun i => x i = v)) ≤ 1
    · refine ⟨id, fun _ => 1, U, Subset.rfl, by simp, ?_, by simp, h, by simp, by simp⟩
      intro j
      exact le_trans (card_le_one_iff.mpr (fun hi hk =>
        (mem_filter.mp hi).2.trans (mem_filter.mp hk).2.symm)) (by decide)
    push Not at h
    obtain ⟨v, hv⟩ := h
    obtain ⟨p, hp, q, hq, hpq⟩ := one_lt_card.mp hv
    obtain ⟨hp, hxp⟩ := mem_filter.mp hp
    obtain ⟨hq, hxq⟩ := mem_filter.mp hq
    have hne : t p ≠ t q := fun h => hpq (ht hp hq h)
    have hsub : ({p,q} : Finset I) ⊆ U := by
      intro i hi
      simp only [mem_insert, mem_singleton] at hi
      rcases hi with rfl | rfl <;> assumption
    let G := U \ {p,q}
    have hG : G ⊆ U := sdiff_subset
    have hpG : p ∉ G := by simp [G]
    have hqG : q ∉ G := by simp [G]
    have hU : U = insert p (insert q G) := by
      calc
        _ = {p,q} ∪ G := (union_sdiff_of_subset hsub).symm
        _ = _ := by simp
    obtain ⟨m, s, W, hW, hs, hm, hw, hwx, hfree, he⟩ :=
      ih G (sdiff_ssubset hsub (by simp)) (ht.mono hG) (fun i hi => ha i (hG hi))
    have hn (i : I) (hi : i ∈ G) : t i ≠ t p ∧ t i ≠ t q := by
      exact ⟨fun h => hpG (ht (hG hi) hp h ▸ hi), fun h => hqG (ht (hG hi) hq h ▸ hi)⟩
    have htp : t p ∉ G.image t := by
      intro h
      obtain ⟨i, hi, heq⟩ := mem_image.mp h
      exact (hn i hi).1 heq
    obtain ⟨hmp, hmp'⟩ := hfree (t p) htp
    let M (j : I) := if j = t q then t p else m j
    let S (j : I) := if j = t p then a p else if j = t q then -a q else s j
    have hmG (i : I) (hi : i ∈ G) : M (t i) = m (t i) := by simp [M, (hn i hi).2]
    have hsG (i : I) (hi : i ∈ G) : S (t i) = s (t i) := by
      simp [S, (hn i hi).1, (hn i hi).2]
    refine ⟨M, S, W, hW.trans hG, ?_, ?_, ?_, hwx, ?_, ?_⟩
    · intro j
      unfold S
      split
      · exact ha p hp
      split
      · rw [abs_neg, ha q hq]
      · exact hs j
    · intro j
      by_cases hj : j = t p
      · subst j
        apply le_trans _ (card_pair hne).le
        apply card_le_card
        intro i hi
        have heq := (mem_filter.mp hi).2
        by_cases h : i = t q
        · simp [h]
        · exact mem_insert.mpr (.inl (hmp' i (by simpa [M, h] using heq)))
      · apply le_trans _ (hm j)
        apply card_le_card
        intro i hi
        obtain ⟨hi, heq⟩ := mem_filter.mp hi
        have h : i ≠ t q := fun h => hj (by simpa [M, h] using heq.symm)
        exact mem_filter.mpr ⟨hi, by simpa [M, h] using heq⟩
    · intro i hi j hij
      rw [hmG i (hW hi)] at hij
      by_cases h : j = t q
      · have heq : m (t i) = t p := by simpa [M, h] using hij.symm
        exact ((hn i (hW hi)).1 (hmp' _ heq)).elim
      · exact hw i hi j (by simpa [M, h] using hij)
    · intro j hj
      have h₁ : j ≠ t p := fun h => hj (h.symm ▸ mem_image_of_mem t hp)
      have h₂ : j ≠ t q := fun h => hj (h.symm ▸ mem_image_of_mem t hq)
      obtain ⟨heq, hu⟩ := hfree j (fun h => hj (image_subset_image hG h))
      refine ⟨by simp [M, h₂, heq], ?_⟩
      intro u hmj
      by_cases h : u = t q
      · exact (h₁ (by simpa [M, h] using hmj.symm)).elim
      · exact hu u (by simpa [M, h] using hmj)
    · intro w z
      have hsums (F : Finset I) (hF : F ⊆ G) :
          (∑ i ∈ F, if x i = z then a i * S (t i) * sgn w (M (t i)) else 0) =
          ∑ i ∈ F.filter (fun i => x i = z), a i * s (t i) * sgn w (m (t i)) := by
        rw [sum_filter]
        apply sum_congr rfl
        intro i hi
        rw [hmG i (hF hi), hsG i (hF hi)]
      have hap : a p * a p = 1 := by rw [← sq, ← sq_abs, ha p hp, one_pow]
      have haq : a q * a q = 1 := by rw [← sq, ← sq_abs, ha q hq, one_pow]
      rw [sum_filter, hU, sum_insert (by simp [hpq, hpG]), sum_insert hqG,
        hsums G Subset.rfl, he, ← hsums W hW, sum_filter]
      by_cases h : v = z
      · simp only [hxp, hxq, ite_eq_left h]
        have hcancel : a p * S (t p) * sgn w (M (t p)) + a q * S (t q) * sgn w (M (t q)) = 0 := by
          simp [S, M, hne, hne.symm, hmp, hap, haq]
        rw [← add_assoc, hcancel, zero_add]
      · simp only [hxp, hxq, ite_eq_right h, zero_add]

/-- Pair active coordinates at each vertex so the paired terms cancel
for every word. Each surviving coordinate is used by no other group. -/
theorem merge (U : Finset I) (x : I → V) (t : I → I) (a : I → ℝ)
    (ht : Set.InjOn t U) (ha : ∀ i ∈ U, |a i| = 1) :
    ∃ (m : I → I) (s : I → ℝ) (W : Finset I), W ⊆ U ∧ (∀ j, |s j| = 1) ∧
      (∀ j, #(univ.filter (fun h => m h = j)) ≤ 2) ∧
      (∀ i ∈ W, ∀ j, m j = m (t i) → j = t i) ∧
      (∀ v, #(W.filter (fun i => x i = v)) ≤ 1) ∧
      ∀ (w : I → Bool) v,
        (∑ i ∈ U.filter (fun i => x i = v), a i * s (t i) * sgn w (m (t i))) =
        ∑ i ∈ W.filter (fun i => x i = v), a i * s (t i) * sgn w (m (t i)) := by
  obtain ⟨m, s, W, hW, hs, hm, hw, hwx, _, he⟩ := merge_aux U x t a ht ha
  exact ⟨m, s, W, hW, hs, hm, hw, hwx, he⟩

#print axioms merge
end Erdos585.Bands
