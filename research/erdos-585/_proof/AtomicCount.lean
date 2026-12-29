/- Apache-2.0. Count connected rectangles by the supports of short walks. -/
import RectReduce

namespace Erdos585.Bands
open Finset

section Walks
variable {W : Type*} [DecidableEq W] (N : W → Finset W)

/-- All vertex sets visited by walks of the given length and starting point. -/
private def visits : ℕ → W → Finset (Finset W)
  | 0, v => {{v}}
  | n+1, v => (N v).biUnion fun u => (visits n u).image (insert v)

private lemma visit_count (D : ℕ) (hD : ∀ v, #(N v) ≤ D) (n : ℕ) (v : W) :
    #(visits N n v) ≤ D^n := by
  induction n generalizing v with
  | zero => simp [visits]
  | succ n ih =>
    rw [visits,pow_succ']
    apply card_biUnion_le.trans
    calc
      _ ≤ ∑ _u ∈ N v, D^n := sum_le_sum fun u _ => card_image_le.trans (ih u)
      _ = #(N v) * D^n := by rw [sum_const,smul_eq_mul]
      _ ≤ _ := Nat.mul_le_mul_right _ (hD v)

private lemma prepend_visit {n : ℕ} {v u : W} {U : Finset W}
    (hu : u ∈ N v) (hU : U ∈ visits N n u) : insert v U ∈ visits N (n+1) v := by
  rw [visits]
  exact mem_biUnion.mpr ⟨u,hu,mem_image_of_mem (insert v) hU⟩

/-- At any occurrence of x, insert the two steps from x to y and back. -/
private lemma detour {n : ℕ} {v x y : W} {U : Finset W}
    (hU : U ∈ visits N n v) (hx : x ∈ U) (hy : y ∈ N x) (hr : x ∈ N y) :
    insert y U ∈ visits N (n+2) v := by
  induction n generalizing v U with
  | zero =>
    rw [visits,mem_singleton] at hU
    subst U
    rw [mem_singleton] at hx
    subst v
    simpa only [insert_comm x y, insert_eq_of_mem (mem_singleton_self x)] using
      prepend_visit N hy (prepend_visit N hr
        (show ({x} : Finset W) ∈ visits N 0 x by simp [visits]))
  | succ n ih =>
    by_cases h : x = v
    · subst v
      simpa only [insert_comm x y,insert_eq_of_mem hx] using
        prepend_visit N hy (prepend_visit N hr hU)
    rw [visits] at hU
    obtain ⟨u,hu,hm⟩ := mem_biUnion.mp hU
    obtain ⟨T,hT,rfl⟩ := mem_image.mp hm
    rw [insert_comm y v]
    exact prepend_visit N hu (ih hT ((mem_insert.mp hx).resolve_left h))

/-- Grow the visited set by one vertex at a time along a crossing edge. -/
private lemma full_visit (U : Finset W) (s : ℕ) (hs : #U = s+1)
    (hc : ∀ T ⊆ U, 0 < #T → #T < #U →
      ∃ x ∈ T, ∃ y ∈ U, y ∉ T ∧ y ∈ N x ∧ x ∈ N y) :
    ∃ v, U ∈ visits N (2*s) v := by
  have grow (n : ℕ) (hn : n ≤ s) :
      ∃ v, ∃ T ∈ visits N (2*n) v, T ⊆ U ∧ #T = n+1 := by
    induction n with
    | zero =>
      obtain ⟨v,hv⟩ := card_pos.mp (show 0 < #U by omega)
      exact ⟨v,{v},by simp [visits],singleton_subset_iff.mpr hv,card_singleton _⟩
    | succ n ih =>
      obtain ⟨v,T,hT,hsub,hcard⟩ := ih (by omega)
      obtain ⟨x,hx,y,hy,hnew,ha,hb⟩ := hc T hsub (by omega) (by omega)
      refine ⟨v,insert y T,?_,insert_subset hy hsub,?_⟩
      · rw [Nat.mul_succ]
        exact detour N hT hx ha hb
      · rw [card_insert_of_notMem hnew,hcard]
  obtain ⟨v,T,hT,hsub,hcard⟩ := grow s le_rfl
  exact ⟨v,eq_of_subset_of_card_le hsub (by omega) ▸ hT⟩
end Walks

variable {I V : Type*} [Fintype I] [DecidableEq V] (x y : I → V)

/-- Use distinct copies of V for the two sides of the incidence graph. -/
private def nbr : V ⊕ V → Finset (V ⊕ V)
  | .inl v => (univ.filter (fun i => x i = v)).image (fun i => Sum.inr (y i))
  | .inr v => (univ.filter (fun i => y i = v)).image (fun i => Sum.inl (x i))

private lemma atomic_cross {S T : Finset V} (h : Atomic x y S T)
    (U : Finset (V ⊕ V)) (hsub : U ⊆ S.disjSum T)
    (hpos : 0 < #U) (hlt : #U < #(S.disjSum T)) :
    ∃ v ∈ U, ∃ w ∈ S.disjSum T, w ∉ U ∧ w ∈ nbr x y v ∧ v ∈ nbr x y w := by
  have he (i : I) : Sum.inr (y i) ∈ nbr x y (.inl (x i)) ∧
      Sum.inl (x i) ∈ nbr x y (.inr (y i)) := by
    constructor <;> rw [nbr] <;> exact mem_image_of_mem _ (mem_filter.mpr ⟨mem_univ i,rfl⟩)
  by_contra hn
  apply h
  have hcard : #U.toLeft + #U.toRight = #U := by
    rw [← card_disjSum,toLeft_disjSum_toRight]
  rw [card_disjSum] at hlt
  refine ⟨U.toLeft,?_,U.toRight,?_,by omega,by omega,?_,?_⟩
  · exact fun _ hm => inl_mem_disjSum.mp (hsub (mem_toLeft.mp hm))
  · exact fun _ hm => inr_mem_disjSum.mp (hsub (mem_toRight.mp hm))
  · apply eq_empty_iff_forall_notMem.mpr
    intro i hi
    obtain ⟨ha,hb⟩ := (mem_filter.mp hi).2
    obtain ⟨hb,hc⟩ := mem_sdiff.mp hb
    exact hn ⟨.inl (x i),mem_toLeft.mp ha,.inr (y i),inr_mem_disjSum.mpr hb,
      fun hm => hc (mem_toRight.mpr hm),he i⟩
  · apply eq_empty_iff_forall_notMem.mpr
    intro i hi
    obtain ⟨ha,hb⟩ := (mem_filter.mp hi).2
    obtain ⟨ha,hc⟩ := mem_sdiff.mp ha
    exact hn ⟨.inr (y i),mem_toRight.mp hb,.inl (x i),inl_mem_disjSum.mpr ha,
      fun hm => hc (mem_toLeft.mpr hm),(he i).2,(he i).1⟩

open scoped Classical in
/-- A connected rectangle of size s is the support of a walk of length
    2(s−1). Counting such walks bounds the number of possible tests. -/
theorem atomic_count [Fintype V] (D s : ℕ) (hs : 0 < s)
    (hx : ∀ v, #(univ.filter fun i => x i = v) ≤ D)
    (hy : ∀ v, #(univ.filter fun i => y i = v) ≤ D) :
    #((univ : Finset (Finset V × Finset V)).filter fun z =>
      z.1.card + z.2.card = s ∧ Atomic x y z.1 z.2) ≤
      (2 * Fintype.card V) * (D+1)^(2*s) := by
  classical
  have hD : ∀ v, #(nbr x y v) ≤ D := by
    rintro (v | v) <;> rw [nbr]
    · exact card_image_le.trans (hx v)
    · exact card_image_le.trans (hy v)
  let walks := visits (nbr x y) (2*(s-1))
  apply le_trans (b := #(univ.biUnion walks))
  · apply card_le_card_of_injOn (fun z : Finset V × Finset V => z.1.disjSum z.2)
    · intro z hz
      obtain ⟨hsize,h⟩ := (mem_filter.mp hz).2
      have hc : #(z.1.disjSum z.2) = s-1+1 := by rw [card_disjSum]; omega
      obtain ⟨v,hv⟩ := full_visit _ _ _ hc (atomic_cross x y h)
      exact mem_biUnion.mpr ⟨v,mem_univ v,hv⟩
    · intro u _ v _ he
      exact Prod.ext (disjSum_inj.mp he).1 (disjSum_inj.mp he).2
  · apply card_biUnion_le.trans
    calc
      _ ≤ ∑ _v : V ⊕ V, (D+1)^(2*s) := by
        apply sum_le_sum
        intro v _
        apply (visit_count _ D hD (2*(s-1)) v).trans
        exact (Nat.pow_le_pow_left (Nat.le_succ D) _).trans
          (Nat.pow_le_pow_right (by omega) (by omega))
      _ = _ := by rw [sum_const,smul_eq_mul,card_univ,Fintype.card_sum,← two_mul]

#print axioms atomic_count
end Erdos585.Bands
