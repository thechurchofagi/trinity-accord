/- Apache-2.0. Walk sparsity controls the incident Dirichlet energy
   after smoothing by normalized adjacency. -/
import OrderWeave

namespace Erdos585.Weave
open Link Common Energy Bands Finset SimpleGraph Matrix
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


omit [DecidableEq V] in
private lemma incoming (u : V → ℝ) (v : V) :
    (∑ i ∈ H.neighborFinset v, (u i)^2) =
      ∑ i, W H i v * (scale H u i)^2 := by
  rw [sparse_neighbors]
  apply sum_congr rfl
  intro i _
  have hi : 0 < (H.degree i:ℝ) := by exact_mod_cast hd i
  rw [scale,mul_pow,Real.sq_sqrt hi.le,mul_comm, mul_div_cancel_right₀ _ hi.ne']

omit [DecidableEq V] in
private lemma direct_mass (u : V → ℝ) {B : Finset V} {β : ℝ}
    (hs : ∀ v, Link.load (W H v) B ≤ β) :
    (∑ v ∈ B, ∑ i ∈ H.neighborFinset v, (u i)^2) ≤
      β * ∑ i, (H.degree i:ℝ)*(u i)^2 := by
  simp_rw [incoming H hd u]
  rw [sum_comm,mul_sum]
  refine sum_le_sum fun i _ => ?_
  rw [← sum_mul,scale,mul_pow,Real.sq_sqrt (by positivity)]
  exact mul_le_mul_of_nonneg_right (hs i) (by positivity)

private lemma projected_mass (u w : V → ℝ) {B : Finset V} {β : ℝ} {k : ℕ}
    (hs : ∀ v, Link.load ((W H^k) v) B ≤ β)
    (he : (normAdj H ^ k) *ᵥ w = scale H u) :
    (∑ v ∈ B, ∑ i ∈ H.neighborFinset v, (u i)^2) ≤ β * (w ⬝ᵥ w) := by
  refine le_trans ?_ (sparse_total H B (sparse_load H hd B hs) w)
  apply sum_le_sum
  intro v _
  rw [incoming H hd u,← he,← sparse_push H w k v]
  exact sum_le_sum fun i _ => mul_le_mul_of_nonneg_left (sparse_jensen H hd w k i)
    (by simpa using walk_nonneg H 1 i v)

omit hd
variable {H}
open Switching Wiring
variable {B : Finset V} {d C T η δ : ℝ} {g : ℕ}

theorem neighbour_center (a : HamInput H d C T g) (hd : 2^400 ≤ d)
    (hd' : (144:ℝ)^1000000 ≤ d) (hη : 0 < η) (he : η ≤ δ)
    (ht : d ≤ T) (hb : 16*max 1 C/η ≤ T)
    (hm : ∀ i, Link.load (W H i) B ≤ η/2 + δ ∧
      Link.load ((W H ^ (100*pairRadius d T)) i) B ≤ 2/T^10)
    (f : V → ℝ) :
    ∃ z : ℝ, (∑ v ∈ B, ∑ i ∈ H.neighborFinset v, (f i-z)^2) ≤ 7*δ*massEn H f := by
  have hd₀ : 0 < d := lt_of_lt_of_le (by positivity) hd
  have hT := hd₀.trans_le ht
  have hc : 0 < max 1 C := zero_lt_one.trans_le (le_max_left ..)
  have hpos (i) : 0 < H.degree i :=
    Nat.cast_pos.mp (lt_of_lt_of_le (by positivity) (ham_degrees a hd i).1)
  obtain ⟨p,inst,hs,hp⟩ := (enlarge_cost a).2.2.1
  obtain ⟨F,hF,hpre⟩ := get_band H hpos
  obtain ⟨j,hv,hj⟩ := hF.decompose p hs hpos f
  have heq (u : V → ℝ) : baseEn H p u = massEn H u := by
    rw [massEn,energy_twice H p hs,mul_div_cancel_left₀ _ (by norm_num : (2:ℝ) ≠ 0)]
    rfl
  rw [heq] at hv
  rw [heq,heq] at hj
  obtain ⟨z,hz⟩ := center hs hp (F j)
  obtain ⟨w,hw,hn⟩ := hpre (100*pairRadius d T) j z
  have hcost := light_cost hη hc hd' ht hb
  have hδ := hη.trans_le he
  have low := (projected_mass H hpos _ w (fun i => (hm i).2) hw).trans
    (mul_le_mul_of_nonneg_left (hn.trans
      (mul_le_mul_of_nonneg_left (hz.trans (mul_le_mul_of_nonneg_left hj
        (by positivity))) (by positivity))) (by positivity))
  have high := (direct_mass H hpos (fun i => f i - F j i) (fun i => (hm i).1)).trans
    (mul_le_mul_of_nonneg_left hv (by positivity))
  refine ⟨z,?_⟩
  have hmf : 0 ≤ massEn H f := by unfold massEn; positivity
  calc
    _ ≤ 2*(∑ v ∈ B, ∑ i ∈ H.neighborFinset v, (f i - F j i)^2) +
        2*(∑ v ∈ B, ∑ i ∈ H.neighborFinset v, (F j i-z)^2) := by
      rw [mul_sum,mul_sum,← sum_add_distrib]
      refine sum_le_sum fun v _ => ?_
      rw [mul_sum,mul_sum,← sum_add_distrib]
      exact sum_le_sum fun i _ => by linarith only [sq_nonneg (f i - 2*F j i + z)]
    _ ≤ _ := by
      linarith only [high,low,mul_le_mul_of_nonneg_right hcost hmf,
        mul_le_mul_of_nonneg_right he hmf,mul_nonneg hδ.le hmf]

#print axioms neighbour_center
end
end Erdos585.Weave
