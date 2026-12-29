/- Apache-2.0. Pair first within right blocks, then within each right vertex. -/
import PairAtoms

namespace Erdos585.Bands
open Rademacher Finset
variable {I V B : Type*} [DecidableEq I] [DecidableEq V] [DecidableEq B]

omit [DecidableEq I] in
private lemma singleton_sign (F : Finset I) (a : I → ℝ) (t : I → I) (y : I → V)
    (ha : ∀ i ∈ F, |a i| = 1)
    (hs : ∀ v, #(F.filter (fun i => y i = v)) ≤ 1)
    (w : I → Bool) (v : V) : |∑ i ∈ F.filter (fun i => y i = v), a i * sgn w (t i)| ≤ 1 := by
  by_cases hn : (F.filter (fun i => y i = v)).Nonempty
  · obtain ⟨i,hi⟩ := hn
    rw [sum_eq_single_of_mem i hi]
    · rw [abs_mul,ha i (mem_filter.mp hi).1]
      cases he : w (t i) <;> simp [sgn,he]
    · intro j hj hjne
      exact (hjne (card_le_one_iff.mp (hs v) hj hi)).elim
  · simp [not_nonempty_iff_eq_empty.mp hn]

private lemma seed_aux (F : Finset I) (y : I → V) (b : I → B) :
    ∃ (a : I → ℝ) (t : I → I), (∀ i∈F, |a i|=1) ∧ (∀ i, i∉F → a i=0) ∧
      (∀ i∈F, t i∈F) ∧ (∀ j, #(F.filter fun i=>t i=j)≤2) ∧
      (∀ (w:I→Bool) (c:V×B), |∑ i∈F.filter (fun i=>(y i,b i)=c), a i * sgn w (t i)|≤1) ∧
      (∀ (w:I→Bool) v, |∑ i∈F.filter (fun i=>y i=v), a i * sgn w (t i)|≤1) := by
  induction F using Finset.strongInductionOn with
  | _ F ih =>
    let block (i : I) := (y i,b i)
    by_cases h : ∀ v, #(F.filter (fun i => y i = v)) ≤ 1
    · let a (i : I) : ℝ := if i ∈ F then 1 else 0
      have ha : ∀ i∈F, |a i|=1 := fun i hi => by simp [a,hi]
      refine ⟨a,id,ha,fun i hi => by simp [a,hi],fun _ hi => hi,?_,?_,
        singleton_sign F a id y ha h⟩
      · intro j
        apply le_trans _ (show 1 ≤ 2 by decide)
        exact card_le_one_iff.mpr fun hi hk => (mem_filter.mp hi).2.trans (mem_filter.mp hk).2.symm
      · apply singleton_sign F a id block ha
        intro c
        apply le_trans _ (h c.1)
        exact card_le_card (fun i hi => mem_filter.mpr ⟨(mem_filter.mp hi).1,
          congrArg Prod.fst (mem_filter.mp hi).2⟩)
    have hchoice : ∃ p ∈ F, ∃ q ∈ F, p ≠ q ∧ y p = y q ∧
        (block p = block q ∨ ∀ c, #(F.filter (fun i => block i = c)) ≤ 1) := by
      by_cases hb : ∀ c, #(F.filter (fun i => block i = c)) ≤ 1
      · push Not at h
        obtain ⟨v,hv⟩ := h
        obtain ⟨p,hp,q,hq,hne⟩ := one_lt_card.mp hv
        obtain ⟨hp,hyp⟩ := mem_filter.mp hp
        obtain ⟨hq,hyq⟩ := mem_filter.mp hq
        exact ⟨p,hp,q,hq,hne,hyp.trans hyq.symm,.inr hb⟩
      · push Not at hb
        obtain ⟨c,hc⟩ := hb
        obtain ⟨p,hp,q,hq,hne⟩ := one_lt_card.mp hc
        obtain ⟨hp,hbp⟩ := mem_filter.mp hp
        obtain ⟨hq,hbq⟩ := mem_filter.mp hq
        have ht := hbp.trans hbq.symm
        exact ⟨p,hp,q,hq,hne,congrArg Prod.fst ht,.inl ht⟩
    obtain ⟨p,hp,q,hq,hne,hy,hb⟩ := hchoice
    have hs : ({p,q} : Finset I) ⊆ F := by
      intro i hi
      simp only [mem_insert,mem_singleton] at hi
      rcases hi with rfl | rfl <;> assumption
    let G := F \ {p,q}
    have hpg : p ∉ G := by simp [G]
    have hqg : q ∉ G := by simp [G]
    have hF : F = insert p (insert q G) := by
      calc
        F = {p,q} ∪ G := (union_sdiff_of_subset hs).symm
        _ = _ := by simp
    obtain ⟨a,t,ha,hzero,ht,hcard,hblock,hy'⟩ := ih G (sdiff_ssubset hs (by simp))
    let u (i : I) := if i ∈ G then t i else p
    let s (i : I) := if i = p then (1 : ℝ) else if i = q then -1 else a i
    have seq (i : I) (hi : i ∈ G) : s i = a i := by
      have hi' : i ≠ p ∧ i ≠ q := by simpa using (mem_sdiff.mp hi).2
      simp [s,hi'.1,hi'.2]
    have hsg : ∀ i∈F, |s i|=1 := by
      intro i hi
      rw [hF] at hi
      rcases mem_insert.mp hi with rfl | hi
      · simp [s]
      rcases mem_insert.mp hi with rfl | hi
      · simp [s,hne.symm]
      rw [seq i hi,ha i hi]
    have hcancel (P : I → Prop) [DecidablePred P] (hpeq : P p ↔ P q) (w : I → Bool) :
        (∑ i ∈ F.filter P, s i * sgn w (u i)) = ∑ i ∈ G.filter P, a i * sgn w (t i) := by
      have he : (∑ i ∈ G, if P i then s i * sgn w (u i) else 0) =
          ∑ i ∈ G.filter P, a i * sgn w (t i) := by
        rw [sum_filter]
        apply sum_congr rfl
        intro i hi
        simp [seq i hi,u,hi]
      rw [sum_filter,hF,sum_insert (by simp [hne,hpg]),sum_insert hqg,he]
      by_cases hq' : P q <;> simp [hpeq,hq',s,u,hpg,hqg,hne.symm]
    refine ⟨s,u,hsg,?_,?_,?_,?_,?_⟩
    · intro i hi
      have hip : i ≠ p := fun he => hi (he.symm ▸ hp)
      have hiq : i ≠ q := fun he => hi (he.symm ▸ hq)
      simp [s,hip,hiq,hzero i (fun hg => hi (mem_sdiff.mp hg).1)]
    · intro i _
      by_cases hi : i ∈ G
      · rw [show u i = t i by simp [u,hi]]
        exact (mem_sdiff.mp (ht i hi)).1
      · simpa [u,hi] using hp
    · intro j
      by_cases hj : j = p
      · subst j
        apply le_trans _ (card_pair hne).le
        apply card_le_card
        intro i hi
        obtain ⟨hi,he⟩ := mem_filter.mp hi
        by_contra hneq
        have hg : i ∈ G := mem_sdiff.mpr ⟨hi,hneq⟩
        have hei : t i = p := by simpa [u,hg] using he
        exact hpg (hei ▸ ht i hg)
      · apply le_trans _ (hcard j)
        apply card_le_card
        intro i hi
        have he := (mem_filter.mp hi).2
        by_cases hg : i ∈ G
        · exact mem_filter.mpr ⟨hg,by simpa [u,hg] using he⟩
        · exact (hj (by simpa [u,hg] using he.symm)).elim
    · rcases hb with hh | hh
      · intro w c
        change |∑ i ∈ F.filter (fun i => block i = c), s i * sgn w (u i)| ≤ 1
        rw [hcancel _ (by rw [hh])]
        exact hblock w c
      · exact singleton_sign F s u block hsg hh
    · intro w v
      rw [hcancel _ (by rw [hy])]
      exact hy' w v

theorem seed [Fintype I] (F : Finset I) (y : I → V) (b : I → B) :
    ∃ (a : I → ℝ) (t : I → I), (∀ i∈F, |a i|=1) ∧ (∀ i, i∉F → a i=0) ∧
      (∀ j, #(univ.filter fun i=>t i=j)≤2) ∧
      (∀ (w:I→Bool) (c:V×B), |∑ i∈F.filter (fun i=>(y i,b i)=c), a i * sgn w (t i)|≤1) ∧
      (∀ (w:I→Bool) v, |∑ i∈F.filter (fun i=>y i=v), a i * sgn w (t i)|≤1) := by
  obtain ⟨a,t,ha,hzero,ht,hcard,hb,hy⟩ := seed_aux F y b
  let u (i : I) := if i ∈ F then t i else i
  have heq (w : I → Bool) (P : I → Prop) [DecidablePred P] :
      (∑ i ∈ F.filter P, a i * sgn w (u i)) = ∑ i ∈ F.filter P, a i * sgn w (t i) :=
    sum_congr rfl fun i hi => by simp [u,(mem_filter.mp hi).1]
  refine ⟨a,u,ha,hzero,?_,fun w c => ?_,fun w v => ?_⟩
  · intro j
    by_cases hj : j ∈ F
    · apply le_trans _ (hcard j)
      apply card_le_card
      intro i hi
      have hu := (mem_filter.mp hi).2
      by_cases hi' : i ∈ F
      · exact mem_filter.mpr ⟨hi',by simpa [u,hi'] using hu⟩
      · exact (hi' (by simpa [u,hi'] using (hu.symm ▸ hj : u i ∈ F))).elim
    · apply le_trans _ (show #({j} : Finset I) ≤ 2 by simp)
      apply card_le_card
      intro i hi
      have hu := (mem_filter.mp hi).2
      by_cases hi' : i ∈ F
      · exact (hj (by rw [← hu]; simpa [u,hi'] using ht i hi')).elim
      · exact mem_singleton.mpr (by simpa [u,hi'] using hu)
  · rw [heq]; exact hb w c
  · rw [heq]; exact hy w v

#print axioms seed
end Erdos585.Bands
