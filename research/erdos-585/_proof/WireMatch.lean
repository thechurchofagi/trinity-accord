/- Apache-2.0. Sparse matching endpoints are genuine eligible bases.
   Even one edge gives an instance for every admissible band. -/
import WireSupply
namespace Erdos585.Wiring
open Router Finset Link Common Bands Switching Extra
noncomputable section
variable {V : Type} [Fintype V] [DecidableEq V] {H : SimpleGraph V}
    [DecidableRel H.Adj] {S : Finset V} {M : Ed V} {η d T C δ : ℝ} {g : ℕ}

theorem Pairs.exterior (h : Pairs S M) (hm : M ⊆ H.edgeFinset) :
    Outside H S (univ \ S) := by
  obtain ⟨w,hw⟩ := h.index
  have he (i : ↥M) : H.Adj (w (i,false)).val (w (i,true)).val :=
    H.mem_edgeSet.mp (SimpleGraph.mem_edgeFinset.mp (hm ((hw _ _).mpr ⟨i,rfl⟩)))
  let q := fun i => (he i).toWalk
  have hi (i) : Link.interior (q i) = ∅ := by
    ext
    simp [Link.interior,q,SimpleGraph.Adj.toWalk]
  refine ⟨↥M,inferInstance,w,q,fun i => ⟨(he i).isPath_toWalk,by simp [hi]⟩,?_,?_⟩
  · intro i _ j _ _
    change Disjoint (Link.interior (q i)) (Link.interior (q j))
    simp [hi]
  · ext v
    simp

theorem Pairs.level (h : Pairs S M) (hm : M ⊆ H.edgeFinset)
    (p : V → Prop) [DecidablePred p] (hb : ∀ i j, H.Adj i j → (p i ↔ ¬p j)) :
    Level S p := by
  have hc : Cable (∅ ∪ S) M ∅ M := by simpa using h.cable
  simpa [Level] using hc.balance (by simp) hm h hm p hb (by simp)

def MatchBases (H : SimpleGraph V) [DecidableRel H.Adj] (d T η : ℝ) :=
  ∀ F, InvertibleBand H F → ∀ (p : V → Prop) [DecidablePred p],
    (∀ i j, H.Adj i j → (p i ↔ ¬p j)) →
    ∀ S M, Pairs S M → M ⊆ H.edgeFinset → M.Nonempty → Sparse H d T η S →
    Eligible H d T η F p S S

theorem match_bases (a : HamInput H d C T g)
    (hd : 2^400 ≤ d) (hd' : (144:ℝ)^1000000 ≤ d)
    (he : 0 < η) (hc : 0 < C) (ht : d ≤ T) (hb : 16*C/η ≤ T) :
    MatchBases H d T η := by
  intro F hF p inst hbip S M hm hM hn hs
  obtain ⟨z,_⟩ := hm.index
  have hz := Fintype.card_congr z
  simp only [Fintype.card_prod,Fintype.card_coe,Fintype.card_bool,mul_two] at hz
  have hpos := card_pos.mpr hn
  have hl := hm.level hM p hbip
  refine ⟨hbip,⟨Subset.rfl,hs.1,?_,hs.2⟩,hl,hl,card_pos.mp (by omega),⟨#M,hz.symm⟩,
    hm.exterior hM⟩
  have hd₂ : 2 ≤ d := (le_self_pow₀ (by norm_num : (1:ℝ) ≤ 2) (by decide)).trans hd
  have hd₀ := lt_of_lt_of_le (by norm_num : (0:ℝ) < 2) hd₂
  have ht₂ := hd₂.trans ht
  have ht₀ := hd₀.trans_le ht
  have hdeg (v) : 0 < H.degree v := Nat.cast_pos (α:=ℝ) |>.mp
    (lt_of_lt_of_le (by positivity) (ham_degrees a hd v).1)
  intro f
  have hk := pair_radius_lower hd₂ ht₂
  have ha : T^10 ≤ (d^pairRadius d T)^7 :=
    ((pow_le_pow_right₀ (one_le_two.trans ht₂) (by decide : 10 ≤ 10000)).trans hk).trans
      (le_self_pow₀ ((one_le_pow₀ (one_le_two.trans ht₂)).trans hk) (by decide))
  have hl : ∀ i, load ((W H ^ (100*pairRadius d T)) i) S ≤ 2/T^10 := fun i =>
    (hs.2 i).trans ((one_div_le_one_div_of_le (by positivity) ha).trans
      (div_le_div_of_nonneg_right (by norm_num) (by positivity)))
  exact (light_energy a hdeg hF (by positivity) hl f).trans
    (mul_le_mul_of_nonneg_right (light_cost he hc hd' ht hb) (by unfold massEn; positivity))

#print axioms Pairs.exterior
#print axioms Pairs.level
#print axioms match_bases
end
end Erdos585.Wiring
