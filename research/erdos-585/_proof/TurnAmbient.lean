/- Apache-2.0. The scales of Lemma 6.2 suffice for separation. -/
import Lemma81
namespace Erdos585.Separate
open SimpleGraph Finset Switching Wiring Router
variable {V : Type} [Fintype V] [DecidableEq V] {H : SimpleGraph V}
    [DecidableRel H.Adj]
    {A D L W S : Finset V} {Y Y₀ : Ed V} {x v z : V} {b s t h : ℕ}
variable {R : V → Finset V} {q : ℝ} {τ : V → ℕ}
noncomputable section

open Common
variable {I : Type} {l r : I ↪ V} {σ : Equiv.Perm I} {Z : Finset I} {g : ℕ}
    {d T C : ℝ}

def Turns (H : SimpleGraph V) [DecidableRel H.Adj] (W : Finset V) (K : ℝ) :=
  ∀ R : V → Finset V, Related W K R → Separated H W R

def RadiusOK (H : SimpleGraph V) [DecidableRel H.Adj] (d T : ℝ) :=
  let u := pairRadius d T
  2^400 ≤ d ∧ 2 ≤ T ∧ 0 < u ∧ T^10000 ≤ d^u ∧ (Fintype.card V:ℝ) ≤ Real.exp T ∧
  Split.NoShort H (4*(10000000*u)+4) ∧ ∀ i, (H.degree i:ℝ) ≤ 2*d

omit [DecidableEq V] in
lemma radius_ok (a : HamInput H d C T g) (hd : 2^400 ≤ d) (hdT : d ≤ T)
    (hg : 10000000000*(40000/Real.log d + 16) * Real.log T ≤ (g:ℝ)) :
    RadiusOK H d T := by
  let u := pairRadius d T
  have hd16 : 16 ≤ d :=
    le_trans ((show (16:ℝ) ≤ 2^4 by norm_num).trans
      (pow_le_pow_right₀ (by norm_num) (by decide : 4 ≤ 400))) hd
  have hg' : (40000/Real.log d + 16) * Real.log T ≤ (g:ℝ) := by
    linarith only [hg,Nat.cast_nonneg (α:=ℝ) g]
  have hu : 4*(10000000000*u)+4 ≤ g := by
    have hg'' : (40000/Real.log d + 16) * Real.log T ≤ ((g/10000000000:ℕ):ℝ) + 1 := by
      have hx : (g:ℝ) ≤ 10000000000*((g/10000000000:ℕ):ℝ)+10000000000 := by
        exact_mod_cast (show g ≤ 10000000000*(g/10000000000)+10000000000 by omega)
      linarith only [hx,hg]
    have hy := (pair_radius_size (by linarith only [hd16] : 2 ≤ d)
      (by linarith only [hd16,hdT] : 2 ≤ T) (g:=g/10000000000+1)
        (by push_cast; exact hg'')).2.1
    unfold u
    omega
  have h₂ : 2 ≤ d := by linarith only [hd16]
  refine ⟨hd,h₂.trans hdT,(pair_radius_size h₂ (h₂.trans hdT) hg').1,
    pair_radius_lower h₂ (h₂.trans hdT),a.1,?_,fun i => (ham_degrees a hd i).2⟩
  intro i p hp
  have hi := a.2.1 i p hp
  unfold u at hu
  omega

theorem turns_of_ball (ha : RadiusOK H d T)
    (hmin : ∀ i ∈ W, d/2 ≤ (#(H.neighborFinset i ∩ W):ℝ))
    (hcov : BallCover H l r σ Z (d^pairRadius d T) (pairRadius d T))
    (hsep : ∀ i j, l i ≠ r j)
    (hw : ∀ v, v ∈ W ↔ (∃ i, l i = v) ∨ ∃ i, r i = v) :
    Turns H W (d^pairRadius d T) := by
  obtain ⟨hd,ht,hu,hk,hn,hg,hmax⟩ := ha
  intro R hr
  exact lemma81 hd ht hu hk hn hg hmax hmin hcov hsep hw hr

#print axioms radius_ok
#print axioms turns_of_ball
end
end Erdos585.Separate
