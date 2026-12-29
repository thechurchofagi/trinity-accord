/- Apache-2.0. Split one half of the base graph a second time,
   retaining the other half with its original spectral bound. -/
import SpanApply

namespace Erdos585.Weave
open Energy Common SimpleGraph Finset Bands Switching Separate
noncomputable section

def TripleRule (d C T : ℝ) (g : ℕ) : Prop :=
  ∀ {V : Type} [Fintype V] [DecidableEq V]
    (H : SimpleGraph V) [DecidableRel H.Adj] (p : V → Prop) [DecidablePred p],
    (Fintype.card V:ℝ) ≤ Real.exp T → Split.NoShort H g →
    (∀ i j, H.Adj i j → (p i ↔ ¬p j)) → Gap H p (C*T^2) → CutOK H d →
    ∃ (x y : Sym2 V → V) (F U R : Finset (Sym2 V)),
      Disjoint F U ∧ Disjoint F R ∧ Disjoint U R ∧
      Ready H x y (side p) F ((1001/999*(1001/999*C))*T^2) (d/2/2) (1/2) g ∧
      Ready H x y (side p) U ((1001/999*(1001/999*C))*T^2) (d/2/2) (1/2) g ∧
      Ready H x y (side p) R ((1001/999*C)*T^2) (d/2) (1/2) g

variable {V : Type} [Fintype V] [DecidableEq V] {H : SimpleGraph V}
    [DecidableRel H.Adj] {d C γ : ℝ} {g : ℕ} {F : Finset (Sym2 V)}
    {p : V → Prop} [DecidablePred p] {x y : Sym2 V → V}

private lemma split_error (hd : 2^400 ≤ d) : err d ≤ 1/10 := by
  have hp : 0 < d := lt_of_lt_of_le (by positivity) hd
  rw [tau_sq hp]
  exact (pow_le_pow_left₀ (by unfold tau; positivity) (tau_small hd) 2).trans (by norm_num)

private lemma split_loose (hr : Ready H x y (side p) F C d γ g) (hg : γ ≤ 1/2) :
    Ready H x y (side p) F C d (1/2) g := by
  obtain ⟨hF,he,hs,hp,hb,hc⟩ := hr
  refine ⟨hF,he,hs,hp,?_,hc⟩
  intro A hA
  exact (hb A hA).trans (mul_le_mul_of_nonneg_right hg (sum_nonneg fun _ _ => abs_nonneg _))

private lemma split_vol (hr : Ready H x y (side p) F C d γ g) (hg : γ ≤ 1/2) (v : V) :
    d/4 ≤ vol F x y (bit {v}) ∧ vol F x y (bit {v}) ≤ 4*d := by
  obtain ⟨_,_,hs,_,hb,_⟩ := split_loose hr hg
  have h := hb {v} (subset_univ _)
  obtain ⟨hf,hc⟩ := side_flow hs v
  rw [hf,hc,sum_singleton,mul_comm d,← mul_sub,abs_mul,
    show |side p v| = 1 by unfold side; split <;> norm_num,one_mul,abs_le] at h
  constructor <;> linarith only [h.1,h.2]

omit [Fintype V] in
private lemma split_single (he : ∀ i ∈ F, s(x i,y i) = i) (j : V × V) :
    Split.deg F (blockOf x y (fun _ v => v)) j ≤ 1 := by
  apply card_le_one.mpr
  intro i hi l hl
  obtain ⟨hi,hi'⟩ := mem_filter.mp hi
  obtain ⟨hl,hl'⟩ := mem_filter.mp hl
  obtain ⟨hy,hx⟩ := Prod.mk.inj (hi'.trans hl'.symm)
  change x i = x l at hx
  exact (he i hi).symm.trans (by rw [hx,hy,he l hl])

theorem thirds :
    ∃ M : ℝ, 2^400 ≤ M ∧ ∀ d : ℝ, M ≤ d → ∀ C : ℝ, 0 ≤ C →
      ∃ A T₀ : ℝ, 0 < A ∧ 1 ≤ T₀ ∧
      ∀ T : ℝ, T₀ ≤ T → ∀ g : ℕ, A*Real.log T ≤ (g:ℝ) → TripleRule d C T g := by
  obtain ⟨M,hM,hs⟩ := Separate.halves
  obtain ⟨K,_,hk⟩ := available54.{0,0} (show (0:ℝ) < 1/1000 by norm_num)
  have hm : 0 < M := lt_of_lt_of_le (by positivity) hM
  refine ⟨2*max M K,hM.trans (by linarith only [hm,le_max_left M K]),?_⟩
  intro d hd C hc
  have hd₁ : M ≤ d := by linarith only [hd,hm,le_max_left M K]
  have hd₂ : 2^400 ≤ d/2 := hM.trans (by linarith only [hd,le_max_left M K])
  have hd₀ := hm.trans_le hd₁
  obtain ⟨A,T₁,ha,ht₁,ha'⟩ := hs d hd₁ C hc
  obtain ⟨B,T₂,_,_,hb'⟩ := hk (d/2) 1 le_rfl
    (by linarith only [hd,le_max_right M K]) (1001/999*C) (by positivity)
  refine ⟨max A B,max T₁ T₂,ha.trans_le (le_max_left ..),ht₁.trans (le_max_left ..),?_⟩
  intro T hT g hg V _ _ H _ p _ hn hcy hb hgap hcut
  obtain ⟨ht,ht'⟩ := max_le_iff.mp hT
  rw [max_mul_of_nonneg _ _ (Real.log_nonneg (ht₁.trans ht)),max_le_iff] at hg
  obtain ⟨x,y,E,R,hdis,hE,hR⟩ := ha' T ht g hg.1 H p hn hcy hb hgap hcut
  have herr : 1000/999*(1/20+err d) ≤ 1/2 := by
    linarith only [split_error (hM.trans hd₁)]
  have hnext : 1000/999*(1000/999*(1/20+err d)+err (d/2)) ≤ 1/2 := by
    linarith only [split_error (hM.trans hd₁),split_error hd₂]
  have hdeg := split_vol hE herr
  obtain ⟨hsub,he,hside,hp,hbal,_⟩ := hE
  have hxy (i) (hi : i ∈ E) : ¬p (x i) ∧ p (y i) := by
    obtain ⟨hx,hy⟩ := hside i hi
    constructor
    · intro h
      norm_num [side,h] at hx
    · by_contra h
      norm_num [side,h] at hy
  have hsign := hb' T ht' g hg.2 H x y p (fun _ v => v) E hn hsub he hxy hdeg
    (fun j => by exact_mod_cast split_single he j)
    (fun v _ q hq hl => (not_lt_of_ge hl (hcy v q hq)).elim) hp
  obtain ⟨F,hF,hsp,hfl,_,_⟩ := Common.bisect (m:=1) hsign
    (fun j => (split_single he j).trans (by decide))
  have child (U : Finset (Sym2 V)) (hu : U ⊆ E) (hsp' : Spectral E U x y)
      (hfl' : FlowError E U x y univ (err (d/2))) :
      Ready H x y (side p) U ((1001/999*(1001/999*C))*T^2) (d/2/2) (1/2) g := by
    apply split_loose _ hnext
    refine ⟨hu.trans hsub,fun i hi => he i (hu hi),fun i hi => hside i (hu hi),?_,
      hsp'.balance hfl' hbal (by unfold err; positivity),?_⟩
    · rw [mul_assoc]
      exact hsp'.transfer hu hside (by positivity) hp
    intro v q hq
    have le := Split.sub_le (hu.trans hsub)
    simpa only [Walk.length_mapLe] using hcy _ (q.mapLe le) ((Walk.isCycle_mapLe _).mpr hq)
  exact ⟨x,y,F,E \ F,R,disjoint_sdiff_self_right,hdis.mono_left hF,hdis.mono_left sdiff_subset,
    child _ hF hsp hfl,child _ sdiff_subset (hsp.other hF) (hfl.other hF),split_loose hR herr⟩

#print axioms thirds
end
end Erdos585.Weave
