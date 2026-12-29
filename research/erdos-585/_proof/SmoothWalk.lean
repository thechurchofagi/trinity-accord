/- Apache-2.0. Smoothing normalized divergence by powers of simple random walk. -/
import LowGraph
import CutTransfer

namespace Erdos585.Bands
open Energy Rademacher Matrix Finset SimpleGraph
noncomputable section
variable {V I B : Type*} [Fintype V] [DecidableEq V] [Fintype I] [DecidableEq B]
    {G : SimpleGraph V} [DecidableRel G.Adj]
    {x y : I → V} {right : V → Prop} [DecidablePred right] {b : V → V → B}
    {k : ℕ} {r d D C : ℝ}

def W (G : SimpleGraph V) [DecidableRel G.Adj] : Matrix V V ℝ :=
  Matrix.of fun v u => if G.Adj v u then 1/(G.degree v : ℝ) else 0

theorem walk_nonneg (G : SimpleGraph V) [DecidableRel G.Adj] (n : ℕ) (v t : V) :
    0 ≤ (W G ^ n) v t := by
  induction n generalizing t with
  | zero => rw [pow_zero, Matrix.one_apply]; split <;> simp
  | succ n ih =>
    rw [pow_succ, Matrix.mul_apply]
    apply sum_nonneg
    intro u _
    apply mul_nonneg (ih u)
    simp only [W, of_apply]
    split <;> positivity

namespace Host
variable (H : Host G x y right b k r d D C)
include H

omit [DecidablePred right] [DecidableEq V] in
lemma walk_mul (z : V → ℝ) (v : V) :
    (G.degree v : ℝ) * (W G *ᵥ z) v =
      ∑ u, if G.Adj v u then z u else 0 := by
  have hd : 0 < (G.degree v : ℝ) := Nat.cast_pos.mpr (H.positive v)
  change (G.degree v : ℝ) * (∑ u, W G v u * z u) = _
  rw [mul_sum]
  apply sum_congr rfl
  intro u _
  simp only [W, of_apply]
  split
  · field_simp
  · ring

omit [DecidablePred right] in
theorem walk_sum (n : ℕ) (v : V) : ∑ t, (W G ^ n) v t = 1 := by
  have h1 : W G *ᵥ (fun _ => 1) = fun _ => 1 := by
    funext u
    have hd : 0 < (G.degree u : ℝ) := Nat.cast_pos.mpr (H.positive u)
    apply mul_left_cancel₀ hd.ne'
    rw [H.walk_mul]
    have hu : (univ.filter fun v => G.Adj u v) = G.neighborFinset u := by
      ext t
      simp [mem_neighborFinset]
    rw [← sum_filter, hu, sum_const, nsmul_eq_mul, card_neighborFinset_eq_degree]
  have hn : (W G ^ n) *ᵥ (fun _ => 1) = fun _ => 1 := by
    induction n with
    | zero => rw [pow_zero, one_mulVec]
    | succ n ih => rw [pow_succ, ← mulVec_mulVec,h1,ih]
  simpa only [mulVec_apply, dotProduct, row_apply, mul_one] using congrFun hn v

omit [DecidablePred right] [DecidableEq V] in
lemma walk_scale (z : V → ℝ) : normAdj G *ᵥ scale G z = scale G (W G *ᵥ z) := by
  have hs (v : V) : 0 < Real.sqrt (G.degree v : ℝ) := Real.sqrt_pos.mpr (by exact_mod_cast H.positive v)
  funext v
  have hv := hs v
  apply mul_left_cancel₀ hv.ne'
  change Real.sqrt (G.degree v : ℝ) * (∑ u, normAdj G v u * scale G z u) =
    Real.sqrt (G.degree v : ℝ) * (Real.sqrt (G.degree v : ℝ) * (W G *ᵥ z) v)
  rw [← mul_assoc _ (Real.sqrt _), Real.mul_self_sqrt (by positivity), H.walk_mul, mul_sum]
  apply sum_congr rfl
  intro u _
  have hu := hs u
  simp only [scale, normAdj, of_apply]
  split
  · field_simp
  · ring

omit [DecidablePred right] in
theorem walk_scale_pow (n : ℕ) (z : V → ℝ) :
    (normAdj G ^ n) *ᵥ scale G z = scale G ((W G ^ n) *ᵥ z) := by
  induction n with
  | zero => simp
  | succ n ih =>
    rw [pow_succ', pow_succ' (W G), ← mulVec_mulVec, ← mulVec_mulVec, ih, H.walk_scale]

private lemma shorter (n : ℕ) (hn : n ≤ k) : OrientedBalls G n r := by
  intro v
  obtain ⟨B',hB,hA,hC⟩ := H.orient v
  have h : ball G v n ⊆ ball G v k := by
    clear H hC
    induction k, hn using Nat.le_induction with
    | base => exact Subset.rfl
    | succ j _ ih => exact ih.trans (grow G v j)
  exact ⟨B',hB,hA,fun i hi j hj => hC _ (h hi) _ (h hj)⟩

theorem walk_max (q : ℝ) (hq : 0 ≤ q) (hbase : (4*r*D*(1/d)^2) * (D/d) ≤ q^2)
    (n : ℕ) (hn : n ≤ k) (v t : V) : (W G ^ n) v t ≤ q^n := by
  by_cases hz : n = 0
  · rw [hz, pow_zero, pow_zero, Matrix.one_apply]
    split <;> simp
  let e : V → ℝ := Pi.single t 1
  have hd := H.dpos
  have hD := H.Dpos
  have hr := zero_lt_one.trans_le H.rmin
  have hdD := (H.lower v).trans (H.upper v)
  obtain ⟨hs,ha,hm⟩ := norm_adj_bounded G d hd H.lower
  have hc := walk_decay G (normAdj G) n r D (1/d) hr.le hD (by positivity)
    (H.shorter n hn) H.upper hs ha hm (scale G e) v
  have hnorm : scale G e ⬝ᵥ scale G e = (G.degree t : ℝ) := by
    rw [dotProduct, sum_eq_single t]
    · simp [scale,e, Real.mul_self_sqrt (Nat.cast_nonneg _)]
    · intro u _ hut
      simp [scale,e,Pi.single_eq_of_ne hut]
    · simp
  rw [hnorm, H.walk_scale_pow, show (W G ^ n) *ᵥ e = (W G ^ n).col t from
    mulVec_single_one _ _, scale] at hc
  rw [mul_pow, col_apply, Real.sq_sqrt (Nat.cast_nonneg _)] at hc
  apply le_of_sq_le_sq _ (by positivity)
  let a := 4*r*D*(1/d)^2
  have hapos : 0 ≤ a := by unfold a; positivity
  calc
    _ ≤ a^n * D / d := by
      rw [le_div_iff₀ hd, mul_comm _ d]
      apply (mul_le_mul_of_nonneg_right (H.lower v) (sq_nonneg _)).trans
      apply hc.trans
      exact mul_le_mul_of_nonneg_left (H.upper t) (by positivity)
    _ = a^n * (D/d) := by ring
    _ ≤ a^n * (D/d)^n := mul_le_mul_of_nonneg_left
      (le_self_pow₀ ((one_le_div hd).mpr hdD) hz) (by positivity)
    _ ≤ (q^n)^2 := by
      rw [← mul_pow, ← pow_mul, Nat.mul_comm n 2, pow_mul]
      exact pow_le_pow_left₀ (by positivity) hbase n

omit [DecidablePred right] in
lemma load_degree (z f : V → ℝ) : load univ x y z f = ∑ v, (G.degree v : ℝ) * (z v * f v) := by
  unfold load
  rw [← sum_oriented G x y H.edges H.inj H.loopless (fun v _ => z v * f v)]
  apply sum_congr rfl
  intro v _
  have hv : (univ.filter fun u => G.Adj v u) = G.neighborFinset v := by
    ext u
    simp [mem_neighborFinset]
  rw [← sum_filter, hv, sum_const, nsmul_eq_mul, card_neighborFinset_eq_degree]

omit [DecidablePred right] in
lemma poisson_step (z f : V → ℝ) :
    load univ x y z f - load univ x y (W G *ᵥ z) f =
      ∑ i, grad x y f i * grad x y z i := by
  have hw : load univ x y (W G *ᵥ z) f =
      ∑ i, (z (y i) * f (x i) + z (x i) * f (y i)) := by
    rw [H.load_degree, ← sum_oriented G x y H.edges H.inj H.loopless (fun v u => z u * f v)]
    apply sum_congr rfl
    intro v _
    rw [← mul_assoc, H.walk_mul, sum_mul]
    apply sum_congr rfl
    intro u _
    split <;> simp
  rw [hw, load, ← sum_sub_distrib]
  apply sum_congr rfl
  intro i _
  unfold grad
  ring

omit [DecidablePred right] in
theorem poisson (j : ℕ) (z f : V → ℝ) :
    load univ x y z f - load univ x y ((W G ^ j) *ᵥ z) f =
      ∑ i, grad x y f i * grad x y ((∑ n∈range j, W G ^ n) *ᵥ z) i := by
  induction j with
  | zero => simp [grad]
  | succ j ih =>
    rw [pow_succ' (W G), ← mulVec_mulVec, sum_range_succ, Matrix.add_mulVec]
    have hh := H.poisson_step ((W G^j) *ᵥ z) f
    rw [show load univ x y z f - load univ x y (W G *ᵥ (W G^j) *ᵥ z) f =
      (load univ x y z f - load univ x y ((W G^j) *ᵥ z) f) +
      (load univ x y ((W G^j) *ᵥ z) f - load univ x y (W G *ᵥ (W G^j) *ᵥ z) f) by ring,
      ih, hh, ← sum_add_distrib]
    apply sum_congr rfl
    intro i _
    simp only [grad,Pi.add_apply]
    ring

#print axioms walk_nonneg
#print axioms walk_sum
#print axioms walk_max
#print axioms poisson
end Host
end
end Erdos585.Bands
