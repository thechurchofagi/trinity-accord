/- Apache-2.0. Simultaneous signing under a finite leverage budget. -/
import MatrixMoment
import SelectWord
import FrameEval
import Projection
import Leverage
import PairAtoms

open Finset Matrix
namespace Erdos585.Rademacher
open Energy
noncomputable section
variable {V I B : Type*} [Fintype I] [DecidableEq I] [DecidableEq V] [DecidableEq B]

/-- The host has all edges indexed by I, oriented from x to y.
The block label may include the right endpoint. -/
def Simultaneous (x y : I → V) (F : Finset I) (b : I → B) (ε β : ℝ) (σ : I → ℝ) : Prop :=
  (∀ i ∈ F, |σ i| = 1) ∧ (∀ i, i ∉ F → σ i = 0) ∧
  (∀ c, |∑ i ∈ F.filter (fun i => b i = c), σ i| ≤ 1) ∧
  (∀ v, |∑ i ∈ F.filter (fun i => x i = v ∨ y i = v), σ i| ≤
    β * ((univ.filter (fun i => x i = v ∨ y i = v)).card : ℝ)) ∧
  (∀ f : V → ℝ, |∑ i ∈ F, σ i * (grad x y f i)^2| ≤ ε * en univ x y f) ∧
  (∀ S : Finset V, |∑ i ∈ F, σ i * grad x y (bit S) i| ≤ β * cut univ x y S)

def Budget (m k : ℕ) (L ε β : ℝ) : Prop :=
  (m : ℝ) * ((2*(↑(2^k : ℕ) : ℝ))*(2*L))^(2^k : ℕ) < (min ε β)^(2*2^k : ℕ) / 2

variable [Fintype V]

/-- This version only needs a bound on edge leverage, no randomness hypotheses. -/
theorem signing_of_leverage (x y : I → V) (F : Finset I) (b : I → B) (ε β L : ℝ) (k : ℕ)
    (he : 0 < ε) (hb : 0 < β) (hL : 0 ≤ L)
    (hs : ∀ v, (∀ i, x i ≠ v) ∨ (∀ i, y i ≠ v))
    (hl : ∀ (f : V → ℝ) i, (grad x y f i)^2 ≤ L * en univ x y f)
    (hcost : Budget (Fintype.card I) k L ε β) :
    ∃ σ, Simultaneous x y F b ε β σ := by
  obtain ⟨P,hP,hg,hf⟩ := gradient_projection x y
  obtain ⟨hr,hc,hv⟩ := frame_bounds P x y L hL hP hg hf hl F
  obtain ⟨a,t,ha,hz,ht,hb'⟩ := pair_atoms F b
  have hv' := atom_variance P F a t L hL ha ht hr hv
  have hm := matrix_moment _ (atom_transpose P F a t) (2*L) (by positivity) hv' (2^k)
  obtain ⟨w,hw,hw'⟩ := select_word _ (route P F a t) k (2*L) ε β (by positivity) he hb
    (series_symm _ (atom_transpose P F a t)) (fun r => route_variance P F a t L ha ht r (hc r))
    hm hcost
  have hp : ∀ f : V → ℝ, ∀ i ∈ F, (P *ᵥ grad x y f) i = grad x y f i :=
    fun f i _ => congrFun (hf f) i
  refine ⟨fun i => a i * sgn w (t i), ?_, ?_, hb' w,
      route_degree P F a t w x y β hp hw' hs, ?_, route_cut P F a t w x y β hp hw'⟩
  · intro i hi
    rw [abs_mul, ha i hi,one_mul]
    unfold sgn
    split <;> norm_num
  · intro i hi
    simp only [hz i hi,zero_mul]
  · intro f
    have hh := hw (grad x y f)
    unfold series at hh
    rw [atom_eval,hf] at hh
    simpa only [en,grad,dotProduct,sq] using hh

/-- An entirely graph-theoretic sufficient condition, with explicit size restriction. -/
theorem signing_of_poincare (x y : I → V) (F : Finset I) (b : I → B) (ε β C d : ℝ) (k : ℕ)
    (he : 0 < ε) (hb : 0 < β) (hC : 0 ≤ C) (hd : 0 < d)
    (hs : ∀ v, (∀ i, x i ≠ v) ∨ (∀ i, y i ≠ v))
    (hdeg : ∀ v, d ≤ ((univ.filter (fun i => x i = v ∨ y i = v)).card : ℝ))
    (hp : Poincare univ x y C)
    (hcost : Budget (Fintype.card I) k (4*C/d) ε β) :
    ∃ σ, Simultaneous x y F b ε β σ :=
  signing_of_leverage x y F b ε β (4*C/d) k he hb (by positivity) hs
    (leverage_of_poincare x y C d hd hdeg hp) hcost

#print axioms signing_of_leverage
#print axioms signing_of_poincare
end
end Erdos585.Rademacher
