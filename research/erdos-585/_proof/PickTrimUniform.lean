/- Apache-2.0. Adapted for the wider tolerance of the Hamiltonian input. -/
import PickTrimBuffer
/- Adapted from the Apache-2.0 implementation. One-step load of the entire deletion pool. -/
namespace Erdos585.Common
open Energy Finset SimpleGraph
noncomputable section
variable {V : Type*} [Fintype V] [DecidableEq V]
    {B : Type*} [DecidableEq B] {G : SimpleGraph V} [DecidableRel G.Adj]
    {x y : Sym2 V → V} {right : V → Prop} [DecidablePred right] {b : V → V → B}
    {F : Finset (Sym2 V)} {m : ℕ} {D C : ℝ}

def TrimUniformPool (F : Finset (Sym2 V)) (x y : Sym2 V → V)
    (right : V → Prop) [DecidablePred right] (U : Finset V) (D : ℝ) :=
  ∃ k : ℝ, |k| ≤ trim_sparse D ∧
    ∀ v, 0 ≤ -side right v * eraseSource F x y right U D v - k ∧
      -side right v * eraseSource F x y right U D v - k ≤ D^(-(1:ℝ)/48)

theorem TrimNear.uniform_pool [DecidableRel (Split.sub F).Adj]
    (H : TrimNear G x y right b F m D C) (hd : (2:ℝ)^6000 ≤ D)
    {S : Finset V} (hr : Rows (Split.sub F) S (trim_bufferD D)) :
    TrimUniformPool F x y right (univ \ S) D := by
  let J := Split.sub F
  let η := D^(-(1:ℝ)/48)
  let R := trim_bufferD D
  have h1 : 1 ≤ D := (one_le_pow₀ (by norm_num : (1:ℝ) ≤ 2)).trans hd
  have hp := zero_lt_one.trans_le h1
  have hη : 0 < η := Real.rpow_pos_of_pos hp _
  have hδ : η ≤ 1/100 := (trim_deletion_rate_small hd).trans (by norm_num)
  have hR : R = (1+8*η)*D := rfl
  have hrD : D ≤ R := le_mul_of_one_le_left hp.le (le_add_of_nonneg_right (by positivity))
  have hrp := hp.trans_le hrD
  have hc : R^(-(1:ℝ)/16) ≤ η/2 := by
    apply (Real.rpow_le_rpow_of_nonpos hp hrD (by norm_num : -(1:ℝ)/16 ≤ 0)).trans
    have h2 : 2 ≤ D^((1:ℝ)/24) := by
      apply le_trans _ (Real.rpow_le_rpow (by positivity) hd (by norm_num : (0:ℝ) ≤ 1/24))
      rw [← Real.rpow_natCast_mul (by norm_num)]
      exact Real.self_le_rpow_of_one_le (by norm_num) (by norm_num)
    rw [le_div_iff₀ (by norm_num)]
    apply (mul_le_mul_of_nonneg_left h2 (Real.rpow_pos_of_pos hp _).le).trans
    rw [← Real.rpow_add hp,show -(1:ℝ)/16+1/24 = -1/48 by norm_num]
  let k := 1 - D/R - η/2
  have hk : 1-D/R = 8*η/(1+8*η) := by
    rw [hR]; field_simp; ring
  refine ⟨k,?_,?_⟩
  · unfold k
    rw [hk,abs_le]
    change -(32*η) ≤ _ ∧ _ ≤ 32*η
    have h := div_le_self (by positivity : 0 ≤ 8*η)
      (show 1 ≤ 1+8*η by linarith only [hη])
    constructor <;> linarith only [h,hη,show 0 ≤ 8*η/(1+8*η) by positivity]
  intro v
  let N := J.neighborFinset v
  let d := (J.degree v:ℝ)
  let q (i : V) := 1/((J.degree i:ℝ)/R)
  have hdeg (u : V) : |(J.degree u:ℝ)-D| ≤ η/2 *D := by
    rw [← H.degree_eq]; exact H.almost u
  have hpos (u : V) : 0 < (J.degree u:ℝ) := by
    linarith only [(abs_le.mp (hdeg u)).1,mul_le_mul_of_nonneg_right hδ hp.le,hp]
  have hs (i : V) (hi : i ∈ N) : -side right v *
      erasePotential F x y right (univ \ S) D i =
        1 - D/R * (if i ∈ S then q i else 0) := by
    have hside : -side right v*side right i = 1 := by
      have h := H.sub_sides v i ((J.mem_neighborFinset _ _).mp hi)
      by_cases hh : right i <;> simp [side,h,hh]
    rw [erasePotential,← mul_assoc,hside,one_mul,H.degree_eq]
    have hpi := hpos i
    by_cases h : i ∈ S
    · simp only [mem_sdiff,mem_univ,h,not_true_eq_false,and_false,ite_false,ite_true,q]
      change 1-D/(J.degree i:ℝ) = _
      field_simp
    · simp [h]
  have hstep : -side right v * eraseSource F x y right (univ \ S) D v =
      (d - D/R * (∑ i ∈ N.filter (· ∈ S), q i))/d := by
    rw [eraseSource,H.neighborSum_eq,H.degree_eq,← mul_div_assoc,mul_sum]
    rw [sum_congr rfl hs,sum_sub_distrib,← mul_sum,← sum_filter,sum_const, nsmul_eq_mul,mul_one]
    simp only [N,d,card_neighborFinset_eq_degree]
    rfl
  let t := (∑ i ∈ N.filter (· ∈ S), q i)
  have hle : |t-d| ≤ η/2*d := (hr v).trans (mul_le_mul_of_nonneg_right hc (hpos v).le)
  have hh : |(d-D/R*t)/d - (1-D/R)| ≤ η/2 := by
    have hdv : 0 < d := hpos v
    rw [show (d-D/R*t)/d - (1-D/R) = D/R * (d-t)/d by field_simp; ring,
        abs_div,abs_of_pos hdv,abs_mul,abs_of_pos (div_pos hp hrp),abs_sub_comm d,
        div_le_iff₀ hdv]
    exact (mul_le_of_le_one_left (abs_nonneg _) ((div_le_one hrp).mpr hrD)).trans hle
  rw [hstep]
  change 0 ≤ (d-D/R*t)/d - (1-D/R-η/2) ∧ (d-D/R*t)/d - (1-D/R-η/2) ≤ η
  constructor <;> linarith only [(abs_le.mp hh).1,(abs_le.mp hh).2]

#print axioms TrimNear.uniform_pool
end
end Erdos585.Common
namespace Erdos585.Common
open Energy Bands Finset SimpleGraph
noncomputable section
universe u w
variable {V : Type u} [Fintype V] [DecidableEq V]

def TrimPool (F : Finset (Sym2 V)) (x y : Sym2 V → V) (right : V → Prop)
    [DecidablePred right] (U : Finset V) (D C : ℝ) : Prop :=
  (∀ v, (2*D^(-(1:ℝ)/48))*degAt F x y v ≤ neighborSum F x y (bit U) v ∧
    neighborSum F x y (bit U) v ≤ trim_sparse D * degAt F x y v) ∧
  (∃ Z ⊆ U, TrimLocalChoice F x y right Z D) ∧
  ∀ Z ⊆ U, TrimLocalChoice F x y right Z D →
    EraseControl F x y Z (trim_slack D) ∧ Poincare (kept F x y Z) x y (2*C)

def TrimLowPool (F : Finset (Sym2 V)) (x y : Sym2 V → V) (U : Finset V) (D : ℝ) :=
  ∀ Z ⊆ U, ∀ f : V → ℝ, ∃ g : V → ℝ, vol F x y (f-g) ≤ 2 * en F x y f ∧
    en (F \ kept F x y Z) x y g ≤ trim_slack D * en F x y f

end
end Erdos585.Common
