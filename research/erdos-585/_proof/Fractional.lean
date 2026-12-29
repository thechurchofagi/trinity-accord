/- Apache-2.0. Local redistribution of the row deficits.
   This is a fractional insertion into the complement of the pool. -/
import UniformPool
import PoolControl
import RouteLoad
import ExtendLoad

namespace Erdos585.Common
open Energy Rademacher Finset SimpleGraph
noncomputable section
variable {V : Type*} [Fintype V] [DecidableEq V]
    {B : Type*} [DecidableEq B] {G : SimpleGraph V} [DecidableRel G.Adj]
    {x y : Sym2 V → V} {right : V → Prop} [DecidablePred right] {b : V → V → B}
    {F : Finset (Sym2 V)} {m : ℕ} {D C : ℝ} {U : Finset V}

def restore (F : Finset (Sym2 V)) (x y : Sym2 V → V)
    (right : V → Prop) [DecidablePred right] (D : ℝ) (a : V → ℝ) (v : V) :=
  side right v * (D * a v) / degAt F x y v

def corrected (F : Finset (Sym2 V)) (x y : Sym2 V → V)
    (right : V → Prop) [DecidablePred right] (U : Finset V) (D : ℝ) (a : V → ℝ) :=
  eraseSource F x y right U D - step F x y (restore F x y right D a)

def Fraction (F : Finset (Sym2 V)) (x y : Sym2 V → V)
    (right : V → Prop) [DecidablePred right] (U : Finset V) (D : ℝ) (a : V → ℝ) :=
  (∀ v, 0 ≤ a v ∧ a v ≤ bit U v) ∧
  ∀ T, |load F x y (corrected F x y right U D a) (bit T)| ≤
    300*slack D * cut F x y T

theorem fractional_pool (H : Near G x y right b F m D C)
    (hd : (2:ℝ)^3000 ≤ D) (hp : Pool F x y right U D C)
    (hl : LowPool F x y U D) (hur : UniformPool F x y right U D) :
    ∃ a, Fraction F x y right U D a := by
  classical
  obtain ⟨k,hk,ht⟩ := hur
  obtain ⟨_,_,_,M⟩ := hp.2.1
  obtain ⟨hs₀,hs₁,hs₂,_⟩ := slack_rate hd
  let Dv := degAt F x y
  let z₀ := eraseSource F x y right U D
  let t (v : V) := -side right v * z₀ v - k
  let N := neighborSum F x y (bit U)
  let c (v : V) := Dv v * t v / N v
  let p := neighborSum F x y c
  let a (v : V) := bit U v * p v / D
  let Y := restore F x y right D a
  let z := corrected F x y right U D a
  let R (v : V) := -side right v * t v
  have hD := M.pos
  have hDv (v) : 0 < Dv v := M.positive v
  have hN (v) : 0 < N v := lt_of_lt_of_le (by have := hDv v; unfold Dv at this; positivity) (hp.1 v).1
  have hc (v) : 0 ≤ c v ∧ c v ≤ 1/2 := by
    refine ⟨div_nonneg (mul_nonneg (hDv v).le (ht v).1) (hN v).le,?_⟩
    unfold c
    rw [div_le_iff₀ (hN v)]
    apply (mul_le_mul_of_nonneg_left (ht v).2 (hDv v).le).trans
    unfold N Dv
    linarith only [(hp.1 v).1]
  have hP (v) : 0 ≤ p v ∧ p v ≤ 1/2 * Dv v := by
    unfold p Dv
    rw [H.neighborSum_eq,H.degree_eq]
    refine ⟨sum_nonneg fun i _ => (hc i).1,?_⟩
    apply (sum_le_sum (s:=(Split.sub F).neighborFinset v) fun i _ => (hc i).2).trans
    rw [sum_const,nsmul_eq_mul,card_neighborFinset_eq_degree,mul_comm]
  have hb (v : V) : 0 ≤ bit U v := by unfold bit; split <;> norm_num
  have hs (v : V) : |side right v| = 1 := by unfold side; split <;> norm_num
  have hY (v) : Dv v * Y v = side right v * bit U v * p v := by
    have hv := hDv v
    dsimp only [Y,restore,a,Dv]
    unfold Dv at hv
    field_simp
  have hy (v) : |Y v| ≤ 1/2 * bit U v := by
    apply le_of_mul_le_mul_left _ (hDv v)
    rw [← abs_of_pos (hDv v),← abs_mul,hY,abs_mul,abs_mul,hs,abs_of_nonneg (hb v),
      abs_of_nonneg (hP v).1,abs_of_pos (hDv v),one_mul]
    exact (mul_le_mul_of_nonneg_left (hP v).2 (hb v)).trans_eq (by ring)
  have hr (v) : Dv v * R v = -side right v * c v * N v := by
    rw [show c v = Dv v * t v / N v from rfl,mul_assoc _ (_ / _) _,div_mul_cancel₀ _ (hN v).ne']
    unfold R; ring
  have heq (v) : z₀ v = -side right v*k + R v := by
    unfold R t
    unfold side
    split <;> ring
  have hz (v) : Dv v * z v = -side right v*k*Dv v + Dv v * R v - neighborSum F x y Y v := by
    change Dv v * (z₀ v - neighborSum F x y Y v / Dv v) = _
    rw [mul_sub,mul_div_cancel₀ _ (hDv v).ne',heq]; ring
  have hzy (v) : |neighborSum F x y Y v| ≤ 1/2 * N v := by
    unfold N
    rw [H.neighborSum_eq,H.neighborSum_eq,mul_sum]
    exact (abs_sum_le_sum_abs _ _).trans (sum_le_sum fun i _ => hy i)
  have hzz (v) : |z v| ≤ 4 * slack D := by
    have hv := hDv v
    have hh : |neighborSum F x y Y v / Dv v| ≤ 1/2 * sparse D := by
      rw [abs_div,abs_of_pos hv,div_le_iff₀ hv]
      exact (hzy v).trans ((mul_le_mul_of_nonneg_left (hp.1 v).2
        (by norm_num : (0:ℝ) ≤ 1/2)).trans_eq (mul_assoc _ _ _).symm)
    change |z₀ v - neighborSum F x y Y v / Dv v| ≤ _
    rw [heq]
    apply (abs_sub _ _).trans
    apply (add_le_add (abs_add_le _ _) hh).trans
    have ht' : |t v| ≤ sparse D := by
      rw [abs_of_nonneg (show 0 ≤ t v from (ht v).1)]
      exact (ht v).2.trans (le_mul_of_one_le_left (by positivity) (by norm_num))
    unfold R
    rw [abs_mul,abs_mul,abs_neg,hs]
    linarith only [hk,ht',hs₀,hs₁]
  refine ⟨a,?_,?_⟩
  · intro v
    have hh : 1/2*Dv v ≤ D := by
      have he : Dv v - D ≤ sparse D/2 * D := (abs_le.mp (M.degree v)).2
      linarith only [he,mul_le_mul_of_nonneg_right M.small hD.le,hD]
    exact ⟨div_nonneg (mul_nonneg (hb v) (hP v).1) hD.le,
      (div_le_iff₀ hD).mpr (mul_le_mul_of_nonneg_left ((hP v).2.trans hh) (hb v))⟩
  exact extend_load (hp.all_control hd hl) hs₂ z hzz
    (route_load M.sides c (fun v => (abs_of_nonneg (hc v).1).trans_le (hc v).2)
      k (slack D) (hk.trans (hs₁.trans (le_mul_of_one_le_left (hs₀.trans hs₁)
        (by norm_num)))) R Y z hr hY hy hz)

#print axioms fractional_pool
end
end Erdos585.Common
