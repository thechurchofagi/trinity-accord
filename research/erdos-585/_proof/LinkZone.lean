/- Apache-2.0. Walk mass on all vertices within u steps of the terminals.
   Commute the extra step with the walk power, so no counting of shortest
   paths and no spectral theorem for restricted matrices are required. -/
import LinkPaths
namespace Erdos585.Link
open Finset SimpleGraph Bands Switching Common
noncomputable section
variable {V : Type} [Fintype V] [DecidableEq V] {H : SimpleGraph V}
    [DecidableRel H.Adj] {d T C b : ℝ} {g u n : ℕ} {S : Finset V}

def zone (H : SimpleGraph V) [DecidableRel H.Adj] (S : Finset V) (k : ℕ) :=
  S.biUnion fun x => Energy.ball H x k

private lemma neighborhood_step (a : HamInput H d C T g) (hd : 2^400 ≤ d)
    (k : ℕ) (x : V) : (if x ∈ zone H S (k+1) then (1:ℝ) else 0) ≤
      (if x ∈ zone H S k then (1:ℝ) else 0) + 2*d*load (W H x) (zone H S k) := by
  have hd' : 0 < d := lt_of_lt_of_le (by positivity) hd
  have hw (y : V) (_ : y ∈ zone H S k) : 0 ≤ W H x y := by
    simp only [W,Matrix.of_apply]
    split <;> positivity
  have hn : 0 ≤ 2*d*load (W H x) (zone H S k) :=
    mul_nonneg (by positivity) (sum_nonneg hw)
  split
  next h =>
    split
    · exact le_add_of_nonneg_right hn
    next hx =>
      obtain ⟨v,hv,hx'⟩ := mem_biUnion.mp h
      rw [Energy.ball] at hx'
      obtain ⟨y,hy,he⟩ := (mem_filter.mp hx').2.resolve_left
        (fun h' => hx (mem_biUnion.mpr ⟨v,hv,h'⟩))
      have hlow : 0 < (H.degree x:ℝ) :=
        lt_of_lt_of_le (by positivity) (ham_degrees a hd x).1
      rw [zero_add]
      apply le_trans _ (mul_le_mul_of_nonneg_left
        (single_le_sum hw (show y ∈ zone H S k from mem_biUnion.mpr ⟨v,hv,hy⟩))
        (by positivity : 0 ≤ 2*d))
      simp only [W,Matrix.of_apply,ite_eq_left he,← mul_div_assoc,mul_one]
      exact (one_le_div hlow).mpr (ham_degrees a hd x).2
  next => split <;> linarith only [hn]

theorem zone_bound (a : HamInput H d C T g) (hd : 2^400 ≤ d)
    (hs : ∀ v, ∑ y, W H v y = 1)
    (he : ∀ v, load ((W H ^ n) v) S ≤ b) (k : ℕ) (v : V) :
    load ((W H ^ n) v) (zone H S k) ≤ (1+2*d)^k*b := by
  have hd' : 0 < d := lt_of_lt_of_le (by positivity) hd
  induction k generalizing v with
  | zero =>
    have h : zone H S 0 = S := by ext; simp [zone,Energy.ball]
    rw [h,pow_zero,one_mul]
    exact he v
  | succ k ih =>
    let P := W H
    let D := zone H S k
    let R := (1+2*d)^k*b
    have hf : (∑ x, (P^n) v x * load (P x) D) ≤ R := by
      simp only [load,mul_sum]
      rw [sum_comm]
      simp_rw [← Matrix.mul_apply,← pow_succ,pow_succ' P,Matrix.mul_apply]
      rw [sum_comm]
      have hw (x : V) : 0 ≤ P v x := by
        simpa only [pow_one] using walk_nonneg H 1 v x
      calc
        _ ≤ ∑ x, P v x * R := by
          apply sum_le_sum
          intro x _
          rw [← mul_sum]
          exact mul_le_mul_of_nonneg_left (ih x) (hw x)
        _ = R := by rw [← sum_mul,show ∑ x, P v x = 1 from hs v,one_mul]
    have hh := sum_le_sum (s:=univ) fun x _ => mul_le_mul_of_nonneg_left
      (neighborhood_step (S:=S) a hd k x) (walk_nonneg H n v x)
    simp only [mul_add,mul_ite,mul_one,mul_zero,sum_add_distrib,← sum_filter,
      filter_mem_eq_inter,univ_inter] at hh
    refine hh.trans ?_
    have hf' : (∑ x, (P^n) v x * (2*d * load (P x) D)) ≤ 2*d*R := by
      simp_rw [mul_left_comm ((P^n) v _) (2*d)]
      rw [← mul_sum]
      exact mul_le_mul_of_nonneg_left hf (by positivity)
    refine (add_le_add (ih v) hf').trans_eq ?_
    unfold R
    rw [pow_succ']
    ring

#print axioms zone_bound
end
end Erdos585.Link
