/- Apache-2.0. Cover-to-cover form, and the remainder after routing. -/
import SpanInput
import OrderSeparate
namespace Erdos585.Weave
open Finset SimpleGraph Switching Wiring Separate Common
noncomputable section
variable {I V : Type} [Fintype V] [DecidableEq V]
    {H : SimpleGraph V} [DecidableRel H.Adj] {d C T η δ : ℝ} {u g : ℕ}
    {l r : I ↪ V} {σ : Equiv.Perm I} {Z : Finset I} {U W B : Finset V}
    {p : V → Prop} [DecidablePred p]
variable [Fintype I] [DecidableEq I] [Nonempty I]

theorem lemma82_cover {J : Type} {l' r' : J ↪ V} {τ : Equiv.Perm J} {Y : Finset J}
    (ha : RadiusOK H d T) (hT : 100 ≤ T)
    (hb : ∀ i j, H.Adj i j → (p i ↔ ¬p j))
    (hl : ∀ i, ¬p (l i)) (hr : ∀ i, p (r i))
    (hs : ∀ v, v ∈ U ↔ (∃ i, l i = v) ∨ ∃ i, r i = v)
    (hcov : WalkCover H l r σ Z (d^pairRadius d T) (pairRadius d T))
    (hj : Unused H U p l r σ Z d T)
    (hdis : Disjoint W U) (hw : Level W p)
    (hreach : ∀ v ∈ W, ∃ z ∈ U, H.Adj v z)
    (hmin : ∀ i ∈ W, d/2 ≤ (#(H.neighborFinset i ∩ W):ℝ))
    (hball : BallCover H l' r' τ Y (d^pairRadius d T) (pairRadius d T))
    (hsep : ∀ i j, l' i ≠ r' j)
    (hW : ∀ v, v ∈ W ↔ (∃ i, l' i = v) ∨ ∃ i, r' i = v) :
    Forest H (ExpCut.ends l (σ.toEmbedding.trans r) Z) (univ \ (W ∪ U)) := by
  have turns := turns_of_ball ha hmin hball hsep hW
  obtain ⟨hd,_,hu,hk,hn,hg,hm⟩ := ha
  exact lemma82 hd hT hu hk hn hg hm hb hl hr hs hcov (reserve_of_cuts hb hj)
    hdis hw hreach turns

theorem weave_left (a : HamInput H d C T g) (ht : Scales d C T g)
    (hb : ∀ i j, H.Adj i j → (p i ↔ ¬p j))
    (hl : ∀ i, ¬p (l i)) (hr : ∀ i, p (r i))
    (hs : ∀ v, v ∈ U ↔ (∃ i, l i = v) ∨ ∃ i, r i = v)
    (hcov : WalkCover H l r σ Z (d^pairRadius d T) (pairRadius d T))
    (hj : Reserve H U p l r σ Z d T)
    (hreach : ∀ v ∉ U, ∃ z ∈ U, H.Adj v z)
    (hleft : Leftover H d C T η δ p U B)
    (hcut : CutOK (H.induce (↑(univ \ (U ∪ B)) : Set V)) d) :
    Forest H (ExpCut.ends l (σ.toEmbedding.trans r) Z) B := by
  have hd := ht.1
  have hd₀ : 0 < d := lt_of_lt_of_le (by positivity) hd
  have hT : 100 ≤ T := (show (100:ℝ) ≤ 2^7 by norm_num).trans
    (((pow_le_pow_right₀ (by norm_num) (by decide : 7 ≤ 400)).trans hd).trans ht.2.1)
  have hmin : ∀ i ∈ univ \ (U ∪ B), d/2 ≤ (#(H.neighborFinset i ∩ (univ \ (U ∪ B))):ℝ) := by
    intro i _
    linarith only [hd₀, (hleft.2.2.1.2.1 i).1]
  obtain ⟨D,E,host,he,hD,hcomp,hT'⟩ := supply_of_cut a ht hleft.2.2.1 hcut
  have turn := turns_from_host a host he hd hD ht.2.1 hcomp hT' ht.2.2.1 hmin
  obtain ⟨_,_,hu,hk,hn,hg,hm⟩ := radius_ok a hd ht.2.1 ht.2.2.1
  have hno (i) (hi : i ∈ univ \ (U ∪ B)) : i ∉ U :=
    fun hv => (mem_sdiff.mp hi).2 (mem_union_left _ hv)
  have hf := lemma82 hd hT hu hk hn hg hm hb hl hr hs hcov hj (disjoint_left.mpr hno)
    hleft.1.2.2.2.1 (fun v hv => hreach _ (hno _ hv)) turn
  have heq : univ \ ((univ \ (U ∪ B)) ∪ U) = B := by
    ext v
    have hn : v ∈ B → v ∉ U := fun hv => disjoint_left.mp hleft.1.1 hv
    simp only [mem_sdiff,mem_univ,mem_union]
    constructor
    · rintro ⟨_,h⟩
      by_contra hv
      exact h (.inl ⟨trivial,fun he => he.elim (fun hu => h (.inr hu)) hv⟩)
    · intro hv
      exact ⟨trivial,fun he => he.elim (fun h => h.2 (.inr hv)) (hn hv)⟩
  rw [heq] at hf
  exact hf

#print axioms lemma82_cover
#print axioms weave_left

end
end Erdos585.Weave
