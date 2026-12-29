/- Apache-2.0. Pair indices inside each block before drawing independent signs. -/
import Rademacher

namespace Erdos585.Rademacher
open Finset
variable {I B : Type*} [DecidableEq I] [DecidableEq B]

private theorem pair_atoms_aux (F : Finset I) (block : I → B) :
    ∃ (base : I → ℝ) (t : I → I), (∀ i ∈ F, |base i| = 1) ∧
      (∀ i, i ∉ F → base i = 0) ∧ (∀ i ∈ F, t i ∈ F) ∧
      (∀ j, #(F.filter (fun i => t i = j)) ≤ 2) ∧
      ∀ w : I → Bool, ∀ b, |∑ i ∈ F.filter (fun i => block i = b), base i * sgn w (t i)| ≤ 1 := by
  induction F using Finset.strongInductionOn with
  | _ F ih =>
    by_cases h : ∀ b, #(F.filter (fun i => block i = b)) ≤ 1
    · refine ⟨fun i => if i ∈ F then 1 else 0, id, ?_, ?_, fun _ hi => hi, ?_, ?_⟩
      · intro i hi
        simp [hi]
      · intro i hi
        simp [hi]
      · intro j
        apply le_trans _ (show 1 ≤ 2 by decide)
        exact card_le_one_iff.mpr fun hi hk => (mem_filter.mp hi).2.trans (mem_filter.mp hk).2.symm
      · intro w b
        by_cases hn : (F.filter (fun i => block i = b)).Nonempty
        · obtain ⟨i,hi⟩ := hn
          rw [sum_eq_single_of_mem i hi]
          · cases he : w i <;> simp [sgn,he,(mem_filter.mp hi).1]
          · intro j hj hjne
            exact (hjne (card_le_one_iff.mp (h b) hj hi)).elim
        · simp [not_nonempty_iff_eq_empty.mp hn]
    push Not at h
    obtain ⟨b,hb⟩ := h
    obtain ⟨a,ha,c,hc,hac⟩ := one_lt_card.mp hb
    obtain ⟨ha,hba⟩ := mem_filter.mp ha
    obtain ⟨hc,hbc⟩ := mem_filter.mp hc
    have hs : ({a,c} : Finset I) ⊆ F := by
      intro i hi
      simp only [mem_insert,mem_singleton] at hi
      rcases hi with rfl | rfl <;> assumption
    let G := F \ {a,c}
    have hag : a ∉ G := by simp [G]
    have hcg : c ∉ G := by simp [G]
    have hF : F = insert a (insert c G) := by
      calc
        F = {a,c} ∪ G := (union_sdiff_of_subset hs).symm
        _ = _ := by simp
    obtain ⟨base,t,hbase,hzero,ht,hcard,hsum⟩ := ih G (sdiff_ssubset hs (by simp))
    let u (i : I) := if i ∈ G then t i else a
    let s (i : I) := if i = a then (1 : ℝ) else if i = c then -1 else base i
    have seq (i : I) (hi : i ∈ G) : s i = base i := by
      have hi' : i ≠ a ∧ i ≠ c := by simpa using (mem_sdiff.mp hi).2
      simp [s,hi'.1,hi'.2]
    refine ⟨s,u,?_,?_,?_,?_,?_⟩
    · intro i hi
      rw [hF] at hi
      rcases mem_insert.mp hi with rfl | hi
      · simp [s]
      rcases mem_insert.mp hi with rfl | hi
      · simp [s,hac.symm]
      rw [seq i hi,hbase i hi]
    · intro i hi
      have hia : i ≠ a := fun he => hi (he.symm ▸ ha)
      have hic : i ≠ c := fun he => hi (he.symm ▸ hc)
      simp [s,hia,hic,hzero i (fun hg => hi (mem_sdiff.mp hg).1)]
    · intro i _
      by_cases hi : i ∈ G
      · rw [show u i = t i by simp [u,hi]]
        exact (mem_sdiff.mp (ht i hi)).1
      · simpa [u,hi] using ha
    · intro j
      by_cases hj : j = a
      · subst j
        apply le_trans _ (card_pair hac).le
        apply card_le_card
        intro i hi
        obtain ⟨hi,he⟩ := mem_filter.mp hi
        by_contra hne
        have hg : i ∈ G := mem_sdiff.mpr ⟨hi,hne⟩
        have hei : t i = a := by simpa [u,hg] using he
        exact hag (hei ▸ ht i hg)
      · apply le_trans _ (hcard j)
        apply card_le_card
        intro i hi
        have he := (mem_filter.mp hi).2
        by_cases hg : i ∈ G
        · exact mem_filter.mpr ⟨hg,by simpa [u,hg] using he⟩
        · exact (hj (by simpa [u,hg] using he.symm)).elim
    · intro w v
      have he : (∑ i ∈ G, if block i = v then s i * sgn w (u i) else 0) =
          ∑ i ∈ G.filter (fun i => block i = v), base i * sgn w (t i) := by
        rw [sum_filter]
        apply sum_congr rfl
        intro i hi
        simp [seq i hi,u,hi]
      rw [sum_filter,hF,sum_insert (by simp [hac,hag]),sum_insert hcg,he]
      by_cases hv : b = v <;>
        simpa [hba,hbc,hv,s,u,hag,hcg,hac.symm] using hsum w v

/-- The same Boolean coordinate can occur twice, with opposite signs in the
    same block. At most one index per block contributes to its signed sum. -/
theorem pair_atoms (F : Finset I) (block : I → B) :
    ∃ (base : I → ℝ) (t : I → I), (∀ i ∈ F, |base i| = 1) ∧
      (∀ i, i ∉ F → base i = 0) ∧ (∀ j, #(F.filter (fun i => t i = j)) ≤ 2) ∧
      ∀ w : I → Bool, ∀ b, |∑ i ∈ F.filter (fun i => block i = b), base i * sgn w (t i)| ≤ 1 := by
  obtain ⟨base,t,hbase,hzero,_,hcard,hsum⟩ := pair_atoms_aux F block
  exact ⟨base,t,hbase,hzero,hcard,hsum⟩

#print axioms pair_atoms
end Erdos585.Rademacher
