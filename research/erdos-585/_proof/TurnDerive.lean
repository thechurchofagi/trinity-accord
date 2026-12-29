/- Apache-2.0. Use only the constant cut condition on the remainder,
   together with the previously obtained spectral and degree statements. -/
import TurnHalves
import TurnMate
namespace Erdos585.Separate
open Energy Common SimpleGraph Finset Bands Switching
noncomputable section
variable {V : Type} [Fintype V] [DecidableEq V] {H : SimpleGraph V}
    [DecidableRel H.Adj] {d C T : ℝ} {g : ℕ}
    {p : V → Prop} [DecidablePred p] {x y : Sym2 V → V}

open Wiring Extra
variable {W B U : Finset V} {η δ : ℝ}

def Scales (d C T : ℝ) (g : ℕ) :=
  2^400 ≤ d ∧ d ≤ T ∧ 10000000000*(40000/Real.log d + 16) * Real.log T ≤ (g:ℝ) ∧
    let B := 1001/999*(2*max 1 C)
    max (10^16) (max (160*B+1) (1/B)) ≤ T ∧ SplitRule d (2*max 1 C) T g

theorem scales_large :
    ∃ M : ℝ, ∀ d : ℝ, M ≤ d → ∀ C : ℝ, ∃ A T₀ : ℝ, 0 < A ∧ 1 ≤ T₀ ∧
      ∀ T : ℝ, T₀ ≤ T → ∀ g : ℕ, A*Real.log T ≤ (g:ℝ) → Scales d C T g := by
  obtain ⟨M,hM,hs⟩ := halves
  refine ⟨M,?_⟩
  intro d hd C
  obtain ⟨A,T₀,ha,ht,h⟩ := hs d hd (2*max 1 C) (by positivity)
  let E := 10000000000*(40000/Real.log d + 16)
  let B := 1001/999*(2*max 1 C)
  let L := max (10^16) (max (160*B+1) (1/B))
  refine ⟨max A E,max T₀ (max d L),ha.trans_le (le_max_left ..),ht.trans (le_max_left ..),?_⟩
  intro T hT g hg
  obtain ⟨ht',hdT,hL⟩ := (show T₀ ≤ T ∧ d ≤ T ∧ L ≤ T by simpa only [max_le_iff] using hT)
  rw [max_mul_of_nonneg _ _ (Real.log_nonneg (ht.trans ht')),max_le_iff] at hg
  exact ⟨hM.trans hd,hdT,hg.2,hL,h T ht' g hg.1⟩

theorem supply_of_cut (a : HamInput H d C T g) (hs : Scales d C T g)
    (hgood : Good H W d (1/128) (2*max 1 C) T)
    (hcut : CutOK (H.induce (↑W : Set V)) d) : Supply H W d T := by
  let J := H.induce (↑W : Set V)
  obtain ⟨hd,_,_,hT,rule⟩ := hs
  obtain ⟨hne,_,p,_,hb,hgap⟩ := hgood
  let _ : Nonempty ↥W := hne.to_subtype
  have hn : (Fintype.card ↥W:ℝ) ≤ Real.exp T := by
    rw [Fintype.card_coe]
    exact (Nat.cast_le.mpr (card_le_univ _)).trans a.1
  have hcy : Split.NoShort J g := by
    intro v q hq
    let f : J ↪g H := Embedding.induce (↑W : Set V)
    simpa only [Walk.length_map] using a.2.1 _ (q.map f.toHom) (hq.map f.injective)
  obtain ⟨x,y,F,U,hdis,hF,hU⟩ := rule J p hn hcy hb hgap hcut
  have hd' : 8000000 ≤ d :=
    (show (8000000:ℝ) ≤ 2^24 by norm_num).trans
      ((pow_le_pow_right₀ (by norm_num : (1:ℝ) ≤ 2) (by decide : 24 ≤ 400)).trans hd)
  have hd₀ : 0 < d := by linarith only [hd']
  have herr : 1000/999*(1/20+err d) ≤ 1/2 := by
    rw [tau_sq hd₀]
    have hh : 0 ≤ tau d := by unfold tau; positivity
    have hsq := pow_le_pow_left₀ hh (tau_small hd) 2
    linarith only [hsq]
  have host := paired_loose hb (half_pos hd₀) (by unfold err; positivity) herr hF hU hdis
  refine ⟨d/2,1001/999*(2*max 1 C),host,by positivity,by linarith only [hd'],?_,hT⟩
  nlinarith only [mul_nonneg (sub_nonneg.mpr hd') hd₀.le,hd₀.le]

theorem stage_of_cut {I : Type} {l r : I ↪ V} {σ : Equiv.Perm I} {Z : Finset I}
    (a : HamInput H d C T g) (hs : Scales d C T g)
    (p : V → Prop) [DecidablePred p] (hb : ∀ i j, H.Adj i j → (p i ↔ ¬p j))
    (hleft : Leftover H d C T η δ p U B)
    (hcut : CutOK (H.induce (↑(univ \ (U ∪ B)) : Set V)) d)
    (hcov : WalkCover H l r σ Z (d^pairRadius d T) (pairRadius d T)) :
    Staged H (univ \ (U ∪ B)) p (pairRadius d T) l r σ Z :=
  stage_left a hs.1 hs.2.1 hs.2.2.1 p hb hleft (supply_of_cut a hs hleft.2.2.1 hcut) hcov

#print axioms scales_large
#print axioms supply_of_cut
#print axioms stage_of_cut
end
end Erdos585.Separate
