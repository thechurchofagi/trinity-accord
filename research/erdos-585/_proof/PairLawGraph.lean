/- Apache-2.0. Index the second matching in the coordinates of a
   prescribed disjoint first matching. Arbitrary common vertex subset. -/
import PairCover
namespace Erdos585.Switching
open SimpleGraph Finset Common
noncomputable section
variable {V W : Type} [Fintype V] [DecidableEq V] [Fintype W] [DecidableEq W]
  [Nonempty W] {H : SimpleGraph V} [DecidableRel H.Adj]
  {J : SimpleGraph W} [DecidableRel J.Adj] {T C D d : ℝ} {g : ℕ}

variable {I : Type} [Fintype I] [DecidableEq I] [Nonempty I]
    {l r : I ↪ W} {p : W → Prop} [DecidablePred p] {w : Sym2 W → ℝ} {h : ℕ}

omit [Nonempty W] in
theorem pair_law_of_graph (e : W ↪ V) (he : ∀ i j, J.Adj i j → H.Adj (e i) (e j))
    (hl : ∀ v, (∃ i, l i = v) ↔ ¬ p v) (hr : ∀ v, (∃ i, r i = v) ↔ p v)
    (hm : ∀ i, H.Adj (e (l i)) (e (r i))) (hx : ∀ i, ¬J.Adj (l i) (r i))
    (hb : ∀ i j, J.Adj i j → (p i ↔ ¬p j)) (hgap : Gap J p (C*T^2))
    (hw : ∀ f ∈ J.edgeFinset, |w f - 1| ≤ 1/2)
    (hs : ∀ v, ∑ v' ∈ J.neighborFinset v, w s(v,v') = D)
    (hn : (Fintype.card V:ℝ) ≤ Real.exp T) (hg : Split.NoShort H g)
    (hd : 16 ≤ d) (hD : 4000000 ≤ D) (hdT : d ≤ T)
    (hcomp : 16*d ≤ D^2) (hc : 0 < C)
    (hT : max (10^16) (max (160*C+1) (1/C)) ≤ T)
    (hg' : (40000/Real.log d + 16) * Real.log T ≤ (g:ℝ))
    (hgh : 4*h+4 ≤ g) :
    ∃ law : Equiv.Perm I → ℝ,
      PairLaw H (l.trans e) (r.trans e) (pairRadius d T) h law (640/D) ∧
      ∀ σ, 0 < law σ ↔ ∀ i, J.Adj (l i) (r (σ i)) := by
  have hD' : 0 < D := by linarith only [hD]
  let P : Matrix I I ℝ := Matrix.of fun i j => edgeP J w D (l i) (r j)
  have hpos (i j : I) : 0 < P i j ↔ J.Adj (l i) (r j) := (edgeP_bounds hD' hw _ _).1
  have hsep (i j : I) : (l.trans e) i ≠ (r.trans e) j := fun h' =>
    (hl _).mp ⟨i,e.injective h'⟩ ((hr _).mp ⟨j,rfl⟩)
  have hh : Split.NoShort H (4*h+4) :=
    fun v z hz => lt_of_le_of_lt hgh (hg v z hz)
  have a : MatchingData H (l.trans e) (r.trans e) P (4/D) (4*(C*T^2))
      (pairRadius d T / 2) (pairSteps C T) := by
    obtain ⟨hrow,hcol⟩ := bip_sums l r hl hr hb (edgeP_rows hD' hs)
    obtain ⟨h₁,h₂⟩ := max_le_iff.mp hT
    obtain ⟨hl',hk⟩ := max_le_iff.mp h₂
    obtain ⟨_,hgir,hbu⟩ := pair_radius_size (by linarith only [hd]) (by linarith only [h₁]) hg'
    obtain ⟨ht,hm',hex,hbt⟩ := pair_steps_size hc (by linarith only [h₁]) hl' hk
    have hn' : (Fintype.card I:ℝ) ≤ Real.exp T :=
      le_trans (Nat.cast_le.mpr (Fintype.card_le_of_injective _ (l.trans e).injective)) hn
    refine ⟨hsep,fun i j hy => he _ _ ((hpos _ _).mp hy),
      fun i j => (edgeP_bounds hD' hw _ _).2.1,hrow,hcol,
      bip_gap l r hl hr hD' hw hs hgap (by positivity),
      fun i z hz => lt_of_le_of_lt (by omega : 4*(pairRadius d T/2)+4 ≤ g) (hg _ z hz),
      by positivity,?_,hm',(half_radius hd hdT).1,ht,?_,
      partner_cost hdT hd hD' hcomp h₁ hbu hbt⟩
    · rw [div_le_iff₀ hD']
      linarith only [hD]
    · exact (mul_le_mul_of_nonneg_left (pow_le_pow_left₀ (by positivity) hn' 2)
         (by norm_num : (0:ℝ) ≤ 32)).trans hex
  obtain ⟨h₁,h₂,h₃⟩ := partner_probability a.pos a.lt_one a.rows a.cols
  have hJ (σ) := (h₃ σ).trans (forall_congr' fun i => hpos i (σ i))
  have step (σ) (hσ : 0 < partnerLaw P σ) (i) := he _ _ ((hJ σ).mp hσ i)
  have flip (σ) (hσ : 0 < partnerLaw P σ) (i) : σ i ≠ i := by
    intro hi
    have hi' := (hJ σ).mp hσ i
    rw [hi] at hi'
    exact hx i hi'
  refine ⟨partnerLaw P,⟨⟨h₁,h₂,by positivity,?_,?_,?_⟩,hsep,hm,hh,step,flip⟩,hJ⟩
  · rw [div_le_iff₀ hD']
    linarith only [hD]
  · intro R S hdis hloc f
    rw [show 640/D = 160*(4/D) by ring]
    exact a.extension f hdis (local_sparse hloc)
  · intro σ τ hσ hτ x
    exact arc_rigid (l.trans e) (r.trans e) hsep hm hh σ (step σ hσ) (flip σ hσ)
      τ (step τ hτ) (flip τ hτ) x le_rfl

#print axioms pair_law_of_graph
end
end Erdos585.Switching
