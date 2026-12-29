/- Apache-2.0. Short matrix walks on graphs with bounded local outdegree. -/
import Balls
import Frame

namespace Erdos585.Bands
open Energy Matrix Finset SimpleGraph
variable {V : Type*}

/-- The edges inside each ball have an orientation with at most r outgoing
    neighbors at each vertex. The choices may depend on the center. -/
def OrientedBalls [Fintype V] [DecidableEq V] (G : SimpleGraph V) [DecidableRel G.Adj]
    (k : ℕ) (r : ℝ) : Prop :=
  ∀ x, ∃ B : V → Finset V, (∀ v, (↑(B v).card : ℝ) ≤ r) ∧
    (∀ v u, u ∈ B v → G.Adj v u) ∧
    (∀ v ∈ ball G x k, ∀ u ∈ ball G x k, G.Adj v u → u ∈ B v ∨ v ∈ B u)

/-- A rectangular part with row and column counts R and C has squared
    operator norm at most RC times the squared entry bound. -/
private lemma piece_bound (A : Matrix V V ℝ) (S T : Finset V) (p : V → V → Prop)
    [DecidableRel p] (R C a : ℝ) (hR : 0 ≤ R)
    (hr : ∀ v, (#(T.filter (p v)) : ℝ) ≤ R)
    (hc : ∀ u, (#(S.filter (fun v => p v u)) : ℝ) ≤ C)
    (hm : ∀ v u, |A v u| ≤ a) (f : V → ℝ) :
    (∑ v ∈ S, (∑ u ∈ T.filter (p v), A v u * f u)^2) ≤
      R * C * a^2 * ∑ u ∈ T, (f u)^2 := by
  calc
    _ ≤ ∑ v ∈ S, R * a^2 * ∑ u ∈ T.filter (p v), (f u)^2 := by
      apply sum_le_sum
      intro v _
      apply (sum_mul_sq_le_sq_mul_sq _ (A v) f).trans
      apply mul_le_mul_of_nonneg_right _ (sum_nonneg fun _ _ => sq_nonneg _)
      calc
        _ ≤ ∑ _u ∈ T.filter (p v), a^2 := by
          apply sum_le_sum
          intro u _
          rw [← sq_abs]
          exact pow_le_pow_left₀ (abs_nonneg _) (hm v u) 2
        _ ≤ R * a^2 := by
          rw [sum_const,nsmul_eq_mul]
          exact mul_le_mul_of_nonneg_right (hr v) (sq_nonneg _)
    _ ≤ R * a^2 * (C * ∑ u ∈ T, (f u)^2) := by
      rw [← Finset.mul_sum]
      apply mul_le_mul_of_nonneg_left _ (mul_nonneg hR (sq_nonneg _))
      simp only [sum_filter]
      rw [sum_comm, Finset.mul_sum]
      apply sum_le_sum
      intro u _
      rw [← sum_filter, sum_const, nsmul_eq_mul]
      exact mul_le_mul_of_nonneg_right (hc u) (sq_nonneg _)
    _ = _ := by ring

variable [Fintype V] [DecidableEq V] (G : SimpleGraph V) [DecidableRel G.Adj]

private lemma ball_subset (x : V) {j k : ℕ} (h : j ≤ k) :
    ball G x j ⊆ ball G x k := by
  induction k, h using Nat.le_induction with
  | base => exact Subset.rfl
  | succ k _ ih => exact ih.trans (grow G x k)

/-- One step on the smaller ball depends only on entries in the next ball.
    An edge listed in both directions is assigned to the outgoing part. -/
private lemma walk_step (A : Matrix V V ℝ) (k : ℕ) (r D a : ℝ)
    (hr : 0 ≤ r) (hD : 0 ≤ D) (ho : OrientedBalls G k r)
    (hd : ∀ v, (G.degree v : ℝ) ≤ D)
    (hz : ∀ v u, ¬ G.Adj v u → A v u = 0) (hm : ∀ v u, |A v u| ≤ a)
    (f : V → ℝ) (x : V) (j : ℕ) (hj : j+1 ≤ k) :
    ∑ v ∈ ball G x j, ((A *ᵥ f) v)^2 ≤
      4*r*D*a^2 * ∑ u ∈ ball G x (j+1), (f u)^2 := by
  obtain ⟨B,hB,hAdj,hcover⟩ := ho x
  let S := ball G x j
  let T := ball G x (j+1)
  have outR (v : V) : (#(T.filter (fun u => u ∈ B v)) : ℝ) ≤ r := by
    apply le_trans _ (hB v)
    exact_mod_cast card_le_card (show T.filter (fun u => u ∈ B v) ⊆ B v from
      fun _ h => (mem_filter.mp h).2)
  have outC (u : V) : (#(S.filter (fun v => u ∈ B v)) : ℝ) ≤ D := by
    have h : S.filter (fun v => u ∈ B v) ⊆ G.neighborFinset u :=
      fun v hv => (G.mem_neighborFinset u v).mpr (hAdj v u (mem_filter.mp hv).2).symm
    apply le_trans _ (hd u)
    rw [← G.card_neighborFinset_eq_degree]
    exact_mod_cast card_le_card h
  have inR (v : V) : (#(T.filter (fun u => u ∉ B v ∧ v ∈ B u)) : ℝ) ≤ D := by
    have h : T.filter (fun u => u ∉ B v ∧ v ∈ B u) ⊆ G.neighborFinset v :=
      fun u hu => (G.mem_neighborFinset v u).mpr (hAdj u v (mem_filter.mp hu).2.2).symm
    apply le_trans _ (hd v)
    rw [← G.card_neighborFinset_eq_degree]
    exact_mod_cast card_le_card h
  have inC (u : V) : (#(S.filter (fun v => u ∉ B v ∧ v ∈ B u)) : ℝ) ≤ r := by
    apply le_trans _ (hB u)
    exact_mod_cast card_le_card (show S.filter (fun v => u ∉ B v ∧ v ∈ B u) ⊆ B u from
      fun _ h => (mem_filter.mp h).2.2)
  let out (v : V) := ∑ u ∈ T.filter (fun u => u ∈ B v), A v u * f u
  let inc (v : V) := ∑ u ∈ T.filter (fun u => u ∉ B v ∧ v ∈ B u), A v u * f u
  have he (v : V) (hv : v ∈ S) : (A *ᵥ f) v = out v + inc v := by
    change (∑ u, A v u * f u) = _
    have hzero : ∀ u ∈ (univ : Finset V), u ∉ T → A v u * f u = 0 := by
      intro u _ hu
      rw [hz v u (fun h => hu (near G hv h.symm)), zero_mul]
    rw [← sum_subset (subset_univ T) hzero]
    unfold out inc
    rw [sum_filter,sum_filter,← sum_add_distrib]
    apply sum_congr rfl
    intro u hu
    by_cases h : u ∈ B v
    · simp [h]
    by_cases g : v ∈ B u
    · simp [h,g]
    have hn : ¬ G.Adj v u := fun ha =>
      g ((hcover v (ball_subset G x hj (grow G x j hv)) u (ball_subset G x hj hu) ha).resolve_left h)
    simp [h,g,hz v u hn]
  have hout := piece_bound A S T (fun v u => u ∈ B v) r D a hr outR outC hm f
  have hin := piece_bound A S T (fun v u => u ∉ B v ∧ v ∈ B u) D r a hD inR inC hm f
  calc
    _ ≤ ∑ v ∈ S, 2 * ((out v)^2 + (inc v)^2) := by
      apply sum_le_sum
      intro v hv
      rw [he v hv]
      exact add_sq_le
    _ ≤ 2 * (r * D * a^2 * (∑ u ∈ T, (f u)^2) + D * r * a^2 * (∑ u ∈ T, (f u)^2)) := by
      rw [← Finset.mul_sum,sum_add_distrib]
      exact mul_le_mul_of_nonneg_left (add_le_add hout hin) (by norm_num)
    _ = _ := by unfold T; ring

/-- For walks up to the orientation radius, one gains a factor r/D per
    step over the squared maximum row sum, up to the factor four. -/
theorem walk_decay (A : Matrix V V ℝ) (k : ℕ) (r D a : ℝ)
    (hr : 0 ≤ r) (hD : 0 ≤ D) (_ha : 0 ≤ a) (ho : OrientedBalls G k r)
    (hd : ∀ v, (G.degree v : ℝ) ≤ D) (_hs : Aᵀ = A)
    (hz : ∀ v u, ¬ G.Adj v u → A v u = 0) (hm : ∀ v u, |A v u| ≤ a)
    (f : V → ℝ) (x : V) :
    (((A^k) *ᵥ f) x)^2 ≤ (4*r*D*a^2)^k * (f ⬝ᵥ f) := by
  have hall (n j : ℕ) (h : n+j ≤ k) :
      ∑ v ∈ ball G x j, (((A^n) *ᵥ f) v)^2 ≤ (4*r*D*a^2)^n * (f ⬝ᵥ f) := by
    induction n generalizing j with
    | zero =>
      rw [pow_zero,one_mulVec,pow_zero,one_mul]
      simp only [dotProduct, ← sq]
      exact sum_le_sum_of_subset_of_nonneg (subset_univ _) (fun _ _ _ => sq_nonneg _)
    | succ n ih =>
      rw [pow_succ', ← mulVec_mulVec,pow_succ',mul_assoc]
      apply (walk_step G A k r D a hr hD ho hd hz hm _ x j (by omega)).trans
      exact mul_le_mul_of_nonneg_left (ih (j+1) (by omega)) (by positivity)
  simpa only [ball, sum_singleton] using hall k 0 (by omega)

#print axioms walk_decay
end Erdos585.Bands
