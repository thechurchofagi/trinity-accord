/- Apache-2.0. The first reduction in Wang and Yu, §3. A greedy cut suffices.
   The excess over s times the number of vertices pays for pruning. -/
import Twin
import Mathlib.Combinatorics.SimpleGraph.DegreeSum

open Finset SimpleGraph
namespace Erdos585.Dense

variable {V : Type*} (G : SimpleGraph V) [DecidableRel G.Adj]

/-- Directed incidences. For disjoint sides this counts each crossing edge once. -/
def cross (X Y : Finset V) : ℕ :=
  ∑ x ∈ X, ∑ y ∈ Y, if G.Adj x y then 1 else 0

lemma cross_comm (X Y : Finset V) : cross G X Y = cross G Y X := by
  unfold cross
  rw [sum_comm]
  exact sum_congr rfl fun y _ => sum_congr rfl fun x _ => by simp only [G.adj_comm x y]

variable [DecidableEq V]

lemma cross_insert (X Y : Finset V) (v : V) (hv : v ∉ X) :
    cross G (insert v X) Y = #(Y.filter (G.Adj v)) + cross G X Y := by
  rw [cross, sum_insert hv, card_filter]
  rfl

/-- Insert one vertex at a time, always placing it on the side that cuts
    more of its incident edges to the vertices already placed. -/
theorem greedy_cut (S : Finset V) : ∃ A B : Finset V,
    Disjoint A B ∧ A ∪ B = S ∧ cross G S S ≤ 4 * cross G A B := by
  induction S using Finset.induction_on with
  | empty => exact ⟨∅, ∅, by simp [cross]⟩
  | @insert v S hv ih =>
    obtain ⟨A,B,hd,rfl,h⟩ := ih
    obtain ⟨ha,hb⟩ := not_or.mp (mt mem_union.mpr hv)
    have hsplit : #((A ∪ B).filter (G.Adj v)) =
        #(A.filter (G.Adj v)) + #(B.filter (G.Adj v)) := by
      rw [filter_union, card_union_of_disjoint
        (Disjoint.mono (filter_subset _ _) (filter_subset _ _) hd)]
    have hself : #((insert v (A ∪ B)).filter (G.Adj v)) = #((A ∪ B).filter (G.Adj v)) := by
      simp [filter_insert]
    rw [cross_insert _ _ _ _ hv, cross_comm G (A ∪ B), cross_insert _ _ _ _ hv, hself, hsplit]
    rcases _root_.le_total #(A.filter (G.Adj v)) #(B.filter (G.Adj v)) with hle | hle
    · refine ⟨insert v A,B,disjoint_insert_left.mpr ⟨hb,hd⟩,insert_union _ _ _,?_⟩
      rw [cross_insert _ _ _ _ ha]
      omega
    · refine ⟨A,insert v B,disjoint_insert_right.mpr ⟨ha,hd⟩,union_insert _ _ _,?_⟩
      rw [cross_comm G A, cross_insert _ _ _ _ hb, cross_comm G B]
      omega

/-- Choose a cut with the target excess using as few vertices as possible.
    Erasing a vertex of degree at most s would preserve the target. -/
theorem prune_cut {A B : Finset V} {s t : ℕ} (hd : Disjoint A B)
    (he : t + (A.card + B.card) * s ≤ cross G A B) :
    ∃ X Y : Finset V, Disjoint X Y ∧ X.card ≤ Y.card ∧
      t + (X.card + Y.card) * s ≤ cross G X Y ∧
      (∀ x ∈ X, s < #(Y.filter (G.Adj x))) ∧
      (∀ y ∈ Y, s < #(X.filter (G.Adj y))) := by
  classical
  let P (m : ℕ) := ∃ X Y : Finset V, Disjoint X Y ∧ X.card + Y.card = m ∧
    t + (X.card + Y.card) * s ≤ cross G X Y
  have hp : ∃ m, P m := ⟨_,A,B,hd,rfl,he⟩
  have small (X Y : Finset V) (h : Disjoint X Y) (hm : X.card + Y.card = Nat.find hp)
      (hc : t + (X.card + Y.card) * s ≤ cross G X Y) :
      ∀ x ∈ X, s < #(Y.filter (G.Adj x)) := by
    intro x hx
    by_contra! hle
    have he' : t + ((X.erase x).card + Y.card) * s ≤ cross G (X.erase x) Y := by
      have hsum := cross_insert G (X.erase x) Y x (notMem_erase _ _)
      rw [insert_erase hx] at hsum
      have hsize : X.card + Y.card = (X.erase x).card + Y.card + 1 := by
        have := card_erase_add_one hx
        omega
      rw [hsize,Nat.add_mul,Nat.one_mul] at hc
      omega
    have := Nat.find_min' hp (m := (X.erase x).card + Y.card)
      ⟨_,_,disjoint_of_subset_left (erase_subset _ _) h,rfl,he'⟩
    have := card_erase_lt_of_mem hx
    omega
  obtain ⟨X,Y,h,hm,hc⟩ := Nat.find_spec hp
  have hm' : Y.card + X.card = Nat.find hp := (Nat.add_comm _ _).trans hm
  have hc' : t + (Y.card + X.card) * s ≤ cross G Y X := by
    rw [Nat.add_comm Y.card, cross_comm]; exact hc
  have hx := small X Y h hm hc
  have hy := small Y X h.symm hm' hc'
  rcases _root_.le_total X.card Y.card with hle | hle
  · exact ⟨X,Y,h,hle,hc,hx,hy⟩
  · exact ⟨Y,X,h.symm,hle,hc',hy,hx⟩

variable [Fintype V]

/-- Starting from at least 4ns edges, at least ns crossing edges survive
    before the last truncation of the degrees on the larger side. -/
theorem dense_cut {s : ℕ} (he : 4 * Fintype.card V * s ≤ G.edgeSet.ncard) :
    ∃ X Y : Finset V, Disjoint X Y ∧ X.card ≤ Y.card ∧
      Fintype.card V * s + (X.card + Y.card) * s ≤ cross G X Y ∧
      (∀ x ∈ X, s < #(Y.filter (G.Adj x))) ∧
      (∀ y ∈ Y, s < #(X.filter (G.Adj y))) := by
  have hsize : cross G univ univ = 2 * G.edgeSet.ncard := by
    have hcard : G.edgeSet.ncard = G.edgeFinset.card := by
      rw [← Set.ncard_coe_finset, coe_edgeFinset]
    rw [hcard, ← G.sum_degrees_eq_twice_card_edges, cross]
    apply sum_congr rfl
    intro v _
    rw [← G.card_neighborFinset_eq_degree, G.neighborFinset_eq_filter, card_filter]
  obtain ⟨A,B,hd,hu,hc⟩ := greedy_cut G univ
  apply prune_cut G hd
  rw [← card_union_of_disjoint hd, hu, card_univ]
  rw [hsize] at hc
  rw [Nat.mul_assoc] at he
  omega

#print axioms greedy_cut
#print axioms prune_cut
#print axioms dense_cut
end Erdos585.Dense
