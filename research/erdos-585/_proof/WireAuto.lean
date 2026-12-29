/- Apache-2.0. Uniform thresholds for constructing all switches. -/
import WireGenerate

namespace Erdos585.Wiring
open Finset Link Common Bands Switching
noncomputable section
variable {V : Type} [Fintype V] [DecidableEq V] {H : SimpleGraph V}
    [DecidableRel H.Adj] {η d T C δ : ℝ} {g : ℕ}

def Sparse (H : SimpleGraph V) [DecidableRel H.Adj] (d T η : ℝ) (S : Finset V) :=
  let u := pairRadius d T
  (∀ i, load (W H i) S ≤ η/2) ∧ ∀ i, load ((W H ^ (100*u)) i) S ≤ 1/(d^u)^7

def FreeEnds (H : SimpleGraph V) [DecidableRel H.Adj] (d T η δ : ℝ) :=
  ∀ S : Finset V, Sparse H d T η S → S.Nonempty → Even #S →
    ∃ L Z X, ReadyRings H d T η S S L ∧ Installed H d T η δ S S L Z X

theorem free_ends (a : HamInput H d C T g)
    (hd : 2^400 ≤ d) (hd' : (144:ℝ)^1000000 ≤ d)
    (he : 0 < η) (hc : 0 < C) (ht : d ≤ T) (hb : 16*C/η ≤ T)
    (h : Automatic H d T η δ) : FreeEnds H d T η δ := by
  obtain ⟨F,hF,hf⟩ := h
  have hd₂ : 2 ≤ d := (le_self_pow₀ (by norm_num : (1:ℝ) ≤ 2) (by decide)).trans hd
  have hd₀ := lt_of_lt_of_le (by norm_num : (0:ℝ) < 2) hd₂
  have ht₂ := hd₂.trans ht
  have ht₀ := hd₀.trans_le ht
  have hdeg (v) : 0 < H.degree v := Nat.cast_pos (α:=ℝ) |>.mp
    (lt_of_lt_of_le (by positivity) (ham_degrees a hd v).1)
  intro S hs hn hev
  refine hf S S ⟨Subset.rfl,hs.1,?_,hs.2⟩ hn hev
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

def Equipped (H : SimpleGraph V) [DecidableRel H.Adj] (d T η δ : ℝ) :=
  Link.Joint H d T η δ ∧ Automatic H d T η δ ∧ FreeEnds H d T η δ

theorem switches {δ : ℝ} (hδ : 0 < δ) (hδ' : δ ≤ 1/4) :
    ∃ η D : ℝ, 0 < η ∧ η ≤ δ ∧ 2^400 ≤ D ∧
      ∀ d : ℝ, D ≤ d → ∀ C : ℝ, ∃ A T₀ : ℝ, 0 < A ∧ 4 ≤ T₀ ∧
      ∀ T : ℝ, T₀ ≤ T → ∀ g : ℕ, A * Real.log T ≤ (g:ℝ) →
      ∀ {V : Type} [Fintype V] [DecidableEq V] [Nonempty V]
        (H : SimpleGraph V) [DecidableRel H.Adj], HamInput H d C T g →
          Equipped H d T η δ := by
  obtain ⟨μ,D,hμ,hD,h⟩ := lemma71_joint hδ hδ'
  let η := min μ δ
  have he : 0 < η := lt_min hμ hδ
  have hle : η ≤ δ := min_le_right ..
  refine ⟨η,max D (max (max (2^2000) ((32/η)^16)) (max (512/η) (144^1000000))),
    he,hle,hD.trans (le_max_left ..),?_⟩
  intro d hd C
  obtain ⟨hd₀,hd₁⟩ := max_le_iff.mp hd
  rw [max_le_iff,max_le_iff,max_le_iff] at hd₁
  have hd₂ := hD.trans hd₀
  have hd₃ : 1 < d := lt_of_lt_of_le (one_lt_pow₀ (by norm_num) (by decide)) hd₂
  obtain ⟨A,T₀,hA,hT,hj⟩ := h d hd₀ C
  refine ⟨max A (radiusCost d),max T₀ (max (Real.exp 1) (max d (16*max 1 C/η))),
    hA.trans_le (le_max_left ..),hT.trans (le_max_left ..),?_⟩
  intro T ht g hg V _ _ _ H _ a
  rw [max_le_iff,max_le_iff,max_le_iff] at ht
  have hlog := Real.log_nonneg (one_le_two.trans ((by norm_num : (2:ℝ) ≤ 4).trans (hT.trans ht.1)))
  rw [max_mul_of_nonneg _ _ hlog,max_le_iff] at hg
  have hJ := shrink (hj T ht.1 g hg.1 H a).2 (show η ≤ μ from min_le_left ..)
  have ha := automatic a hd₁.1.1 hd₁.1.2 hd₁.2.1 he (hle.trans hδ') ht.2.2.1
    (girth_cost hd₃ ht.2.1 hg.2) hJ
  exact ⟨hJ,ha,free_ends (enlarge_cost a) hd₂ hd₁.2.2 he
    (zero_lt_one.trans_le (le_max_left ..)) ht.2.2.1 ht.2.2.2 ha⟩

#print axioms free_ends
#print axioms switches
end
end Erdos585.Wiring
