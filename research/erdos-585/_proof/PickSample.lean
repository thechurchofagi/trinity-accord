/- Apache-2.0. A common protected sample for every admissible later deletion. -/
import PickFinal
namespace Erdos585.Pick
open Common Rademacher Bands Finset Matrix Energy SimpleGraph Link
noncomputable section

open Weave Filter
variable {V : Type} [Fintype V] [DecidableEq V] {H : SimpleGraph V}
    [DecidableRel H.Adj] {d C T c r ε τ : ℝ} {g : ℕ}
    {x y : Sym2 V → V} {p : V → Prop} [DecidablePred p]
    {F : (V → ℝ) → V → ℝ}

variable {n : ℕ} {η δ : ℝ}

lemma small_limit (hq : 1/(2:ℝ)^n ≤ η/8) (hη : 0 < η)
    (ha : 2*((2:ℝ)/3)^n ≤ η/4) (hb : ((3:ℝ)/8)^n ≤ (1/(2:ℝ)^n)/200000) :
    limit 0 n ((1/2^n)/600000) ≤ η/2 ∧
    limit 1 n ((1/2^n)/600000) ≤ (1/2^n)/100000 := by
  norm_num only [limit,initial,rate,ite_true,show (1:Fin 3) ≠ 0 by decide,ite_false,one_mul]
  constructor <;> linarith only [ha,hb,hq,hη]

set_option maxHeartbeats 1000000 in
theorem sample_rule (hc : 1 ≤ C) (hd : 2^400 ≤ d) (hd' : (144:ℝ)^1000000 ≤ d)
    (het : 0 < η) (he : η ≤ δ) (hδ : δ ≤ 1/10^9)
    (hq : 1/(2:ℝ)^n ≤ η/8) (ha : 2*((2:ℝ)/3)^n ≤ η/4)
    (hi : ((3:ℝ)/8)^n ≤ (1/(2:ℝ)^n)/200000) (hs : Steps d n ε) :
    ∃ L D : ℝ, 1 ≤ D ∧ ∀ᶠ T : ℝ in atTop, ∀ g : ℕ, L*Real.log T ≤ (g:ℝ) →
      ∀ {V : Type} [Fintype V] [DecidableEq V] [Nonempty V]
        (H : SimpleGraph V) [DecidableRel H.Adj],
        HamInput H d C T g → Sampled H d C T η δ ((1/2^n)*d) D := by
  let q := 1/(2:ℝ)^n
  let t := q / 600000
  have hq₀ : 0 < q := by unfold q; positivity
  have ht₀ : 0 < t := by unfold t; positivity
  have heq : d/2^n = q*d := by unfold q;ring
  obtain ⟨M,S,_,hS,hm⟩ := schedule hd hc ht₀ hs.1
  obtain ⟨N,R,_,_,hn⟩ := trim_rule hs.1 (stage_one hc n)
  refine ⟨max M N,2*stage C n,one_le_mul_of_one_le_of_one_le one_le_two (stage_one hc n),?_⟩
  filter_upwards [eventually_ge_atTop S,eventually_ge_atTop R,eventually_ge_atTop d,
    eventually_ge_atTop (16*max 1 C/η)] with T hT hR hdt ht
  intro g hg V _ _ _ H _ a F hF
  rw [max_mul_of_nonneg _ _ (Real.log_nonneg (hS.trans hT)),max_le_iff] at hg
  obtain ⟨p,_,hb,hgap⟩ := a.2.2.1
  have hsize (v : V) (_ : p v) (j : V) :
      (↑((H.neighborFinset v).filter (fun u => u = j)).card:ℝ) ≤ 1 := by
    exact Nat.cast_le.mpr (card_le_one.mpr fun _ hx _ hy =>
      (mem_filter.mp hx).2.trans (mem_filter.mp hy).2.symm)
  obtain ⟨x,y,hxy,hp,_⟩ := present_edges H p (fun _ v => v) hb (by norm_num : (0:ℝ) ≤ 1)
    hsize hgap
  obtain ⟨A,hA,hcharge⟩ := run_rounds a hd hb hxy hp hF hs ht₀ (hm T hT g hg.1) le_rfl
  obtain ⟨U,hsub,hne,hadj,hgu,hcut⟩ :=
    hn T hR g hg.2 a hb hd hs.2.1 hs.2.2.2.2.2.2 A hA
  rw [heq] at hA hcut
  have hl := last_load a hd hq₀ hs.2.2.2.1 hA hsub
  obtain ⟨hz,hi'⟩ := small_limit hq het ha hi
  have hh (f) := last_energy hsub hxy (F f)
    ((hcharge 0 f).trans (mul_le_mul_of_nonneg_right hz (by unfold massEn; positivity)))
    ((hcharge 1 f).trans (mul_le_mul_of_nonneg_right hi' (by unfold massEn; positivity)))
  refine ⟨p,inferInstance,U,hb,hne,fun v _ => hadj v,?_,fun f => (hh f).1,hgu,hcut,?_⟩
  · intro v
    exact (hl v).trans (by unfold q;linarith only [hq])
  exact residual_all a hd hd' het he hδ hdt ht hb hxy hp hF hq₀ hq hl
    (fun f => (hh f).1) (fun f => (hh f).2) hcut

#print axioms sample_rule
end
end Erdos585.Pick

