/- Apache-2.0. One state for every node of the bisection tree. -/
import Available
import Joint

namespace Erdos585.Common
open Energy Bands Finset SimpleGraph
noncomputable section
universe u w
variable {V : Type u} {B : Type w} [Fintype V] [DecidableEq V] [DecidableEq B]
    {G : SimpleGraph V} [DecidableRel G.Adj]
    {x y : Sym2 V → V} {right : V → Prop} [DecidablePred right] {b : V → V → B}
    {m g₀ : ℕ} {D c C γ : ℝ} {F R : Finset (Sym2 V)}

def side (right : V → Prop) [DecidablePred right] (v : V) : ℝ := if right v then -1 else 1
def tau (D : ℝ) := D^(-(1:ℝ)/40)
def err (D : ℝ) := D^(-(1:ℝ)/20)

def Cycles (G : SimpleGraph V) (right : V → Prop) (b : V → V → B) (g₀ : ℕ) :=
  ∀ v, right v → ∀ p : G.Walk v v, p.IsCycle → p.length ≤ g₀ →
    ∀ a z, s(v,a) ∈ p.edges → s(v,z) ∈ p.edges → b v a = b v z

structure State (G : SimpleGraph V) [DecidableRel G.Adj] (x y : Sym2 V → V)
    (right : V → Prop) [DecidablePred right] (b : V → V → B)
    (F : Finset (Sym2 V)) (m : ℕ) (D C : ℝ) : Prop where
  sub : F ⊆ G.edgeFinset
  ends : ∀ i∈F, s(x i,y i) = i
  sides : ∀ i∈F, ¬right (x i) ∧ right (y i)
  size : ∀ j, Split.deg F (blockOf x y b) j ≤ m
  gap : Poincare F x y C
  bal : Balance F x y univ (side right) D (tau D)

lemma tau_sq (hd : 0 < D) : err D = tau D ^ 2 := by
  unfold tau err
  rw [← Real.rpow_mul_natCast hd.le]
  norm_num

lemma tau_small (hd : (2:ℝ)^400 ≤ D) : tau D ≤ 1/1024 := by
  have h : 0 < D := lt_of_lt_of_le (by positivity) hd
  unfold tau
  rw [neg_div,Real.rpow_neg h.le,← one_div]
  apply one_div_le_one_div_of_le (by norm_num)
  apply le_trans _ (Real.rpow_le_rpow (by norm_num) hd (by norm_num : (0:ℝ) ≤ 1/40))
  rw [← Real.rpow_natCast_mul (by norm_num)]
  norm_num

lemma tau_half (hd : (2:ℝ)^400 ≤ D) : 1000/999 * (tau D + err D) ≤ tau (D/2) := by
  have hp : 0 < D := lt_of_lt_of_le (by positivity) hd
  have h₁ : (101:ℝ)/100 ≤ 2^((1:ℝ)/40) := by
    apply (pow_le_pow_iff_left₀ (by norm_num) (by positivity) (by decide : 40 ≠ 0)).mp
    rw [← Real.rpow_mul_natCast (by norm_num)]
    norm_num
  have h₂ : tau (D/2) = tau D * 2^((1:ℝ)/40) := by
    unfold tau
    rw [Real.div_rpow hp.le (by norm_num),neg_div,Real.rpow_neg (by norm_num : (0:ℝ) ≤ 2), div_inv_eq_mul]
  have ht : 0 ≤ tau D := by unfold tau; positivity
  rw [h₂,tau_sq hp]
  apply le_trans _ (mul_le_mul_of_nonneg_left h₁ ht)
  nlinarith only [ht,mul_le_mul_of_nonneg_left (tau_small hd) ht]

lemma State.oriented (H : State G x y right b F m D C) : Sides F x y (side right) := by
  intro i hi
  simp [side,(H.sides i hi).1,(H.sides i hi).2]

omit [Fintype V] in
lemma side_flow (hs : Sides F x y (side right)) (v : V) :
    flow F x y {v} = side right v * vol F x y (bit {v}) ∧
    cut F x y {v} = vol F x y (bit {v}) := by
  unfold flow vol cut
  rw [mul_sum]
  constructor <;> apply sum_congr rfl <;> intro i hi <;>
    have h := hs i hi <;>
    by_cases hx : x i = v <;> by_cases hy : y i = v <;>
    simp [bit,hx,hy] at h ⊢ <;> linarith


lemma State.degrees (H : State G x y right b F m D C) (hd : (2:ℝ)^400 ≤ D) (v : V) :
    D/4 ≤ vol F x y (bit {v}) ∧ vol F x y (bit {v}) ≤ 4*D := by
  have h := H.bal {v} (subset_univ _)
  obtain ⟨hf,hc⟩ := side_flow H.oriented v
  rw [hf,hc,sum_singleton,mul_comm D,← mul_sub,abs_mul,
    show |side right v| = 1 by unfold side; split <;> norm_num,one_mul] at h
  have hv : 0 ≤ vol F x y (bit {v}) := sum_nonneg fun _ _ => add_nonneg (sq_nonneg _) (sq_nonneg _)
  have h' := abs_le.mp (h.trans (mul_le_mul_of_nonneg_right (tau_small hd) hv))
  constructor <;> linarith only [h'.1,h'.2,hv]

lemma State.nonempty [Nonempty V] (H : State G x y right b F m D C)
    (hd : (2:ℝ)^400 ≤ D) : F.Nonempty := by
  have h := (H.degrees hd (Classical.arbitrary V)).1
  have hp : 0 < D := lt_of_lt_of_le (by positivity) hd
  by_contra! hf
  simp [hf,vol] at h
  exact (by positivity : 0 < D/4).not_ge h

lemma State.child (H : State G x y right b F (2*m) D C) (hd : (2:ℝ)^400 ≤ D)
    (hc : 0 ≤ C) (hr : R ⊆ F) (hs : Spectral F R x y) (hf : FlowError F R x y univ (err D))
    (hb : ∀ j, Split.deg R (blockOf x y b) j ≤ m) :
    State G x y right b R m (D/2) (1001/999*C) := by
  refine ⟨hr.trans H.sub, fun i hi => H.ends i (hr hi), fun i hi => H.sides i (hr hi), hb,
    hs.transfer hr H.oriented hc H.gap, ?_⟩
  intro S hS
  have hD : 0 < D := lt_of_lt_of_le (by positivity) hd
  exact (hs.balance hf H.bal (by unfold tau err; positivity) S hS).trans
    (mul_le_mul_of_nonneg_right (tau_half hd) (sum_nonneg fun _ _ => abs_nonneg _))

#print axioms tau_half
#print axioms State.degrees
#print axioms State.child
end
end Erdos585.Common
