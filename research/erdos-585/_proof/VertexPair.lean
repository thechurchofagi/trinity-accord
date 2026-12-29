/- Apache-2.0. Pair an arbitrary even set and identify its smoothed signed load. -/
import IntegralPool
import WalkCoeff

namespace Erdos585.Common
open Energy Rademacher Bands Finset SimpleGraph Matrix
noncomputable section
variable {V : Type*} [Fintype V] [DecidableEq V]

theorem vertex_pair (A : Finset V) (he : Even A.card) :
    ∃ (e : V → ℝ) (tag : V → V), (∀ j, #(univ.filter fun v => tag v = j) ≤ 2) ∧
      (∀ v ∈ A, |e v| = 1) ∧ (∀ v, v ∉ A → e v = 0) ∧
      (∀ w : V → Bool, (∑ v, e v * sgn w (tag v)) = 0) := by
  obtain ⟨a,t,ha,_,hc,hs⟩ := pair_atoms univ (fun v => decide (v ∈ A))
  refine ⟨fun v => if v ∈ A then a v else 0,t,hc,?_,?_,?_⟩
  · intro v hv
    simpa [hv] using ha v (mem_univ _)
  · intro v hv
    simp [hv]
  intro w
  let f (v : V) := a v * sgn w (t v)
  have hf : univ.filter (fun v => decide (v ∈ A) = true) = A := by ext; simp
  have h := hs w true
  rw [hf] at h
  have ht : univ.filter (fun v => v ∈ A) = A := by ext; simp
  simp only [ite_mul,zero_mul,← sum_filter,ht]
  change (∑ v ∈ A, f v) = 0
  change |∑ v ∈ A, f v| ≤ 1 at h
  let n := #(A.filter fun v => f v = 1)
  have hsign (v : V) : f v = 2 * (if f v = 1 then 1 else 0) - 1 := by
    have hunit : |f v| = 1 := by
      unfold f
      rw [abs_mul,ha _ (mem_univ _)]
      unfold sgn
      split <;> norm_num
    split
    · rename_i hp; rw [hp]; norm_num
    · rename_i hn
      rcases _root_.le_total 0 (f v) with hp|hm
      · exact (hn ((abs_of_nonneg hp).symm.trans hunit)).elim
      · rw [abs_of_nonpos hm] at hunit
        linarith only [hunit]
  have htotal : (∑ v ∈ A, f v) = 2 * (n:ℝ) - A.card := by
    calc
      _ = ∑ v ∈ A, (2 * (if f v = 1 then (1:ℝ) else 0) - 1) :=
        sum_congr rfl fun v _ => hsign v
      _ = _ := by rw [sum_sub_distrib,← mul_sum,sum_boole,sum_const,nsmul_eq_mul,mul_one]
  rw [htotal] at h ⊢
  have h1 : 2 * n ≤ A.card + 1 := by
    exact_mod_cast (show 2 * (n:ℝ) ≤ A.card + 1 by linarith only [(abs_le.mp h).2])
  have h2 : A.card ≤ 2 * n + 1 := by
    exact_mod_cast (show (A.card:ℝ) ≤ 2 * (n:ℝ) + 1 by linarith only [(abs_le.mp h).1])
  obtain ⟨k,hk⟩ := he
  exact sub_eq_zero.mpr (by exact_mod_cast (show 2*n = A.card by omega))

#print axioms vertex_pair

variable {B : Type*} [DecidableEq B] {G : SimpleGraph V} [DecidableRel G.Adj]
    {x y : Sym2 V → V} {right : V → Prop} [DecidablePred right] {b : V → V → B}
    {m : ℕ} {D C : ℝ} {F : Finset (Sym2 V)} {U : Finset V}
    [DecidableRel (Split.sub F).Adj]

theorem Near.pair_source (H : Near G x y right b F m D C) (hp : Pool F x y right U D C)
    {A : Finset V} (ha : A ⊆ U) (σ : V → ℝ) (he : ∀ v ∈ A, |σ v| = 1)
    (hz : ∀ v, v ∉ A → σ v = 0) (ht : ∑ v, σ v = 0) :
    let z := (W (Split.sub F)) *ᵥ (fun i => D * σ i / degAt F x y i)
    (∀ v, |z v| ≤ 2 * sparse D) ∧ (∀ c, load F x y z (fun _ => c) = 0) ∧
    ∀ T, load F x y z (bit T) = ∑ i ∈ U, σ i * (D * step F x y (bit T) i) := by
  obtain ⟨_,_,_,M⟩ := hp.2.1
  let g (i : V) := D * σ i / degAt F x y i
  let z := W (Split.sub F) *ᵥ g
  have hw : z = step F x y g := by
    funext i
    change (∑ j, W (Split.sub F) i j * g j) = step F x y g i
    rw [step,H.neighborSum_eq,H.degree_eq,sum_div]
    have hf : (Split.sub F).neighborFinset i = univ.filter (fun j => (Split.sub F).Adj i j) := by
      ext j
      simp [mem_neighborFinset]
    rw [hf,sum_filter]
    apply sum_congr rfl
    intro j _
    simp only [W,of_apply]
    split <;> ring
  have hg (i : V) : |g i| ≤ 2 * bit U i := by
    by_cases hi : i ∈ A
    · unfold g
      rw [abs_div,abs_mul,abs_of_pos (M.positive i),abs_of_pos M.pos,he i hi,
        bit,ite_eq_left (ha hi),mul_one,mul_one,div_le_iff₀ (M.positive i)]
      linarith only [M.half i]
    · simp only [g,hz i hi,mul_zero,zero_div,abs_zero]
      unfold bit
      split <;> norm_num
  have hstep (p q : V → ℝ) : load F x y (step F x y p) q =
      ∑ i ∈ F, (p (y i) * q (x i) + p (x i) * q (y i)) := by
    rw [load,← degree_sum F x y (fun i => step F x y p i * q i)]
    have hev (i : V) : degAt F x y i * (step F x y p i * q i) =
        neighborSum F x y p i * q i := by
      rw [step,← mul_assoc,mul_div_cancel₀ _ (M.positive i).ne']
    simp_rw [hev,neighborSum,sum_mul]
    rw [sum_comm]
    apply sum_congr rfl
    intro i _
    simp only [add_mul,ite_mul,zero_mul,sum_add_distrib,sum_ite_eq,mem_univ,ite_true]
  have htest (f : V → ℝ) : load F x y z f = ∑ i, σ i * (D * step F x y f i) := by
    calc
      _ = load F x y (step F x y f) g := by
        rw [hw,hstep,hstep]
        exact sum_congr rfl fun _ _ => by ring
      _ = _ := by
        rw [load,← degree_sum F x y (fun i => step F x y f i * g i)]
        apply sum_congr rfl
        intro i _
        rw [mul_left_comm,show g i = D * σ i / degAt F x y i from rfl,
          mul_div_cancel₀ _ (M.positive i).ne']
        ring
  refine ⟨?_,?_,?_⟩
  · intro v
    change |z v| ≤ _
    rw [hw,step,abs_div,abs_of_pos (M.positive v),div_le_iff₀ (M.positive v),
      mul_assoc]
    apply le_trans _ (mul_le_mul_of_nonneg_left (hp.1 v).2 (by norm_num : (0:ℝ) ≤ 2))
    rw [H.neighborSum_eq,H.neighborSum_eq,mul_sum]
    exact (abs_sum_le_sum_abs _ _).trans (sum_le_sum fun i _ => hg i)
  · intro c
    change load F x y z _ = _
    have hconst (i : V) : step F x y (fun _ => c) i = c := by
      rw [step,div_eq_iff (M.positive i).ne',H.neighborSum_eq,H.degree_eq,
        sum_const,nsmul_eq_mul,card_neighborFinset_eq_degree,mul_comm]
    rw [htest]
    simp_rw [hconst]
    rw [← sum_mul,ht,zero_mul]
  · intro T
    change load F x y z _ = _
    rw [htest]
    symm
    apply sum_subset (subset_univ _)
    intro i _ hi
    rw [hz i (fun h => hi (ha h)),zero_mul]

#print axioms Near.pair_source
end
end Erdos585.Common
