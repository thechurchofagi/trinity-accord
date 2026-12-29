/- Apache-2.0. A bounded maximum degree and an edge count suffice for the
   expanding core. The input degrees need not be constant. -/
import SampleCore

namespace Erdos585.Common
open Energy Bands Finset SimpleGraph
noncomputable section

private lemma wide_radius {T : ℝ} {n : ℕ} (hT : 1 ≤ T) (hv : (n:ℝ) ≤ Real.exp T) :
    ∃ k : ℕ, n ≤ 2^k ∧ 288*((k:ℝ)+1)^2 ≤ 20000*T^2 := by
  let k := ⌈2*T⌉₊
  have hl : 2*T ≤ k := Nat.le_ceil _
  have hu : (k:ℝ) < 2*T+1 := Nat.ceil_lt_add_one (by linarith)
  have h2 : (1:ℝ)/2 ≤ Real.log 2 := by
    have h := Real.log_le_sub_one_of_pos (by norm_num : (0:ℝ) < (2:ℝ)⁻¹)
    rw [Real.log_inv] at h
    linarith
  have he : T ≤ k * Real.log 2 := by
    linarith only [hl,mul_le_mul_of_nonneg_left h2 (Nat.cast_nonneg k)]
  have hc := hv.trans (Real.exp_le_exp.mpr he)
  rw [Real.exp_natCast_mul,Real.exp_log (by norm_num)] at hc
  refine ⟨k,by exact_mod_cast hc,?_⟩
  have hm := pow_le_pow_left₀ (show 0 ≤ (k:ℝ)+1 by positivity)
    (show (k:ℝ)+1 ≤ 4*T by linarith) 2
  linarith only [hm,sq_nonneg T]

variable {V B : Type*} [Fintype V] [DecidableEq V] [DecidableEq B]
    {G : SimpleGraph V} [DecidableRel G.Adj]
    {right : V → Prop} [DecidablePred right] {b : V → V → B} {m g₀ : ℕ}

/-- The density margin above `d/3` pays for expansion at each dyadic scale.
The induced graph inherits the original bipartition and block constraints. -/
theorem wide_core [Nonempty V] {d T : ℝ} (H : Context G right b m g₀ T)
    (hT : 1 ≤ T) (hd : 0 < d) (hcap : ∀ v, (G.degree v:ℝ) ≤ d)
    (hdens : (5/12:ℝ)*d*Fintype.card V ≤ G.edgeFinset.card) :
    ∃ A : Finset V, A.Nonempty ∧
    let J := G.induce (↑A : Set V)
    let p := fun v : ↥A => right v.val
    let j := fun v u : ↥A => b v.val u.val
    Context J p j m g₀ T ∧
    (∀ v, d/3 ≤ (J.degree v:ℝ) ∧ (J.degree v:ℝ) ≤ d) ∧
    Gap J p (20000*T^2) := by
  obtain ⟨k,hk,hC⟩ := wide_radius hT H.size
  let c := d / (12*((k:ℝ)+1))
  have hc : 0 < c := by unfold c; positivity
  have hmul : c * (12*((k:ℝ)+1)) = d := div_mul_cancel₀ d (by positivity)
  have hbase : (d/3+c*k) * #(univ : Finset V) ≤
      internal G.edgeFinset firstEnd lastEnd univ := by
    simp only [card_univ,internal,bit,mem_univ,ite_true,sum_const,nsmul_eq_mul,mul_one]
    exact (mul_le_mul_of_nonneg_right (show d/3+c*k ≤ (5/12:ℝ)*d by linarith only [hmul,hc])
      (Nat.cast_nonneg _)).trans hdens
  obtain ⟨A,_,hA,_,hdel,hcut⟩ := dense_core_general (internal G.edgeFinset firstEnd lastEnd)
    (by simp [internal,bit]) hc.le univ_nonempty (by simpa using hk : #(univ : Finset V) ≤ 2^k) hbase
  have hu (v : V) : (localDeg G A v:ℝ) ≤ d :=
    (Nat.cast_le.mpr (localDeg_le G A v)).trans (hcap v)
  refine ⟨A,hA,H.restrict A,?_,?_⟩
  · intro v
    rw [degree_induced]
    refine ⟨?_,hu v.val⟩
    have hlow := hdel {v.val} (singleton_subset_iff.mpr v.property)
    rw [erase_degree]
    simpa only [card_singleton,Nat.cast_one,mul_one,internal_eq] using hlow
  · apply induced_gap G right A H.sides
    have hinside : InSet (edgesOn G A) firstEnd lastEnd A := fun _ hi => (mem_filter.mp hi).2
    have hexp : Expands (edgesOn G A) firstEnd lastEnd A c := by
      intro S hs hl
      unfold edgesOn
      rw [cut_eq hs]
      exact hcut S hs hl
    have hbound : Cap (edgesOn G A) firstEnd lastEnd A d := by
      intro f
      rw [volume_eq,mass,mul_sum]
      exact sum_le_sum fun v _ => mul_le_mul_of_nonneg_right (hu v) (sq_nonneg _)
    intro f
    obtain ⟨a,ha⟩ := cheeger hinside hexp hc.le hd.le hbound f
    refine ⟨a,le_of_mul_le_mul_left (ha.trans ?_) (pow_pos hc 2)⟩
    have heq : 2*d^2 = c^2 * (288*((k:ℝ)+1)^2) := by
      rw [← hmul]
      ring
    rw [heq,mul_assoc]
    exact mul_le_mul_of_nonneg_left (mul_le_mul_of_nonneg_right hC (en_pos _ _ _ _)) (sq_nonneg _)

#print axioms wide_core
end
end Erdos585.Common
