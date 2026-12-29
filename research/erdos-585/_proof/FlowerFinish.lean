/- Apache-2.0. A disjoint coloring turns the detection estimate into
   a sunflower and completes the high-degree reduction. -/
import Detection
import HighFinal

open Finset
namespace Erdos585.Dense

/-- With d = 2qt the expected number of color classes missing every
    residual set is at most one half. Hence all q classes can succeed. -/
theorem bloom_of_detection (h : Detection) : Bloom := by
  intro n q l hq _ hln M hm hbig
  let t := Nat.clog 2 n + 1
  let d := 2*q*t
  have ht : 0 < t := Nat.succ_pos _
  have hd : 2 ≤ d := (show 2 ≤ 2*q by omega).trans (Nat.le_mul_of_pos_right _ ht)
  have hr : 0 < (4*d^2)^2 := by positivity
  apply core_flower hr hm hbig
  intro J F hj hsize hdiff
  have hlt : n < 2^t :=
    (Nat.le_pow_clog (by decide : 1 < 2) n).trans_lt
      (Nat.pow_lt_pow_right (by decide) (Nat.lt_succ_self _))
  have hall : ∀ i ∈ J, F i ⊆ univ ∧ (F i).card < 2^t :=
    fun i hi => ⟨subset_univ _, ((hsize i hi).2.trans hln).trans_lt hlt⟩
  have hq' : (0:ℝ) < q := Nat.cast_pos.mpr (by omega)
  have hd' : (0:ℝ) < d := Nat.cast_pos.mpr (by omega)
  have hgap : (q:ℝ)*t < d := by
    have hn : q*t < d := by
      have := Nat.mul_pos (show 0 < q by omega) ht
      unfold d
      rw [Nat.mul_assoc]
      omega
    exact_mod_cast hn
  have hs : (t:ℝ)/d ≤ 1/q := by
    rw [div_le_div_iff₀ hd' hq',one_mul,mul_comm]
    exact hgap.le
  have hs' : (1:ℝ)/q ≤ 1 := (div_le_one hq').mpr (by exact_mod_cast (show 1 ≤ q by omega))
  have hmiss := h univ J F d t (1/(q:ℝ)) hj hd hs hs' hdiff hall
  have hcost : (q:ℝ) * (∑ X ∈ univ.powerset, law univ (1/(q:ℝ)) X * miss J F X) < 1 := by
    refine (mul_le_mul_of_nonneg_left hmiss hq'.le).trans_lt ?_
    rw [← mul_div_assoc,div_lt_one hd']
    exact hgap
  have hn (X : Finset (Fin n)) : 0 ≤ miss J F X := by
    unfold miss
    split <;> simp
  obtain ⟨C,hC,hgood⟩ := disjoint_samples univ q hq (miss J F) hn hcost
  have hit (i : Fin q) : ∃ j ∈ J, F j ⊆ C i := by
    by_contra hno
    have := hgood i
    simp [miss,hno] at this
  refine ⟨fun i => (hit i).choose,fun i => (hit i).choose_spec.1,?_⟩
  intro i j hij
  exact Disjoint.mono (hit i).choose_spec.2 (hit j).choose_spec.2 (hC i j hij)

theorem high_of_detection (h : Detection) : HighExtraction :=
  high_of_bloom (bloom_of_detection h)

#print axioms bloom_of_detection
#print axioms high_of_detection
end Erdos585.Dense
