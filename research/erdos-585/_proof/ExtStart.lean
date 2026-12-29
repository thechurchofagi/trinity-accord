/- Apache-2.0. Deletion and the first invariant for the ambient sampler. -/
import ExtThin
import ExtScale
import ExtDelete

namespace Erdos585.Link
open Common Extra Bands Finset
noncomputable section
variable {V : Type} [Fintype V] [DecidableEq V] {H : SimpleGraph V} [DecidableRel H.Adj]
    {B : Finset V} {d C T η δ : ℝ} {g n : ℕ}

/-- The two smallness tests on the forbidden set. The energy on the right
    counts each undirected edge once. -/
def Avoid (H : SimpleGraph V) [DecidableRel H.Adj] (B : Finset V) (η : ℝ) : Prop :=
  (∀ v, load (W H v) B ≤ η) ∧
  ∃ L, Band H L ∧ ∀ f, zoneMass H B (L f) ≤
    η * ((∑ v, ∑ w ∈ H.neighborFinset v, (L f v - L f w)^2)/2)

theorem start_good [Nonempty V] (a : HamInput H d C T g) (hd : 2^400 ≤ d) (hc : 0 < C)
    (het : 0 ≤ η) (hsm : η ≤ 1/10000) (he : η ≤ tol n/4)
    (hd' : (4/tol n)^40 ≤ d) (hB : Avoid H B η) :
    Good H (univ \ B) d (tol n) (2*C) T := by
  obtain ⟨hb,L,hL,hl⟩ := hB
  obtain ⟨p,inst,hs,hp⟩ := a.2.2.1
  have hd₀ : 0 < d := lt_of_lt_of_le (by positivity) hd
  have hpos (i) : 0 < H.degree i :=
    Nat.cast_pos.mp (lt_of_lt_of_le (by positivity) (pool_degrees a hd i).1)
  have hr := start_rows a hd (tol_pos n) (tol_le n) (tau_scale (tol_pos n) hd')
    (B:=B) (fun v => (hb v).trans he)
  refine ⟨?_,hr,p ∘ Subtype.val,inferInstance,fun i j hij => hs _ _ hij,?_⟩
  · obtain ⟨v⟩ := ‹Nonempty V›
    have hx := lt_of_lt_of_le (mul_pos
      (by linarith only [tol_le n] : 0 < 1-tol n) hd₀) (hr v).1
    exact (card_pos.mp (Nat.cast_pos.mp hx)).mono inter_subset_right
  · rw [mul_assoc]
    apply delete_gap H B p L (by positivity) hs hpos hp hL het hsm hb
    intro f
    simpa only [energy_twice H p hs,mul_div_cancel_left₀ _ (by norm_num : (2:ℝ) ≠ 0),
      baseEn] using hl f

omit [DecidableEq V] in
set_option maxRecDepth 6000 in
theorem ambient_col (a : HamInput H d C T g) (hd : 2^400 ≤ d)
    (hs : ((2:ℝ)^n)^2 ≤ d) (v : V) : (H.degree v:ℝ) ≤ (2*(d/2^n))^2 := by
  have hd₀ : 0 < d := lt_of_lt_of_le (by positivity) hd
  apply (pool_degrees a hd v).2.trans
  rw [mul_pow,div_pow,← mul_div_assoc,le_div_iff₀ (by positivity)]
  nlinarith only [mul_le_mul_of_nonneg_left hs hd₀.le,sq_nonneg d]

#print axioms start_good
#print axioms ambient_col
end
end Erdos585.Link
