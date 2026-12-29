/- Apache-2.0. Lowering a row cap by two. If the large loads account
   for at most 1/32 of the row budget, the next Low instance survives.
   The asymmetric case uses a random half of the columns. -/
import Bernoulli
import DenseBands
open Finset SimpleGraph
namespace Erdos585.Dense
noncomputable section
variable {V : Type} [DecidableEq V] {X Y A : Finset V} {N : V → Finset V}
    {s D : ℕ} {G : SimpleGraph V}

private lemma mid_row (hs : 192 ≤ s) (ha : A ⊆ X) (hc : #A ≤ s) :
    (1/2:ℝ)*A.card - s/16 ≤ ∑ S ∈ X.powerset, law X (1/2) S *
      ↑(min #(S ∩ A) (s/2)) := by
  let W := law X (1/2)
  have hs' : (192:ℝ) ≤ s := by exact_mod_cast hs
  have hc' : (A.card:ℝ) ≤ s := by exact_mod_cast hc
  have hv := law_variance (1/2) ha
  have he := law_mean (1/2) ha
  have hm := law_mass X (1/2)
  have hu : ∑ S ∈ X.powerset, W S * (↑(S ∩ A).card -
      ((↑(S ∩ A).card:ℝ) - 1/2*A.card)^2 * (1/24) - 7) ≤
      ∑ S ∈ X.powerset, W S * ↑(min #(S ∩ A) (s/2)) := by
    apply sum_le_sum
    intro S _
    apply mul_le_mul_of_nonneg_left _ (law_nonneg (by norm_num) (by norm_num))
    rw [Nat.cast_min]
    apply le_min
    · linarith only [sq_nonneg ((↑(S ∩ A).card:ℝ)-1/2*A.card)]
    have hfloor : (s:ℝ) ≤ 2*↑(s/2:ℕ) + 1 := by exact_mod_cast (show s ≤ 2*(s/2)+1 by omega)
    linarith only [hc',hfloor,sq_nonneg ((↑(S ∩ A).card:ℝ)-1/2*A.card-12)]
  apply le_trans _ hu
  simp only [mul_sub,← mul_assoc,sum_sub_distrib,← sum_mul,W]
  linarith only [hv,he,hm,hc',hs']

private lemma mid_sample (hs : 192 ≤ s) (hy : Y.Nonempty)
    (hn : ∀ y ∈ Y, N y ⊆ X ∧ #(N y) ≤ s)
    (hsize : 7*#Y ≤ 4*#X)
    (hm : (8*#X+7*#Y)*s ≤ 32*∑ y ∈ Y, #(N y)) :
    ∃ S ⊆ X, S.Nonempty ∧ (S.card + Y.card) * (s/2) ≤
      4 * ∑ y ∈ Y, min #(S ∩ N y) (s/2) := by
  let W := law X (1/2)
  let value (S : Finset V) := ∑ y ∈ Y, min #(S ∩ N y) (s/2)
  have hsum : (1/2:ℝ)*↑(∑ y ∈ Y, #(N y)) - Y.card*(s/16:ℝ) ≤
      ∑ S ∈ X.powerset, W S * (value S:ℝ) := by
    simp only [value,Nat.cast_sum,mul_sum]
    rw [sum_comm (s:=X.powerset)]
    convert sum_le_sum (s:=Y) (fun y hy' => mid_row hs (hn y hy').1 (hn y hy').2) using 1
    rw [sum_sub_distrib,sum_const,nsmul_eq_mul]
  have hm' : (8*(X.card:ℝ)+7*Y.card)*s ≤ 32*↑(∑ y ∈ Y, #(N y)) := by exact_mod_cast hm
  have hc : 7*(Y.card:ℝ) ≤ 4*X.card := by exact_mod_cast hsize
  have hs' : (0:ℝ) < s := by exact_mod_cast (show 0 < s by omega)
  have hy' : (0:ℝ) < Y.card := by exact_mod_cast card_pos.mpr hy
  obtain ⟨S,hS,hlt⟩ : ∃ S ∈ X.powerset,
      ((S.card:ℝ)+Y.card)*s < 8*(value S:ℝ) := by
    by_contra! hfail
    have h := sum_le_sum (s:=X.powerset) (fun S hS =>
      mul_le_mul_of_nonneg_left (hfail S hS)
        (show 0 ≤ W S from law_nonneg (by norm_num) (by norm_num)))
    have hid (S) : W S * (8*(value S:ℝ)) = W S * value S * 8 := by ring
    have hmean : ∑ S ∈ X.powerset, W S * S.card = (1/2:ℝ)*X.card := by
      refine Eq.trans (sum_congr rfl ?_) (law_mean _ (Subset.refl X))
      intro S hS
      rw [inter_eq_left.mpr (mem_powerset.mp hS)]
    have hmass : ∑ S ∈ X.powerset, W S = 1 := law_mass _ _
    simp only [hid,← mul_assoc,mul_add,sum_add_distrib,← sum_mul,hmass,hmean] at h
    linarith only [h,hsum,hm',mul_le_mul_of_nonneg_right hc hs'.le,mul_pos hy' hs']
  have hv : (S.card + Y.card)*s < 8 * value S := by exact_mod_cast hlt
  refine ⟨S,mem_powerset.mp hS,?_,?_⟩
  · by_contra hem
    rw [not_nonempty_iff_eq_empty.mp hem] at hv
    simp [value] at hv
  · have ht := Nat.mul_le_mul_left (S.card + Y.card) (show 2*(s/2) ≤ s by omega)
    rw [Nat.mul_left_comm _ 2] at ht
    change _ ≤ 4 * value S
    omega

private lemma mid_trim (hs : 192 ≤ s) (hx : X.Nonempty) (hy : Y.Nonempty)
    (hn : ∀ y ∈ Y, N y ⊆ X ∧ #(N y) ≤ s)
    (hm : (8*#X+7*#Y)*s ≤ 32*∑ y ∈ Y, #(N y)) :
    ∃ S ⊆ X, S.Nonempty ∧ ∃ Z ⊆ Y, Z.Nonempty ∧
      (S.card + Z.card) * (s/2) ≤ 4 * ∑ y ∈ Z, min #(S ∩ N y) (s/2) := by
  by_cases hsize : 7*#Y ≤ 4*#X
  · obtain ⟨S,hS,hS',ht⟩ := mid_sample hs hy hn hsize hm
    exact ⟨S,hS,hS',Y,Subset.rfl,hy,ht⟩
  let f (y : V) := min #(X ∩ N y) (s/2)
  let Z := Y.filter (fun y => s/2 ≤ 4*f y)
  have ht (y) (hy' : y ∈ Y) :
      40 * #(N y) ≤ 24*(if s/2 ≤ 4*f y then 4*f y - s/2 else 0) + 5*s := by
    unfold f
    rw [inter_eq_right.mpr (hn y hy').1]
    have := (hn y hy').2
    split <;> omega
  have h := sum_le_sum ht
  simp only [← mul_sum,sum_add_distrib,← sum_filter,sum_const,smul_eq_mul] at h
  have hz : ∑ y ∈ Z, (4*f y - s/2) = 4*(∑ y ∈ Z, f y) - #Z*(s/2) := by
    rw [sum_tsub_distrib Z (f:=fun y => 4*f y) (g:=fun _ => s/2) (fun _ hy' => (mem_filter.mp hy').2),← mul_sum,sum_const,smul_eq_mul]
  change 40 * (∑ y ∈ Y, #(N y)) ≤ 24 * (∑ y ∈ Z, (4*f y - s/2)) + 5 * (#Y*s) at h
  rw [hz] at h
  have hxy := Nat.mul_le_mul_right s (le_of_not_ge hsize)
  rw [Nat.mul_assoc,Nat.mul_assoc 7] at hxy
  rw [Nat.add_mul,Nat.mul_assoc 8,Nat.mul_assoc 7] at hm
  have hX := Nat.mul_le_mul_left #X (show 2*(s/2) ≤ s by omega)
  rw [Nat.mul_left_comm _ 2] at hX
  have hpos := Nat.mul_pos (card_pos.mpr hx) (show 0 < s/2 by omega)
  have hg : (#X+#Z)*(s/2) ≤ 4*∑ y ∈ Z, f y := by
    rw [Nat.add_mul]
    omega
  refine ⟨X,Subset.rfl,hx,Z,filter_subset _ _,?_,hg⟩
  by_contra hem
  rw [not_nonempty_iff_eq_empty.mp hem] at hg
  simp only [card_empty,Nat.add_zero,sum_empty,Nat.mul_zero] at hg
  omega


theorem mid_low (hd : Disjoint X Y) (hy : Y.Nonempty) (hs : 192 ≤ s)
    (hn : ∀ y ∈ Y, N y ⊆ X ∧ (N y).card ≤ s ∧ ∀ x ∈ N y, G.Adj y x)
    (hstart : (#X+#Y)*s ≤ 4*∑ y ∈ Y, #(N y)) (D : ℕ) :
    Low G (s/2) D ∨ Y.card*s < 32*∑ x ∈ X with D < load Y N x, load Y N x := by
  let B := X.filter (fun x => ¬D < load Y N x)
  have hb : B ⊆ X := filter_subset _ _
  have htot : ∑ x ∈ X, load Y N x = ∑ y ∈ Y, #(N y) := by
    rw [load_sum]
    exact sum_congr rfl (fun y hy' => by rw [inter_eq_left.mpr (hn y hy').1])
  by_cases hh : Y.card*s < 32*∑ x ∈ X with D < load Y N x, load Y N x
  · exact .inr hh
  left
  have hsum := sum_filter_add_sum_filter_not X (fun x => D < load Y N x) (load Y N)
  rw [htot] at hsum
  have hm : (8*#B + 7*#Y)*s ≤ 32*∑ y ∈ Y, #(N y ∩ B) := by
    rw [← load_sum,Nat.add_mul,Nat.mul_assoc 8,Nat.mul_assoc 7]
    have := Nat.mul_le_mul_right s (card_le_card hb)
    rw [Nat.add_mul] at hstart
    unfold B at *
    omega
  have hne : B.Nonempty := by
    by_contra hem
    rw [not_nonempty_iff_eq_empty.mp hem] at hm
    simp only [card_empty,Nat.mul_zero,Nat.zero_add,inter_empty,sum_const_zero,
      Nat.mul_assoc] at hm
    have hp := Nat.mul_pos (card_pos.mpr hy) (show 0 < s by omega)
    omega
  obtain ⟨S,hS,hS',Z,hZ,hZ',he⟩ := mid_trim hs hne hy
    (N:=fun y => N y ∩ B)
    (fun y hy' => ⟨inter_subset_right, (card_le_card inter_subset_left).trans (hn y hy').2.1⟩) hm
  choose M hM hm' using (fun y => exists_subset_card_eq
    (min_le_left #(S ∩ (N y ∩ B)) (s/2)))
  have hsub (y) : M y ⊆ N y := (hM y).trans (inter_subset_right.trans inter_subset_left)
  refine ⟨S,Z,M,Disjoint.mono (hS.trans hb) hZ hd,hS',hZ',?_,?_,?_⟩
  · intro y hy'
    exact ⟨(hM y).trans inter_subset_left,(hm' y).trans_le (min_le_right _ _),
      fun x hx => (hn y (hZ hy')).2.2 x (hsub y hx)⟩
  · intro x hx
    exact (load_mono hZ (fun y _ => hsub y) x).trans (not_lt.mp (mem_filter.mp (hS hx)).2)
  · simp_rw [hm']
    exact he

#print axioms mid_low
end
end Erdos585.Dense
