/- Apache-2.0. Deterministic transfer of (P) and (B) for bipartite edge splits.
   The sign-flip identity recovers volume from the edge form. -/
import GraphCore
import Sign
import GraphSplit

open Finset
namespace Erdos585.Energy
noncomputable section
variable {V I : Type*} {F R : Finset I} {x y : I → V} {p : V → ℝ}
    {C D γ η : ℝ}

def Sides (F : Finset I) (x y : I → V) (p : V → ℝ) : Prop :=
  ∀ i ∈ F, p (x i) = 1 ∧ p (y i) = -1

def grad (x y : I → V) (f : V → ℝ) : I → ℝ := fun i => f (x i) - f (y i)

/-- The two-sided estimate on every real test function for a single fixed R. -/
def Spectral (F R : Finset I) (x y : I → V) : Prop :=
  ∀ f : V → ℝ, |2 * en R x y f - en F x y f| ≤ (1/1000 : ℝ) * en F x y f

lemma en_pos (F : Finset I) (x y : I → V) (f : V → ℝ) :
    0 ≤ en F x y f := sum_nonneg fun _ _ => sq_nonneg _

lemma flip (h : Sides F x y p) (f : V → ℝ) :
    en F x y f + en F x y (fun v => p v * f v) = 2 * vol F x y f := by
  unfold en vol
  rw [← sum_add_distrib,mul_sum]
  apply sum_congr rfl
  intro i hi
  dsimp only
  rw [(h i hi).1,(h i hi).2]
  ring

lemma Spectral.volume (he : Spectral F R x y) (hs : R ⊆ F)
    (h : Sides F x y p) (f : V → ℝ) :
    |2 * vol R x y f - vol F x y f| ≤ (1/1000 : ℝ) * vol F x y f := by
  have h₁ := abs_le.mp (he f)
  have h₂ := abs_le.mp (he (fun v => p v * f v))
  have hf := flip h f
  have hr := flip (F := R) (x := x) (y := y) (p := p) (fun i hi => h i (hs hi)) f
  rw [abs_le]
  constructor <;> linarith only [h₁.1,h₁.2,h₂.1,h₂.2,hf,hr]

theorem Spectral.transfer (he : Spectral F R x y) (hs : R ⊆ F)
    (h : Sides F x y p) (hC : 0 ≤ C) (hp : Poincare F x y C) :
    Poincare R x y (1001/999 * C) := by
  intro f
  obtain ⟨a,ha⟩ := hp f
  refine ⟨a,?_⟩
  have hu := (abs_le.mp (he.volume hs h (fun v => f v - a))).2
  have hl := mul_le_mul_of_nonneg_left (abs_le.mp (he f)).1 hC
  linarith only [hu,hl,ha]

variable [DecidableEq V]

def flow (F : Finset I) (x y : I → V) (B : Finset V) : ℝ :=
  ∑ i ∈ F, (bit B (x i) - bit B (y i))

/-- B is tested on subsets of the actual common vertex set A. -/
def Balance (F : Finset I) (x y : I → V) (A : Finset V) (p : V → ℝ) (D γ : ℝ) : Prop :=
  ∀ B ⊆ A, |flow F x y B - D * ∑ v ∈ B, p v| ≤ γ * cut F x y B

def FlowError (F R : Finset I) (x y : I → V) (A : Finset V) (η : ℝ) : Prop :=
  ∀ B ⊆ A, |2 * flow R x y B - flow F x y B| ≤ η * cut F x y B

variable {A : Finset V}
lemma cut_bit (F : Finset I) (x y : I → V) (B : Finset V) :
    en F x y (bit B) = cut F x y B := by
  apply sum_congr rfl
  intro i _
  by_cases h : x i ∈ B <;> by_cases g : y i ∈ B <;> norm_num [bit,h,g]

theorem Spectral.balance (he : Spectral F R x y) (herr : FlowError F R x y A η)
    (hb : Balance F x y A p D γ) (hg : 0 ≤ γ + η) :
    Balance R x y A p (D/2) (1000/999 * (γ+η)) := by
  intro B hB
  have ht := (abs_le.mp (he (bit B))).1
  rw [cut_bit,cut_bit] at ht
  have h₁ := mul_le_mul_of_nonneg_left ht hg
  have h₂ := abs_le.mp (hb B hB)
  have h₃ := abs_le.mp (herr B hB)
  rw [abs_le]
  constructor <;> linarith only [h₁,h₂.1,h₂.2,h₃.1,h₃.2]

variable [DecidableEq I]
omit [DecidableEq V] in
lemma Spectral.other (he : Spectral F R x y) (hs : R ⊆ F) :
    Spectral F (F \ R) x y := by
  intro f
  have hadd : en (F \ R) x y f + en R x y f = en F x y f := sum_sdiff hs
  rw [show 2 * en (F \ R) x y f - en F x y f = -(2 * en R x y f - en F x y f)
        by linarith only [hadd],abs_neg]
  exact he f

lemma FlowError.other (he : FlowError F R x y A η) (hs : R ⊆ F) :
    FlowError F (F \ R) x y A η := by
  intro B hB
  have hadd : flow (F \ R) x y B + flow R x y B = flow F x y B := sum_sdiff hs
  rw [show 2 * flow (F \ R) x y B - flow F x y B = -(2 * flow R x y B - flow F x y B)
        by linarith only [hadd],abs_neg]
  exact he B hB

/-- A deterministic condition on one signing, with the frequency decomposition
    allowed to depend on f. It is not an existence claim for such a signing. -/
def Estimates (F R : Finset I) (x y : I → V) : Prop :=
  ∃ (σ : I → ℝ) (β ξ : ℝ), (∀ i ∈ R, σ i = 1) ∧ (∀ i ∈ F \ R, σ i = -1) ∧
    0 ≤ β ∧ 0 ≤ ξ ∧ 4 * β + 8 * ξ ≤ 1/1000 ∧
    ∀ f : V → ℝ, ∃ (u v : I → ℝ) (N : ℝ),
      grad x y f = u + v ∧ 0 ≤ N ∧ N ≤ 2 * Sign.Eop F v ∧
      Sign.Eop F (u + v) = Sign.Eop F u + Sign.Eop F v ∧
      |Sign.Q F σ u| ≤ β * Sign.Eop F u ∧ |Sign.Q F σ v| ≤ (β + 4 * ξ) * N ∧
      (Sign.M F σ u v)^2 ≤ β^2 * N * Sign.Eop F u

omit [DecidableEq V] in
theorem Estimates.spectral (h : Estimates F R x y) (hs : R ⊆ F) : Spectral F R x y := by
  obtain ⟨σ,β,ξ,hp,hn,hβ,hξ,hsmall,hf⟩ := h
  intro f
  obtain ⟨u,v,N,hu,hN,hv,hadd,hl,hh,hm⟩ := hf f
  change |2 * Sign.Eop R (grad x y f) - Sign.Eop F (grad x y f)| ≤
    1/1000 * Sign.Eop F (grad x y f)
  rw [hu,← Sign.Q_eq_twice_sub hs hp hn]
  exact (Sign.low_high_bound hβ hξ hN hv hadd hl hh hm).trans
    (mul_le_mul_of_nonneg_right hsmall (Sign.Eop_nonneg F _))

#print axioms Spectral.transfer
#print axioms Spectral.balance
#print axioms Estimates.spectral
end
end Erdos585.Energy
