/- Apache-2.0. Coordinate bounds for the gradient space at cutoff 1/12. -/
import SampleBand

namespace Erdos585.Bands
open Energy Common Finset SimpleGraph Matrix
noncomputable section

def sampleLoss (k : ℕ) (r d D C : ℝ) : ℝ :=
  4 * ((4*r*D*(1/d)^2)^k * (144:ℝ)^k * C / d)

theorem sampleLoss_le {s:ℕ} {r D C : ℝ} (hd : 1 ≤ D/3) (hr : 1 ≤ r)
    (hbase : 20000*r ≤ D) (hC : 0 ≤ C) (hC' : C ≤ ((2:ℝ)^s)^3) :
    sampleLoss (16*s) r (D/3) D C ≤ 4/((2:ℝ)^s)^13 := by
  have hD : 0 < D := by linarith only [hd]
  have hr' : 0 < r := zero_lt_one.trans_le hr
  have hb : 4*r*D*(1/(D/3))^2*144 ≤ 1/2 := by
    have hh : 4*r*D*(1/(D/3))^2*144 = 5184*r/D := by field_simp; ring
    rw [hh,div_le_iff₀ hD]
    linarith only [hr',hbase]
  have he : (1/(2:ℝ))^(16*s) * ((2:ℝ)^s)^3 = 1/((2:ℝ)^s)^13 := by
    rw [one_div, inv_pow, Nat.mul_comm 16 s, pow_mul, inv_mul_eq_div,
      div_eq_div_iff (by positivity) (by positivity),← pow_add]
    norm_num
  unfold sampleLoss
  rw [← mul_pow]
  have hl := pow_le_pow_left₀ (by positivity) hb (16*s)
  have hu := mul_le_mul hl hC' hC (by positivity)
  rw [he] at hu
  rw [show (4:ℝ)/((2:ℝ)^s)^13 = 4 * (1/((2:ℝ)^s)^13) by ring]
  exact mul_le_mul_of_nonneg_left ((div_le_self (by positivity) hd).trans hu) (by norm_num)

variable {V I B : Type*} [Fintype V] [DecidableEq V] [Fintype I] [DecidableEq B]
    {G : SimpleGraph V} [DecidableRel G.Adj]
    {x y : I → V} {right : V → Prop} [DecidablePred right] {b : V → V → B}
    {k : ℕ} {r d D C : ℝ}

variable (H : Host G x y right b k r d D C)
include H

omit [DecidablePred right] [DecidableEq V] in
private lemma Host.sample_nonneg : 0 ≤ sampleLoss k r d D C := by
  have hr : 0 < r := zero_lt_one.trans_le H.rmin
  have hd := H.dpos
  have hD := H.Dpos
  have hC := H.cpos
  unfold sampleLoss
  positivity

private lemma Host.sample_point (g w : V → ℝ)
    (he : (normAdj G ^ k) *ᵥ w = scale G g)
    (hw : w ⬝ᵥ w ≤ (144:ℝ)^k * (C * en univ x y g)) (v : V) :
    (g v)^2 ≤ (4*r*D*(1/d)^2)^k * (144:ℝ)^k * C / d * en univ x y g := by
  have hd := H.dpos
  have hD := H.Dpos
  have hr := zero_lt_one.trans_le H.rmin
  obtain ⟨hs,hz,hm⟩ := norm_adj_bounded G d hd H.lower
  have ha := walk_decay G (normAdj G) k r D (1/d) hr.le hD (by positivity) H.orient
    H.upper hs hz hm w v
  rw [he,scale] at ha
  simp only [mul_pow,Real.sq_sqrt (Nat.cast_nonneg _)] at ha
  rw [div_mul_eq_mul_div,le_div_iff₀ hd,mul_comm (g v ^ 2)]
  exact (mul_le_mul_of_nonneg_right (H.lower v) (sq_nonneg _)).trans
    (ha.trans ((mul_le_mul_of_nonneg_left hw (by positivity)).trans_eq (by ring)))

/-- A single edge-coordinate projector for every function in the band. -/
theorem Host.sample_projector [DecidableEq I] :
    ∃ L P, Band G L ∧
      (P : Matrix I I ℝ)ᵀ = P ∧ (∀ i, ∃ f, P i = grad x y (L f)) ∧
      (∀ f, P *ᵥ grad x y (L f) = grad x y (L f)) ∧
      (∀ i, ∑ t, (P i t)^2 ≤ sampleLoss k r d D C) ∧
      (∀ v : I → ℝ, ∑ i, ((P *ᵥ v) i)^2 ≤ v ⬝ᵥ v) := by
  obtain ⟨L,h,hinv⟩ := get_band G H.positive
  have hedge (f : V → ℝ) (i : I) : (grad x y (L f) i)^2 ≤
      sampleLoss k r d D C * en univ x y (L f) := by
    obtain ⟨a,ha⟩ := H.gap (L f)
    let g := fun v => L f v - a
    obtain ⟨w,hw,hn⟩ := hinv k f a
    have he : en univ x y g = en univ x y (L f) := by
      apply sum_congr rfl
      intro e _
      simp only [g]
      ring
    have hvol : scale G g ⬝ᵥ scale G g ≤ C * en univ x y g := by
      rw [← (H.norm g).1,he]; exact ha
    have hb := H.sample_point g w hw (hn.trans (mul_le_mul_of_nonneg_left hvol (by positivity)))
    have hi : grad x y (L f) i = g (x i) - g (y i) := by
      simp only [grad,g]
      ring
    rw [hi,← he]
    unfold sampleLoss
    linarith only [hb (x i),hb (y i),sq_nonneg (g (x i)+g (y i))]

  let T := fun f => grad x y (L f)
  have ht (f g : V → ℝ) (a : ℝ) : T (f-a • g) = T f - a • T g := by
    funext i
    simp only [T,grad,h.lin,Pi.sub_apply,Pi.smul_apply,smul_eq_mul]
    ring
  have he (f : V → ℝ) : en univ x y (L f) = T f ⬝ᵥ T f := by
    simp only [en,T,grad,dotProduct,sq]
  obtain ⟨P,hp⟩ := low_frame T ht _ H.sample_nonneg (fun f i => by rw [← he]; exact hedge f i)
  exact ⟨L,P,h,hp⟩

#print axioms sampleLoss_le
#print axioms Host.sample_projector
end
end Erdos585.Bands
