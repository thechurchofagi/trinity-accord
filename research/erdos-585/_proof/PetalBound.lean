/- Apache-2.0. Quantitative extraction of low label marginals. -/
import PetalShrink
open Finset
namespace Erdos585.Dense.Petal
noncomputable section

private lemma strict_bound {u L D k : ℝ} {h : ℕ} (hu : 0 < u) (_hD : 0 < D)
    (hk : 0 ≤ k) (_hh : 0 < (h:ℝ))
    (hs : D^(2*h) ≤ u^(2*h+1)) (hL : 1 ≤ L) (he : L*u ≤ 2*h*D)
    (hc : (2*(8*h)^h*k)^2 < u) :
    k * (4*L)^h < u*L/2 := by
  have hl := zero_lt_one.trans_le hL
  apply lt_of_lt_of_le _ (div_le_div_of_nonneg_right (le_mul_of_one_le_right hu.le hL)
    (by positivity) : u/2 ≤ _)
  rw [lt_div_iff₀ (by positivity)]
  have he' : 4*L ≤ (8*h)*(D/u) := by
    rw [← mul_div_assoc,le_div_iff₀ hu]
    linarith only [he]
  apply lt_of_le_of_lt (mul_le_mul_of_nonneg_right
    (mul_le_mul_of_nonneg_left (pow_le_pow_left₀ (by positivity) he' h) hk)
    (by positivity))
  rw [mul_pow]
  apply lt_of_pow_lt_pow_left₀ 2 hu.le
  have ha : ((D/u)^h)^2 ≤ u := by
    rw [← pow_mul,Nat.mul_comm h,div_pow,div_le_iff₀ (by positivity),mul_comm u]
    rw [pow_succ] at hs
    exact hs
  calc
    _ = (2*(8*h)^h*k)^2 * ((D/u)^h)^2 := by ring
    _ ≤ (2*(8*h)^h*k)^2 * u := mul_le_mul_of_nonneg_left ha (sq_nonneg _)
    _ < u^2 := by rw [sq u]; exact mul_lt_mul_of_pos_right hc hu

variable {V : Type*} [DecidableEq V] {X Y : Finset V} {N : V → Finset V}
  {h D k l : ℕ}

theorem thin (hN : ∀ y ∈ Y, N y ⊆ X ∧ #(N y) = h)
    (hx : X.Nonempty) (hy : Y.Nonempty) (hh : 0 < h)
    (hs : ∀ x ∈ X, load Y N x ^ (2*h) * X.card ^ (2*h+1) ≤ (Y.card*h)^(2*h+1))
    (hc : (2*(8*h)^h*k)^2 * #X < #Y*h) :
    ThinFamily Y N k := by
  obtain ⟨x,hx',hD⟩ := exists_max_image X (load Y N) hx
  let D := load Y N x
  have hDx : 0 < D := by
    have hh' := sum_le_sum hD
    rw [load_total hN,sum_const,smul_eq_mul] at hh'
    exact Nat.pos_of_mul_pos_left (lt_of_lt_of_le (Nat.mul_pos (card_pos.mpr hy) hh) hh')
  have hex : ∃ i : ℕ, #Y ≤ 2*(i*h)*D :=
    ⟨#Y, (Nat.le_mul_of_pos_right _ hh).trans
      ((Nat.le_mul_of_pos_left _ (by decide : 0 < 2)).trans (Nat.le_mul_of_pos_right _ hDx))⟩
  let l := Nat.find hex
  have hsize : #Y ≤ 2*(l*h)*D := Nat.find_spec hex
  have hl : 0 < l := by
    by_contra! hn
    rw [Nat.eq_zero_of_le_zero hn] at hsize
    simp [hy.ne_empty] at hsize
  have hg := greedy hN hh hD hl (fun _ hj => lt_of_not_ge (Nat.find_min hex hj)) l le_rfl
  have hX : (0:ℝ) < #X := by exact_mod_cast card_pos.mpr hx
  have hY : (0:ℝ) < #Y := by exact_mod_cast card_pos.mpr hy
  have hH : (0:ℝ) < h := by exact_mod_cast hh
  have hL : (0:ℝ) < l := by exact_mod_cast hl
  have hm : 0 < #(mats Y N l) := by
    exact_mod_cast (lt_of_lt_of_le (by positivity : (0:ℝ) < ((#Y:ℝ)/(2*l))^l) hg)
  obtain ⟨A,hA⟩ := card_pos.mp hm
  obtain ⟨hsub,hcard⟩ := support hN hA
  have hle : l*h ≤ #X := hcard ▸ card_le_card hsub
  let U := (#Y:ℝ)*h/#X
  let L := (#X:ℝ)/((l:ℝ)*h)
  have hp : 0 < U := by unfold U; positivity
  have hu : (D:ℝ)^(2*h) ≤ U^(2*h+1) := by
    unfold U
    rw [div_pow,le_div_iff₀ (by positivity)]
    exact_mod_cast hs x hx'
  have hconst : (2*(8*h)^h*(k:ℝ))^2 < U := by
    unfold U
    rw [lt_div_iff₀ hX]
    exact_mod_cast hc
  have h₁ : 1 ≤ L := (one_le_div (by positivity : (0:ℝ) < (l:ℝ)*h)).mpr (by exact_mod_cast hle)
  have heq : L*U = (#Y:ℝ)/l := by unfold L U; field_simp
  have h₂ : L*U ≤ 2*h*(D:ℝ) := by
    rw [heq,div_le_iff₀ hL]
    exact_mod_cast (hsize.trans_eq (by ac_rfl : 2*(l*h)*D = 2*h*D*l))
  have h₃ := strict_bound hp (by exact_mod_cast hDx : (0:ℝ)<D)
    (Nat.cast_nonneg k) hH hu h₁ h₂ hconst
  rw [mul_comm U,heq,show (#Y:ℝ)/l/2 = (#Y:ℝ)/(2*l) by ring] at h₃
  have hE : Real.exp 1 ≤ 4 := by
    have ha := Real.log_le_sub_one_of_pos (by norm_num : (0:ℝ)<(2:ℝ)⁻¹)
    rw [Real.log_inv] at ha
    rw [← Real.le_log_iff_exp_le (by norm_num),show (4:ℝ) = 2*2 by norm_num,
      Real.log_mul (by norm_num) (by norm_num)]
    norm_num at ha
    linarith
  by_contra hn
  have hC : ((#X).choose (l*h) : ℝ) ≤ (4*L)^(l*h) := by
    apply le_trans _ ((Real.sum_choose_le_exp_pow hle).trans _)
    · exact single_le_sum (f:=fun i => ((#X).choose i:ℝ)) (fun _ _ => by positivity)
        (mem_range.mpr (Nat.lt_succ_self _))
    · apply pow_le_pow_left₀ (by positivity)
      rw [Nat.cast_mul,div_mul_eq_mul_div]
      unfold L
      rw [← mul_div_assoc]
      gcongr
  have hb : (#(mats Y N l):ℝ) ≤ (k:ℝ)^l * ((#X).choose (l*h):ℝ) := by
    exact_mod_cast ceiling (j:=l) hN hn
  have hbad := (hg.trans hb).trans (mul_le_mul_of_nonneg_left hC (by positivity))
  rw [Nat.mul_comm l,pow_mul,← mul_pow] at hbad
  exact (pow_lt_pow_left₀ h₃ (by positivity) hl.ne').not_ge hbad

#print axioms thin
end
end Erdos585.Dense.Petal
