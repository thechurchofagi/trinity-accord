/- Apache-2.0. Scalar bounds for the two classes of path endpoints in Lemma 6.2(ii). -/
import PairCover

namespace Erdos585.Switching
noncomputable section
variable {u s A : ℕ} {T K : ℝ}

theorem cover_two_optional (hk : 16 ≤ K) (ht : T^2 ≤ K)
    (m : ℝ) (_hm : 0 ≤ m) (hm : m ≤ K^400000) :
    2*m/(⌈K^500000⌉₊:ℝ)+2*T^2*1 ≤ K^25000 := by
  have h₁ : 1 ≤ K := by linarith only [hk]
  have h₂ : 0 < K := zero_lt_one.trans_le h₁
  have hd : 0 < (⌈K^500000⌉₊:ℝ) :=
    (pow_pos h₂ _).trans_le (Nat.le_ceil _)
  have ha : m ≤ (⌈K^500000⌉₊:ℝ) :=
    hm.trans ((pow_le_pow_right₀ h₁ (by decide : 400000 ≤ 500000)).trans (Nat.le_ceil _))
  have hb : 2*m/(⌈K^500000⌉₊:ℝ) ≤ 2 :=
    (div_le_iff₀ hd).mpr (mul_le_mul_of_nonneg_left ha (by norm_num))
  calc
    _ ≤ 2 + 2*K := add_le_add hb (by rw [mul_one]; exact mul_le_mul_of_nonneg_left ht (by norm_num))
    _ ≤ 4*K := by linarith only [h₁]
    _ ≤ K^2 := by rw [sq]; exact mul_le_mul_of_nonneg_right (by linarith only [hk]) h₂.le
    _ ≤ _ := pow_le_pow_right₀ h₁ (by decide)

private theorem four_ceil {x : ℝ} (h : 1 ≤ x) :
    ((4*⌈x⌉₊:ℕ):ℝ) ≤ 8*x := by
  have hx : (⌈x⌉₊:ℝ) < x+1 := Nat.ceil_lt_add_one (zero_le_one.trans h)
  push_cast
  linarith only [hx,h]

theorem cover_two_length (hk : 16 ≤ K) :
    ((4*⌈K^500000⌉₊:ℕ):ℝ) ≤ K^500001 := by
  have h₁ : 1 ≤ K := by linarith only [hk]
  have h₂ := one_le_pow₀ h₁ (n:=500000)
  calc
    _ ≤ 8*K^500000 := four_ceil h₂
    _ ≤ K*K^500000 := mul_le_mul_of_nonneg_right (by linarith only [hk]) (zero_le_one.trans h₂)
    _ = K^500001 := (pow_succ' K 500000).symm

theorem cover_two_forced (hk : 16 ≤ K) (hs : (s:ℝ) ≤ K)
    (hu : (A:ℝ)^u ≤ K^2) (ha : (A:ℝ) ≤ K^2)
    (m : ℝ) (hm₀ : 0 ≤ m) (hm : m ≤ K^40000000) :
    forceCost s (4*⌈K^500000⌉₊) A u (1/K^100000000) 1 m ≤ K^2500000 := by
  have h₁ : 1 ≤ K := by linarith only [hk]
  have h₂ : 0 < K := zero_lt_one.trans_le h₁
  have hn := pow_le_pow_left₀ (Nat.cast_nonneg _) (cover_two_length hk) 2
  have hu' : ((A^(2*u):ℕ):ℝ) ≤ (K^2)^2 := by
    rw [Nat.cast_pow,Nat.mul_comm,pow_mul]
    exact pow_le_pow_left₀ (by positivity) hu 2
  have hb : (s:ℝ)*((4*⌈K^500000⌉₊:ℕ):ℝ)^2*((A^(2*u):ℕ):ℝ)*A ≤ K^2499999 := by
    calc
      _ ≤ K*(K^500001)^2*(K^2)^2*K^2 :=
        mul_le_mul (mul_le_mul (mul_le_mul hs hn (by positivity) h₂.le) hu'
          (by positivity) (by positivity)) ha (by positivity) (by positivity)
      _ = K^1*(K^500001)^2*(K^2)^2*K^2 := by rw [pow_one]
      _ ≤ _ := by
        rw [← pow_mul,← pow_mul,← pow_add,← pow_add,← pow_add]
        exact pow_le_pow_right₀ h₁ (by decide)
  have hc : 1/K^100000000*(A:ℝ)*m ≤ 1 := by
    rw [mul_assoc,one_div,inv_mul_le_iff₀ (pow_pos h₂ _),mul_one]
    refine (mul_le_mul ha hm hm₀ (sq_nonneg K)).trans ?_
    rw [← pow_add]
    exact pow_le_pow_right₀ h₁ (by decide)
  unfold forceCost
  rw [mul_one]
  calc
    _ ≤ K^2499999 + K^2499999 := add_le_add hb (hc.trans (one_le_pow₀ h₁))
    _ = 2*K^2499999 := (two_mul _).symm
    _ ≤ K*K^2499999 :=
      mul_le_mul_of_nonneg_right (by linarith only [hk]) (pow_nonneg h₂.le _)
    _ = _ := (pow_succ' K 2499999).symm

/-- Bounding the cardinalities of the two balls uses the same calculation
    with r = 100000 and r = 10000000. -/
theorem cover_two_mass (hu : (A:ℝ)^u ≤ K^2) (r : ℕ) :
    ((A^(2*r*u):ℕ):ℝ) ≤ K^(4*r) := by
  rw [Nat.cast_pow,Nat.mul_comm (2*r) u,pow_mul]
  refine (pow_le_pow_left₀ (by positivity) hu (2*r)).trans_eq ?_
  rw [← pow_mul,← Nat.mul_assoc,show 2*2 = (4:ℕ) from rfl]

theorem cover_two (hk : 16 ≤ K) (hs : (s:ℝ) ≤ K) (ht : T^2 ≤ K)
    (hu : (A:ℝ)^u ≤ K^2) (ha : (A:ℝ) ≤ K^2) :
    let L := ⌈K^500000⌉₊
    let q := 1/K^100000000
    (∀ m : ℝ, 0 ≤ m → m ≤ K^400000 → 2*m/L+2*T^2*1 ≤ K^25000) ∧
    (∀ m : ℝ, 0 ≤ m → m ≤ K^40000000 → forceCost s (4*L) A u q 1 m ≤ K^2500000) :=
  ⟨cover_two_optional hk ht,cover_two_forced hk hs hu ha⟩

#print axioms cover_two_mass
#print axioms cover_two
#print axioms cover_two_optional
#print axioms cover_two_length
#print axioms cover_two_forced
end
end Erdos585.Switching
