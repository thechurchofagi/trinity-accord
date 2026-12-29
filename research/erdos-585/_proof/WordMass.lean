/- Apache-2.0. Paths indexed by the list of internal vertices. -/
import RevPair
namespace Erdos585.Switching
open Matrix Finset
noncomputable section
variable {I : Type} [Fintype I] [DecidableEq I] {A : Matrix I I ℝ}

def listsOf (I : Type) [Fintype I] [DecidableEq I] : ℕ → Finset (List I)
  | 0 => {[]}
  | n+1 => (univ ×ˢ listsOf I n).image (fun z => z.1 :: z.2)

@[simp] lemma lists_mem (l : List I) (n : ℕ) : l ∈ listsOf I n ↔ l.length = n := by
  induction n generalizing l with
  | zero => simp [listsOf]
  | succ n ih => cases l <;> simp [listsOf,ih]

def bag (I : Type) [Fintype I] [DecidableEq I] (s : Finset ℕ) := s.biUnion (listsOf I)
@[simp] lemma bag_mem (l : List I) (s : Finset ℕ) : l ∈ bag I s ↔ l.length ∈ s := by
  simp [bag]

lemma sum_listsOf (A : Matrix I I ℝ) (n : ℕ) (x y : I) :
    ∑ l ∈ listsOf I n, pathWt A x l y = (A^(n+1)) x y := by
  induction n generalizing x with
  | zero => simp [listsOf,pathWt]
  | succ n ih =>
    rw [listsOf,sum_image,sum_product,pow_succ' A (n+1),Matrix.mul_apply]
    · simp only [pathWt,← mul_sum,ih]
    · rintro ⟨a,b⟩ _ ⟨c,d⟩ _ h
      simpa using h

def mass (A : Matrix I I ℝ) (s : Finset ℕ) (x y : I) := ∑ r ∈ s, (A^(r+1)) x y

lemma bag_mass (A : Matrix I I ℝ) (s : Finset ℕ) (x y : I) :
    ∑ l ∈ bag I s, pathWt A x l y = mass A s x y := by
  unfold bag mass
  rw [sum_biUnion]
  · simp only [sum_listsOf]
  · intro i _ j _ ne
    exact disjoint_left.mpr fun l h g =>
      ne (((lists_mem l i).mp h).symm.trans ((lists_mem l j).mp g))

omit [Fintype I] [DecidableEq I] in
lemma cut_word (A : Matrix I I ℝ) (x y v : I) (l r : List I) :
    pathWt A x (l ++ v :: r) y = pathWt A x l v * pathWt A v r y := by
  induction l generalizing x with
  | nil => simp [pathWt]
  | cons j l ih => simp [pathWt,ih,mul_assoc]

omit [Fintype I] [DecidableEq I] in
lemma twice_word {l : List I} (hn : ¬l.Nodup) :
    ∃ v : I, ∃ a b c : List I, l = a ++ v :: (b ++ v :: c) := by
  induction l with
  | nil => simp at hn
  | cons v l ih =>
    by_cases hv : v ∈ l
    · obtain ⟨b,c,h⟩ := List.append_of_mem hv
      exact ⟨v,[],b,c,by simp [h]⟩
    · obtain ⟨i,a,b,c,h⟩ := ih (fun hd => hn (List.nodup_cons.mpr ⟨hv,hd⟩))
      exact ⟨i,v::a,b,c,by simp [h]⟩

#print axioms bag_mass
end
end Erdos585.Switching
