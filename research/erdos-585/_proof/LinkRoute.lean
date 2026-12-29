/- Apache-2.0. One-point marginals suffice. No independence between
   paths is required and no lower bound on acceptance is an input. -/
import LinkChoice
namespace Erdos585.Link
open Finset
noncomputable section
variable {V K Ω I : Type} [DecidableEq V]
   {b a : ℝ} {tests : Finset K}
variable [DecidableEq I] {U : Finset I} {w : K → V → ℝ} {m : I → K → ℝ}
  {A : I → Finset Ω} {p : I → Ω → ℝ} {Y : I → Ω → Finset V}


def hit (A : Finset Ω) (p : Ω → ℝ) (Y : Ω → Finset V) (v : V) : ℝ :=
  ∑ x ∈ A, if v ∈ Y x then p x else 0

theorem accept {S : Finset Ω} {p : Ω → ℝ} {Y : Ω → Finset V}
    (hp : ∀ x ∈ S, 0 ≤ p x) (hs : ∑ x ∈ S, p x = 1)
    {D : Finset V} (hc : load (hit S p Y) D ≤ 1/2) :
    1/2 ≤ ∑ x ∈ S with Disjoint (Y x) D, p x := by
  classical
  unfold load hit at hc
  rw [sum_comm] at hc
  suffices h : ∑ x ∈ S, p x ≤
      (∑ x ∈ S with Disjoint (Y x) D, p x) +
      ∑ x ∈ S, ∑ v ∈ D, if v ∈ Y x then p x else 0 by linarith only [hs,hc,h]
  rw [sum_filter,← sum_add_distrib]
  apply sum_le_sum
  intro x hx
  have hn (v : V) (_ : v ∈ D) : 0 ≤ if v ∈ Y x then p x else 0 := by
    split
    · exact hp _ hx
    · exact le_rfl
  by_cases h : Disjoint (Y x) D
  · rw [ite_eq_left h]
    exact le_add_of_nonneg_right (sum_nonneg hn)
  obtain ⟨v,hv,hv'⟩ := not_disjoint_iff.mp h
  rw [ite_eq_right h,zero_add]
  exact le_trans (le_of_eq (ite_eq_left hv).symm) (single_le_sum hn hv')

variable [Fintype V]
lemma average {S : Finset Ω} {p : Ω → ℝ} {Y : Ω → Finset V} (w : V → ℝ) :
    (∑ x ∈ S, p x * load w (Y x)) = ∑ v, hit S p Y v * w v := by
  simp only [load,hit,sum_mul,ite_mul,zero_mul]
  rw [sum_comm (s:=univ)]
  apply sum_congr rfl
  intro x _
  rw [← sum_filter,filter_mem_eq_inter,univ_inter,mul_sum]

theorem route [Nonempty Ω] {ε R : ℝ}
    (hb : 0 < b) (ha : (tests.card:ℝ) < Real.exp (a/b))
    (hp : ∀ i ∈ U, ∀ x ∈ A i, 0 ≤ p i x) (hs : ∀ i ∈ U, ∑ x ∈ A i, p i x = 1)
    (hpin : ∀ i ∈ U, ∃ k ∈ tests, w k = hit (A i) (p i) (Y i))
    (hw : ∀ k ∈ tests, ∀ v, 0 ≤ w k v)
    (hload : ∀ k ∈ tests, ∑ v, w k v ≤ R)
    (hinc : ∀ i ∈ U, ∀ k ∈ tests, ∀ x ∈ A i, load (w k) (Y i x) ≤ b)
    (huse : ∀ v, ∑ i ∈ U, hit (A i) (p i) (Y i) v ≤ ε)
    (he : 0 ≤ ε) (hbudget : a + 4*(ε*R) ≤ 1/2) :
    ∃ f : I → Ω, (∀ i ∈ U, f i ∈ A i) ∧
      (U : Set I).PairwiseDisjoint (fun i => Y i (f i)) ∧
      ∀ k ∈ tests, load (w k) (U.biUnion fun i => Y i (f i)) < a + 4*(ε*R) := by
  let M i k := ∑ x ∈ A i, p i x * load (w k) (Y i x)
  have hl (k) (hk : k ∈ tests) (D : Finset V) : 0 ≤ load (w k) D :=
    sum_nonneg fun v _ => hw k hk v
  have hc (k) (hk : k ∈ tests) : a + 4*(∑ i ∈ U, M i k) ≤ a + 4*(ε*R) := by
    apply add_le_add_right
    apply mul_le_mul_of_nonneg_left _ (by norm_num)
    unfold M
    simp_rw [average]
    rw [sum_comm]
    apply le_trans _ (mul_le_mul_of_nonneg_left (hload k hk) he)
    rw [mul_sum]
    apply sum_le_sum
    intro v _
    rw [← sum_mul]
    exact mul_le_mul_of_nonneg_right (huse v) (hw k hk v)
  have hh (i) (hi : i ∈ U) (k) (hk : k ∈ tests) : 0 ≤ M i k ∧
      (∑ x ∈ A i, p i x * load (w k) (Y i x)) ≤ M i k :=
    ⟨sum_nonneg (fun x hx => mul_nonneg (hp i hi x hx) (hl k hk _)),le_rfl⟩
  have hpass (i) (hi : i ∈ U) (D : Finset V)
      (ht : ∀ k ∈ tests, load (w k) D < a+4*∑ j ∈ U, M j k) :
      (1:ℝ)/2 ≤ ∑ x ∈ (A i).filter (fun x => Disjoint (Y i x) D), p i x := by
    obtain ⟨k,hk,heq⟩ := hpin i hi
    apply accept (hp i hi) (hs i hi)
    rw [← heq]
    exact (ht k hk).le.trans ((hc k hk).trans hbudget)
  obtain ⟨f,hf,hd,hv⟩ := disjoint_choice hb ha hp
    (fun i hi k hk x hx => ⟨hl k hk _,hinc i hi k hk x hx⟩) hh hpass
  exact ⟨f,hf,hd,fun k hk => (hv k hk).trans_le (hc k hk)⟩

#print axioms route
end
end Erdos585.Link
