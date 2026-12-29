/- Apache-2.0. Nonempty instances: cycles containing a specified matching
   whose complement is still balanced and has a controlled spectral gap. -/
import WireMatch
namespace Erdos585.Wiring
open Router Finset Link Common Bands Switching Extra
noncomputable section
variable {V : Type} [Fintype V] [DecidableEq V] {H : SimpleGraph V}
    [DecidableRel H.Adj] {η d T C δ : ℝ} {g : ℕ}

def Through (H : SimpleGraph V) [DecidableRel H.Adj] (d C T η δ : ℝ) :=
  ∀ (p : V → Prop) [DecidablePred p], (∀ i j, H.Adj i j → (p i ↔ ¬p j)) →
    ∀ S M, Pairs S M → M ⊆ H.edgeFinset → M.Nonempty → Sparse H d T η S →
      ∃ B, Leftover H d C T η δ p S B ∧
        (∀ N, Pairs S N → N ⊆ H.edgeFinset → ∃ Y, N ⊆ Y ∧ OneCycle H (S ∪ B) Y) ∧
        (Forest H S B → H.IsHamiltonian)

theorem through [Nonempty V] (a : HamInput H d C T g) (hd : 2^400 ≤ d)
    (he : η ≤ δ) (hδ : δ ≤ 1/4) (ha : Available H d C T η δ) (hbase : MatchBases H d T η) :
    Through H d C T η δ := by
  obtain ⟨F,hF,hmake⟩ := ha.1.2.1
  intro p inst hb S M hm hM hn hs
  obtain ⟨_,hU,hu,hl,hpos,hev,_⟩ := hbase F hF p hb S M hm hM hn hs
  obtain ⟨L,Z,X,_,hz⟩ := hmake S S hU hpos hev
  have hr := hz.remainder a hd (he.trans hδ) hδ p hb hu hl hU.2.1
  obtain ⟨hav,hgood⟩ := ha.2.2.1 F hF S (sites L ∪ Z) hU.2.1 hU.2.2.1 hr.2.2.1
  have hall : ∀ N, Pairs S N → N ⊆ H.edgeFinset →
      ∃ Y, N ⊆ Y ∧ OneCycle H (S ∪ (sites L ∪ Z)) Y := by
    intro N hp hN
    obtain ⟨E,_,hc⟩ := hz.2.2.1.1 N hp
    rw [sup_eq_left.mpr (Split.sub_le hN),union_assoc S] at hc
    exact ⟨_,subset_union_right.trans subset_union_left,hc⟩
  obtain ⟨Y,_,hc⟩ := hall M hm hM
  exact ⟨_,⟨hr,hav,hgood,Y,hc⟩,hall,hz.finish Subset.rfl⟩

def Validated (H : SimpleGraph V) [DecidableRel H.Adj] (d C T η δ : ℝ) :=
  Available H d C T η δ ∧ MatchBases H d T η ∧ Through H d C T η δ ∧
    2 ≤ η*d/4 ∧ ∀ S : Finset V, (#S:ℝ) ≤ η*d/4 → Sparse H d T η S

theorem Validated.edge (h : Validated H d C T η δ)
    (p : V → Prop) [DecidablePred p] (hb : ∀ i j, H.Adj i j → (p i ↔ ¬p j))
    {x y : V} (hxy : H.Adj x y) :
    ∃ B Y, Leftover H d C T η δ p {x,y} B ∧ s(x,y) ∈ Y ∧
      OneCycle H ({x,y} ∪ B) Y ∧ (Forest H {x,y} B → H.IsHamiltonian) := by
  have hm : Pairs {x,y} {s(x,y)} := by
    constructor
    · intro u v hu
      rcases Sym2.eq_iff.mp (mem_singleton.mp hu) with ⟨rfl,rfl⟩|⟨rfl,rfl⟩ <;>
        simp [hxy.ne,hxy.ne.symm]
    · intro v hv
      rcases mem_insert.mp hv with rfl|hv'
      · exact ⟨y,by simp,fun z hz => by simpa [Sym2.eq_iff,hxy.ne] using hz⟩
      · obtain rfl := mem_singleton.mp hv'
        exact ⟨x,mem_singleton.mpr Sym2.eq_swap,fun z hz => by
          simpa [Sym2.eq_iff,hxy.ne.symm] using hz⟩
  have he : {s(x,y)} ⊆ H.edgeFinset :=
    singleton_subset_iff.mpr (SimpleGraph.mem_edgeFinset.mpr (H.mem_edgeSet.mpr hxy))
  have hs := h.2.2.2.2 {x,y} (by simpa [hxy.ne] using h.2.2.2.1)
  obtain ⟨B,hl,hh,hf⟩ := h.2.2.1 p hb _ _ hm he (singleton_nonempty _) hs
  obtain ⟨Y,hY,hc⟩ := hh _ hm he
  exact ⟨B,Y,hl,hY (mem_singleton_self _),hc,hf⟩

theorem matching_supply (hδ : 0 < δ) (hδ' : δ ≤ 1/40000) :
    ∃ η D : ℝ, 0 < η ∧ η ≤ δ ∧ 2^400 ≤ D ∧
      ∀ d : ℝ, D ≤ d → ∀ C : ℝ, ∃ A T₀ : ℝ, 0 < A ∧ 4 ≤ T₀ ∧
      ∀ T : ℝ, T₀ ≤ T → ∀ g : ℕ, A * Real.log T ≤ (g:ℝ) →
      ∀ {V : Type} [Fintype V] [DecidableEq V] [Nonempty V]
        (H : SimpleGraph V) [DecidableRel H.Adj], HamInput H d C T g →
          Validated H d C T η δ := by
  have hd₀ : δ ≤ 1/4 := hδ'.trans (by norm_num)
  obtain ⟨η,D,he,hle,hD,h⟩ := switch_supply hδ hδ'
  refine ⟨η,max D (max (144^1000000) (8/η)),he,hle,hD.trans (le_max_left ..),?_⟩
  intro d hd C
  rw [max_le_iff,max_le_iff] at hd
  obtain ⟨A,T₀,hA,hT,hj⟩ := h d hd.1 C
  refine ⟨max A (radiusCost d),max T₀ (max (Real.exp 1) (max d (16*max 1 C/η))),
    hA.trans_le (le_max_left ..),hT.trans (le_max_left ..),?_⟩
  intro T ht g hg V _ _ _ H _ a
  rw [max_le_iff,max_le_iff,max_le_iff] at ht
  have hd₂ := hD.trans hd.1
  have hd₃ : 2 ≤ d := (le_self_pow₀ (by norm_num : (1:ℝ) ≤ 2) (by decide)).trans hd₂
  have hd₄ := one_lt_two.trans_le hd₃
  have ht₂ := hd₃.trans ht.2.2.1
  have hlog := Real.log_nonneg (one_le_two.trans ht₂)
  rw [max_mul_of_nonneg _ _ hlog,max_le_iff] at hg
  have ha := hj T ht.1 g hg.1 H a
  have hb := match_bases (enlarge_cost a) hd₂ hd.2.1 he (zero_lt_one.trans_le (le_max_left ..))
    ht.2.2.1 ht.2.2.2
  refine ⟨ha,hb,through a hd₂ hle hd₀ ha hb,?_,?_⟩
  · linarith only [(div_le_iff₀ he).mp hd.2.2]
  intro S hs
  apply sparse_of_size a hd₂ (girth_cost hd₄ ht.2.1 hg.2) he hs
  have hsd : (#S:ℝ) ≤ d := by
    linarith only [hs,mul_le_mul_of_nonneg_right (hle.trans hd₀) (zero_le_one.trans hd₄.le),hd₄]
  have hk : d ≤ d^pairRadius d T :=
    ht.2.2.1.trans ((le_self_pow₀ (one_le_two.trans ht₂) (by decide)).trans
      (pair_radius_lower hd₃ ht₂))
  exact hsd.trans (hk.trans (le_self_pow₀ (hd₄.le.trans hk) (by decide)))

#print axioms through
#print axioms Validated.edge
#print axioms matching_supply
end
end Erdos585.Wiring
