/- Apache-2.0. Remove selected edges from the permutation of matched pairs.
   Index each segment by the cut source immediately preceding its start. -/
import ExpCutPaths
namespace Erdos585.Switching
open Finset Function
noncomputable section

variable {I : Type} [DecidableEq I]

def slot (σ : Equiv.Perm I) (i : I) (k : ℕ) := σ^[k] (σ i)

omit [DecidableEq I] in
@[simp] theorem slot_start (σ : Equiv.Perm I) (i : I) : slot σ i 0 = σ i := rfl

omit [DecidableEq I] in
theorem slot_next (σ : Equiv.Perm I) (i : I) (k : ℕ) :
    slot σ i (k+1) = σ (slot σ i k) := iterate_succ_apply' σ k (σ i)

omit [DecidableEq I] in
theorem slot_shift (σ : Equiv.Perm I) (i : I) (k j : ℕ) :
    σ^[j] (slot σ i k) = slot σ i (k+j) := by
  unfold slot
  rw [Nat.add_comm k j,iterate_add_apply]

/-- There are n i uncut links and n i + 1 matched pairs in segment i. -/
structure CutRuns (σ : Equiv.Perm I) (cut : Finset I) (n : ↥cut → ℕ) : Prop where
  stop : ∀ i : ↥cut, slot σ i (n i) ∈ cut
  early : ∀ i k, k < n i → slot σ i k ∉ cut
  unique : ∀ i j k t, k ≤ n i → t ≤ n j → slot σ i k = slot σ j t → i = j ∧ k = t
  cover : ∀ x, ∃ i k, k ≤ n i ∧ slot σ i k = x

variable {σ : Equiv.Perm I} {cut : Finset I} {n : ↥cut → ℕ}

omit [DecidableEq I] in
private lemma slot_unique (he : ∀ i k, k < n i → slot σ i k ∉ cut)
    (i j : ↥cut) (k t : ℕ) (hk : k ≤ n i) (ht : t ≤ n j)
    (hs : slot σ i k = slot σ j t) : i = j ∧ k = t := by
  induction k generalizing t with
  | zero =>
    cases t with
    | zero => exact ⟨Subtype.ext (σ.injective hs),rfl⟩
    | succ t =>
      rw [slot_next,slot_start] at hs
      exact (he j t ht ((σ.injective hs) ▸ i.property)).elim
  | succ k ih =>
    cases t with
    | zero =>
      rw [slot_next,slot_start] at hs
      exact (he i k hk ((σ.injective hs).symm ▸ j.property)).elim
    | succ t =>
      rw [slot_next,slot_next] at hs
      obtain ⟨h,e⟩ := ih t (by omega) (by omega) (σ.injective hs)
      exact ⟨h,congrArg Nat.succ e⟩

variable [Fintype I]

private lemma slot_cover (he : ∀ i : ↥cut, slot σ i (n i) ∈ cut)
    (hit : ∀ x, ∃ j : ℕ, σ^[j] x ∈ cut) (x : I) :
    ∃ i k, k ≤ n i ∧ slot σ i k = x := by
  classical
  let P (v : I) := ∃ i k, k ≤ n i ∧ slot σ i k = v
  have start (v : I) (hv : v ∈ cut) : P (σ v) :=
    ⟨⟨v,hv⟩,0,Nat.zero_le _,rfl⟩
  have step (v : I) (hv : P v) : P (σ v) := by
    obtain ⟨i,k,hk,rfl⟩ := hv
    rcases hk.eq_or_lt with h|h
    · subst k
      exact start _ (he i)
    · exact ⟨i,k+1,h,slot_next _ _ _⟩
  let A := univ.filter P
  have eq : A.image σ = A := by
    apply eq_of_subset_of_card_le
    · intro v hv
      obtain ⟨u,hu,rfl⟩ := mem_image.mp hv
      exact mem_filter.mpr ⟨mem_univ _,step u (mem_filter.mp hu).2⟩
    · rw [card_image_of_injective _ σ.injective]
  have back (v : I) (hv : P (σ v)) : P v := by
    have hv' : σ v ∈ A := mem_filter.mpr ⟨mem_univ _,hv⟩
    rw [← eq] at hv'
    obtain ⟨u,hu,h⟩ := mem_image.mp hv'
    exact (σ.injective h) ▸ (mem_filter.mp hu).2
  obtain ⟨j,hj⟩ := hit x
  have walk (m : ℕ) : P (σ^[m] x) → P x := by
    induction m with
    | zero => exact id
    | succ m ih =>
      rw [iterate_succ_apply']
      exact fun h => ih (back _ h)
  exact walk j (back _ (start _ hj))

theorem cut_runs (hit : ∀ x, ∃ j : ℕ, σ^[j] x ∈ cut) :
    ∃ n : ↥cut → ℕ, CutRuns σ cut n := by
  let n (i : ↥cut) := Nat.find (hit (σ i))
  have stop (i : ↥cut) : slot σ i (n i) ∈ cut := Nat.find_spec (hit (σ i))
  have early (i : ↥cut) (k : ℕ) (hk : k < n i) : slot σ i k ∉ cut :=
    Nat.find_min (hit (σ i)) hk
  exact ⟨n,stop,early,slot_unique early,slot_cover stop hit⟩

#print axioms cut_runs
end
end Erdos585.Switching
