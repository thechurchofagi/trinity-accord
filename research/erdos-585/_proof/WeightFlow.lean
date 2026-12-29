/- Apache-2.0. A finite cut criterion for real flows, applied to the
   bipartite balance condition. The proof eliminates one edge at a time. -/
import State

namespace Erdos585.Common
open Energy Finset
noncomputable section
variable {V I : Type*} [DecidableEq V]

private def jump (u v : V) (A : Finset V) := bit A u - bit A v

private lemma jump_add (u v : V) (A B : Finset V) :
    jump u v (A ∪ B) + jump u v (A ∩ B) = jump u v A + jump u v B := by
  have hb (w : V) : bit (A ∪ B) w + bit (A ∩ B) w = bit A w + bit B w := by
    by_cases ha : w ∈ A <;> by_cases hb : w ∈ B <;> simp [bit,ha,hb]
  unfold jump
  linarith only [hb u,hb v]

private lemma cut_submod (F : Finset I) (x y : I → V) (A B : Finset V) :
    cut F x y (A ∪ B) + cut F x y (A ∩ B) ≤ cut F x y A + cut F x y B := by
  unfold cut
  rw [← sum_add_distrib,← sum_add_distrib]
  apply sum_le_sum
  intro i _
  by_cases ha : x i ∈ A <;> by_cases hb : x i ∈ B <;>
    by_cases hc : y i ∈ A <;> by_cases hd : y i ∈ B <;>
    norm_num [bit,ha,hb,hc,hd]

variable [Fintype V]

/-- Choose the flow on a single edge. A cut requiring a lower bound and
    one requiring an upper bound have union and intersection on which
    the edge contributes nothing. Supermodularity makes the bounds compatible. -/
private lemma choose_flow (u v : V) (γ : ℝ) (hg : 0 ≤ γ) (p : Finset V → ℝ)
    (hs : ∀ A B, p A + p B ≤ p (A ∪ B) + p (A ∩ B))
    (hp : ∀ A, p A ≤ γ * |jump u v A|) :
    ∃ c : ℝ, |c| ≤ γ ∧ ∀ A, p A ≤ c * jump u v A := by
  let L := insert (-γ) ((univ.filter fun A : Finset V => u ∈ A ∧ v ∉ A).image p)
  have hl : -γ ∈ L := mem_insert_self _ _
  have hn : L.Nonempty := ⟨_,hl⟩
  refine ⟨L.max' hn,abs_le.mpr ⟨le_max' L _ hl,?_⟩,?_⟩
  · apply max'_le
    intro a ha
    rcases mem_insert.mp ha with h | h
    · rw [h]; linarith only [hg]
    obtain ⟨A,hA,rfl⟩ := mem_image.mp h
    obtain ⟨hu,hv⟩ := (mem_filter.mp hA).2
    simpa [jump,bit,hu,hv] using hp A
  · intro B
    by_cases hu : u ∈ B
    · by_cases hv : v ∈ B
      · simpa [jump,bit,hu,hv] using hp B
      · have hm : p B ∈ L :=
          mem_insert_of_mem (mem_image_of_mem p (mem_filter.mpr ⟨mem_univ _,hu,hv⟩))
        simpa [jump,bit,hu,hv] using le_max' L _ hm
    by_cases hv : v ∈ B
    · have hB : p B ≤ γ := by simpa [jump,bit,hu,hv] using hp B
      have hmax : L.max' hn ≤ -p B := by
        apply max'_le
        intro a ha
        rcases mem_insert.mp ha with h | h
        · rw [h]; exact neg_le_neg hB
        obtain ⟨A,hA,rfl⟩ := mem_image.mp h
        obtain ⟨hx,hy⟩ := (mem_filter.mp hA).2
        have h₁ : p (A ∪ B) ≤ 0 := by simpa [jump,bit,hx,hv] using hp (A ∪ B)
        have h₂ : p (A ∩ B) ≤ 0 := by simpa [jump,bit,hy,hu] using hp (A ∩ B)
        linarith only [hs A B,h₁,h₂]
      simp only [jump,bit,ite_eq_right hu,ite_eq_left hv,zero_sub,mul_neg,mul_one]
      linarith only [hmax]
    · simpa [jump,bit,hu,hv] using hp B

/-- A modular demand with zero total can be met by flows of absolute value
    at most γ whenever its value on each cut is at most the cut capacity. -/
private theorem route_demand (F : Finset I) (x y : I → V) (γ : ℝ) (hg : 0 ≤ γ)
    (d : Finset V → ℝ) (h₀ : d ∅ = 0) (h₁ : d univ = 0)
    (hm : ∀ A B, d (A ∪ B) + d (A ∩ B) = d A + d B)
    (hd : ∀ A, d A ≤ γ * cut F x y A) :
    ∃ a : I → ℝ, (∀ i ∈ F, |a i| ≤ γ) ∧
      ∀ A, (∑ i ∈ F, a i * jump (x i) (y i) A) = d A := by
  classical
  induction F using Finset.induction_on generalizing d with
  | empty =>
    refine ⟨fun _ => 0,by simp,?_⟩
    intro A
    have he := hm A (univ \ A)
    rw [union_sdiff_of_subset (subset_univ _),inter_sdiff_self,h₀,h₁] at he
    have h (B : Finset V) : d B ≤ 0 := by simpa [cut] using hd B
    rw [sum_empty]
    linarith only [he,h A,h (univ \ A)]
  | @insert i F hi ih =>
    let p := fun A => d A - γ * cut F x y A
    have hs (A B : Finset V) : p A + p B ≤ p (A ∪ B) + p (A ∩ B) := by
      unfold p
      linarith only [hm A B,mul_le_mul_of_nonneg_left (cut_submod F x y A B) hg]
    have hp (A : Finset V) : p A ≤ γ * |jump (x i) (y i) A| := by
      have h := hd A
      unfold p cut jump
      rw [cut,sum_insert hi] at h
      linarith only [h]
    obtain ⟨c,hc,hbound⟩ := choose_flow (x i) (y i) γ hg p hs hp
    let d' := fun A => d A - c * jump (x i) (y i) A
    have hm' (A B : Finset V) : d' (A ∪ B) + d' (A ∩ B) = d' A + d' B := by
      unfold d'
      linarith only [hm A B,congrArg (c * ·) (jump_add (x i) (y i) A B)]
    have hd' (A : Finset V) : d' A ≤ γ * cut F x y A := by
      have h := hbound A
      unfold p at h
      unfold d'
      linarith only [h]
    obtain ⟨a,ha,he⟩ := ih d' (by simp [d',jump,bit,h₀]) (by simp [d',jump,bit,h₁]) hm' hd'
    refine ⟨fun j => if j = i then c else a j,?_,?_⟩
    · intro j hj
      by_cases h : j = i
      · simp [h,hc]
      · simpa only [ite_eq_right h] using ha j ((mem_insert.mp hj).resolve_left h)
    · intro A
      simp only [sum_insert hi,ite_true]
      have hh : (∑ j ∈ F, (if j = i then c else a j) * jump (x j) (y j) A) = d' A := by
        apply Eq.trans _ (he A)
        apply sum_congr rfl
        intro j hj
        rw [ite_eq_right (show j ≠ i from fun h => hi (h ▸ hj))]
      rw [hh]
      unfold d'
      ring

/-- Balance on all cuts yields edge weights within γ of one with weighted
    degree exactly D on both sides of the bipartition. -/
theorem weight_flow {F : Finset I} {x y : I → V} {right : V → Prop}
    [DecidablePred right] {D γ : ℝ} (hside : Sides F x y (side right))
    (bal : Balance F x y univ (side right) D γ) (hg : 0 ≤ γ) :
    ∃ w : I → ℝ, (∀ i ∈ F, |w i - 1| ≤ γ) ∧
      ∀ v, (∑ i ∈ F.filter (fun i => x i = v ∨ y i = v), w i) = D := by
  let d := fun A => D * (∑ v ∈ A, side right v) - flow F x y A
  have hd (A : Finset V) : d A ≤ γ * cut F x y A := by
    rw [show d A = -(flow F x y A - D * ∑ v ∈ A, side right v) by unfold d; ring]
    exact (neg_le_abs _).trans (bal A (subset_univ A))
  have h₀ : d ∅ = 0 := by simp [d,flow,bit]
  have h₁ : d univ = 0 := by
    have h := bal univ Subset.rfl
    simp only [cut,bit,mem_univ,ite_true,sub_self,abs_zero,sum_const_zero,mul_zero] at h
    exact sub_eq_zero.mpr (sub_eq_zero.mp (abs_nonpos_iff.mp h)).symm
  have hm (A B : Finset V) : d (A ∪ B) + d (A ∩ B) = d A + d B := by
    have hf : flow F x y (A ∪ B) + flow F x y (A ∩ B) = flow F x y A + flow F x y B := by
      unfold flow
      rw [← sum_add_distrib,← sum_add_distrib]
      exact sum_congr rfl fun i _ => jump_add (x i) (y i) A B
    unfold d
    linarith only [hf,congrArg (D * ·) (sum_union_inter (s₁ := A) (s₂ := B) (f := side right))]
  obtain ⟨a,ha,he⟩ := route_demand F x y γ hg d h₀ h₁ hm hd
  refine ⟨fun i => 1 + a i,fun i hi => by simpa using ha i hi,?_⟩
  intro v
  have hv : side right v ≠ 0 := by unfold side; split <;> norm_num
  apply mul_left_cancel₀ hv
  rw [sum_filter,mul_sum,mul_comm _ D]
  have hterm (i : I) (hi : i ∈ F) :
      side right v * (if x i = v ∨ y i = v then 1 + a i else 0) =
        jump (x i) (y i) {v} + a i * jump (x i) (y i) {v} := by
    obtain ⟨hx,hy⟩ := hside i hi
    by_cases h : x i = v
    · subst v
      have hne : y i ≠ x i := by intro h; rw [h] at hy; linarith only [hx,hy]
      simp [jump,bit,hne,hx]
    · by_cases h' : y i = v
      · subst v
        simp [jump,bit,h,hy]
        ring
      · simp [jump,bit,h,h']
  rw [sum_congr rfl hterm,sum_add_distrib,he]
  change flow F x y {v} + d {v} = _
  rw [show d {v} = D * side right v - flow F x y {v} by simp [d]]
  ring

#print axioms weight_flow
end
end Erdos585.Common
