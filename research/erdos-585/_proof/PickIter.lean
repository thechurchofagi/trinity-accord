/- Apache-2.0. Prescribe the number of rounds before the graph and spectral band. -/
import PickStep
import PickScale
import PickTrimInduce
namespace Erdos585.Pick
open Common Rademacher Bands Finset Matrix Energy SimpleGraph Link
noncomputable section

variable {V : Type} [Fintype V] [DecidableEq V] {H : SimpleGraph V}
    [DecidableRel H.Adj] {d C T c r ε τ : ℝ} {g : ℕ}
    {x y : Sym2 V → V} {p : V → Prop} [DecidablePred p]
    {F : (V → ℝ) → V → ℝ}

open Weave
variable {n i : ℕ}

lemma good_start [Nonempty V] (a : HamInput H d C T g) (hd : 2^400 ≤ d)
    (hb : ∀ i j, H.Adj i j → (p i ↔ ¬p j))
    (he : ∀ i ∈ H.edgeFinset, s(x i,y i) = i)
    (hε : 0 < ε) (ht : ε ≤ 1/8) (hr : d^(-(1:ℝ)/40) ≤ ε/4) :
    Extra.Good H univ d ε C T := by
  have h := Extra.start_rows a hd hε ht hr (B:=∅) (fun v => by
    simp only [Link.load,sum_empty]
    positivity)
  rw [sdiff_empty] at h
  refine ⟨univ_nonempty,h,fun i => p i.val,inferInstance,fun i j => hb i.val j.val,?_⟩
  apply trim_gap hb he
  have hfull : inside H.edgeFinset x y univ = H.edgeFinset := by ext; simp [inside]
  rw [hfull]
  obtain ⟨q,_,hq,hg⟩ := a.2.2.1
  exact (gap_links_iff H p hb x y he).mpr (gap_recolour hq hb hg)

def stage (C : ℝ) (i : ℕ) := 216^i*C
lemma stage_one (hc : 1 ≤ C) (i : ℕ) : 1 ≤ stage C i :=
  one_le_mul_of_one_le_of_one_le (one_le_pow₀ (by norm_num)) hc

lemma lower (hd : 2^400 ≤ d) (h : i ≤ n) : d/2^n ≤ d/2^i :=
  div_le_div_of_nonneg_left (le_trans (by positivity) hd) (by positivity)
    (pow_le_pow_right₀ (by norm_num) h)

lemma upper (he : 0 < ε) (h : i ≤ n) : 4^i*ε ≤ 4^n*ε :=
  mul_le_mul_of_nonneg_right (pow_le_pow_right₀ (by norm_num) h) he.le

def Schedule (d C τ T : ℝ) (g n : ℕ) :=
  ∀ i : ℕ, i < n → Halve (d/2^i) (stage C i) C τ T g

lemma schedule (hd : 2^400 ≤ d) (hc : 1 ≤ C) (ht : 0 < τ)
    (hn : 2^6000 ≤ d/2^n) :
    ∃ L T₀ : ℝ, 0 < L ∧ 1 ≤ T₀ ∧ ∀ T : ℝ, T₀ ≤ T →
      ∀ g : ℕ, L * Real.log T ≤ (g:ℝ) → Schedule d C τ T g n := by
  induction n with
  | zero => exact ⟨1,1,zero_lt_one,le_rfl,fun _ _ _ _ _ h => (Nat.not_lt_zero _ h).elim⟩
  | succ n ih =>
    have hn' := hn.trans (lower hd (Nat.le_succ n))
    obtain ⟨L,R,hL,hR,h⟩ := ih hn'
    have hv : 2^2000 ≤ 2*(d/2^n) :=
      (pow_le_pow_right₀ (by norm_num : (1:ℝ) ≤ 2) (by decide : 2000 ≤ 6000)).trans
        (hn'.trans (le_mul_of_one_le_left (le_trans (by positivity) hn') one_le_two))
    obtain ⟨M,S,_,_,k⟩ := step hv (stage_one hc n) hc ht
    refine ⟨max L M,max R S,hL.trans_le (le_max_left ..),hR.trans (le_max_left ..),?_⟩
    intro T hT g hg i hi
    rw [max_le_iff] at hT
    rw [max_mul_of_nonneg _ _ (Real.log_nonneg (hR.trans hT.1)),max_le_iff] at hg
    rcases (Nat.lt_succ_iff.mp hi).eq_or_lt with rfl|hi'
    · exact k T hT.2 g hg.2
    · exact h T hT.1 g hg.1 i hi'

def initial (l : Fin 3) : ℝ := if l = 0 then 2 else 1

def limit (l : Fin 3) (i : ℕ) (τ : ℝ) := initial l * (rate l)^i + 3*τ

lemma limit_step (l : Fin 3) (i : ℕ) (ht : 0 < τ) :
    rate l * limit l i τ + τ ≤ limit l (i+1) τ := by
  unfold limit
  rw [pow_succ]
  have hh : rate l ≤ 2/3 := by unfold rate; split <;> norm_num
  linarith only [mul_le_mul_of_nonneg_right hh ht.le]

lemma charge_start (he : ∀ i ∈ H.edgeFinset, s(x i,y i) = i) (ht : 0 < τ)
    (l : Fin 3) (f : V → ℝ) :
    charge H x y univ l f ≤ limit l 0 τ * massEn H f := by
  let v := grad (X H x) (X H y) f
  have h : charge H x y univ l f = initial l * (v ⬝ᵥ v) := by
    unfold charge
    rw [mat_sum,dotProduct,mul_sum]
    refine sum_congr rfl fun z _ => ?_
    norm_num [mask,initial,bit,sq,v]
  rw [h,(ambient_eq he univ f).1,limit,pow_zero,mul_one]
  exact mul_le_mul_of_nonneg_right (le_add_of_nonneg_right (by positivity))
    (by unfold massEn; positivity)

#print axioms good_start
#print axioms schedule
end
end Erdos585.Pick

