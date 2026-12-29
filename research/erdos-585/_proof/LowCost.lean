/- Apache-2.0. The gap between the two degree scales is chosen explicitly. -/
import SpreadHost
open Filter
namespace Erdos585.Dense.Scale

theorem powers (k : ℕ) : ∀ᶠ z : ℕ in atTop, z^k ≤ 2^z := by
  filter_upwards [(isLittleO_pow_const_const_pow_of_one_lt (R:=ℝ) k
    (by norm_num : (1:ℝ)<2)).bound (by norm_num : (0:ℝ)<1)] with z hz
  simp only [one_mul, Real.norm_of_nonneg (by positivity : (0:ℝ) ≤ (z:ℝ)^k),
    Real.norm_of_nonneg (by positivity : (0:ℝ) ≤ 2^z)] at hz
  exact_mod_cast hz

theorem small_cost {s z q : ℕ} (hz : 2^z ≤ s) (hq : 3000 ≤ q)
    (hf : q^100 ≤ 2^z) (hle : z ≤ q) :
    64*(3*q*z^2)*q ≤ s ∧ 2^100*(9*q*q^4+1)^12*q^10 ≤ s/2 ∧
    (2*(8*q)^q*(1024*q))^2 < 2^(q^4) := by
  have hp : 0 < q := by omega
  have h₁ : q^100 ≤ s := hf.trans hz
  refine ⟨?_,?_,?_⟩
  · apply le_trans _ h₁
    calc
      _ ≤ 64*(3*q*q^2)*q := by gcongr
      _ = 192*q^4 := by ring
      _ ≤ q*q^4 := Nat.mul_le_mul_right _ (by omega)
      _ = q^5 := by ring
      _ ≤ _ := Nat.pow_le_pow_right hp (by decide)
  · have hb : 9*q*q^4+1 ≤ q^6 := by
      rw [show 9*q*q^4 = 9*q^5 by ring,pow_succ q 5]
      have h := Nat.mul_le_mul_left (q^5) (by omega : 10 ≤ q)
      have := pow_pos hp 5
      omega
    have hC : 2^100 * 2 ≤ q^11 := by
      calc
        _ ≤ 1024^11 := by norm_num
        _ ≤ _ := Nat.pow_le_pow_left (by omega) _
    apply (Nat.le_div_iff_mul_le (by decide : 0 < 2)).mpr
    calc
      _ = 2^100 * 2 * (9*q*q^4+1)^12*q^10 := by ac_rfl
      _ ≤ q^11 * (q^6)^12*q^10 := by gcongr
      _ = q^93 := by rw [← pow_mul,← pow_add,← pow_add]
      _ ≤ _ := (Nat.pow_le_pow_right hp (by decide : 93 ≤ 100)).trans h₁
  · have e : (1+8*q*q+1024*q)*2 < q^4 := by
      have ho := Nat.mul_le_mul_left (q^2) (hq.trans (Nat.le_pow (by decide)) : 3000 ≤ q^2)
      have hh : q ≤ q^2 := Nat.le_pow (by decide)
      rw [show q^4=q^2*q^2 by ring,show 8*q*q=8*q^2 by ring]
      omega
    apply lt_of_le_of_lt _ (Nat.pow_lt_pow_right (by decide : 1 < 2) e)
    rw [pow_mul, pow_add 2 (1+8*q*q), pow_add 2 1, pow_one, pow_mul 2 (8*q)]
    exact Nat.pow_le_pow_left (Nat.mul_le_mul
      (Nat.mul_le_mul_left _ (Nat.pow_le_pow_left Nat.lt_two_pow_self.le _))
      Nat.lt_two_pow_self.le) _

theorem band_cost {s z q : ℕ} (hq : 3000 ≤ q) (hle : z ≤ q) (hs : s ≤ 2^(2*z)) :
    64*(3*q*z^2)*s ≤ q*2^(q^4) := by
  have he : 64*(3*q*z^2)+2*z ≤ q^4 := by
    have ht : 64*(3*q*z^2) ≤ 192*q^3 := by
      rw [show 192*q^3 = 64*(3*q*q^2) by ring]
      gcongr
    have hh : q ≤ q^3 := Nat.le_pow (by decide)
    have ho := Nat.mul_le_mul_left (q^3) hq
    rw [pow_succ q 3]
    omega
  apply le_trans _ (Nat.le_mul_of_pos_left _ (show 0 < q by omega))
  apply le_trans _ (Nat.pow_le_pow_right (by decide : 0 < 2) he)
  rw [pow_add]
  exact Nat.mul_le_mul Nat.lt_two_pow_self.le hs

#print axioms small_cost
#print axioms band_cost
end Erdos585.Dense.Scale
