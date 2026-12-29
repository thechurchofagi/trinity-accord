/- Apache-2.0. A uniform walk may visit a vertex more than once.
   Charge each visit separately before conditioning on a common meeting point. -/
import LinkSupply
namespace Erdos585.Coupling
open Finset Switching
noncomputable section
variable {E I F : Type} [Fintype E] [DecidableEq E]
    {P : Matrix E E ℝ} {k : ℕ}

structure Spread (P : Matrix E E ℝ) (k : ℕ) : Prop where
  pos : ∀ i j, 0 ≤ P i j
  rows : ∀ i, ∑ j, P i j = 1
  cols : ∀ j, ∑ i, P i j = 1
  lower : ∀ i j, 1/(4*(Fintype.card E:ℝ)) ≤ (P^(k+1)) i j

def visits (x y : E) (a : List E) := insert x (insert y a.toFinset)

def charge (P : Matrix E E ℝ) (v x y : E) (a : List E) :=
  if v ∈ visits x y a then pathWt P x a y else 0

lemma rows_pow (hr : ∀ i, ∑ j, P i j = 1) (x : E) (r : ℕ) :
    ∑ y, (P^r) x y = 1 := by
  induction r with
  | zero => simp [Matrix.one_apply]
  | succ r ih =>
    simp only [pow_succ P r,Matrix.mul_apply]
    rw [sum_comm]
    simp only [← mul_sum,hr,mul_one,ih]

omit [Fintype E] in
lemma charge_nn (hp : ∀ i j, 0 ≤ P i j) (v x y : E) (a : List E) :
    0 ≤ charge P v x y a := by
  unfold charge
  split
  · exact pathWt_nonneg hp _ _ _
  · exact le_rfl

def total (P : Matrix E E ℝ) (v : E) (n : ℕ) (x : E) :=
  ∑ y, ∑ a ∈ listsOf E n, charge P v x y a

lemma sum_next (v x : E) (n : ℕ) :
    total P v (n+1) x =
      ∑ y, ∑ j, ∑ a ∈ listsOf E n, charge P v x y (j::a) := by
  apply sum_congr rfl
  intro y _
  rw [listsOf,sum_image,sum_product]
  · rintro ⟨a,b⟩ _ ⟨c,d⟩ _ h
    simpa using h

lemma total_step (hp : ∀ i j, 0 ≤ P i j) (hr : ∀ i, ∑ j, P i j = 1) (v x : E) (n : ℕ) :
    total P v (n+1) x ≤ (if v=x then 1 else 0) + ∑ j, P x j * total P v n j := by
  have ht : 0 ≤ ∑ j, P x j * total P v n j :=
    sum_nonneg fun j _ => mul_nonneg (hp _ _) (sum_nonneg fun _ _ =>
      sum_nonneg fun _ _ => charge_nn hp _ _ _ _)
  by_cases he : v=x
  · rw [ite_eq_left he]
    apply le_trans _ (le_add_of_nonneg_right ht)
    simp only [total,charge,visits,he,mem_insert,true_or,ite_true,sum_listsOf,rows_pow hr]
    exact le_rfl
  · rw [ite_eq_right he, zero_add,sum_next]
    simp only [total,mul_sum]
    rw [sum_comm]
    apply le_of_eq
    apply sum_congr rfl
    intro j _
    apply sum_congr rfl
    intro y _
    apply sum_congr rfl
    intro a _
    simp [charge,visits,he,pathWt,mul_ite,or_left_comm]

theorem total_bound (hp : ∀ i j, 0 ≤ P i j) (hr : ∀ i, ∑ j, P i j = 1)
    (hc : ∀ j, ∑ i, P i j = 1) (v : E) (n : ℕ) :
    (∑ x, total P v n x) ≤ (n:ℝ)+2 := by
  induction n with
  | zero =>
    have h (x y : E) : charge P v x y [] ≤
        (if v=x then P x y else 0) + (if v=y then P x y else 0) := by
      by_cases h : v=x <;> by_cases h' : v=y <;>
        simp [charge,visits,pathWt,h,h'] <;> split <;> first | exact hp _ _ | exact le_rfl
    simp only [total,listsOf,sum_singleton]
    apply (sum_le_sum fun x _ => sum_le_sum fun y _ => h x y).trans
    simp [sum_add_distrib,hr,hc]
    norm_num
  | succ n ih =>
    apply (sum_le_sum fun x _ => total_step hp hr v x n).trans
    rw [sum_add_distrib,sum_comm (f:=fun x j => P x j * total P v n j)]
    simp only [← sum_mul,hc,one_mul,sum_ite_eq,mem_univ,ite_true,Nat.cast_succ]
    linarith

#print axioms total_bound
end
end Erdos585.Coupling
