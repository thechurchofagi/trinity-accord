/- Apache-2.0. A deterministic simultaneous choice instead of a stopped
   random process. Maintain one exponential sum after each accepted path. -/
import ExpCut
namespace Erdos585.Link
open Finset
noncomputable section
variable {V K Ω I : Type} [DecidableEq V]
   {b a : ℝ} {tests : Finset K}

def load (w : V → ℝ) (Y : Finset V) : ℝ := ∑ v ∈ Y, w v

def potential (tests : Finset K) (b : ℝ) (X : K → ℝ) :=
  ∑ k ∈ tests, Real.exp (X k / b)

theorem select_step (hb : 0 < b) (X m : K → ℝ) (Y : Ω → K → ℝ)
    (S : Finset Ω) (p : Ω → ℝ) (hp : ∀ x ∈ S, 0 ≤ p x)
    (hs : (1:ℝ)/2 ≤ ∑ x ∈ S, p x)
    (hY : ∀ k ∈ tests, ∀ x ∈ S, 0 ≤ Y x k ∧ Y x k ≤ b)
    (hm : ∀ k ∈ tests, 0 ≤ m k ∧ (∑ x ∈ S, p x * Y x k) ≤ m k) :
    ∃ x ∈ S, potential tests b (fun k => X k + Y x k - 4*m k) ≤ potential tests b X := by
  let P := fun x => potential tests b (fun k => X k + Y x k - 4*m k)
  have h : ∑ x ∈ S, p x * P x ≤ (∑ x ∈ S, p x) * potential tests b X := by
    simp only [P,potential,mul_sum]
    rw [sum_comm (s:=S)]
    apply sum_le_sum
    intro k hk
    have hle : (∑ x ∈ S, p x * Y x k) ≤ (∑ x ∈ S, p x) * (2*m k) := by
      apply (hm k hk).2.trans
      nlinarith only [mul_le_mul_of_nonneg_right hs (hm k hk).1]
    have he := ExpCut.step (X:=fun x => Y x k) hp hb (hY k hk) hle
    refine le_trans ?_ (mul_le_mul_of_nonneg_right he (Real.exp_pos (X k/b)).le)
    rw [sum_mul]
    apply sum_le_sum
    intro x _
    rw [mul_assoc,← Real.exp_add]
    exact le_of_eq (by congr 2; ring)
  have ht : 0 < ∑ x ∈ S, p x := by linarith only [hs]
  have hn : S.Nonempty := by
    by_contra! he
    simp [he] at ht
  obtain ⟨x,hx,hmin⟩ := exists_min_image S P hn
  refine ⟨x,hx,le_of_mul_le_mul_left ?_ ht⟩
  apply le_trans _ h
  rw [sum_mul]
  exact sum_le_sum fun y hy => mul_le_mul_of_nonneg_left (hmin y hy) (hp y hy)

theorem potential_test {X : K → ℝ} (hb : 0 < b)
    (h : potential tests b X ≤ tests.card) (ha : (tests.card:ℝ) < Real.exp (a/b))
    {k : K} (hk : k ∈ tests) : X k < a := by
  have hu : Real.exp (X k / b) ≤ potential tests b X :=
    single_le_sum (f:=fun t => Real.exp (X t/b)) (fun _ _ => (Real.exp_pos _).le) hk
  exact (div_lt_div_iff_of_pos_right hb).mp (Real.exp_lt_exp.mp (hu.trans_lt (h.trans_lt ha)))

#print axioms select_step
end
end Erdos585.Link
