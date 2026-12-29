/- Apache-2.0. Scalar budget for the first assertion of Lemma 6.2. -/
import PairCover

namespace Erdos585.Switching

noncomputable section
variable {s A u : ℕ} {T K : ℝ}

private theorem cover_bound_aux (hK : 16 ≤ K) (hs : (s:ℝ) ≤ K)
    (hT : T^2 ≤ K) (hAu : (A:ℝ)^u ≤ K^2) (hA : (A:ℝ) ≤ K^2)
    {q : ℝ} (hq' : q ≤ 1/K^10) :
    let L := ⌈K^8⌉₊
    (∀ m : ℝ, 0 ≤ m → m ≤ 1 →
      forceCost s (4*L) A u q (1/K^43) m + (2*m/L+2*T^2*(1/K^43)) ≤ 1/K^7) ∧
    8 * (L:ℝ) ≤ K^9 := by
  intro L
  have hK1 : 1 ≤ K := by linarith
  have hK0 : 0 < K := by linarith
  have hL : K^8 ≤ (L:ℝ) := Nat.le_ceil _
  have hL' : (L:ℝ) ≤ 2*K^8 :=
    (Nat.ceil_lt_add_one (by positivity : 0 ≤ K^8)).le.trans
      (by linarith only [one_le_pow₀ (n:=8) hK1])
  have h8L : 8*(L:ℝ) ≤ K^9 := by
    rw [pow_succ K 8]
    linarith only [hL',mul_le_mul_of_nonneg_left hK (show 0≤K^8 by positivity)]
  refine ⟨?_, h8L⟩
  intro m hm hm'
  have hA4 : (A:ℝ)^(2*u) ≤ K^4 := by
    rw [Nat.mul_comm 2 u,pow_mul, show 4=2*2 by rfl, pow_mul]
    exact pow_le_pow_left₀ (by positivity) hAu _
  have h4L : ((↑(4*L) : ℝ)) ≤ K^9 := by
    push_cast
    linarith only [h8L,Nat.cast_nonneg (α:=ℝ) L]
  have hprod : (s:ℝ)*((↑(4*L) : ℝ))^2*((A^(2*u):ℕ):ℝ)*A ≤ K^35 := by
    rw [Nat.cast_pow]
    calc
      _ ≤ K*(K^9)^2*K^4*K^2 := by gcongr
      _ = K^25 := by ring
      _ ≤ K^35 := pow_le_pow_right₀ hK1 (by decide)
  have ht2 : 2*T^2 ≤ K^35 := by
    calc
      _ ≤ K*K := mul_le_mul (by linarith) hT (sq_nonneg _) hK0.le
      _ = K^2 := by ring
      _ ≤ K^35 := pow_le_pow_right₀ hK1 (by decide)
  have hbound : ∀ a : ℝ, a ≤ K^35 → a*(1/K^43) ≤ 1/K^8 := by
    intro a ha
    exact (mul_le_mul_of_nonneg_right ha (by positivity : 0 ≤ 1/K^43)).trans_eq
      (by field_simp)
  have hqB : q*(A:ℝ)*m ≤ 1/K^8 := by
    calc
      _ ≤ (1/K^10)*K^2*1 := by gcongr
      _ = _ := by field_simp
  have hmB : 2*m/(L:ℝ) ≤ 2*(1/K^8) := by
    rw [← mul_div_assoc]
    gcongr
  unfold forceCost
  calc
    _ ≤ 5*(1/K^8) := by linarith only [hbound _ hprod,hbound _ ht2,hqB,hmB]
    _ ≤ K*(1/K^8) := mul_le_mul_of_nonneg_right (by linarith) (by positivity)
    _ = _ := by field_simp

theorem cover_one (hK : 16 ≤ K) (_ht : 2 ≤ T) (_hu : 0 < u) (hs : (s:ℝ) ≤ K)
    (hT : T^2 ≤ K) (hAu : (A:ℝ)^u ≤ K^2) (hA : (A:ℝ) ≤ K^2) :
    let L := ⌈K^8⌉₊
    let q := 1/K^100000000
    (∀ m : ℝ, 0 ≤ m → m ≤ 1 →
      forceCost s (4*L) A u q (1/K^43) m + (2*m/L+2*T^2*(1/K^43)) ≤ 1/K^7) ∧
    8 * (L:ℝ) ≤ K^9 := by
  have hK1 : 1 ≤ K := by linarith
  have hK0 : 0 < K := by linarith
  exact cover_bound_aux hK hs hT hAu hA (q:=1/K^100000000)
    (one_div_le_one_div_of_le (by positivity) (pow_le_pow_right₀ hK1 (by decide)))

#print axioms cover_one
end
end Erdos585.Switching
