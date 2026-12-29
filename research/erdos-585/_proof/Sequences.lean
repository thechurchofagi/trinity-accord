/- Apache-2.0. Consequences of failure for a fixed integer weighted degree.
   The size and girth parameters can be chosen together in a single sequence. -/
import OrderOne
open Filter Finset SimpleGraph Asymptotics

namespace Erdos585
open Erdos585.Dense Common
noncomputable section

abbrev SharpOrder : Prop :=
  (fun n:ℕ => (maxEdges n:ℝ)) =Θ[atTop] (fun n => (n:ℝ) * Real.log (Real.log n))

theorem often_dense (hbad : ¬SharpOrder) (h : ℕ) :
    ∃ᶠ n : ℕ in atTop, 4*n*Dense.width h n ≤ maxEdges n := by
  by_contra hn
  have ht : ∀ᶠ n : ℕ in atTop, maxEdges n < 4*n*Dense.width h n := by
    simpa only [not_frequently,not_le] using hn
  apply hbad
  refine ⟨IsBigO.of_bound (384*(h:ℝ)^2) ?_,lower_order⟩
  filter_upwards [ht,groups_le] with n hn hg
  rw [Real.norm_of_nonneg (by positivity : (0:ℝ) ≤ maxEdges n)]
  have H : (maxEdges n:ℝ) ≤ 4*(n:ℝ)*(12*(h:ℝ)^2*groups n) := by
    unfold Dense.width at hn
    exact_mod_cast hn.le
  refine H.trans (le_trans ?_ (mul_le_mul_of_nonneg_left (Real.le_norm_self _) (by positivity)))
  linarith only [mul_le_mul_of_nonneg_left hg (by positivity : (0:ℝ) ≤ (n:ℝ)*(h:ℝ)^2)]

def ExtremeObstruction (k n : ℕ) (T : ℝ) (g : ℕ) : Prop :=
  ∃ G : SimpleGraph (Fin n), G.edgeSet.ncard = maxEdges n ∧
    4*n*Dense.width (512*k) n ≤ G.edgeSet.ncard ∧
    ¬ HasTwoEdgeDisjointCyclesSameVertexSet G ∧
    Standoff G (512*k) T g ∧ Reserve G (512*k) T g ∧
    HamFailure.{0} (9*k) gapCost T g

private lemma scaled_target (k : ℕ) : target (512*k) = 9*k := by
  unfold target
  push_cast
  ring

private lemma scaled_large (B : ℝ) :
    ∀ᶠ k : ℕ in atTop, B ≤ target (512*k) := by
  obtain ⟨N,hN⟩ := exists_nat_gt B
  filter_upwards [eventually_ge_atTop N] with k hnk
  rw [scaled_target]
  have hx : (N:ℝ) ≤ k := by exact_mod_cast hnk
  exact (hN.le.trans hx).trans (le_mul_of_one_le_left (by positivity) (by norm_num))

theorem fixed_parameters (hbad : ¬SharpOrder) :
    ∀ᶠ k : ℕ in atTop, ∀ A L : ℝ,
      ∃ᶠ n : ℕ in atTop, AtScale A L (ExtremeObstruction k n) := by
  obtain ⟨H,_,hs⟩ := joint_reduction
  filter_upwards [eventually_ge_atTop H,scaled_large (2^3000)] with k hk hd
  intro A L
  refine ((often_dense hbad (512*k)).and_eventually
    (hs (512*k) (hk.trans (Nat.le_mul_of_pos_left _ (by decide))) A L)).mono ?_
  rintro n ⟨he,hj⟩
  obtain ⟨G,hg,hmax⟩ := attainable n
  rw [← hmax] at he
  obtain ⟨T,ht,g,hg',hc⟩ := hj G he hg
  refine ⟨T,ht,g,hg',G,hmax,he,hg,hc,hc.reserve hd,?_⟩
  rw [← scaled_target]
  exact hc.failure

theorem fixed_sequence (hbad : ¬SharpOrder) :
    ∀ᶠ k : ℕ in atTop, ∃ (n : ℕ → ℕ) (T : ℕ → ℝ) (g : ℕ → ℕ),
      Tendsto n atTop atTop ∧ Tendsto T atTop atTop ∧
      Tendsto (fun i => (g i : ℝ) / Real.log (T i)) atTop atTop ∧
      ∀ i, ExtremeObstruction k (n i) (T i) (g i) := by
  filter_upwards [fixed_parameters hbad] with k hk
  have h (i : ℕ) : ∃ n : ℕ, i ≤ n ∧ ∃ T : ℝ, i+2 ≤ T ∧ ∃ g : ℕ,
      (i:ℝ) * Real.log T ≤ (g:ℝ) ∧ ExtremeObstruction k n T g := by
    exact ((eventually_ge_atTop i).and_frequently (hk i (i+2))).exists
  choose n hn T hT g hg hu using h
  refine ⟨n,T,g,tendsto_atTop_mono hn tendsto_id,?_,?_,hu⟩
  · exact tendsto_atTop_mono (fun i => show (i:ℝ) ≤ T i by linarith [hT i])
      tendsto_natCast_atTop_atTop
  · apply tendsto_atTop_mono _ tendsto_natCast_atTop_atTop
    intro i
    exact (le_div_iff₀ (Real.log_pos (by linarith [hT i, Nat.cast_nonneg (α:=ℝ) i] :
      1 < T i))).mpr (hg i)

#print axioms often_dense
#print axioms fixed_parameters
#print axioms fixed_sequence
end
end Erdos585
