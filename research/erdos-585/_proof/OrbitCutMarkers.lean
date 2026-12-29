/- Apache-2.0. Put a temporary marker on each orbit missed by the forced cuts.
   No temporary marker is ever charged in the endpoint budget. -/
import OrbitCutOptional
namespace Erdos585.Switching
open Finset Function
noncomputable section
variable {I : Type} [DecidableEq I] [Fintype I] {σ : Equiv.Perm I}
    {cut : Finset I} {L : ℕ}

def ShortHit (σ : Equiv.Perm I) (cut : Finset I) (L : ℕ) : Prop :=
  ∀ x, ∀ j : ℕ, 0 < j → j ≤ 4*L → σ^[j] x = x → ∃ k : ℕ, σ^[k] x ∈ cut

theorem markers (short : ShortHit σ cut L) :
    ∃ U : Finset I, cut ⊆ U ∧ ∃ n : ↥U → ℕ, CutRuns σ U n ∧
      ∀ i : ↥U, i.val ∉ cut → 4*L ≤ n i := by
  classical
  let F := (univ : Finset I).powerset.filter
    (fun B => cut ⊆ B ∧ ∀ x, ∃ j : ℕ, σ^[j] x ∈ B)
  have hf : F.Nonempty := by
    refine ⟨univ,mem_filter.mpr ⟨mem_powerset.mpr Subset.rfl,subset_univ _,?_⟩⟩
    intro x
    exact ⟨0,mem_univ _⟩
  obtain ⟨U,hu,hmin⟩ := exists_min_image F card hf
  obtain ⟨hs,hh⟩ := (mem_filter.mp hu).2
  obtain ⟨n,hn⟩ := cut_runs hh
  refine ⟨U,hs,n,hn,?_⟩
  intro i hi
  by_contra! he
  have hab : ∃ k : ℕ, σ^[k] i.val ∈ U.erase i.val := by
    by_cases hr : σ^[n i+1] i.val = i.val
    · obtain ⟨k,hk⟩ := short i.val (n i+1) (by omega) he hr
      exact ⟨k,mem_erase.mpr ⟨fun e => hi (e ▸ hk),hs hk⟩⟩
    · refine ⟨n i+1,mem_erase.mpr ⟨hr,?_⟩⟩
      rw [iterate_succ_apply]
      exact hn.stop i
  have hU : U.erase i.val ∈ F := by
    refine mem_filter.mpr ⟨mem_powerset.mpr (subset_univ _),?_,?_⟩
    · intro x hx
      exact mem_erase.mpr ⟨fun e => hi (e ▸ hx),hs hx⟩
    · intro x
      obtain ⟨j,hj⟩ := hh x
      by_cases hj' : σ^[j] x = i.val
      · obtain ⟨k,hk⟩ := hab
        exact ⟨k+j,by rw [iterate_add_apply,hj']; exact hk⟩
      · exact ⟨j,mem_erase.mpr ⟨hj',hj⟩⟩
  exact (card_erase_lt_of_mem i.property).not_ge (hmin _ hU)

omit [Fintype I] in
theorem cross_marker {D U : Finset I} {n : ↥U → ℕ} (h : CutRuns σ U n)
    (hl : ∀ i : ↥U, i.val ∉ cut → 4*L ≤ n i)
    (hh : ∀ (i : ↥U) (s : ℕ), s+2*L ≤ n i →
      ∃ t, s ≤ t ∧ t < s+2*L ∧ slot σ i t ∈ D) (x : I) :
    ∃ j < 4*L, σ^[j] x ∈ cut ∪ D := by
  obtain ⟨i,s,hs,rfl⟩ := h.cover x
  by_cases ha : s+2*L ≤ n i
  · obtain ⟨t,ht,hu,hD⟩ := hh i s ha
    refine ⟨t-s,by omega,mem_union_right _ ?_⟩
    rw [slot_shift,Nat.add_sub_of_le ht]
    exact hD
  let y : ↥U := ⟨slot σ i (n i),h.stop i⟩
  by_cases hy : y.val ∈ cut
  · refine ⟨n i-s,by omega,mem_union_left _ ?_⟩
    rw [slot_shift,Nat.add_sub_of_le hs]
    exact hy
  have hb := hl y hy
  obtain ⟨t,_,ht,hD⟩ := hh y 0 (by omega)
  refine ⟨(t+1)+(n i-s),by omega,mem_union_right _ ?_⟩
  rw [iterate_add_apply,slot_shift,Nat.add_sub_of_le hs,iterate_succ_apply]
  exact hD

#print axioms markers
#print axioms cross_marker
end
end Erdos585.Switching
