/- Apache-2.0. Finite reduction with separate low-mode and large-set tests.
   No existence of a word passing any of the tests is assumed. -/
import LocalJoint
import CutTransfer
import WalkVariance
import Signing

open Finset Matrix
namespace Erdos585.Rademacher
open Energy
noncomputable section
variable {V I B J R N Z : Type*} [Fintype I] [DecidableEq I] [DecidableEq V] [DecidableEq B]
    [Fintype J] [DecidableEq J] [Fintype R] [Fintype N] [DecidableEq N]
    [Fintype Z] [DecidableEq Z]

def width (β : ℝ) (i : Fin 3) : ℝ := if i = 0 then β else β^2/2
def form (A : Matrix N N ℝ) (v : N → ℝ) := v ⬝ᵥ (A *ᵥ v)

/-- Tests on one low vector and its associated high part.
    The first matrix measures the signed low energy. The other two
    bound the excess over the allowed mean for mixed energy and smoothed flow. -/
def Comparison (x y : I → V) (β ξ : ℝ) (f g : V → ℝ) (v : N → ℝ)
    (σ : (J → Bool) → I → ℝ) (u : (J → Bool) → V → ℝ)
    (A : Fin 3 → (J → Bool) → Matrix N N ℝ)
    (c : R → J → ℝ) (b : R → ℝ) : Prop :=
  let l := grad x y g
  let h := grad x y f - l
  let H := vol univ x y (fun i => g i - f i)
  en univ x y f = en univ x y g + Sign.Eop univ h ∧
  H ≤ 2 * Sign.Eop univ h ∧ v ⬝ᵥ v = en univ x y g ∧
  ∀ w,
    Sign.Q univ (σ w) l = form (A 0 w) v ∧
    (Sign.M univ (σ w) l h)^2 ≤ H * (β^2/2 * en univ x y g + form (A 1 w) v) ∧
    weighted univ x y (u w) g ≤ β^2/2 * en univ x y g + form (A 2 w) v ∧
    ((∀ r, |∑ j, sgn w j * c r j| ≤ b r) → |Sign.Q univ (σ w) h| ≤ (β+4*ξ)*H)

omit [DecidableEq I] [DecidableEq V] [DecidableEq N] [Fintype R] [DecidableEq J] in
lemma compare_one (x y : I → V) (β ξ : ℝ) (f g : V → ℝ) (v : N → ℝ)
    (σ : (J → Bool) → I → ℝ) (u : (J → Bool) → V → ℝ)
    (A : Fin 3 → (J → Bool) → Matrix N N ℝ) (c : R → J → ℝ) (b : R → ℝ)
    (hb : 0 ≤ β) (hx : 0 ≤ ξ) (h : Comparison x y β ξ f g v σ u A c b)
    (w : J → Bool) (hm : ∀ i, |form (A i w) v| ≤ width β i * (v ⬝ᵥ v))
    (hw : ∀ r, |∑ j, sgn w j * c r j| ≤ b r) :
    |Sign.Q univ (σ w) (grad x y f)| ≤ (4*β+8*ξ) * en univ x y f ∧
    vol univ x y (fun i => g i - f i) ≤ 2 * en univ x y f ∧
    en univ x y g ≤ en univ x y f ∧ weighted univ x y (u w) g ≤ β^2 * en univ x y g := by
  let l := grad x y g
  let r := grad x y f - l
  let H := vol univ x y (fun i => g i - f i)
  have hn : 0 ≤ H := sum_nonneg fun _ _ => add_nonneg (sq_nonneg _) (sq_nonneg _)
  have hg := en_pos univ x y g
  have hr := Sign.Eop_nonneg univ r
  change en univ x y f = en univ x y g + Sign.Eop univ r ∧ H ≤ 2 * Sign.Eop univ r ∧
    v ⬝ᵥ v = en univ x y g ∧ _ at h
  obtain ⟨he,hH,hv,hall⟩ := h
  obtain ⟨h₀,h₁,h₂,h₃⟩ := hall w
  have hl := hm 0
  have hmix := (abs_le.mp (hm 1)).2
  have hwt := (abs_le.mp (hm 2)).2
  simp only [width,hv,show (1:Fin 3) ≠ 0 by decide, ite_false,ite_true,show (2:Fin 3) ≠ 0 by decide] at hl hmix hwt
  refine ⟨?_,?_,?_,?_⟩
  · have heq : l + r = grad x y f := add_sub_cancel _ _
    have hadd : Sign.Eop univ (l+r) = Sign.Eop univ l + Sign.Eop univ r := by
      rw [heq]; exact he
    have hm' : (Sign.M univ (σ w) l r)^2 ≤ β^2 * H * Sign.Eop univ l := by
      apply h₁.trans
      change H * _ ≤ β^2 * H * en univ x y g
      linarith only [mul_le_mul_of_nonneg_left hmix hn]
    rw [← h₀] at hl
    have H' := Sign.low_high_bound hb hx hn hH hadd hl (h₃ hw) hm'
    rw [heq] at H'
    exact H'
  · change H ≤ _
    linarith only [hH,he,hg]
  · linarith only [he,hr]
  · linarith only [h₂,hwt]

omit [DecidableEq I] in
/-- The coefficients, local bounds, comparisons and moment budget are
    deterministic inputs. The word is chosen once before both quantifiers. -/
theorem three_tests (x y : I → V) (F : Finset I) (block : I → B)
    (C β η ξ : ℝ) (σ : (J → Bool) → I → ℝ) (z u r : (J → Bool) → V → ℝ)
    (A : Fin 3 → (J → Bool) → Matrix N N ℝ)
    (c : R → J → ℝ) (b : R → ℝ) (k : Fin 3 → ℕ) (p : R → ℕ) (ρ : Fin 3 → ℝ)
    (hb : 0 < β) (hη : 0 ≤ η) (hs : η ≤ β) (hc : η*C ≤ β) (hx : 0 ≤ ξ)
    (hp : Poincare univ x y C)
    (hsign : ∀ w, (∀ i ∈ F, |σ w i| = 1) ∧ (∀ i, i ∉ F → σ w i = 0) ∧
      (∀ a, |∑ i∈F.filter (fun i => block i = a), σ w i| ≤ 1) ∧
      (∀ v, |∑ i∈F.filter (fun i => x i = v ∨ y i = v), σ w i| ≤
        β * ((univ.filter (fun i => x i = v ∨ y i = v)).card : ℝ)))
    (hz : ∀ w v, |z w v| ≤ β)
    (hdiv : ∀ w f, (∑ i∈F, σ w i * grad x y f i) = load univ x y (z w) f)
    (hpois : ∀ w f, load univ x y (z w) f - load univ x y (r w) f =
      ∑ i, grad x y f i * grad x y (u w) i)
    (hr : ∀ w, (∀ a, |∑ j, sgn w j * c a j| ≤ b a) → ∀ v, |r w v| ≤ η)
    (hcomp : ∀ f, ∃ g v, Comparison x y β ξ f g v σ u A c b)
    (hpos : ∀ a, 0 < b a) (hsym : ∀ i w, (A i w)ᵀ = A i w)
    (hpure : ∀ i, Pure (A i)) (hl : ∀ i, LocalControl (A i) Z (ρ i))
    (hcost : BudgetMany (Fintype.card N) c k p ρ (width β) b) :
    ∃ w, Simultaneous x y F block (4*β+8*ξ) (100*β) (σ w) ∧
      ∀ v, |∑ i∈F.filter (fun i => x i = v ∨ y i = v), σ w i| ≤
        β * ((univ.filter (fun i => x i = v ∨ y i = v)).card : ℝ) := by
  have he (i : Fin 3) : 0 < width β i := by unfold width; split <;> positivity
  obtain ⟨w,hm,hw⟩ := joint_local A c k p ρ _ b he hpos hsym hpure hl hcost
  obtain ⟨ha,h0,hblock,hdeg⟩ := hsign w
  have hit (f : V → ℝ) := fun g v h =>
    compare_one x y β ξ f g v σ u A c b hb.le hx h w (fun i => hm i v) hw
  refine ⟨w,⟨ha,h0,hblock,?_,?_,?_⟩,hdeg⟩
  · intro v
    exact (hdeg v).trans (mul_le_mul_of_nonneg_right (by linarith) (by positivity))
  · intro f
    obtain ⟨g,v,h⟩ := hcomp f
    have hq := (hit f g v h).1
    have hsum : Sign.Q univ (σ w) (grad x y f) =
        ∑ i ∈ F, σ w i * (grad x y f i)^2 := by
      apply (sum_subset (subset_univ F) ?_).symm
      intro i _ hi
      rw [h0 i hi,zero_mul]
    rwa [hsum] at hq
  · apply all_cuts univ F x y (σ w) (z w) (u w) (r w) C β η hb.le hη hs hc hp
      (hz w) (hr w hw) (hdiv w) (hpois w)
    intro f
    obtain ⟨g,v,h⟩ := hcomp f
    exact ⟨g,(hit f g v h).2⟩

#print axioms compare_one
#print axioms three_tests
end
end Erdos585.Rademacher
