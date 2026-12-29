/- Apache-2.0. Equalize the two vertex classes by deleting only sampled vertices. -/
import State
namespace Erdos585.Common
open Finset SimpleGraph
variable {V : Type*} [Fintype V] [DecidableEq V]

private lemma not_sampled (G : SimpleGraph V) [DecidableRel G.Adj]
    (D η : ℝ) (hD : 0 < D) (hη : 0 ≤ η) (hu : η ≤ 1/100)
    (hdeg : ∀v, |(G.degree v:ℝ)-D| ≤ η/2*D)
    (Z : Finset V) (hz : ∀ v, (2*η)*(G.degree v:ℝ) ≤
       (#((G.neighborFinset v).filter (·∈Z)):ℝ))
    (A B : Finset V) (hp : ∀ u∈A, ∀ v, G.Adj u v → v ∈ B) :
    #(A \ Z) ≤ #B := by
  let m := (1-η/2)*D
  have hm : 0 < m := mul_pos (by linarith) hD
  have hc (v : V) : (#(G.neighborFinset v \ Z):ℝ) ≤ m := by
    have hcard : (#(G.neighborFinset v \ Z):ℝ) +
        (#((G.neighborFinset v).filter (·∈Z)):ℝ) = (G.degree v:ℝ) := by
      have hh : (G.neighborFinset v).filter (·∈Z) = G.neighborFinset v ∩ Z := by
        ext i; simp
      rw [hh,← G.card_neighborFinset_eq_degree]
      exact_mod_cast card_sdiff_add_card_inter (G.neighborFinset v) Z
    have hm' := mul_le_mul_of_nonneg_left (abs_le.mp (hdeg v)).2
      (show 0 ≤ 1-2*η by linarith)
    unfold m
    linarith only [hcard,hz v,hm',mul_nonneg hη hD.le,mul_nonneg (sq_nonneg η) hD.le]
  have ha (u : V) (hh : u∈A \ Z) :
      m ≤ ∑ v∈B, (if G.Adj u v then (1:ℝ) else 0) := by
    rw [sum_boole]
    have he : B.filter (fun v => G.Adj u v) = G.neighborFinset u := by
      ext v
      rw [mem_filter,mem_neighborFinset]
      exact ⟨And.right,fun hv => ⟨hp u (mem_sdiff.mp hh).1 v hv,hv⟩⟩
    rw [he,card_neighborFinset_eq_degree]
    unfold m
    linarith only [(abs_le.mp (hdeg u)).1]
  have hb (v : V) :
      (∑ u∈A \ Z, (if G.Adj u v then (1:ℝ) else 0)) ≤ m := by
    rw [sum_boole]
    apply le_trans _ (hc v)
    apply Nat.cast_le.mpr
    apply card_le_card
    intro u hu'
    obtain ⟨htu,had⟩ := mem_filter.mp hu'
    exact mem_sdiff.mpr ⟨(G.mem_neighborFinset _ _).mpr had.symm, (mem_sdiff.mp htu).2⟩
  have hs := sum_le_sum ha
  rw [sum_comm] at hs
  have h := hs.trans (sum_le_sum fun v _ => hb v)
  rw [sum_const,sum_const,nsmul_eq_mul,nsmul_eq_mul] at h
  exact Nat.cast_le.mp (le_of_mul_le_mul_right h hm)

omit [Fintype V] in
private lemma trim_equal (A B Z : Finset V) (hd : Disjoint A B)
    (ha : #(A \ Z) ≤ #B) (hb : #(B \ Z) ≤ #A) :
    ∃ W ⊆ Z, #(A \ W) = #(B \ W) := by
  have aux (X Y : Finset V) (hxy : #Y ≤ #X) (hx : #(X \ Z) ≤ #Y)
      (hdis : Disjoint X Y) : ∃ W ⊆ Z, #(X \ W) = #(Y \ W) := by
    have hi := card_sdiff_add_card_inter X Z
    obtain ⟨W,hw,hwc⟩ := exists_subset_card_eq (show #X - #Y ≤ #(X ∩ Z) by omega)
    have hs : W ⊆ X := hw.trans inter_subset_left
    have hy : Y \ W = Y := by
      ext i
      rw [mem_sdiff]
      exact ⟨And.left,fun h => ⟨h,fun h' => disjoint_left.mp hdis (hs h') h⟩⟩
    refine ⟨W,hw.trans inter_subset_right,?_⟩
    rw [card_sdiff_of_subset hs,hy,hwc]
    omega
  rcases _root_.le_total (#B) (#A) with h|h
  · exact aux A B h ha hd
  · obtain ⟨W,hw,hc⟩ := aux B A h hb hd.symm
    exact ⟨W,hw,hc.symm⟩

theorem equal_sides [Nonempty V] (G : SimpleGraph V) [DecidableRel G.Adj]
    (right : V → Prop) [DecidablePred right] (hs : ∀ v u, G.Adj v u → (right v ↔ ¬right u))
    {D η : ℝ} (hD : 0 < D) (hη : 0 ≤ η) (hu : η ≤ 1/100)
    (hdeg : ∀v, |(G.degree v:ℝ)-D| ≤ η/2*D)
    (Z : Finset V) (hz : ∀ v, (2*η)*(G.degree v:ℝ) ≤
       (#((G.neighborFinset v).filter (·∈Z)):ℝ) ∧
       (#((G.neighborFinset v).filter (·∈Z)):ℝ) ≤ (32*η)*(G.degree v:ℝ)) :
    ∃ W : Finset V, (∑ v∈univ \ W, side right v)=0 ∧
      (∀ v, (#((G.neighborFinset v).filter (·∈W)):ℝ) ≤ (32*η)*(G.degree v:ℝ)) ∧
      (univ \ W : Finset V).Nonempty := by
  let A := univ.filter right
  let B := univ.filter fun v => ¬right v
  have hd : Disjoint A B := disjoint_left.mpr fun _ ha hb =>
    (mem_filter.mp hb).2 (mem_filter.mp ha).2
  have hp := not_sampled G D η hD hη hu hdeg Z (fun v => (hz v).1)
  have ha : #(A \ Z) ≤ #B := hp A B (fun u hh v had =>
    mem_filter.mpr ⟨mem_univ _,(hs u v had).mp (mem_filter.mp hh).2⟩)
  have hb : #(B \ Z) ≤ #A := hp B A (fun u hh v had =>
    mem_filter.mpr ⟨mem_univ _,(hs v u had.symm).mpr (mem_filter.mp hh).2⟩)
  obtain ⟨W,hw,hc⟩ := trim_equal A B Z hd ha hb
  have hbound (v : V) : (#((G.neighborFinset v).filter (·∈W)):ℝ) ≤ (32*η)*(G.degree v:ℝ) := by
    apply le_trans _ (hz v).2
    apply Nat.cast_le.mpr
    apply card_le_card
    intro i hi
    exact mem_filter.mpr ⟨(mem_filter.mp hi).1,hw (mem_filter.mp hi).2⟩
  refine ⟨W,?_,hbound,?_⟩
  · have he : A ∪ B = univ := by
      ext v; simp [A,B]; exact Classical.em _
    have hd' : Disjoint (A \ W) (B \ W) :=
      disjoint_left.mpr fun _ hi hj => disjoint_left.mp hd (mem_sdiff.mp hi).1 (mem_sdiff.mp hj).1
    have h₁ : (∑ v∈A \ W, side right v) = ∑ _v∈A \ W, (-1:ℝ) :=
      sum_congr rfl fun _ hi => ite_eq_left (mem_filter.mp (mem_sdiff.mp hi).1).2
    have h₂ : (∑ v∈B \ W, side right v) = ∑ _v∈B \ W, (1:ℝ) :=
      sum_congr rfl fun _ hi => ite_eq_right (mem_filter.mp (mem_sdiff.mp hi).1).2
    rw [← he,union_sdiff_distrib,sum_union hd',h₁,h₂,sum_const,sum_const,nsmul_eq_mul,nsmul_eq_mul,hc]
    ring
  · obtain ⟨v⟩ := ‹Nonempty V›
    by_contra! hn
    have hsub := sdiff_eq_empty_iff_subset.mp hn
    have he : (G.neighborFinset v).filter (·∈W) = G.neighborFinset v := by
      ext u; exact mem_filter.trans ⟨And.left,fun h => ⟨h,hsub (mem_univ _)⟩⟩
    have hh := hbound v
    rw [he,card_neighborFinset_eq_degree] at hh
    have hp' : 0 < (G.degree v:ℝ) := by
      linarith only [(abs_le.mp (hdeg v)).1, mul_le_mul_of_nonneg_right hu hD.le,hD]
    exact (mul_lt_of_lt_one_left hp' (by linarith only [hu] : 32*η < 1)).not_ge hh

#print axioms equal_sides
end Erdos585.Common
