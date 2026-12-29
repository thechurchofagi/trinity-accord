/- Apache-2.0. Generate the switches from the graph and a sparse terminal set.
   No reservoir, short cycles, or choice of pairings in the hypotheses. -/
import WireChoose
import GrowPool
namespace Erdos585.Wiring
open Finset Link Common Bands Switching
noncomputable section
variable {V : Type} [Fintype V] [DecidableEq V] {H : SimpleGraph V}
    [DecidableRel H.Adj] {U S : Finset V} {η μ d T C δ : ℝ} {g s : ℕ}

theorem make_rings [Nonempty V] (a : HamInput H d C T g)
    (hd : 2^2000 ≤ d) (hd' : (32/η)^16 ≤ d) (hl : 512/η ≤ d)
    (hη : 0 < η) (hη' : η ≤ 1/4) (ht : d ≤ T) (hg : 2*(100*pairRadius d T)+2 ≤ g)
    (hu : ∀ v, load (W H v) U ≤ η/2) (hs : #S = 2*(s+1))
    (hs' : ∀ i, load ((W H ^ (100*pairRadius d T)) i) S ≤ 1/(d^pairRadius d T)^7) :
    ∃ L, ReadyRings H d T η U S L := by
  have hd₁ : 2^400 ≤ d :=
    (pow_le_pow_right₀ (by norm_num : (1:ℝ) ≤ 2) (by decide : 400 ≤ 2000)).trans hd
  have hd₂ : 2 ≤ d := (le_self_pow₀ (by norm_num : (1:ℝ) ≤ 2) (by decide)).trans hd₁
  have hd₃ : 1 ≤ d := one_le_two.trans hd₂
  have ht₂ := hd₂.trans ht
  have hk := pair_radius_lower hd₂ ht₂
  obtain ⟨J,hj,hJ⟩ := sample_pool a hd hη (by linarith only [hη']) (pool_scale hη hd')
    (fun v => (hu v).trans (by linarith only [hη']))
  have hdeg := ham_degrees a hd₁
  have hsize := scarce_ends (zero_lt_one.trans_le hd₃)
    ((one_le_pow₀ (hd₃.trans ht)).trans hk) hdeg hs' hs
  obtain ⟨p,_,hb,_⟩ := a.2.2.1
  obtain ⟨D,hdis,hD⟩ := pack_pool hJ (by rw [mul_comm]; exact (div_le_iff₀ hη).mp hl)
    (fun v => (hdeg v).2) hd₃ p hb (rank_radius ht₂ a.1).1 (pool_budget ht₂ hd₃ ht hk a.1 hsize)
  exact select_rings (enlarge_cost a) (zero_lt_one.trans_le (le_max_left ..)) hd₁ ht₂ hg
    hj (fun v => (hJ v).2.2) hs D hdis hD

theorem shrink (h : Link.Joint H d T η δ) (hle : μ ≤ η) : Link.Joint H d T μ δ := by
  obtain ⟨F,hF,hj⟩ := h
  refine ⟨F,hF,?_⟩
  intro U R S hs hu hr hf hs' hr' I _ _ z
  have he := div_le_div_of_nonneg_right hle (by norm_num : (0:ℝ) ≤ 2)
  obtain ⟨P,hp,hd,hl⟩ := hj U R S hs (fun i => (hu i).trans he) (fun i => (hr i).trans he)
    (fun f => (hf f).trans (mul_le_mul_of_nonneg_right he (by unfold massEn; positivity))) hs' hr' z
  refine ⟨P,hp,hd,?_⟩
  intro Z i
  have hw (j) : 0 ≤ W H i j := by
    simp only [W,Matrix.of_apply]
    split <;> positivity
  exact ⟨(hl i).1,(hl i).2.1,(load_sub R Z hw).trans
    (add_le_add (hr i) (hl i).1),(hl i).2.2.2⟩

def Automatic (H : SimpleGraph V) [DecidableRel H.Adj] (d T η δ : ℝ) :=
  ∃ F, InvertibleBand H F ∧ ∀ U S, Base H d T η F U S → S.Nonempty → Even #S →
    ∃ L Z X, ReadyRings H d T η U S L ∧ Installed H d T η δ U S L Z X

theorem automatic [Nonempty V] (a : HamInput H d C T g)
    (hd : 2^2000 ≤ d) (hd' : (32/η)^16 ≤ d) (hl : 512/η ≤ d)
    (hη : 0 < η) (hη' : η ≤ 1/4) (ht : d ≤ T) (hg : 2*(100*pairRadius d T)+2 ≤ g)
    (hj : Link.Joint H d T η δ) : Automatic H d T η δ := by
  obtain ⟨F,hF,h⟩ := install hj
  refine ⟨F,hF,?_⟩
  intro U S ha hn he
  obtain ⟨s,hs⟩ := he
  have hpos := card_pos.mpr hn
  have hsz : #S = 2*(s-1+1) := by omega
  obtain ⟨L,hL⟩ := make_rings a hd hd' hl hη hη' ht hg ha.2.1 hsz ha.2.2.2
  obtain ⟨Z,X,hZ⟩ := h U S L ha hL
  exact ⟨L,Z,X,hL,hZ⟩

#print axioms make_rings
#print axioms shrink
#print axioms automatic
end
end Erdos585.Wiring
