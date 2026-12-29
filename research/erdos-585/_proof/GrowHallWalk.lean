/- Apache-2.0. A dense set traps enough walk mass to contradict sparsity. -/
import GrowHallCore

namespace Erdos585.Link
open Finset SimpleGraph Bands Switching Common
noncomputable section
variable {V : Type} [Fintype V] [DecidableEq V] {H : SimpleGraph V}
    [DecidableRel H.Adj] {d T C θ : ℝ} {g u b : ℕ} {Z S X : Finset V}

theorem grow_survival (a : HamInput H d C T g) (hd : 2^400 ≤ d)
    (hθ : 0 < θ) (hb : 1 ≤ b) (hz : Z ⊆ X)
    (hc : ∀ v ∈ Z, θ*d/(4*b) ≤ (#(H.neighborFinset v ∩ Z):ℝ)) (n : ℕ) (x : V)
    (hx : x ∈ Z) : (θ/(8*b))^n ≤ load ((W H ^ n) x) X := by
  have hd' : 0 < d := lt_of_lt_of_le (by positivity) hd
  have hb' : 0 < (b:ℝ) := by exact_mod_cast hb
  have hw (v w : V) : 0 ≤ W H v w := by
    simpa only [pow_one] using walk_nonneg H 1 v w
  induction n generalizing x with
  | zero =>
    simp [load,Matrix.one_apply,hz hx]
  | succ n ih =>
    have hdeg : 0 < (H.degree x:ℝ) :=
      lt_of_lt_of_le (by positivity) (ham_degrees a hd x).1
    have hprob : θ/(8*b) ≤ ∑ y ∈ H.neighborFinset x ∩ Z, W H x y := by
      have eq : (∑ y ∈ H.neighborFinset x ∩ Z, W H x y) =
          (#(H.neighborFinset x ∩ Z):ℝ)*(1/(H.degree x:ℝ)) := by
        rw [← nsmul_eq_mul,← sum_const]
        apply sum_congr rfl
        intro w h
        simp only [W, Matrix.of_apply,ite_eq_left
          ((H.mem_neighborFinset x w).mp (mem_inter.mp h).1)]
      rw [eq,← mul_div_assoc,mul_one,le_div_iff₀ hdeg]
      apply le_trans _ (hc x hx)
      apply le_trans (mul_le_mul_of_nonneg_left (ham_degrees a hd x).2
        (by positivity : 0 ≤ θ/(8*b)))
      exact le_of_eq (by ring)
    calc
      _ = θ/(8*b) * (θ/(8*b))^n := pow_succ' _ _
      _ ≤ (∑ y ∈ H.neighborFinset x ∩ Z, W H x y) * (θ/(8*b))^n :=
        mul_le_mul_of_nonneg_right hprob (by positivity)
      _ ≤ ∑ y ∈ H.neighborFinset x ∩ Z, W H x y * load ((W H ^ n) y) X := by
        rw [sum_mul]
        exact sum_le_sum fun y hy =>
          mul_le_mul_of_nonneg_left (ih y (mem_inter.mp hy).2) (hw _ _)
      _ ≤ ∑ y, W H x y * load ((W H ^ n) y) X := by
        apply sum_le_sum_of_subset_of_nonneg (subset_univ _)
        exact fun y _ _ => mul_nonneg (hw x y) (sum_nonneg fun w _ => walk_nonneg H n y w)
      _ = _ := by
        simp only [load,mul_sum,pow_succ' (W H),Matrix.mul_apply]
        rw [sum_comm]

theorem grow_zone_mass (a : HamInput H d C T g) (hd : 2^400 ≤ d)
    (he : ∀ v, load ((W H ^ (100*u)) v) S ≤ 1/(d^u)^5) (v : V) :
    load ((W H ^ (100*u)) v) (zone H S u) ≤ 1/(d^u)^3 := by
  have h₀ : 4 ≤ d := (show (4:ℝ) ≤ 2^2 by norm_num).trans
    ((pow_le_pow_right₀ (by norm_num) (by decide : 2 ≤ 400)).trans hd)
  have hd' : 0 < d := by linarith only [h₀]
  have hs (w) : ∑ y, W H w y = 1 := by
    have h : 0 < (H.degree w:ℝ) :=
      lt_of_lt_of_le (by positivity) (ham_degrees a hd w).1
    have heq : univ.filter (H.Adj w) = H.neighborFinset w := by ext; simp
    simp only [W,Matrix.of_apply,← sum_filter,heq,sum_const,nsmul_eq_mul,
      card_neighborFinset_eq_degree]
    field_simp
  have hh : (1+2*d)^u ≤ (d^u)^2 := by
    rw [← pow_mul,Nat.mul_comm u,pow_mul]
    exact pow_le_pow_left₀ (by positivity) (by nlinarith only [h₀,sq_nonneg (d-4)]) _
  exact (zone_bound a hd hs he u v).trans
    ((mul_le_mul_of_nonneg_right hh (by positivity : 0 ≤ 1/(d^u)^5)).trans_eq
      (by field_simp))

set_option maxRecDepth 5000 in
theorem grow_no_core (a : HamInput H d C T g) (hd : 2^400 ≤ d)
    (hu : 0 < u) (he : ∀ v, load ((W H ^ (100*u)) v) S ≤ 1/(d^u)^5)
    (hθ : 0 < θ) (hb : 1 ≤ b) (hr : (8*(b:ℝ)/θ)^100 < d^3)
    (hz : Z ⊆ zone H S u) (hne : Z.Nonempty)
    (hc : ∀ v ∈ Z, θ*d/(4*b) ≤ (#(H.neighborFinset v ∩ Z):ℝ)) : False := by
  obtain ⟨x,hx⟩ := hne
  have h := (grow_survival a hd hθ hb hz hc (100*u) x hx).trans (grow_zone_mass a hd he x)
  have hd' : 0 < d := lt_of_lt_of_le (by positivity) hd
  have hb' : 0 < (b:ℝ) := by exact_mod_cast hb
  apply h.not_gt
  have hl : (8*(b:ℝ)/θ)^(100*u) < (d^u)^3 := by
    rw [pow_mul,← pow_mul d,Nat.mul_comm u,pow_mul d]
    exact pow_lt_pow_left₀ hr (by positivity) hu.ne'
  rw [show θ/(8*b) = 1 / (8*(b:ℝ)/θ) by field_simp,div_pow,one_pow]
  exact one_div_lt_one_div_of_lt (by positivity) hl

#print axioms grow_no_core
end
end Erdos585.Link
