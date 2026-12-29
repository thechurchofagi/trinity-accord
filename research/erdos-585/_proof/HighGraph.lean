/- Apache-2.0. Original graph hypotheses plus large connected discrepancy
   imply the adjacency norm and high-energy conclusions. -/
import LowGraph
import BallMass
import AdjNorm
import Diagonal
import RectReduce

namespace Erdos585.Bands
open Energy Finset SimpleGraph Matrix
noncomputable section
variable {V I B : Type*} [Fintype V] [DecidableEq V] [Fintype I] [DecidableEq B]
    {G : SimpleGraph V} [DecidableRel G.Adj]
    {x y : I → V} {right : V → Prop} [DecidablePred right] {b : V → V → B}
    {k m : ℕ} {r d D C : ℝ}

/-- Only these rectangles need random tests. -/
def Large (x y : I → V) (σ : I → ℝ) (m : ℕ) (α : ℝ) :=
  ∀ S T : Finset V, m < S.card + T.card → Atomic x y S T →
    (bil x y σ (bit S) (bit T))^2 ≤ α^2 * S.card * T.card

namespace Host
variable (H : Host G x y right b k r d D C)
include H

theorem rectangles (σ : I → ℝ) (α : ℝ) (hα : 0 ≤ α)
    (hth : 4*r*D ≤ α^2) (hm : m < 2^k) (hs : ∀i, |σ i| ≤ 1) (hl : Large x y σ m α) :
    Rect x y σ α := by
  have hr := zero_lt_one.trans_le H.rmin
  apply extend_rect x y σ α D (2*r) m hα H.Dpos (by positivity) (by linarith only [hth]) hs
    (cap_boxes G x y H.edges H.inj D H.upper) _ hl
  exact fun S T ht => small_boxes G x y H.edges H.inj k r hr H.orient S T (ht.trans_lt hm)

omit [DecidablePred right] in
lemma cap (α R : ℝ) (hα : 0 ≤ α) (f : V → ℝ) :
    4*α*R^2 * mass univ f ≤ (4*α*R^2/d) * vol univ x y f := by
  have hd := H.dpos
  apply le_trans _ (mul_le_mul_of_nonneg_left (H.volume f).1
    (show 0 ≤ 4*α*R^2/d by positivity))
  exact le_of_eq (by field_simp)

theorem operator (σ : I → ℝ) (α R : ℝ) (hα : 0 ≤ α) (hR : 1 ≤ R)
    (hth : 4*r*D ≤ α^2) (hm : m < 2^k) (hs : ∀i, |σ i| ≤ 1) (hl : Large x y σ m α)
    (v : V → ℝ) :
    (signedAdj x y σ *ᵥ v) ⬝ᵥ (signedAdj x y σ *ᵥ v) ≤
      (2*((6*(4*α*R^2/d)+1/R)*D))^2 * (v ⬝ᵥ v) := by
  have hd := H.dpos
  exact signed_operator x y σ α R _ hα hR (by positivity)
    (H.rectangles σ α hα hth hm hs hl) hs (H.cap α R hα) D H.Dpos (fun f => (H.volume f).2) v

theorem high (σ : I → ℝ) (α R β ξ : ℝ) (hα : 0 ≤ α) (hR : 1 ≤ R)
    (hth : 4*r*D ≤ α^2) (hm : m < 2^k) (hs : ∀i, |σ i| ≤ 1) (hl : Large x y σ m α)
    (hξ : 6*(4*α*R^2/d)+1/R ≤ 2*ξ)
    (hdeg : ∀ v, |∑ i ∈ univ.filter (fun i => x i = v ∨ y i = v), σ i| ≤
      β * ((univ.filter (fun i => x i = v ∨ y i = v)).card : ℝ))
    (f g : V → ℝ) :
    |Sign.Q univ σ (grad x y f - grad x y g)| ≤
      (β + 4*ξ) * vol univ x y (fun v => g v - f v) := by
  apply signed_high x y σ β H.loopless hdeg ξ _ f g
  intro h
  have hd := H.dpos
  apply (peel x y σ α R (4*α*R^2/d) hα hR (by positivity)
    (H.rectangles σ α hα hth hm hs hl) hs (H.cap α R hα) h).trans
  exact mul_le_mul_of_nonneg_right hξ (sum_nonneg fun _ _ => add_nonneg (sq_nonneg _) (sq_nonneg _))

#print axioms rectangles
#print axioms operator
#print axioms high
end Host
end
end Erdos585.Bands
