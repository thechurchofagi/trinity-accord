/- Apache-2.0. Walk sparsity controls the incident Dirichlet energy
   after smoothing by normalized adjacency. -/
import Lemma71

namespace Erdos585.Link
open Common Energy Bands Finset SimpleGraph Matrix
noncomputable section
variable {V : Type} [Fintype V] [DecidableEq V] (H : SimpleGraph V)
    [DecidableRel H.Adj] (hd : ∀ v, 0 < H.degree v)

omit [DecidableEq V] in
private lemma sparse_neighbors (x : V → ℝ) (v : V) :
    (∑ u, W H u v * (x u)^2) = ∑ u ∈ H.neighborFinset v, (x u)^2 / H.degree u := by
  have h : univ.filter (fun u => H.Adj u v) = H.neighborFinset v := by
    ext
    simp [H.adj_comm v]
  simp only [W,of_apply,ite_mul,zero_mul,div_mul_eq_mul_div,one_mul,← sum_filter,h]

include hd

omit [DecidableEq V] in
private lemma sparse_step (x : V → ℝ) (v : V) :
    ((normAdj H *ᵥ x) v)^2 ≤ ∑ u, W H u v * (x u)^2 := by
  let f := fun u => x u / Real.sqrt (H.degree u:ℝ)
  have hv : 0 < (H.degree v:ℝ) := by exact_mod_cast hd v
  have hm : (normAdj H *ᵥ x) v = (∑ u ∈ H.neighborFinset v, f u) /
      Real.sqrt (H.degree v:ℝ) := by
    have h : H.neighborFinset v = univ.filter (H.Adj v) := by ext; simp
    rw [h,sum_filter,sum_div]
    apply sum_congr rfl
    intro u _
    simp only [normAdj,of_apply,f]
    split <;> ring
  rw [hm,div_pow,Real.sq_sqrt hv.le,sparse_neighbors,div_le_iff₀ hv,mul_comm]
  have hcs := sum_mul_sq_le_sq_mul_sq (H.neighborFinset v) (fun _ => (1:ℝ)) f
  simpa [f,div_pow,Real.sq_sqrt] using hcs

omit hd in
private lemma sparse_push (w : V → ℝ) (k : ℕ) (v : V) :
    (∑ y, W H y v * ∑ u, (W H ^ k) u y * (w u)^2) =
      ∑ u, (W H ^ (k+1)) u v * (w u)^2 := by
  simp only [pow_succ (W H),Matrix.mul_apply,sum_mul,mul_sum]
  rw [sum_comm]
  apply sum_congr rfl
  intro i _
  apply sum_congr rfl
  intro j _
  ring

theorem sparse_jensen (w : V → ℝ) (k : ℕ) (v : V) :
    (((normAdj H ^ k) *ᵥ w) v)^2 ≤ ∑ u, (W H ^ k) u v * (w u)^2 := by
  induction k generalizing v with
  | zero => simp [Matrix.one_apply]
  | succ k ih =>
    rw [pow_succ' (normAdj H),← mulVec_mulVec]
    apply (sparse_step H hd _ v).trans
    calc
      _ ≤ ∑ y, W H y v * ∑ u, (W H ^ k) u y * (w u)^2 := by
        apply sum_le_sum
        intro y _
        exact mul_le_mul_of_nonneg_left (ih y) (by simpa using walk_nonneg H 1 y v)
      _ = _ := sparse_push H w k v

private lemma sparse_load (R : Finset V) {k : ℕ} {β : ℝ}
    (hs : ∀ v, load ((W H ^ k) v) R ≤ β) (v : V) :
    load ((W H ^ (k+1)) v) R ≤ β := by
  have hv : 0 < (H.degree v:ℝ) := by exact_mod_cast hd v
  have hw : ∑ y, W H v y = 1 := by
    have heq : univ.filter (H.Adj v) = H.neighborFinset v := by ext; simp
    simp only [W,Matrix.of_apply,← sum_filter,heq,sum_const,nsmul_eq_mul,
      card_neighborFinset_eq_degree]
    field_simp
  calc
    _ = ∑ y, W H v y * load ((W H ^ k) y) R := by
      simp only [load,pow_succ' (W H),Matrix.mul_apply,mul_sum]
      rw [sum_comm]
    _ ≤ ∑ y, W H v y * β := sum_le_sum fun y _ =>
      mul_le_mul_of_nonneg_left (hs y) (by simpa using walk_nonneg H 1 v y)
    _ = β := by rw [← sum_mul,hw,one_mul]

omit hd in
private lemma sparse_total (R : Finset V) {k : ℕ} {β : ℝ}
    (hs : ∀ v, load ((W H ^ k) v) R ≤ β) (w : V → ℝ) :
    (∑ v ∈ R, ∑ y, (W H ^ k) y v * (w y)^2) ≤ β * (w ⬝ᵥ w) := by
  rw [sum_comm,dotProduct,mul_sum]
  refine sum_le_sum fun y _ => ?_
  rw [← sum_mul,← sq]
  exact mul_le_mul_of_nonneg_right (hs y) (sq_nonneg _)

omit hd in
private lemma sparse_zone (R : Finset V) (x : V → ℝ) :
    zoneMass H R x ≤ 2*(∑ v ∈ R, (scale H x v)^2) +
      2*(∑ v ∈ R, ∑ u ∈ H.neighborFinset v, (x u)^2) := by
  have he : zoneMass H R x = ∑ v ∈ R, ∑ u ∈ H.neighborFinset v, (x u-x v)^2 := by
    have h (v : V) : H.neighborFinset v = univ.filter (H.Adj v) := by ext; simp
    simp only [zoneMass,h,sum_filter]
    rw [sum_comm,← univ_inter R,← filter_mem_eq_inter,sum_filter]
    apply sum_congr rfl
    intro v _
    by_cases hv : v ∈ R
    · simp [bit,hv,H.adj_comm v]
    · simp [bit,hv]
  rw [he,mul_sum,mul_sum,← sum_add_distrib]
  apply sum_le_sum
  intro v _
  have h : (scale H x v)^2 = ∑ _ ∈ H.neighborFinset v, (x v)^2 := by
    rw [scale,mul_pow,Real.sq_sqrt (by positivity),sum_const,nsmul_eq_mul,
      card_neighborFinset_eq_degree]
  rw [h,mul_sum,mul_sum,← sum_add_distrib]
  exact sum_le_sum fun y _ => by linarith only [sq_nonneg (x y+x v)]

theorem sparse_norm (R : Finset V) {k : ℕ} {β : ℝ}
    (hs : ∀ v, load ((W H ^ k) v) R ≤ β) (x w : V → ℝ)
    (he : (normAdj H ^ k) *ᵥ w = scale H x) :
    zoneMass H R x ≤ 4 * β * (w ⬝ᵥ w) := by
  have hv (v : V) : (scale H x v)^2 ≤ ∑ u, (W H ^ k) u v * (w u)^2 := by
    rw [← he]
    exact sparse_jensen H hd w k v
  have hne (v : V) : (∑ u ∈ H.neighborFinset v, (x u)^2) ≤
      ∑ y, (W H ^ (k+1)) y v * (w y)^2 := by
    calc
      _ = ∑ u, W H u v * (scale H x u)^2 := by
        rw [sparse_neighbors]
        apply sum_congr rfl
        intro u _
        have hu : 0 < (H.degree u:ℝ) := by exact_mod_cast hd u
        rw [scale,mul_pow,Real.sq_sqrt hu.le,mul_comm, mul_div_cancel_right₀ _ hu.ne']
      _ ≤ ∑ u, W H u v * ∑ y, (W H ^ k) y u * (w y)^2 := by
        exact sum_le_sum fun u _ =>
          mul_le_mul_of_nonneg_left (hv u) (by simpa using walk_nonneg H 1 u v)
      _ = _ := sparse_push H w k v
  have h₁ := (sum_le_sum (s:=R) fun v _ => hv v).trans (sparse_total H R hs w)
  have h₂ := (sum_le_sum (s:=R) fun v _ => hne v).trans
    (sparse_total H R (sparse_load H hd R hs) w)
  exact (sparse_zone H R x).trans (by linarith only [h₁,h₂])

#print axioms sparse_jensen
#print axioms sparse_norm
end
end Erdos585.Link
