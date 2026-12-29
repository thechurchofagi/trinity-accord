/- Apache-2.0. Allocate the moment budget at two distinct radii. -/
import CostRate
import ScaleRadius
import SignGraph

namespace Erdos585.Bands
open Energy Rademacher Finset SimpleGraph Matrix
noncomputable section

private lemma tail_rate {s ℓ : ℕ} {d : ℝ} (hs : 8 ≤ s) (hl : ℓ ≤ 2^s)
    (hd : 1 ≤ d) :
    8 * (↑(2^(s+4):ℕ):ℝ) * (2*ℓ*(1/4:ℝ)^(8*s)/d) ≤ (1/((2:ℝ)^s)^4)^2 := by
  have hX : (256:ℝ) ≤ 2^s := by
    calc
      256 = (2:ℝ)^8 := by norm_num
      _ ≤ _ := pow_le_pow_right₀ (by norm_num) hs
  have hl' : (ℓ:ℝ) ≤ 2^s := by exact_mod_cast hl
  have hp : (1/4:ℝ)^(8*s) = 1/((2:ℝ)^s)^16 := by
    rw [div_pow,one_pow,show (4:ℝ) = 2^2 by norm_num,← pow_mul,← pow_mul,
      show 2*(8*s)=s*16 by ring]
  rw [hp]
  push_cast
  rw [pow_add]
  calc
    _ ≤ 8 * ((2:ℝ)^s * 2^4) * (2 * (2:ℝ)^s * (1 / ((2:ℝ)^s)^16)) := by
      apply mul_le_mul_of_nonneg_left _ (by positivity)
      apply (div_le_self (by positivity) hd).trans
      gcongr
    _ ≤ _ := by
      have h : (256:ℝ) ≤ ((2:ℝ)^s)^6 := hX.trans (le_self_pow₀ (by linarith) (by decide))
      generalize (2:ℝ)^s = X at h hX ⊢
      have hx : 0 < X := by linarith
      field_simp
      nlinarith only [h]

variable {V I B : Type*} [Fintype V] [DecidableEq V] [Fintype I] [DecidableEq B]
    {G : SimpleGraph V} [DecidableRel G.Adj]
    {x y : I → V} {right : V → Prop} [DecidablePred right] {b : V → V → B}
    {q s N t : ℕ} {r D C β ξ α R : ℝ}

omit [DecidableEq V] [DecidablePred right] in
theorem Host.dyadic_plan (H : Host G x y right b ((32*t+64)*s) r (D/4) (4*D) C)
    (hd : 4 ≤ D) (hs : 8 ≤ s) (hl : 2*2^q ≤ 2^s) (hC : C ≤ ((2:ℝ)^s)^3)
    (hm : 8 * (Fintype.card V * Fintype.card V) ≤ 2^(2^(s+4)))
    (hp : 0 < β) (ho : β ≤ 1) (hx : 0 ≤ ξ) (ha : 0 < α) (hR : 1 ≤ R)
    (hu : 4*D ≤ (N:ℝ)) (hbase : (4*r*(4*D)*(1/(D/4))^2)*((4*D)/(D/4)) ≤ (1/4:ℝ)^2)
    (hmix : 32*(↑(2*2^q:ℕ):ℝ) ≤ β^2*(D/4)) (hbox : 4*r*(4*D) ≤ α^2)
    (hhigh : 6*(4*α*R^2/(D/4))+1/R ≤ 2*ξ) (ht : 0<t) (hbuck : 2*(N+1)^2 ≤ 2^t)
    (hrect : 16*(t:ℝ)*(↑(2*2^q:ℕ):ℝ)*(4*D) ≤ α^2)
    (hb : 1/(2:ℝ)^q+3/(D/4) ≤ β) :
    Plan I V ((32*t+64)*s) (2*2^q) N (8*s) (s+4) t r (D/4) (4*D)
      C β (1/((2:ℝ)^s)^4) ξ α R := by
  have hd' : 1 ≤ D/4 := by linarith
  have hD : 0 < D := by linarith
  have hr : 0 ≤ r := zero_le_one.trans H.rmin
  have hβ : 1/(2:ℝ)^s ≤ β := by
    have hq : 2^q ≤ (2:ℕ)^s := by omega
    apply le_trans _ hb
    apply le_add_of_le_of_nonneg _ (by positivity)
    exact one_div_le_one_div_of_le (by positivity) (by exact_mod_cast hq)
  have hN : N+1 ≤ 2^t := by
    have : N+1 ≤ (N+1)^2 := le_self_pow₀ (by omega) (by decide)
    omega
  have hbase' : 4*r*(4*D)*(1/(D/4))^2 * 4 ≤ 1/2 := by
    rw [show (4*D)/(D/4) = 16 by field_simp; ring] at hbase
    linarith only [hbase]
  have hk : 64*s ≤ (32*t+64)*s := Nat.mul_le_mul_right _ (by omega)
  refine ⟨hp,ho,by positivity,?_,?_,hx,ha,hR,hu,by omega,?_,?_,?_,hbase,hmix,hbox,
    hhigh,ht,hbuck,hrect,tail_rate hs hl hd',cost_rate hs hN hl hr hd' H.Dpos H.cpos hC hβ hbase'⟩
  · exact le_trans (one_div_le_one_div_of_le (by positivity)
      (le_self_pow₀ (one_le_pow₀ (by norm_num)) (by decide))) hβ
  · apply le_trans _ hβ
    apply le_trans (mul_le_mul_of_nonneg_left hC (show 0 ≤ 1/((2:ℝ)^s)^4 by positivity))
    exact le_of_eq (by field_simp)
  · apply le_trans _ hm
    exact Nat.mul_le_mul_left _ (by nlinarith [Nat.zero_le (Fintype.card V)])
  · apply le_trans _ hm
    apply Nat.mul_le_mul_left
    rw [← Fintype.card_prod]
    apply Fintype.card_le_of_injective (fun i => (x i, y i))
    intro i j e
    exact H.inj (congrArg (fun p : V × V => s(p.1,p.2)) e)
  · exact pow_lt_pow_right₀ (by decide) (by omega)

#print axioms Host.dyadic_plan
end
end Erdos585.Bands
