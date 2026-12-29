/- Apache-2.0. A constant cut error is sufficient on the remainder. -/
import TurnResidual
namespace Erdos585.Separate
open Energy Common SimpleGraph Finset Bands Switching
noncomputable section
variable {V : Type} [Fintype V] [DecidableEq V] {H : SimpleGraph V}
    [DecidableRel H.Adj] {d C T : ℝ} {g : ℕ}
    {p : V → Prop} [DecidablePred p] {x y : Sym2 V → V}

/-- The cut inequality is tested on the full induced graph, before any split. -/
def CutOK (H : SimpleGraph V) [DecidableRel H.Adj] (d : ℝ) :=
  ∀ (p : V → Prop) [DecidablePred p] (x y : Sym2 V → V),
    (∀ i ∈ H.edgeFinset, s(x i,y i) = i) →
    (∀ i ∈ H.edgeFinset, ¬ p (x i) ∧ p (y i)) →
    Balance H.edgeFinset x y univ (side p) d (1/20)

theorem cut_of_weights {w : Sym2 V → ℝ}
    (hw : ∀ i ∈ H.edgeFinset, |w i - 1| ≤ 1/20)
    (hs : ∀ v, ∑ u ∈ H.neighborFinset v, w s(v,u) = d) :
    CutOK H d := by
  intro p inst x y he hp
  have hside : Sides H.edgeFinset x y (side p) := fun i hi => by
    simp [side,(hp i hi).1,(hp i hi).2]
  have hi : ∀ v, (∑ i ∈ H.edgeFinset, w i*(grad x y (bit {v}) i)^2) = d := by
    intro v
    exact (incident_weight H x y he w v).trans (hs v)
  intro A _
  have hv (v : V) : (∑ i ∈ H.edgeFinset, w i * (bit {v} (x i) - bit {v} (y i))) = d * side p v := by
    rw [← hi v,sum_mul]
    apply sum_congr rfl
    intro i h
    rw [mul_assoc]
    congr 1
    have h := hside i h
    by_cases hx : x i = v <;> by_cases hy : y i = v <;>
      simp [grad,bit,hx,hy] at h ⊢ <;> linarith
  have hh : d * (∑ v ∈ A, side p v) =
      ∑ i ∈ H.edgeFinset, w i * (bit A (x i) - bit A (y i)) := by
    rw [mul_sum]
    simp_rw [← hv]
    rw [sum_comm (s:=A)]
    apply sum_congr rfl
    intro i _
    rw [← mul_sum]
    simp [bit,sum_sub_distrib]
  rw [hh,flow,← sum_sub_distrib,cut,mul_sum]
  refine (abs_sum_le_sum_abs _ _).trans (sum_le_sum ?_)
  intro i h
  rw [← one_sub_mul,abs_mul,abs_sub_comm]
  exact mul_le_mul_of_nonneg_right (hw i h) (abs_nonneg _)

def SplitRule (d C T : ℝ) (g : ℕ) : Prop :=
  ∀ {V : Type} [Fintype V] [DecidableEq V]
    (H : SimpleGraph V) [DecidableRel H.Adj] (p : V → Prop) [DecidablePred p],
    (Fintype.card V:ℝ) ≤ Real.exp T → Split.NoShort H g →
    (∀ i j, H.Adj i j → (p i ↔ ¬p j)) → Gap H p (C*T^2) → CutOK H d →
    ∃ (x y : Sym2 V → V) (F U : Finset (Sym2 V)), Disjoint F U ∧
      Ready H x y (side p) F ((1001/999*C)*T^2) (d/2) (1000/999*(1/20+err d)) g ∧
      Ready H x y (side p) U ((1001/999*C)*T^2) (d/2) (1000/999*(1/20+err d)) g

theorem halves :
    ∃ M : ℝ, 2^400 ≤ M ∧ ∀ d : ℝ, M ≤ d → ∀ C : ℝ, 0 ≤ C →
      ∃ A T₀ : ℝ, 0 < A ∧ 1 ≤ T₀ ∧
      ∀ T : ℝ, T₀ ≤ T → ∀ g : ℕ, A*Real.log T ≤ (g:ℝ) → SplitRule d C T g := by
  obtain ⟨M,_,hM⟩ := available54.{0,0} (show (0:ℝ) < 1/1000 by norm_num)
  refine ⟨max (2^400) M,le_max_left ..,?_⟩
  intro d hd C hc
  obtain ⟨hd₁,hd₂⟩ := max_le_iff.mp hd
  obtain ⟨A,T₀,ha,ht,hs⟩ := hM d 1 le_rfl (by simpa) C hc
  refine ⟨A,T₀,ha,ht,?_⟩
  intro T hT g hg V _ _ H _ p _ hn hcy hb hgap hcub
  have hsize (v : V) (_ : p v) (c : V) :
      (↑((H.neighborFinset v).filter (fun x => x = c)).card:ℝ) ≤ 1 := by
    have hs' : ((H.neighborFinset v).filter (fun x => x = c)) ⊆ {c} :=
      fun _ hi => mem_singleton.mpr (mem_filter.mp hi).2
    exact (Nat.cast_le.mpr (card_le_card hs')).trans (by simp)
  obtain ⟨x,y,he,hside,hc',hp,_,_⟩ :=
    present_edges H p (fun _ v => v) hb (by norm_num : (0:ℝ) ≤ 1) hsize hgap
  have hbal := hcub p x y he hside
  have hxy : Sides H.edgeFinset x y (side p) :=
    fun i hi => by simp [side,(hside i hi).1,(hside i hi).2]
  have hdeg (v : V) : d/4 ≤ vol H.edgeFinset x y (bit {v}) ∧
      vol H.edgeFinset x y (bit {v}) ≤ 4*d := by
    have h := hbal {v} (subset_univ _)
    obtain ⟨hf,hc''⟩ := side_flow hxy v
    rw [hf,hc'',sum_singleton,mul_comm d,← mul_sub,abs_mul,
      show |side p v| = 1 by unfold side; split <;> norm_num,one_mul,abs_le] at h
    constructor <;> linarith only [h.1,h.2]
  have hsign := hs T hT g hg H x y p (fun _ v => v) H.edgeFinset hn Subset.rfl he hside
    hdeg hc' (fun v _ q hq hl => (not_lt_of_ge hl (hcy v q hq)).elim) hp
  obtain ⟨F,hF,hsp,hfl,_,_⟩ := Common.bisect (m:=1) hsign (fun j => by
    have h : Split.deg H.edgeFinset (blockOf x y (fun _ v => v)) j ≤ 1 := by exact_mod_cast hc' j
    exact h.trans (by decide))
  have hd₀ : 0 < d := lt_of_lt_of_le (by positivity) hd₁
  have half (U : Finset (Sym2 V)) (hu : U ⊆ H.edgeFinset) (hs' : Spectral H.edgeFinset U x y)
      (hf : FlowError H.edgeFinset U x y univ (err d)) :
      Ready H x y (side p) U ((1001/999*C)*T^2) (d/2) (1000/999*(1/20+err d)) g := by
    refine ⟨hu,fun i hi => he i (hu hi),fun i hi => hxy i (hu hi),?_,
      hs'.balance hf hbal (by unfold err; positivity),?_⟩
    · rw [mul_assoc]
      exact hs'.transfer hu hxy (by positivity) hp
    intro v q hq
    have le := Split.sub_le hu
    simpa only [Walk.length_mapLe] using hcy _ (q.mapLe le) ((Walk.isCycle_mapLe _).mpr hq)
  exact ⟨x,y,F,H.edgeFinset \ F,disjoint_sdiff_self_right,half _ hF hsp hfl,
    half _ sdiff_subset (hsp.other hF) (hfl.other hF)⟩

#print axioms cut_of_weights
#print axioms halves
end
end Erdos585.Separate
