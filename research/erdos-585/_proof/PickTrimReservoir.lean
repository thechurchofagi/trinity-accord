/- Apache-2.0. Keep every ambient row occupied during balancing. -/
import PickTrimSign
import PickTrimSelect

namespace Erdos585.Weave
open Common Extra Energy Bands Finset SimpleGraph
noncomputable section

theorem trim_reservoir (D c : ℝ) (hd : (2:ℝ)^6000 ≤ D) (hc : 1 ≤ c) :
    ∃ A T₀ : ℝ, 0 < A ∧ 1 ≤ T₀ ∧
    ∀ T : ℝ, T₀ ≤ T → ∀ g₀ : ℕ, A * Real.log T ≤ (g₀:ℝ) →
    ∀ {V : Type} [Fintype V] [DecidableEq V] [Nonempty V]
      (G : SimpleGraph V) [DecidableRel G.Adj] (right : V → Prop) [DecidablePred right],
      Context G right (fun _ v => v) 1 g₀ T →
      ∀ x y, TrimNear G x y right (fun _ v => v) G.edgeFinset 1 D (c*T^2) →
      ∀ {R : Type} [Fintype R] [DecidableEq R] (N : R → Finset V),
      (∀ i, ∃ r, N r = G.neighborFinset i) →
      (∀ r, |(#(N r):ℝ) - D| ≤ D^(-(1:ℝ)/48)/2*D) →
      (∀ i, (#(univ.filter fun r => i ∈ N r):ℝ) ≤ D^2) →
      ∃ U, TrimPool G.edgeFinset x y right U D (c*T^2) ∧
        TrimLowPool G.edgeFinset x y U D ∧ TrimUniformPool G.edgeFinset x y right U D ∧
        ∀ r, (N r \ U).Nonempty := by
  have hD : 0 < D := lt_of_lt_of_le (by positivity) hd
  let η := D^(-(1:ℝ)/48)
  have hη : 0 < η := Real.rpow_pos_of_pos hD _
  have hu : D ≤ trim_bufferD D := le_mul_of_one_le_left hD.le (le_add_of_nonneg_right (by positivity))
  have hd' := (pow_le_pow_right₀ (by norm_num : (1:ℝ) ≤ 2) (by decide : 2000 ≤ 6000)).trans
    (hd.trans hu)
  have hbase : 20000*(↑(1:ℕ):ℝ) ≤ trim_bufferD D :=
    ((by norm_num : 20000*(↑(1:ℕ):ℝ) ≤ 2^16).trans
      (pow_le_pow_right₀ (by norm_num) (by decide : 16 ≤ 2000))).trans hd'
  obtain ⟨A,T₀,hA,hT₀,ha⟩ := ambient_buffer_selection (trim_bufferD D) η hη 1 hd' le_rfl hbase c hc
  refine ⟨A,T₀,hA,hT₀,?_⟩
  intro T ht g₀ hg V _ _ _ G _ right _ H x y K R _ _ N hself hrow hcol
  classical
  let F := G.edgeFinset
  let J := Split.sub F
  obtain ⟨hcJ,hp,henergy⟩ := K.buffer_transfer H
  have hdeg (v : V) : |(J.degree v:ℝ)-D| ≤ η/2*D := by
    rw [← K.degree_eq]
    exact K.almost v
  obtain ⟨_,hdeg',hlim⟩ := trim_buffer_bounds J hd hdeg
  have hself' (i : V) : ∃ r, N r = J.neighborFinset i := by
    obtain ⟨r,hr⟩ := hself i
    refine ⟨r,hr.trans ?_⟩
    ext j
    rw [mem_neighborFinset,mem_neighborFinset]
    refine ⟨fun h => ?_,fun h => Split.sub_le K.sub h⟩
    rw [show J = Split.sub F from rfl,Split.sub,fromEdgeSet_adj]
    exact ⟨mem_edgeFinset.mpr (G.mem_edgeSet.mpr h),h.ne⟩
  have hrow' (r : R) :
      trim_bufferD D/3 ≤ (#(N r):ℝ) ∧ (#(N r):ℝ) ≤ trim_bufferD D := by
    have he : η ≤ 1/100 := (trim_deletion_rate_small hd).trans (by norm_num)
    have hhh : trim_bufferD D = (1+8*η)*D := rfl
    rw [hhh]
    have hr : |(#(N r):ℝ) - D| ≤ η/2*D := hrow r
    constructor <;> linarith only [hD,(abs_le.mp hr).1,(abs_le.mp hr).2,
      mul_le_mul_of_nonneg_right he hD.le,mul_nonneg hη.le hD.le]
  obtain ⟨L,S,hL,hr,htouch,hbuf⟩ := ha T ht g₀ hg J right (fun _ v => v)
    hcJ hdeg' hp hlim N hself' hrow' (fun i => (hcol i).trans (pow_le_pow_left₀ hD.le hu _))
  obtain ⟨_,hs,hu',_⟩ := trim_slack_rate hd
  have hpos (v : V) : 0 < J.degree v := by
    exact_mod_cast (lt_of_lt_of_le (div_pos (hD.trans_le hu) (by norm_num)) (hdeg' v).1)
  have hlow : TrimLowPool F x y (univ \ S) D := by
    intro Z hZ f
    obtain ⟨a,hv,he⟩ := hL.decompose right K.sub_sides hpos f
    refine ⟨L a,?_,?_⟩
    · rw [(henergy f).1,vol,← degree_sum G.edgeFinset x y (fun i => ((f-L a) i)^2)]
      simp only [K.degree_eq,Pi.sub_apply]
      exact hv
    · rw [(henergy f).1]
      apply ((henergy (L a)).2 Z).trans
      apply (hbuf Z hZ a).trans
      exact mul_le_mul (trim_buffer_slack hd) he (sum_nonneg fun _ _ => sq_nonneg _)
        ((trim_slack_rate hd).1.trans hs)
  refine ⟨univ \ S,⟨?_,K.buffer_trim hd hr,?_⟩,hlow,K.uniform_pool hd hr,?_⟩
  · intro v
    rw [K.neighborSum_bit,K.degree_eq]
    exact trim_buffer_rows J hd hdeg hr v
  · intro Z hZ hlocal
    have hcon := hlocal.2.control hs (hlow Z hZ)
    have hc' : 0 ≤ c := zero_le_one.trans hc
    exact ⟨hcon,hcon.poincare hu' (by positivity) K.gap⟩
  · intro r
    obtain ⟨i,hi⟩ := htouch r
    exact ⟨i,mem_sdiff.mpr ⟨(mem_inter.mp hi).1,fun h => (mem_sdiff.mp h).2 (mem_inter.mp hi).2⟩⟩

#print axioms trim_reservoir
end
end Erdos585.Weave
