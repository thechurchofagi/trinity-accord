/- Apache-2.0. Reduce signed rectangle tests to large connected pieces. -/
import WeightedRect

namespace Erdos585.Bands
open Finset Energy
variable {I V : Type*} [Fintype I] [DecidableEq V]

def edgesIn (x y : I → V) (S T : Finset V) : Finset I :=
  univ.filter (fun i => x i ∈ S ∧ y i ∈ T)

/-- The two vertex sets are treated as separate sides of a bipartite graph.
    A proper nonempty piece must have an edge to its complement. -/
def Atomic (x y : I → V) (S T : Finset V) : Prop :=
  ¬ ∃ S' ⊆ S, ∃ T' ⊆ T, 0 < S'.card + T'.card ∧ S'.card + T'.card < S.card + T.card ∧
    edgesIn x y S' (T \ T') = ∅ ∧ edgesIn x y (S \ S') T' = ∅

lemma bil_edges (x y : I → V) (σ : I → ℝ) (S T : Finset V) :
    bil x y σ (bit S) (bit T) = ∑ i ∈ edgesIn x y S T, σ i := by
  unfold bil edgesIn
  rw [sum_filter]
  apply sum_congr rfl
  intro i _
  by_cases hx : x i ∈ S <;> by_cases hy : y i ∈ T <;> simp [bit,hx,hy]

private lemma bil_split (x y : I → V) (σ : I → ℝ) {S T S' T' : Finset V}
    (hS : S' ⊆ S) (hT : T' ⊆ T) (h₁ : edgesIn x y S' (T \ T') = ∅)
    (h₂ : edgesIn x y (S \ S') T' = ∅) :
    bil x y σ (bit S) (bit T) = bil x y σ (bit S') (bit T') +
      bil x y σ (bit (S \ S')) (bit (T \ T')) := by
  classical
  have he : edgesIn x y S T =
      edgesIn x y S' T' ∪ edgesIn x y (S \ S') (T \ T') := by
    ext i
    have hn₁ : i ∉ edgesIn x y S' (T \ T') := by rw [h₁]; simp
    have hn₂ : i ∉ edgesIn x y (S \ S') T' := by rw [h₂]; simp
    have hx : x i ∈ S' → x i ∈ S := fun h => hS h
    have hy : y i ∈ T' → y i ∈ T := fun h => hT h
    simp only [edgesIn,mem_union,mem_filter,mem_univ,true_and,mem_sdiff] at hn₁ hn₂ ⊢
    tauto
  have hd : Disjoint (edgesIn x y S' T') (edgesIn x y (S \ S') (T \ T')) := by
    intro U hU hU' i hi
    exact ((mem_sdiff.mp (mem_filter.mp (hU' hi)).2.1).2 (mem_filter.mp (hU hi)).2.1).elim
  rw [bil_edges,bil_edges,bil_edges,he,sum_union hd]

private lemma small_sq (x y : I → V) (σ : I → ℝ) (α D r : ℝ) (hD : 0 ≤ D) (hr : 0 ≤ r)
    (hm : 2*r*D ≤ α^2) (hs : ∀ i, |σ i| ≤ 1) (S T : Finset V)
    (hcap : (#(edgesIn x y S T) : ℝ) ≤ D * S.card ∧
      (#(edgesIn x y S T) : ℝ) ≤ D * T.card)
    (hsmall : (#(edgesIn x y S T) : ℝ) ≤ r * (S.card + (T.card : ℝ))) :
    (bil x y σ (bit S) (bit T))^2 ≤ α^2 * S.card * T.card := by
  let n := (#(edgesIn x y S T) : ℝ)
  have hn : 0 ≤ n := Nat.cast_nonneg _
  have h : |bil x y σ (bit S) (bit T)| ≤ n := by
    rw [bil_edges]
    apply (abs_sum_le_sum_abs _ _).trans
    apply le_trans (sum_le_sum (fun i _ => hs i))
    rw [sum_const,nsmul_eq_mul,mul_one]
  calc
    _ ≤ n^2 := by rw [← sq_abs]; exact pow_le_pow_left₀ (abs_nonneg _) h 2
    _ ≤ r * (S.card + (T.card : ℝ)) * n := by
      rw [sq]
      exact mul_le_mul_of_nonneg_right hsmall hn
    _ = r * (n * S.card + n * T.card) := by ring
    _ ≤ r * ((D * T.card) * S.card + (D * S.card) * T.card) := by
      exact mul_le_mul_of_nonneg_left (add_le_add
        (mul_le_mul hcap.2 le_rfl (Nat.cast_nonneg _) (mul_nonneg hD (Nat.cast_nonneg _)))
        (mul_le_mul hcap.1 le_rfl (Nat.cast_nonneg _) (mul_nonneg hD (Nat.cast_nonneg _)))) hr
    _ = 2*r*D * S.card * T.card := by ring
    _ ≤ _ := mul_le_mul_of_nonneg_right
      (mul_le_mul_of_nonneg_right hm (Nat.cast_nonneg _)) (Nat.cast_nonneg _)

private lemma atomic_rect (x y : I → V) (σ : I → ℝ) (α : ℝ) (hα : 0 ≤ α)
    (h : ∀ S T : Finset V, Atomic x y S T →
      (bil x y σ (bit S) (bit T))^2 ≤ α^2 * S.card * T.card) : Rect x y σ α := by
  intro S T a b ha hb
  generalize hn : S.card + T.card = n
  induction n using Nat.strong_induction_on generalizing S T with
  | ind n ih =>
    by_cases hat : Atomic x y S T
    · apply le_of_sq_le_sq _ (by positivity)
      rw [mul_pow,mul_pow,sq_abs]
      apply (mul_le_mul_of_nonneg_right
        (mul_le_mul_of_nonneg_right (h S T hat) (sq_nonneg a)) (sq_nonneg b)).trans
      have h₁ : 0 ≤ α^2 * (a^2 * (S.card : ℝ))^2 := by positivity
      have h₂ : 0 ≤ α^2 * (b^2 * (T.card : ℝ))^2 := by positivity
      have h₃ : 0 ≤ α^2 * a^2 * b^2 * (S.card : ℝ) * T.card := by positivity
      linarith only [h₁,h₂,h₃]
    unfold Atomic at hat
    obtain ⟨S',hS,T',hT,hpos,hlt,h₁,h₂⟩ := not_not.mp hat
    have hsc := card_sdiff_add_card_eq_card hS
    have htc := card_sdiff_add_card_eq_card hT
    have hs' : ((S \ S').card : ℝ) + S'.card = S.card := by exact_mod_cast hsc
    have ht' : ((T \ T').card : ℝ) + T'.card = T.card := by exact_mod_cast htc
    have hA := ih (S'.card + T'.card) (by omega) S' T' rfl
    have hB := ih ((S \ S').card + (T \ T').card) (by omega) (S \ S') (T \ T') rfl
    rw [bil_split x y σ hS hT h₁ h₂]
    apply (mul_le_mul_of_nonneg_right
      (mul_le_mul_of_nonneg_right (abs_add_le _ _) ha) hb).trans
    rw [add_mul,add_mul]
    apply (add_le_add hA hB).trans_eq
    rw [← hs',← ht']
    ring

/-- Sparsity and the two degree caps handle small rectangles. Only large
    atomic rectangles require an independent signed discrepancy estimate. -/
theorem extend_rect (x y : I → V) (σ : I → ℝ) (α D r : ℝ) (m : ℕ)
    (hα : 0 ≤ α) (hD : 0 ≤ D) (hr : 0 ≤ r) (hm : 2*r*D ≤ α^2)
    (hs : ∀ i, |σ i| ≤ 1)
    (hcap : ∀ S T, (#(edgesIn x y S T) : ℝ) ≤ D * S.card ∧
      (#(edgesIn x y S T) : ℝ) ≤ D * T.card)
    (hsmall : ∀ S T : Finset V, S.card + T.card ≤ m →
      (#(edgesIn x y S T) : ℝ) ≤ r * (S.card + (T.card : ℝ)))
    (hlarge : ∀ S T : Finset V, m < S.card + T.card → Atomic x y S T →
      (bil x y σ (bit S) (bit T))^2 ≤ α^2 * S.card * T.card) :
    Rect x y σ α := by
  apply atomic_rect x y σ α hα
  intro S T hat
  rcases le_or_gt (S.card + T.card) m with h | h
  · exact small_sq x y σ α D r hD hr hm hs S T (hcap S T) (hsmall S T h)
  · exact hlarge S T h hat

#print axioms extend_rect
end Erdos585.Bands
