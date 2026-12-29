/- Apache-2.0. A necessary cut size for the two-split strategy, even for
   irregular degrees. The single obstruction below is not a sufficiency test. -/
import Barrier
namespace Erdos585.Energy
open Finset
noncomputable section
variable {V I : Type*} [DecidableEq V] {A B : Finset V} {p : V → ℝ}
  {F R U : Finset I} {x y : I → V} {D γ : ℝ}

/-- The two directions have integral counts. -/
lemma cut_directions (F : Finset I) (x y : I → V) (B : Finset V) :
    ∃ a b : ℕ, cut F x y B = (a:ℝ) + b ∧ flow F x y B = (a:ℝ) - b := by
  refine ⟨#(F.filter fun i => x i ∈ B ∧ y i ∉ B),#(F.filter fun i => y i ∈ B ∧ x i ∉ B),?_,?_⟩
  · rw [cut,← sum_boole,← sum_boole,← sum_add_distrib]
    apply sum_congr rfl
    intro i _
    by_cases h : x i ∈ B <;> by_cases g : y i ∈ B <;> norm_num [bit,h,g]
  · rw [flow,← sum_boole,← sum_boole,← sum_sub_distrib]
    apply sum_congr rfl
    intro i _
    by_cases h : x i ∈ B <;> by_cases g : y i ∈ B <;> norm_num [bit,h,g]

theorem Balance.two (hb : Balance F x y A p D γ) (hg : γ < 1)
    (hs : B ⊆ A) (hj : ∑ v ∈ B, p v = 0) (hp : 0 < cut F x y B) :
    2 ≤ cut F x y B := by
  have h := hb B hs
  rw [hj,mul_zero,sub_zero] at h
  have ht := h.trans_lt (show γ * cut F x y B < cut F x y B by
    simpa only [one_mul] using mul_lt_mul_of_pos_right hg hp)
  obtain ⟨a,b,hc,hf⟩ := cut_directions F x y B
  rw [hc,hf,abs_lt] at ht
  have ha : (0:ℝ) < a := by linarith only [ht.1]
  have hb' : (0:ℝ) < b := by linarith only [ht.2]
  rw [hc]
  have ha' : 0 < a := by exact_mod_cast ha
  have hb'' : 0 < b := by exact_mod_cast hb'
  exact_mod_cast (show 2 ≤ a+b by omega)

lemma Spectral.cut_pos (h : Spectral F R x y) (hp : 0 < cut F x y B) :
    0 < cut R x y B := by
  have hh := (abs_le.mp (h (bit B))).1
  rw [cut_bit,cut_bit] at hh
  linarith only [hh,hp]

variable [DecidableEq I]
/-- Even if only one first half is split, any positive balanced cut of
    the host must contain at least eight edges. No degree equality is assumed. -/
theorem eight_needed {D' γ' : ℝ}
    (hu : U ⊆ R) (eR : Spectral F R x y) (eU : Spectral R U x y)
    (bU : Balance U x y A p D γ) (bW : Balance (R \ U) x y A p D' γ')
    (hg : γ < 1) (hg' : γ' < 1) (hs : B ⊆ A)
    (hj : ∑ v ∈ B, p v = 0) (hp : 0 < cut F x y B) :
    8 ≤ cut F x y B := by
  have hR := eR.cut_pos hp
  have h₁ := bU.two hg hs hj (eU.cut_pos hR)
  have h₂ := bW.two hg' hs hj ((eU.other hu).cut_pos hR)
  have hadd : cut (R \ U) x y B + cut U x y B = cut R x y B := sum_sdiff hu
  have ht := (abs_le.mp (eR (bit B))).2
  rw [cut_bit,cut_bit] at ht
  obtain ⟨a,b,hc,_⟩ := cut_directions F x y B
  have hn : (7:ℝ) < (a:ℝ)+b := by linarith only [h₁,h₂,hadd,ht,hc]
  have hn' : 7 < a+b := by exact_mod_cast hn
  rw [hc]
  exact_mod_cast (show 8 ≤ a+b by omega)

#print axioms Balance.two
#print axioms eight_needed
end
end Erdos585.Energy
