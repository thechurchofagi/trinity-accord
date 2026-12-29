/- Apache-2.0. Uniformly pick a leaf and condition a walk to end at c.
   Only the lower bound in mixing is needed for congestion. -/
import MeetVisits
namespace Erdos585.Coupling
open Finset Switching
noncomputable section
variable {E I F : Type} [Fintype E] [DecidableEq E]
    {P : Matrix E E ℝ} {k : ℕ}
variable [Fintype F] [Nonempty F] [Nonempty E]

def legs (F E : Type) [Fintype F] [Fintype E] [DecidableEq E] (k : ℕ) :=
  (univ : Finset F) ×ˢ listsOf E k

def law (P : Matrix E E ℝ) (k : ℕ) (f : F → E) (c : E) (z : F × List E) : ℝ :=
  pathWt P (f z.1) z.2 c / (P^(k+1)) (f z.1) c / Fintype.card F

def seen (f : F → E) (c : E) (z : F × List E) := visits (f z.1) c z.2

lemma Spread.strict (h : Spread P k) (x y : E) : 0 < (P^(k+1)) x y :=
  lt_of_lt_of_le (by positivity) (h.lower x y)

lemma Spread.nn (h : Spread P k) (f : F → E) (c : E) (z : F × List E) :
    0 ≤ law P k f c z :=
  div_nonneg (div_nonneg (pathWt_nonneg h.pos _ _ _) (h.strict _ _).le) (by positivity)

theorem Spread.norm (h : Spread P k) (f : F → E) (c : E) :
    ∑ z ∈ legs F E k, law P k f c z = 1 := by
  unfold legs law
  rw [sum_product]
  simp only [← sum_div,sum_listsOf,div_self (h.strict _ _).ne',sum_const,card_univ,nsmul_eq_mul]
  field_simp

def legCost (P : Matrix E E ℝ) (k : ℕ) (f : F → E) (c v : E) :=
  ∑ z ∈ legs F E k, if v ∈ seen f c z then law P k f c z else 0

lemma Spread.leg_bound (h : Spread P k) (f : F → E) (c v : E) :
    legCost P k f c v ≤ (∑ i, ∑ a ∈ listsOf E k, charge P v (f i) c a) *
        (4*Fintype.card E/Fintype.card F : ℝ) := by
  unfold legCost legs
  rw [sum_product,sum_mul]
  apply sum_le_sum
  intro i _
  rw [sum_mul]
  apply sum_le_sum
  intro l _
  change (if v ∈ visits (f i) c l then pathWt P (f i) l c / (P^(k+1)) (f i) c /
    Fintype.card F else 0) ≤ _
  unfold charge
  split
  · rw [← mul_div_assoc]
    apply div_le_div_of_nonneg_right _ (by positivity)
    have hh := div_le_div_of_nonneg_left (pathWt_nonneg h.pos (f i) l c)
      (by positivity) (h.lower (f i) c)
    simpa only [div_div_eq_mul_div,div_one] using hh
  · simp

variable [Fintype I]

theorem Spread.all_legs (h : Spread P k) (f : I → F → E)
    (hf : Function.Injective (fun a : I × F => f a.1 a.2)) (v : E) :
    (∑ i, ∑ c, legCost P k (f i) c v) ≤
      ((k:ℝ)+2) * (4*Fintype.card E/Fintype.card F : ℝ) := by
  classical
  have hh : (∑ i, ∑ j, total P v k (f i j)) ≤ (k:ℝ)+2 := by
    let e := fun a : I × F => f a.1 a.2
    rw [show (∑ i, ∑ j, total P v k (f i j)) = ∑ a : I × F, total P v k (e a)
      from (Fintype.sum_prod_type (fun a : I × F => total P v k (e a))).symm,← sum_image hf.injOn]
    exact (sum_le_sum_of_subset_of_nonneg (subset_univ _) (fun _ _ _ =>
      sum_nonneg (fun _ _ => sum_nonneg fun _ _ => charge_nn h.pos _ _ _ _))).trans
      (total_bound h.pos h.rows h.cols v k)
  apply le_trans (sum_le_sum fun i _ => sum_le_sum fun c _ => h.leg_bound (f i) c v)
  simp only [← sum_mul]
  refine mul_le_mul_of_nonneg_right (le_trans (le_of_eq ?_) hh) (by positivity)
  apply sum_congr rfl
  intro i _
  exact sum_comm

#print axioms Spread.norm
#print axioms Spread.all_legs
end
end Erdos585.Coupling
