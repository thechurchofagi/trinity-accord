/- Apache-2.0. A positive mass of simple cycles avoiding all exposed states. -/
import WordLoss
namespace Erdos585.Switching
open Matrix Finset
noncomputable section
variable {I : Type} [Fintype I] [DecidableEq I] {A : Matrix I I ℝ}

variable {t : ℕ} {b : ℝ}

private lemma union_two {α : Type} [DecidableEq α] {f : α → ℝ}
    (hf : ∀ i, 0 ≤ f i) {S T : Finset α} {a b : ℝ}
    (h : ∑ i ∈ S, f i ≤ a) (k : ∑ i ∈ T, f i ≤ b) :
    ∑ i ∈ S ∪ T, f i ≤ a+b := by
  have hu := sum_union_inter (s₁:=S) (s₂:=T) (f:=f)
  have hi : 0 ≤ ∑ i ∈ S ∩ T, f i := sum_nonneg fun i _ => hf i
  linarith

theorem good_mass (hm : Mixed A t) (ha : ∀ i j, 0 ≤ A i j)
    (hr : ∀ i, ∑ j, A i j = 1) (hc : ∀ n : ℕ, ∀ j, ∑ i, (A^n) i j ≤ 2)
    (hd : ∀ i n, 0 < n → (A^n) i i ≤ b) (hb : 0 ≤ b)
    (he : (5*(t:ℝ))^2*b ≤ 1/10000) (x : I) (S : Finset I)
    (ho : ∑ i ∈ insert x S, mass A (wide t) x i ≤ 1/1000)
    (hi : ∑ i ∈ insert x S, mass A (wide t) i x ≤ 1/1000) :
    rate I t / 8 ≤ ∑ l ∈ goodWords x S t, pathWt A x l x := by
  obtain ⟨h₁,h₂⟩ := small_hits hm ha hr x _ ho hi
  obtain ⟨h₃,h₄,h₅⟩ := small_repeats hm ha hr hc hd hb he x
  have pos := fun l => pathWt_nonneg ha x l x
  have h₀ : (∑ l ∈ goodWords x S t, pathWt A x l x) ≤
      ∑ l ∈ goodWords x S t, pathWt A x l x := le_rfl
  have h := union_two pos (union_two pos (union_two pos (union_two pos
    (union_two pos h₀ h₁) h₂) h₃) h₄) h₅
  have h' := (sum_le_sum_of_subset_of_nonneg (word_cover x S t) (fun l _ _ => pos l)).trans h
  rw [bag_mass] at h'
  have h'' := (hm.lower ha hr x x).trans h'
  have h₆ : 0 ≤ rate I t := by unfold rate; positivity
  linarith only [h'',h₆]

#print axioms good_mass
end
end Erdos585.Switching
