/- Apache-2.0. A fixed positive sample density suffices for both
   scales in the two matching walks. -/
import SpanApply
namespace Erdos585.Weave
open Finset SimpleGraph Switching Wiring Separate Common
noncomputable section
variable {I V : Type} [Fintype V] [DecidableEq V]
    {H : SimpleGraph V} [DecidableRel H.Adj] {d C T η δ : ℝ} {u g : ℕ}
    {l r : I ↪ V} {σ : Equiv.Perm I} {Z : Finset I} {U W B : Finset V}
    {p : V → Prop} [DecidablePred p]

def Compatible (d D : ℝ) :=
  4000000 ≤ D ∧ 640^2*d ≤ D^2 ∧ (2/(2*D))^4*d^3 ≤ 1

theorem compatible {q : ℝ} (hq : 0 < q) :
    ∃ M : ℝ, ∀ d : ℝ, M ≤ d → Compatible d (q*d/2/2) := by
  let u := q/2/2
  have hu : 0 < u := by unfold u; positivity
  refine ⟨max (4000000/u) (max (640^2/u^2) (1/u^4)),?_⟩
  intro d hd
  obtain ⟨ha,hb,hc⟩ := (show 4000000/u ≤ d ∧ 640^2/u^2 ≤ d ∧ 1/u^4 ≤ d by
    simpa only [max_le_iff] using hd)
  have hd₀ : 0 < d := lt_of_lt_of_le (by positivity) ha
  rw [show q*d/2/2 = d*u by unfold u; ring]
  rw [div_le_iff₀ hu] at ha
  rw [div_le_iff₀ (by positivity : 0 < u^2)] at hb
  rw [div_le_iff₀ (by positivity : 0 < u^4)] at hc
  refine ⟨ha,?_,?_⟩
  · linarith only [mul_le_mul_of_nonneg_right hb hd₀.le]
  · rw [show (2/(2*(d*u)))^4*d^3 = 1/(d*u^4) by field_simp]
    exact (one_div_le_one_div_of_le (by norm_num) hc).trans_eq (by norm_num)

theorem price {E A : ℝ} (he : 1 ≤ E) :
    ∃ T₀ : ℝ, ∀ T : ℝ, T₀ ≤ T →
      max (10^16) (max (160*A+1) (1/A)) ≤ T ∧ 1 ≤ 4*(E*T^2) ∧ 4*(E*T^2) ≤ T^4 := by
  refine ⟨max (max (10^16) (max (160*A+1) (1/A))) (4*E),?_⟩
  intro T ht
  obtain ⟨hl,hr⟩ := max_le_iff.mp ht
  have hT : 1 ≤ T := by linarith only [he,hr]
  have hx : T ≤ T^2 := le_self_pow₀ hT (by norm_num)
  have h1 := mul_le_mul_of_nonneg_right he (sq_nonneg T)
  refine ⟨hl,by linarith only [h1,hx,hT],?_⟩
  linarith only [mul_le_mul_of_nonneg_right (hr.trans hx) (sq_nonneg T)]

#print axioms compatible
#print axioms price

end
end Erdos585.Weave
