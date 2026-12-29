/- Apache-2.0. Convert the degree-weighted Poincare estimate to the
   Rayleigh upper bound for the non-lazy simple random walk. -/
import Sequences
open Filter Finset SimpleGraph Asymptotics
namespace Erdos585
open Erdos585.Dense Common Bands
noncomputable section
variable {V : Type} [Fintype V] [DecidableEq V] (G : SimpleGraph V) [DecidableRel G.Adj]

def transition (f : V → ℝ) (v : V) : ℝ :=
  (∑ u ∈ G.neighborFinset v, f u) / (G.degree v:ℝ)

/-- The upper end of the spectrum on the degree-orthogonal complement
    of constants. The negative eigenvalue -1 is allowed. -/
def WalkGap (δ : ℝ) :=
  ∀ f : V → ℝ, ∑ v, (G.degree v:ℝ)*f v = 0 →
    ∑ v, (G.degree v:ℝ)*f v*transition G f v ≤
      (1-δ) * ∑ v, (G.degree v:ℝ)*(f v)^2

variable {p : V → Prop} [DecidablePred p]
theorem walk_energy (hb : ∀ v u, G.Adj v u → (p v ↔ ¬p u))
    (hd : ∀ v, 0 < G.degree v) (f : V → ℝ) :
    (∑ v, (G.degree v:ℝ)*(f v)^2) - (∑ v, (G.degree v:ℝ)*f v*transition G f v) =
      ∑ i : Links G p, (f (leftEnd i)-f (rightEnd i))^2 := by
  obtain ⟨he,hi⟩ := links_exact hb
  rw [← sum_sub_distrib]
  calc
    _ = ∑ v, ∑ u, if G.Adj v u then (f v)^2 - f v*f u else 0 := by
      apply sum_congr rfl
      intro v _
      have hv : (univ.filter (G.Adj v)) = G.neighborFinset v := by ext; simp
      rw [← sum_filter,hv,sum_sub_distrib,sum_const,nsmul_eq_mul,
        card_neighborFinset_eq_degree,← mul_sum,transition]
      have hdv : 0 < (G.degree v : ℝ) := by exact_mod_cast hd v
      field_simp
    _ = _ := by
      rw [sum_oriented G leftEnd rightEnd he hi (fun i => i.property.1.ne)
        (fun v u => (f v)^2 - f v*f u)]
      apply sum_congr rfl
      intro i _
      ring

theorem walk_gap {C T : ℝ} (hc : 0 < C) (ht : 0 < T)
    (hb : ∀ v u, G.Adj v u → (p v ↔ ¬p u)) (hd : ∀ v, 0 < G.degree v)
    (hg : Gap G p (C*T^2)) : WalkGap G (C⁻¹ / T^2) := by
  intro f hf
  obtain ⟨a,ha⟩ := hg f
  have hle : (∑ v, (G.degree v:ℝ)*f v^2) ≤ ∑ v, (G.degree v:ℝ)*(f v-a)^2 := by
    calc
      _ = ∑ v, ((G.degree v:ℝ)*f v^2 - (G.degree v:ℝ)*f v*(2*a)) := by
        rw [sum_sub_distrib,← sum_mul,hf,zero_mul,sub_zero]
      _ ≤ _ := by
        apply sum_le_sum
        intro v _
        linarith only [mul_nonneg (Nat.cast_nonneg (α:=ℝ) (G.degree v)) (sq_nonneg a)]
  rw [← walk_energy G hb hd f] at ha
  have hz := (div_le_iff₀' (by positivity : 0 < C*T^2)).mpr (hle.trans ha)
  rw [show (1-C⁻¹/T^2) * ∑ v, (G.degree v:ℝ)*f v^2 =
    (∑ v, (G.degree v:ℝ)*f v^2) - (∑ v, (G.degree v:ℝ)*f v^2) / (C*T^2) by
      rw [div_eq_mul_inv,div_eq_mul_inv,mul_inv]; ring]
  exact le_sub_comm.mp hz

#print axioms walk_energy
#print axioms walk_gap
end
end Erdos585
