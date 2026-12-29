/- Apache-2.0. Parameters of the weighted path cover, including the common
   sampling size and exact polynomial scales of (6.1). -/
import CoverWalk
import CoverRisk
import CoverOne
import CoverTwo
namespace Erdos585.Switching
open SimpleGraph Finset Common Bands
noncomputable section
variable {V : Type} [Fintype V] [DecidableEq V] {H : SimpleGraph V}
    [DecidableRel H.Adj] {d T C : ℝ} {g u : ℕ}


variable {A s : ℕ} {K δ : ℝ}

structure CoverScale (T K δ : ℝ) (u s A : ℕ) : Prop where
  large : 16 ≤ K
  time : 2 ≤ T
  radius : 0 < u
  trials : T^2 ≤ (s:ℝ)
  bounded : (s:ℝ) ≤ K
  cap : ((A+1:ℕ):ℝ)^u ≤ K^2
  cap' : ((A+1:ℕ):ℝ) ≤ K^2
  decay : δ^(2*u) ≤ 1/K

theorem cover_scale (hd : 2^400 ≤ d) (ht : d ≤ T) (hu : u = pairRadius d T)
    (_hd' : 0 ≤ δ) (hp : δ^2 ≤ 1/d) :
    CoverScale T (d^u) δ u ⌈T^2⌉₊ ⌈2*d⌉₊ := by
  have hd16 : 16 ≤ d :=
    le_trans ((show (16:ℝ) ≤ 2^4 by norm_num).trans
      (pow_le_pow_right₀ (by norm_num) (by decide : 4 ≤ 400))) hd
  have hT : 2 ≤ T := by linarith only [ht,hd16]
  have h₂ : 0 < d := by linarith only [hd16]
  have h₃ : 1 ≤ d := by linarith only [hd16]
  have h₄ : 0 < u := by have h := (half_radius hd16 ht).1; omega
  have hK := le_self_pow₀ h₃ h₄.ne'
  have hA : ((⌈2*d⌉₊+1:ℕ):ℝ) ≤ d^2 := by
    push_cast
    nlinarith only [hd16,Nat.ceil_lt_add_one (show 0 ≤ 2*d by positivity),sq_nonneg (d-16)]
  refine ⟨hd16.trans hK,hT,h₄,Nat.le_ceil _,?_,?_,
    hA.trans (pow_le_pow_left₀ h₂.le hK _),?_⟩
  · have hT' : 1 ≤ T := by linarith only [hT]
    have hu' : T^10000 ≤ d^u := by rw [hu]; exact pair_radius_lower (by linarith only [hd16]) hT
    refine le_trans (Nat.ceil_lt_add_one (sq_nonneg T)).le (le_trans ?_
      ((pow_le_pow_right₀ hT' (by decide : 3 ≤ 10000)).trans hu'))
    nlinarith only [mul_nonneg (show 0 ≤ T-2 by linarith only [hT]) (sq_nonneg T),
      sq_nonneg (T-2),hT]
  · rw [← pow_mul,Nat.mul_comm u,pow_mul]
    exact pow_le_pow_left₀ (by positivity) hA _
  · rw [pow_mul]
    exact (pow_le_pow_left₀ (sq_nonneg _) hp u).trans_eq (by rw [div_pow,one_pow])

variable {I : Type} [Fintype I] [DecidableEq I] {l r : I ↪ V} {law : Equiv.Perm I → ℝ}

theorem CoverScale.risk (h : CoverScale T K δ u s A) (hδ : 0 ≤ δ)
    {m : ℝ} (hm : 0 ≤ m) (hm' : m ≤ 2*Real.exp T) {a : ℕ} (ha : a ≤ 500000) :
    m*(forceRisk (4*⌈K^a⌉₊) (A+1) (4002*u) (10000000000*u) δ/(1/K^100000000))^s < 1 := by
  apply cover_risk h.large h.time h.radius h.trials h.cap hδ h.decay hm hm'
  have hk : 1 ≤ K := le_trans (by norm_num) h.large
  have hk' : 0 ≤ K := zero_le_one.trans hk
  have hu := pow_le_pow_right₀ hk ha
  have hv : 1 ≤ K^500000 := one_le_pow₀ hk
  linarith only [hu,hv,Nat.ceil_lt_add_one (pow_nonneg hk' a)]

#print axioms cover_scale
#print axioms CoverScale.risk
end
end Erdos585.Switching
