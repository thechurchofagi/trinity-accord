/- Apache-2.0. Integral directed cut routing with unit capacities. -/
import WeightFlow
namespace Erdos585.Common.UnitFlow
open Energy Finset
variable {V I : Type*} [DecidableEq V]

def mark (A : Finset V) (v : V) : ℤ := if v ∈ A then 1 else 0
def diff (u v : V) (A : Finset V) := mark A u - mark A v
def cap (u v : V) (A : Finset V) : ℤ := if u ∈ A ∧ v ∉ A then 1 else 0

private lemma diff_add (u v : V) (A B : Finset V) :
    diff u v (A ∪ B) + diff u v (A ∩ B) = diff u v A + diff u v B := by
  have hb (w : V) : mark (A ∪ B) w + mark (A ∩ B) w = mark A w + mark B w := by
    by_cases ha : w ∈ A <;> by_cases hh : w ∈ B <;> simp [mark,ha,hh]
  unfold diff
  linarith only [hb u,hb v]

private lemma cap_submod (u v : V) (A B : Finset V) :
    cap u v (A ∪ B) + cap u v (A ∩ B) ≤ cap u v A + cap u v B := by
  by_cases ha : u ∈ A <;> by_cases hb : u ∈ B <;>
    by_cases hc : v ∈ A <;> by_cases hd : v ∈ B <;>
    norm_num [cap,ha,hb,hc,hd]

private lemma choose_edge (u v : V) (p : Finset V → ℤ)
    (hs : ∀ A B, p A + p B ≤ p (A ∪ B) + p (A ∩ B))
    (hp : ∀ A, p A ≤ cap u v A) :
    (∀ A, p A ≤ 0) ∨ (∀ A, p A ≤ diff u v A) := by
  by_cases hh : ∀ A, p A ≤ 0
  · exact .inl hh
  push Not at hh
  obtain ⟨A,ha⟩ := hh
  have hv : u ∈ A ∧ v ∉ A := by
    by_contra hh
    exact ha.not_ge (by simpa [cap,hh] using hp A)
  right
  intro B
  by_cases hu : u ∈ B
  · by_cases hw : v ∈ B <;> simpa [cap,diff,mark,hu,hw] using hp B
  by_cases hw : v ∈ B
  · have h₁ : p (A ∪ B) ≤ 0 := by simpa [cap,hw] using hp (A ∪ B)
    have h₂ : p (A ∩ B) ≤ 0 := by simpa [cap,hu] using hp (A ∩ B)
    simp only [diff,mark,ite_eq_left hw,ite_eq_right hu]
    have h := hs A B
    omega
  · simpa [cap,diff,mark,hu,hw] using hp B

variable [Fintype V]
theorem integral (F : Finset I) (x y : I → V) (d : Finset V → ℤ)
    (h₀ : d ∅ = 0) (h₁ : d univ = 0)
    (hm : ∀ A B, d (A ∪ B) + d (A ∩ B) = d A + d B)
    (hd : ∀ A, d A ≤ ∑ i ∈ F, cap (x i) (y i) A) :
    ∃ R ⊆ F, ∀ A, (∑ i ∈ R, diff (x i) (y i) A) = d A := by
  classical
  induction F using Finset.induction_on generalizing d with
  | empty =>
    refine ⟨∅,Subset.rfl,?_⟩
    intro A
    have he := hm A (univ \ A)
    rw [union_sdiff_of_subset (subset_univ _),inter_sdiff_self,h₀,h₁] at he
    simp only [sum_empty] at hd ⊢
    linarith only [he,hd A,hd (univ \ A)]
  | @insert i F hi ih =>
    let p := fun A => d A - ∑ j ∈ F, cap (x j) (y j) A
    have hs (A B : Finset V) : p A + p B ≤ p (A ∪ B) + p (A ∩ B) := by
      have hh := sum_le_sum (s:=F) (fun j _ => cap_submod (x j) (y j) A B)
      rw [sum_add_distrib,sum_add_distrib] at hh
      unfold p
      linarith only [hm A B,hh]
    have hp (A : Finset V) : p A ≤ cap (x i) (y i) A := by
      have h := hd A
      rw [sum_insert hi] at h
      exact sub_le_iff_le_add.mpr h
    rcases choose_edge (x i) (y i) p hs hp with h|h
    · obtain ⟨R,hr,he⟩ := ih d h₀ h₁ hm (fun A => sub_nonpos.mp (h A))
      exact ⟨R,hr.trans (subset_insert _ _),he⟩
    · let d' := fun A => d A - diff (x i) (y i) A
      have hm' (A B : Finset V) : d' (A ∪ B) + d' (A ∩ B) = d' A + d' B := by
        unfold d'
        linarith only [hm A B,diff_add (x i) (y i) A B]
      have hd' (A : Finset V) : d' A ≤ ∑ j ∈ F, cap (x j) (y j) A := by
        have h' := h A
        unfold p at h'
        unfold d'; linarith only [h']
      obtain ⟨R,hr,he⟩ := ih d' (by simp [d',diff,mark,h₀]) (by simp [d',diff,mark,h₁]) hm' hd'
      refine ⟨insert i R,insert_subset_insert i hr,?_⟩
      intro A
      rw [sum_insert (fun h => hi (hr h)),he]
      unfold d'; ring

#print axioms integral
end Erdos585.Common.UnitFlow
