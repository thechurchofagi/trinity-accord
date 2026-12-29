/- Apache-2.0. Extract a family of perfect matchings with small one-label
   marginals. No sunflower lemma is used. -/
import DenseBands
open Finset
namespace Erdos585.Dense.Petal
variable {V : Type*} [DecidableEq V] {X Y : Finset V} {N : V → Finset V}
  {h D j k l : ℕ}
noncomputable section

def mats (Y : Finset V) (N : V → Finset V) (j : ℕ) := by
  classical
  exact (Y.powersetCard j).filter fun M : Finset V => (↑M : Set V).PairwiseDisjoint N

omit [DecidableEq V] in
lemma mat_iff {M : Finset V} :
    M ∈ mats Y N j ↔ M ⊆ Y ∧ #M = j ∧ (↑M : Set V).PairwiseDisjoint N := by
  classical
  simp only [mats,mem_filter,mem_powersetCard,and_assoc]

lemma support {M : Finset V} (hN : ∀ y ∈ Y, N y ⊆ X ∧ #(N y) = h)
    (hM : M ∈ mats Y N j) :
    M.biUnion N ⊆ X ∧ #(M.biUnion N) = j*h := by
  obtain ⟨hs,he,hp⟩ := mat_iff.mp hM
  exact ⟨biUnion_subset.mpr fun y hy => (hN y (hs hy)).1, by
    rw [card_biUnion hp,sum_const_nat (m:=h) (fun y hy => (hN y (hs hy)).2),he]⟩

lemma disj_erase {M : Finset V} (hp : (↑M : Set V).PairwiseDisjoint N) {y : V} (hy : y ∈ M) :
    Disjoint (N y) ((M.erase y).biUnion N) := by
  · apply disjoint_left.mpr
    intro x hx h
    obtain ⟨z,hz,hxz⟩ := mem_biUnion.mp h
    exact disjoint_left.mp (hp hy (mem_of_mem_erase hz) (mem_erase.mp hz).1.symm) hx hxz


lemma extensions (hN : ∀ y ∈ Y, N y ⊆ X ∧ #(N y) = h)
    (hh : 0 < h) (hD : ∀ x ∈ X, load Y N x ≤ D)
    (hj : 2 * (j*h) * D < #Y) :
    #(mats Y N j) * #Y ≤ 2 * (#(mats Y N (j+1)) * (j+1)) := by
  classical
  let free (M : Finset V) := Y.filter fun y => Disjoint (N y) (M.biUnion N)
  have many (M) (hM : M ∈ mats Y N j) : #Y ≤ 2 * #(free M) := by
    obtain ⟨hs,he⟩ := support hN hM
    let hit := (M.biUnion N).biUnion fun x => Y.filter fun y => x ∈ N y
    have hhit : #hit ≤ j*h*D := by
      rw [← he]
      exact card_biUnion_le_card_mul _ _ D fun x hx => hD x (hs hx)
    have hsub : Y ⊆ free M ∪ hit := by
      intro y hy
      by_cases ha : Disjoint (N y) (M.biUnion N)
      · exact mem_union_left _ (mem_filter.mpr ⟨hy,ha⟩)
      obtain ⟨x,hx,hm⟩ := not_disjoint_iff.mp ha
      exact mem_union_right _ (mem_biUnion.mpr ⟨x,hm,mem_filter.mpr ⟨hy,hx⟩⟩)
    have := (card_le_card hsub).trans (card_union_le _ _)
    rw [mul_assoc 2] at hj
    omega
  let A := (mats Y N j).sigma free
  let B := (mats Y N (j+1)).sigma id
  have add {M : Finset V} {y : V} (ha : Sigma.mk M y ∈ A) :
      insert y M ∈ mats Y N (j+1) ∧ y ∉ M := by
    obtain ⟨hm,hy⟩ := mem_sigma.mp ha
    obtain ⟨hy,hdis⟩ := mem_filter.mp hy
    obtain ⟨hs,he,hp⟩ := mat_iff.mp hm
    have hny : y ∉ M := by
      intro h
      obtain ⟨x,hx⟩ := card_pos.mp (hh.trans_eq (hN y hy).2.symm)
      exact disjoint_left.mp hdis hx (mem_biUnion.mpr ⟨y,h,hx⟩)
    refine ⟨mat_iff.mpr ⟨insert_subset hy hs,by rw [card_insert_of_notMem hny,he],?_⟩,hny⟩
    intro u hu v hv hne
    change u ∈ insert y M at hu
    change v ∈ insert y M at hv
    rcases mem_insert.mp hu with rfl|hu' <;> rcases mem_insert.mp hv with rfl|hv'
    · exact (hne rfl).elim
    · exact hdis.mono_right (subset_biUnion_of_mem N hv')
    · exact (hdis.mono_right (subset_biUnion_of_mem N hu')).symm
    · exact hp hu' hv' hne
  have hAB : #A ≤ #B := by
    apply card_le_card_of_injOn (fun z => Sigma.mk (insert z.2 z.1) z.2)
    · rintro ⟨M,y⟩ ha
      exact mem_sigma.mpr ⟨(add ha).1,mem_insert_self ..⟩
    · rintro ⟨M,y⟩ ha ⟨W,z⟩ hb he
      have e : y = z := congrArg (fun p : Σ _ : Finset V, V => p.2) he
      subst z
      have e' : insert y M = insert y W := congrArg Sigma.fst he
      have ee := congrArg (fun R : Finset V => R.erase y) e'
      simp only [erase_insert (add ha).2,erase_insert (add hb).2] at ee
      rw [ee]
  have hB : #B = #(mats Y N (j+1)) * (j+1) := by
    unfold B
    rw [card_sigma]
    exact sum_const_nat fun M hm => (mat_iff.mp hm).2.1
  rw [← hB]
  apply le_trans _ (Nat.mul_le_mul_left 2 hAB)
  unfold A
  rw [card_sigma,mul_sum,← smul_eq_mul,← sum_const]
  exact sum_le_sum many

end
end Erdos585.Dense.Petal
