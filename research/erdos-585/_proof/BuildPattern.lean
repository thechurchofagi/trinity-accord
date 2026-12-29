/- Apache-2.0. Uniformly balanced sign coordinates by repeated local pairings.
The labels can be merged in rounds. The number of active incidences shrinks
while each merged label can still drive at most two active incidences. -/
import Seed
import Spare
import Merge
import SignPattern

namespace Erdos585.Bands
open Rademacher Finset SimpleGraph
noncomputable section
variable {I V B : Type*} [DecidableEq I] [Fintype I] [DecidableEq V] [DecidableEq B]

private lemma fibre_comp (A : Finset I) (t m : I → I) (n : ℕ)
    (ht : ∀ j, #(A.filter fun i => t i = j) ≤ n)
    (hm : ∀ j, #(univ.filter fun i => m i = j) ≤ 2) (j : I) :
    #(A.filter fun i => m (t i) = j) ≤ 2*n := by
  let S := univ.filter fun i => m i = j
  have hs : (A.filter fun i => m (t i) = j) ⊆
      S.biUnion (fun u => A.filter fun i => t i = u) := by
    intro i hi
    obtain ⟨hi,he⟩ := mem_filter.mp hi
    exact mem_biUnion.mpr ⟨t i,mem_filter.mpr ⟨mem_univ _,he⟩,mem_filter.mpr ⟨hi,rfl⟩⟩
  apply (card_le_card hs).trans
  apply card_biUnion_le.trans
  calc
    _ ≤ ∑ _u∈S, n := sum_le_sum fun u _ => ht u
    _ = #S * n := by rw [sum_const,smul_eq_mul]
    _ ≤ _ := Nat.mul_le_mul_right n (hm j)

private lemma two_tokens (A U W : Finset I) (t m : I → I)
    (hu : U ⊆ A) (hw : W ⊆ U)
    (ht : ∀ j, #(A.filter fun i => t i = j) ≤ 2)
    (hr : ∀ j, #((A \ U).filter fun i => t i = j) ≤ 1)
    (hm : ∀ j, #(univ.filter fun i => m i = j) ≤ 2)
    (hf : ∀ i ∈ W, ∀ j, m j = m (t i) → j = t i) (j : I) :
    #(((A \ U) ∪ W).filter fun i => m (t i) = j) ≤ 2 := by
  by_cases h : ∃ i ∈ W, m (t i) = j
  · obtain ⟨i,hi,hj⟩ := h
    apply le_trans _ (ht (t i))
    apply card_le_card
    intro l hl
    obtain ⟨hl,he⟩ := mem_filter.mp hl
    exact mem_filter.mpr ⟨union_subset sdiff_subset (hw.trans hu) hl,
      hf i hi (t l) (he.trans hj.symm)⟩
  · apply le_trans _ (fibre_comp (A \ U) t m 1 hr hm j)
    apply card_le_card
    intro i hi
    obtain ⟨hi,he⟩ := mem_filter.mp hi
    exact mem_filter.mpr ⟨(mem_union.mp hi).resolve_right (fun hw' => h ⟨i,hw',he⟩),he⟩

omit [DecidableEq I] [Fintype I] in
private lemma pull_word (a s : I → ℝ) (t m : I → I) (hs : ∀ j, |s j| = 1)
    (w : I → Bool) :
    ∃ w' : I → Bool, signs (fun i => a i * s (t i)) (fun i => m (t i)) w = signs a t w' := by
  refine ⟨fun j => if s j = 1 then w (m j) else !(w (m j)),?_⟩
  funext i
  rcases (abs_eq zero_le_one).mp (hs (t i)) with h|h <;>
    cases he : w (m (t i)) <;> norm_num [signs,sgn,h,he]

omit [Fintype I] in
private lemma replace_sum (A U W : Finset I) (hu : U ⊆ A) (hw : W ⊆ U)
    (x : I → V) (v : V) (σ : I → ℝ)
    (he : (∑ i ∈ U.filter (fun i => x i = v), σ i) = ∑ i ∈ W.filter (fun i => x i = v), σ i) :
    (∑ i ∈ A.filter (fun i => x i = v), σ i) =
      ∑ i ∈ ((A \ U) ∪ W).filter (fun i => x i = v), σ i := by
  have hd (Z : Finset I) (hz : Z ⊆ U) : Disjoint ((A \ U).filter fun i => x i = v)
      (Z.filter fun i => x i = v) :=
    disjoint_left.mpr fun _ hi hl =>
      (mem_sdiff.mp (mem_filter.mp hi).1).2 (hz (mem_filter.mp hl).1)
  have hpre : (∑ i ∈ A.filter (fun i => x i = v), σ i) =
      (∑ i ∈ ((A \ U) ∪ U).filter (fun i => x i = v), σ i) := by
    rw [sdiff_union_of_subset hu]
  rw [hpre,filter_union,filter_union,sum_union (hd U Subset.rfl),sum_union (hd W hw),he]

private structure Round (x y : I → V) (b : V → V → B) (F : Finset I)
    (a : I → ℝ) (t : I → I) (A : Finset I) (q : ℕ) : Prop where
  sub : A ⊆ F
  one : ∀ i∈F, |a i|=1
  zero : ∀ i, i∉F → a i=0
  size : ∀ j, #(univ.filter fun i => t i = j) ≤ 2*2^q
  block : ∀ w c, |∑ i∈F.filter (fun i => blockOf x y b i = c), signs a t w i| ≤ 1
  right : ∀ w v, |∑ i∈F.filter (fun i => y i = v), signs a t w i| ≤ 1
  active : ∀ j, #(A.filter fun i => t i = j) ≤ 2
  left : ∀ w v, (∑ i∈F.filter (fun i => x i = v), signs a t w i) =
    ∑ i∈A.filter (fun i => x i = v), signs a t w i
  count : ∀ v, 2^q * #(A.filter fun i => x i = v) ≤ #(incident x y v) + 3*2^q

private lemma run_rounds (x y : I → V) (b : V → V → B) (F : Finset I) (q : ℕ) :
    ∃ a t A, Round x y b F a t A q := by
  induction q with
  | zero =>
    obtain ⟨a,t,ha,hz,hs,hb,hy⟩ := seed F y (fun i => b (y i) (x i))
    refine ⟨a,t,F,Subset.rfl,ha,hz,by simpa using hs,hb,hy,?_,fun _ _ => rfl,?_⟩
    · intro j
      exact (card_le_card (filter_subset_filter _ (subset_univ F))).trans (hs j)
    · intro v
      rw [pow_zero, one_mul]
      apply le_trans _ (Nat.le_add_right _ _)
      apply card_le_card
      intro i hi
      exact mem_filter.mpr ⟨mem_univ _,Or.inl (mem_filter.mp hi).2⟩
  | succ q ih =>
    obtain ⟨a,t,A,h⟩ := ih
    obtain ⟨U,hu,ht,hr,_,hv⟩ := spare A x t h.active
    have hinj : Set.InjOn t U := by
      intro i hi j hj hij
      exact card_le_one_iff.mp (ht (t j)) (mem_filter.mpr ⟨hi,hij⟩) (mem_filter.mpr ⟨hj,rfl⟩)
    obtain ⟨m,s,W,hw,hs,hm,hf,hx,he⟩ :=
      merge U x t a hinj (fun i hi => h.one i (h.sub (hu hi)))
    refine ⟨fun i => a i * s (t i),fun i => m (t i),(A \ U) ∪ W,
      union_subset (sdiff_subset.trans h.sub) (hw.trans (hu.trans h.sub)),?_,?_,?_,?_,?_,
      two_tokens A U W t m hu hw h.active hr hm hf,?_,?_⟩
    · intro i hi
      rw [abs_mul,h.one i hi,hs,one_mul]
    · intro i hi
      rw [h.zero i hi,zero_mul]
    · intro j
      rw [pow_succ',← mul_assoc]
      exact (fibre_comp univ t m _ h.size hm j).trans_eq (by ring)
    · intro w c
      obtain ⟨w',hh⟩ := pull_word a s t m hs w
      rw [hh]
      exact h.block w' c
    · intro w v
      obtain ⟨w',hh⟩ := pull_word a s t m hs w
      rw [hh]
      exact h.right w' v
    · intro w v
      obtain ⟨w',hh⟩ := pull_word a s t m hs w
      rw [hh,h.left,← hh]
      exact replace_sum A U W hu hw x v _ (he w v)
    · intro v
      have hstep : 2 * #(((A \ U) ∪ W).filter fun i => x i = v) ≤
          #(A.filter fun i => x i = v) + 3 := by
        rw [filter_union]
        have h₁ := card_union_le ((A \ U).filter fun i => x i = v) (W.filter fun i => x i = v)
        have h₂ := hv v
        have h₃ := hx v
        omega
      rw [pow_succ, mul_assoc]
      apply (Nat.mul_le_mul_left (2^q) hstep).trans
      rw [mul_add]
      apply (Nat.add_le_add_right (h.count v) _).trans
      exact le_of_eq (by ring)

omit [DecidableEq I] in
private lemma restrict_signs (F : Finset I) (a : I → ℝ) (t : I → I) (w : I → Bool)
    (hz : ∀ i, i∉F → a i=0) (P : I → Prop) [DecidablePred P] :
    (∑ i∈univ.filter P, signs a t w i) = ∑ i∈F.filter P, signs a t w i := by
  symm
  apply sum_subset (filter_subset_filter P (subset_univ F))
  intro i hi h
  have hnot : i ∉ F := fun hF => h (mem_filter.mpr ⟨hF,(mem_filter.mp hi).2⟩)
  rw [signs,hz i hnot,zero_mul]

variable [Fintype V] {G : SimpleGraph V} [DecidableRel G.Adj]
    {x y : I → V} {right : V → Prop} {b : V → V → B}
    {k : ℕ} {r d D C β : ℝ}

/-- A choice of labels of bounded multiplicity giving both degree constraints
and all right-block constraints, uniformly over arbitrary independent starts. -/
theorem Host.build_pattern (H : Host G x y right b k r d D C) (F : Finset I) (q : ℕ)
    (hb : 1/(2:ℝ)^q+3/d ≤ β) :
    ∃ (a : I→ℝ) (t : I→I), Pattern x y b F a t (2*2^q) β := by
  obtain ⟨a,t,A,h⟩ := run_rounds x y b F q
  refine ⟨a,t,h.one,h.zero,h.size,h.block,?_⟩
  intro w v
  have hd := H.dpos
  have hdeg : d ≤ (#(incident x y v):ℝ) := by rw [H.degree_eq]; exact H.lower v
  have haux : 3 ≤ 3/d * (#(incident x y v):ℝ) := by
    exact (div_mul_cancel₀ (3:ℝ) hd.ne').symm.le.trans
      (mul_le_mul_of_nonneg_left hdeg (by positivity))
  have hc : (#(incident x y v) : ℝ)/(2:ℝ)^q + 3 ≤ β * (#(incident x y v):ℝ) := by
    apply le_trans _ (mul_le_mul_of_nonneg_right hb (Nat.cast_nonneg _))
    rw [add_mul,div_mul_eq_mul_div,one_mul]
    exact add_le_add_right haux _
  apply le_trans _ hc
  by_cases hv : right v
  · have he : incident x y v = univ.filter (fun i => y i = v) := by
      ext i
      have hne : x i ≠ v := fun h' => (H.sides i).1 (h'.symm ▸ hv)
      simp [incident,hne]
    rw [he,restrict_signs F a t w h.zero]
    apply (h.right w v).trans
    exact le_trans (by norm_num : (1:ℝ) ≤ 3) (le_add_of_nonneg_left (by positivity))
  · have he : incident x y v = univ.filter (fun i => x i = v) := by
      ext i
      have hne : y i ≠ v := fun h' => hv (h' ▸ (H.sides i).2)
      simp [incident,hne]
    have hcount : (#(A.filter fun i => x i = v) : ℝ) ≤
        (#(incident x y v) : ℝ)/(2:ℝ)^q + 3 := by
      have hh : (2:ℝ)^q * #(A.filter fun i => x i = v) ≤
          (#(incident x y v):ℝ) + 3 * (2:ℝ)^q := by exact_mod_cast h.count v
      rw [← sub_le_iff_le_add,le_div_iff₀ (by positivity)]
      linarith only [hh]
    apply le_trans _ hcount
    rw [he,restrict_signs F a t w h.zero,h.left]
    apply (abs_sum_le_sum_abs _ _).trans
    calc
      _ ≤ ∑ _i∈A.filter (fun i => x i = v), (1:ℝ) := by
        apply sum_le_sum
        intro i hi
        rw [signs,abs_mul,h.one i (h.sub (mem_filter.mp hi).1)]
        cases h' : w (t i) <;> simp [sgn,h']
      _ = _ := by simp

#print axioms Host.build_pattern
end
end Erdos585.Bands
