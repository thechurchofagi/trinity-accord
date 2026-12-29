/- Apache-2.0. Cover paths with forbidden visits and repetitions by products. -/
import WordMass
namespace Erdos585.Switching
open Matrix Finset
noncomputable section
variable {I : Type} [Fintype I] [DecidableEq I] {A : Matrix I I ℝ}

lemma union_cost {ι α : Type*} [DecidableEq α] (s : Finset ι)
    (t : ι → Finset α) {f : α → ℝ} (hf : ∀ a, 0 ≤ f a) :
    ∑ a ∈ s.biUnion t, f a ≤ ∑ i ∈ s, ∑ a ∈ t i, f a := by
  classical
  induction s using Finset.induction_on with
  | empty => simp
  | @insert i s hi ih =>
    rw [biUnion_insert,sum_insert hi]
    have he := sum_union_inter (s₁:=t i) (s₂:=s.biUnion t) (f:=f)
    have hz : 0 ≤ ∑ a ∈ t i ∩ s.biUnion t, f a := sum_nonneg fun a _ => hf a
    linarith

lemma image_cost {α β : Type} [DecidableEq β] (s : Finset α) (t : α → β)
    {f : β → ℝ} (hf : ∀ b, 0 ≤ f b) :
    ∑ b ∈ s.image t, f b ≤ ∑ i ∈ s, f (t i) := by
  have h : s.image t = s.biUnion (fun i => {t i}) := by ext; simp [eq_comm]
  rw [h]
  simpa using union_cost s (fun i => {t i}) hf

def glue (v : I) (L R : Finset (List I)) :=
  (L ×ˢ R).image fun z => z.1 ++ v :: z.2

omit [Fintype I] in
lemma mem_glue {v : I} {L R : Finset (List I)} {l r : List I} (hl : l ∈ L) (hr : r ∈ R) :
    l ++ v :: r ∈ glue v L R :=
  mem_image.mpr ⟨(l,r),mem_product.mpr ⟨hl,hr⟩,rfl⟩

omit [Fintype I] in
lemma glue_cost (ha : ∀ i j, 0 ≤ A i j) (x y v : I) (L R : Finset (List I)) :
    ∑ l ∈ glue v L R, pathWt A x l y ≤
    (∑ l ∈ L, pathWt A x l v) * ∑ r ∈ R, pathWt A v r y := by
  apply (image_cost _ _ (fun l => pathWt_nonneg ha x l y)).trans_eq
  rw [sum_product,sum_mul]
  simp only [cut_word,mul_sum]

def hit (F : Finset I) (s u : Finset ℕ) :=
  F.biUnion fun v => glue v (bag I s) (bag I u)
def repeatAt (I : Type) [Fintype I] [DecidableEq I] (s u w : Finset ℕ) :=
  univ.biUnion fun v : I => glue v (bag I s) (glue v (bag I u) (bag I w))

lemma hit_cost (ha : ∀ i j, 0 ≤ A i j) (x : I) (F : Finset I) (s u : Finset ℕ) :
    ∑ l ∈ hit F s u, pathWt A x l x ≤ ∑ v ∈ F, mass A s x v * mass A u v x := by
  apply (union_cost _ _ (fun l => pathWt_nonneg ha x l x)).trans
  apply sum_le_sum
  intro v _
  simpa only [bag_mass] using glue_cost ha x x v (bag I s) (bag I u)

lemma repeat_cost (ha : ∀ i j, 0 ≤ A i j) (x : I) (s u w : Finset ℕ) :
    ∑ l ∈ repeatAt I s u w, pathWt A x l x ≤
    ∑ v, mass A s x v * (mass A u v v * mass A w v x) := by
  apply (union_cost _ _ (fun l => pathWt_nonneg ha x l x)).trans
  apply sum_le_sum
  intro v _
  apply (glue_cost ha x x v (bag I s) _).trans
  simp only [← bag_mass]
  exact mul_le_mul_of_nonneg_left (glue_cost ha v x v _ _)
    (sum_nonneg fun l _ => pathWt_nonneg ha x l v)

#print axioms hit_cost
#print axioms repeat_cost
end
end Erdos585.Switching
