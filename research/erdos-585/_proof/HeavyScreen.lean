/- Apache-2.0. A complete label screen with an explicit cost. -/
import HeavyChain

namespace Erdos585.Dense
open Finset SimpleGraph Heavy

private lemma cost_union {α : Type*} [DecidableEq α] (f : α → ℝ)
    (hf : ∀ x, 0 ≤ f x) (A B : Finset α) :
    ∑ i ∈ A ∪ B, f i ≤ (∑ i ∈ A, f i) + ∑ i ∈ B, f i := by
  rw [← sum_union_inter]
  exact le_add_of_nonneg_right (sum_nonneg fun i _ => hf i)

private lemma cost_biUnion {α β : Type*} [DecidableEq β] (f : β → ℝ)
    (hf : ∀ x, 0 ≤ f x) (A : Finset α) (B : α → Finset β) :
    ∑ i ∈ A.biUnion B, f i ≤ ∑ j ∈ A, ∑ i ∈ B j, f i := by
  classical
  induction A using Finset.induction_on with
  | empty => simp
  | @insert a s ha ih =>
    rw [biUnion_insert,sum_insert ha]
    exact (cost_union f hf _ _).trans (add_le_add le_rfl ih)

theorem heavy_screen {V : Type*} [DecidableEq V] {G : SimpleGraph V}
    {X Y : Finset V} {N : V → Finset V} {h q r D g : ℕ}
    (hG : ¬ K44 ⊑ G)
    (hn : ∀ y ∈ Y, N y ⊆ X ∧ (N y).card = h ∧ ∀ x ∈ N y, G.Adj y x)
    (hl : ∀ x ∈ X, load Y N x ≤ q) (hr : 0 < r) (hD : q*h ≤ D*r)
    (hh : 1 ≤ h) (hq : h ≤ q) :
    ∃ (b : V → V → V) (bad : Finset (Finset V)), Screen X Y N b bad g ∧
      ∑ B ∈ bad, ((h:ℝ)/q)^B.card ≤
        (X.card:ℝ) * (3*(4*(D:ℝ))^3*h / q + (g+1:ℝ)*(h:ℝ)^(2*g+2)*r/q) := by
  obtain ⟨b,F,hFY,hF,hcap,hcode⟩ := heavy_blocks hG hn hl hr hD
  let singletonBad := F.image fun y => ({y} : Finset V)
  let B := casesAt X Y N r
  let C := (range (g+1)).biUnion B
  refine ⟨b,singletonBad ∪ C,⟨?_,?_,?_⟩,?_⟩
  · intro S hS
    rcases mem_union.mp hS with hs|hs
    · obtain ⟨y,hy,rfl⟩ := mem_image.mp hs
      exact ⟨singleton_subset_iff.mpr (hFY hy),singleton_nonempty _⟩
    · obtain ⟨k,_,hk⟩ := mem_biUnion.mp hs
      obtain ⟨_,hSY,hsize⟩ := mem_filter.mp hk
      exact ⟨hSY,card_pos.mp (by omega)⟩
  · intro y hy hnot
    exact hcap y hy (fun he => hnot (mem_union_left _ (mem_image.mpr ⟨y,he,rfl⟩)))
  · intro v hv p hp hg a z ha hz hne
    obtain ⟨S,hs,ht⟩ := catch_cycle b hcode v hv p hp hg a z ha hz hne
    exact ⟨S,mem_union_right _ hs,ht⟩
  let cost := fun A : Finset V => ((h:ℝ)/q)^A.card
  have hf : ∀ A, 0 ≤ cost A := by intro A; unfold cost; positivity
  have hp : (0:ℝ) < q := by exact_mod_cast hh.trans hq
  have hh' : (1:ℝ) ≤ h := by exact_mod_cast hh
  apply (cost_union cost hf singletonBad C).trans
  rw [mul_add]
  apply add_le_add
  · have he : ∀ i ∈ singletonBad, cost i = (h:ℝ)/q := by
      intro i hi
      obtain ⟨y,_,rfl⟩ := mem_image.mp hi
      simp [cost]
    have hsize : (singletonBad.card:ℝ) ≤ (X.card:ℝ)*3*(4*(D:ℝ))^3 := by
      exact_mod_cast (show singletonBad.card ≤ X.card*3*(4*D)^3 from card_image_le.trans hF)
    calc
      _ = ∑ _ ∈ singletonBad, (h:ℝ)/q := sum_congr rfl he
      _ = _ := by rw [sum_const,nsmul_eq_mul]
      _ ≤ (X.card:ℝ)*3*(4*D)^3*(h/q) := mul_le_mul_of_nonneg_right hsize (by positivity)
      _ = _ := by ring
  · apply (cost_biUnion cost hf _ _).trans
    calc
      _ ≤ ∑ _ ∈ range (g+1), (X.card:ℝ)*h^(2*g+2)*r/q := by
        apply sum_le_sum
        intro k hk
        have hk' : k ≤ g := Nat.lt_succ_iff.mp (mem_range.mp hk)
        have he : ∀ i ∈ B k, cost i = ((h:ℝ)/q)^(k+1) := by
          intro i hi
          unfold cost
          rw [(mem_filter.mp hi).2.2]
        have hsize : ((B k).card:ℝ) ≤ (X.card:ℝ)*(((q:ℝ)*h)^k*r) := by
          exact_mod_cast case_bound (fun y hy => ⟨(hn y hy).1,(hn y hy).2.1⟩) hl r k
        calc
          _ = ∑ _ ∈ B k, ((h:ℝ)/q)^(k+1) := sum_congr rfl he
          _ = _ := by rw [sum_const,nsmul_eq_mul]
          _ ≤ (X.card:ℝ)*(((q:ℝ)*h)^k*r)*((h:ℝ)/q)^(k+1) :=
            mul_le_mul_of_nonneg_right hsize (by positivity)
          _ = (X.card:ℝ)*h^(2*k+1)*r/q := by
            rw [mul_pow,div_pow,pow_succ,pow_succ,pow_succ,pow_mul]
            field_simp
            ring
          _ ≤ _ := by
            have he' := pow_le_pow_right₀ hh' (show 2*k+1 ≤ 2*g+2 by omega)
            exact div_le_div_of_nonneg_right (mul_le_mul_of_nonneg_right
              (mul_le_mul_of_nonneg_left he' (Nat.cast_nonneg _)) (Nat.cast_nonneg _)) hp.le
      _ = _ := by
        rw [sum_const,nsmul_eq_mul,card_range,Nat.cast_add,Nat.cast_one]
        ring

#print axioms heavy_screen
end Erdos585.Dense
