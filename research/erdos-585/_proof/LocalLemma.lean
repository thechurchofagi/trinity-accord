/- Apache-2.0. A finite local lemma on the Boolean cube for neighborhood rows. -/
import State

namespace Erdos585.Common
open Finset SimpleGraph
section
variable {J W : Type*} [Fintype W] [DecidableEq W] [DecidableEq J]
    (bad : J → Finset W)

def avoid (S : Finset J) : Finset W := univ.filter fun w => ∀ i ∈ S, w ∉ bad i

omit [DecidableEq J] in
@[simp] lemma mem_avoid {w : W} {S : Finset J} :
    w ∈ avoid bad S ↔ ∀ i ∈ S, w ∉ bad i := by simp [avoid]

private theorem local_count (touch : J → Finset J) (K : ℝ) (hk : 1 ≤ K)
    (ht : ∀ i, ((touch i).card:ℝ) ≤ K)
    (indep : ∀ i S, Disjoint S (touch i) →
      8*K*((bad i ∩ avoid bad S).card:ℝ) ≤ ((avoid bad S).card:ℝ))
    (S : Finset J) (i : J) :
    4*K*((bad i ∩ avoid bad S).card:ℝ) ≤ ((avoid bad S).card:ℝ) := by
  induction S using Finset.strongInductionOn generalizing i with
  | _ S ih =>
    let P := S \ touch i
    have hp : P ⊆ S := sdiff_subset
    have he := indep i P (Finset.disjoint_left.mpr fun _ h => (mem_sdiff.mp h).2)
    have hc : (#(bad i ∩ avoid bad S) : ℝ) ≤ #(bad i ∩ avoid bad P) := by
      apply Nat.cast_le.mpr
      apply card_le_card
      intro w hw
      obtain ⟨h₁,h₂⟩ := mem_inter.mp hw
      exact mem_inter.mpr ⟨h₁,(mem_avoid bad).mpr fun j hj => (mem_avoid bad).mp h₂ j (hp hj)⟩
    suffices h : (#(avoid bad P) : ℝ) ≤ 2 * #(avoid bad S) by
      linarith only [h,he,mul_le_mul_of_nonneg_left hc (show 0 ≤ K by linarith)]
    by_cases eq : P = S
    · rw [eq]
      linarith only [Nat.cast_nonneg (α:=ℝ) #(avoid bad S)]
    have hlt : P ⊂ S := ⟨hp,fun hs => eq (Subset.antisymm hp hs)⟩
    let Q := (touch i).biUnion fun j => bad j ∩ avoid bad P
    have hsub : avoid bad P ⊆ avoid bad S ∪ Q := by
      intro w hw
      by_cases h : w ∈ avoid bad S
      · exact mem_union_left _ h
      rw [mem_avoid] at h
      push Not at h
      obtain ⟨j,hj,hb⟩ := h
      have hj' : j ∈ touch i := by
        by_contra h'
        exact (mem_avoid bad).mp hw j (mem_sdiff.mpr ⟨hj,h'⟩) hb
      exact mem_union_right _ (mem_biUnion.mpr ⟨j,hj',mem_inter.mpr ⟨hb,hw⟩⟩)
    have hcard : (#(avoid bad P):ℝ) ≤ #(avoid bad S) + (#Q:ℝ) := by
      exact_mod_cast (card_le_card hsub).trans (card_union_le _ _)
    have hq : 4*K*(#Q:ℝ) ≤ K * #(avoid bad P) := by
      calc
        _ ≤ 4*K*∑ j∈touch i, (#(bad j ∩ avoid bad P):ℝ) := by
          apply mul_le_mul_of_nonneg_left _ (by linarith)
          rw [← Nat.cast_sum]
          exact Nat.cast_le.mpr card_biUnion_le
        _ ≤ ∑ _j∈touch i, (#(avoid bad P):ℝ) := by
          rw [mul_sum]; exact sum_le_sum fun j _ => ih P hlt j
        _ ≤ _ := by
          rw [sum_const,nsmul_eq_mul]
          exact mul_le_mul_of_nonneg_right (ht i) (by positivity)
    rw [mul_comm 4,mul_assoc] at hq
    have h := le_of_mul_le_mul_left hq (by linarith)
    linarith only [h,hcard,Nat.cast_nonneg (α:=ℝ) #Q]

private lemma local_avoid [Nonempty W] (touch : J → Finset J) (K : ℝ) (hk : 1 ≤ K)
    (ht : ∀ i, ((touch i).card:ℝ) ≤ K)
    (indep : ∀ i S, Disjoint S (touch i) →
      8*K*((bad i ∩ avoid bad S).card:ℝ) ≤ ((avoid bad S).card:ℝ))
    (S : Finset J) : (avoid bad S).Nonempty := by
  induction S using Finset.induction_on with
  | empty => exact ⟨Classical.arbitrary W,by simp⟩
  | @insert i S _ ih =>
    by_contra! h
    have he : bad i ∩ avoid bad S = avoid bad S := by
      apply inter_eq_right.mpr
      intro w hw
      by_contra hn
      have hh : w ∈ avoid bad (insert i S) := by
        rw [mem_avoid]
        simp [hn]
        exact (mem_avoid bad).mp hw
      simp [h] at hh
    have hc := local_count bad touch K hk ht indep S i
    rw [he] at hc
    have hp : 0 < (#(avoid bad S):ℝ) := by exact_mod_cast card_pos.mpr ih
    nlinarith only [hc, mul_le_mul_of_nonneg_right hk hp.le,hp]
end

theorem local_cube {V : Type*} [Fintype V] [DecidableEq V] (G : SimpleGraph V)
    [DecidableRel G.Adj] {D : ℝ} (hd : 1 ≤ D) (hu : ∀ v, (G.degree v:ℝ) ≤ D)
    (bad : V → Finset (V → Bool))
    (hloc : ∀ v w z, (∀ i ∈ G.neighborFinset v, w i = z i) → (w ∈ bad v ↔ z ∈ bad v))
    (hrare : ∀ v, 8*D^2*((bad v).card:ℝ) ≤ (Fintype.card (V → Bool):ℝ)) :
    ∃ w, ∀ v, w ∉ bad v := by
  let touch (v : V) := (G.neighborFinset v).biUnion (fun u => G.neighborFinset u)
  have ht (v : V) : (#(touch v):ℝ) ≤ D^2 := by
    calc
      _ ≤ ∑ i ∈ G.neighborFinset v, (#(G.neighborFinset i):ℝ) := by
        rw [← Nat.cast_sum]; exact Nat.cast_le.mpr card_biUnion_le
      _ ≤ ∑ _ ∈ G.neighborFinset v, D := by
        simp only [card_neighborFinset_eq_degree]
        exact sum_le_sum fun i _ => hu i
      _ ≤ _ := by
        rw [sum_const,nsmul_eq_mul,card_neighborFinset_eq_degree,sq]
        exact mul_le_mul_of_nonneg_right (hu v) (by linarith)
  have hi (i : V) (S : Finset V) (hs : Disjoint S (touch i)) :
      8*D^2*((bad i ∩ avoid bad S).card:ℝ) ≤ ((avoid bad S).card:ℝ) := by
    let f (p : (V → Bool) × (V → Bool)) : (V → Bool) × (V → Bool) :=
      (fun v => if v ∈ G.neighborFinset i then p.1 v else p.2 v,
       fun v => if v ∈ G.neighborFinset i then p.2 v else p.1 v)
    have hf : Function.Involutive f := by
      intro p
      apply Prod.ext <;> funext v <;> simp only [f] <;> split <;> rfl
    have hmap : Set.MapsTo f (↑((bad i ∩ avoid bad S) ×ˢ (univ : Finset (V → Bool))))
        (↑(bad i ×ˢ avoid bad S)) := by
      intro p hp
      obtain ⟨hb,ha⟩ := mem_inter.mp (mem_product.mp hp).1
      apply mem_product.mpr
      refine ⟨(hloc i p.1 (f p).1 (fun v hv => by simp [f,hv])).mp hb,?_⟩
      apply (mem_avoid bad).mpr
      intro j hj
      apply (hloc j p.1 (f p).2 ?_).not.mp ((mem_avoid bad).mp ha j hj)
      intro v hv
      have hn : v ∉ G.neighborFinset i := fun h =>
        Finset.disjoint_left.mp hs hj (mem_biUnion.mpr
          ⟨v,h,(G.mem_neighborFinset _ _).mpr ((G.mem_neighborFinset _ _).mp hv).symm⟩)
      simp [f,hn]
    have hc := card_le_card_of_injOn f hmap hf.injective.injOn
    rw [card_product,card_product,card_univ] at hc
    have hc' := Nat.cast_le (α:=ℝ) |>.mpr hc
    rw [Nat.cast_mul,Nat.cast_mul] at hc'
    apply le_of_mul_le_mul_right _ (show 0 < (Fintype.card (V → Bool):ℝ) by positivity)
    rw [mul_assoc]
    exact (mul_le_mul_of_nonneg_left hc' (by positivity)).trans
      (by rw [← mul_assoc,mul_comm (#(avoid bad S):ℝ)]; exact mul_le_mul_of_nonneg_right (hrare i) (by positivity))
  obtain ⟨w,hw⟩ := local_avoid bad touch (D^2) (one_le_pow₀ hd) ht hi univ
  exact ⟨w,fun v => (mem_avoid bad).mp hw v (mem_univ _)⟩

#print axioms local_cube
end Erdos585.Common
