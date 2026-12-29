/- Apache-2.0. Counting edges in a box from local orientations and degree bounds. -/
import WalkDecay
import Normalize

namespace Erdos585.Bands
open Energy SimpleGraph Finset
variable {V I : Type*} [Fintype V] [DecidableEq V] [Fintype I]
    (G : SimpleGraph V) [DecidableRel G.Adj]

omit [Fintype V] in
private lemma source_bound (E : Finset (Sym2 V)) (S : Finset V)
    (B : V → Finset V) (r : ℝ) (hB : ∀ v, (↑(B v).card : ℝ) ≤ r)
    (he : ∀ e ∈ E, ∃ v ∈ S, ∃ u ∈ B v, s(v,u) = e) :
    (#E : ℝ) ≤ r * #S := by
  have hsub : E ⊆ S.biUnion (fun v => (B v).image fun u => s(v,u)) := by
    intro e h
    obtain ⟨v,hv,u,hu,huv⟩ := he e h
    exact mem_biUnion.mpr ⟨v,hv,mem_image.mpr ⟨u,hu,huv⟩⟩
  have hh : #E ≤ ∑ v∈S, #(B v) :=
    (card_le_card hsub).trans (card_biUnion_le.trans (sum_le_sum fun _ _ => card_image_le))
  calc
    _ ≤ ∑ v∈S, (#(B v) : ℝ) := by exact_mod_cast hh
    _ ≤ ∑ _v∈S, r := sum_le_sum fun v _ => hB v
    _ = _ := by rw [sum_const, nsmul_eq_mul, mul_comm]

theorem oriented_sparse (k : ℕ) (r : ℝ) (ho : OrientedBalls G k r) : BallBound G k r := by
  intro z i hi S hS
  obtain ⟨B,hB,_,hcov⟩ := ho z
  have hball : ball G z i ⊆ ball G z k := by
    clear ho hcov
    induction k, hi using Nat.le_induction with
    | base => exact Subset.rfl
    | succ k _ ih => exact ih.trans (grow G z k)
  apply source_bound _ S B r hB
  intro e he
  obtain ⟨hf,hx,hy⟩ := mem_filter.mp he
  have had : G.Adj (firstEnd e) (lastEnd e) := by
    rw [← G.mem_edgeSet, ends_eq]
    exact mem_edgeFinset.mp hf
  rcases hcov _ (hball (hS hx)) _ (hball (hS hy)) had with h | h
  · exact ⟨_,hx,_,h,ends_eq e⟩
  · exact ⟨_,hy,_,h,Sym2.eq_swap.trans (ends_eq e)⟩

theorem small_boxes (x y : I → V)
    (hE : ∀ v u, G.Adj v u ↔ ∃ i, s(x i,y i)=s(v,u))
    (hinj : Function.Injective (fun i => s(x i,y i)))
    (k : ℕ) (r : ℝ) (hr : 0 < r) (ho : OrientedBalls G k r)
    (S T : Finset V) (hs : S.card + T.card < 2^k) :
    (↑(univ.filter (fun i => x i ∈ S ∧ y i ∈ T)).card : ℝ) ≤ 2*r*((S.card:ℝ)+T.card) := by
  have hc := card_union_le S T
  have hb := small_sets G hr (oriented_sparse G k r ho) (S ∪ T) (hc.trans_lt hs)
  apply le_trans _ (hb.trans (mul_le_mul_of_nonneg_left (by exact_mod_cast hc)
    (by positivity : 0 ≤ 2*r)))
  suffices #(univ.filter (fun i => x i ∈ S ∧ y i ∈ T)) ≤ #(edgesOn G (S ∪ T)) by
    exact_mod_cast this
  apply card_le_card_of_injOn (fun i => s(x i,y i)) _ hinj.injOn
  intro i hi
  obtain ⟨_,hx,hy⟩ := mem_filter.mp hi
  refine mem_filter.mpr ⟨mem_edgeFinset.mpr (G.mem_edgeSet.mpr ((hE _ _).mpr ⟨i,rfl⟩)),?_⟩
  have h₁ := mem_union_left T hx
  have h₂ := mem_union_right S hy
  rcases Sym2.eq_iff.mp (ends_eq s(x i,y i)) with ⟨h,h'⟩ | ⟨h,h'⟩
  · rw [h,h']
    exact ⟨h₁,h₂⟩
  · rw [h,h']
    exact ⟨h₂,h₁⟩

theorem cap_boxes (x y : I → V)
    (hE : ∀ v u, G.Adj v u ↔ ∃ i, s(x i,y i)=s(v,u))
    (hinj : Function.Injective (fun i => s(x i,y i)))
    (D : ℝ) (hD : ∀ v, (G.degree v : ℝ) ≤ D) (S T : Finset V) :
    (↑(univ.filter (fun i => x i ∈ S ∧ y i ∈ T)).card : ℝ) ≤ D*(S.card:ℝ) ∧
    (↑(univ.filter (fun i => x i ∈ S ∧ y i ∈ T)).card : ℝ) ≤ D*(T.card:ℝ) := by
  have hB : ∀ v, (#(G.neighborFinset v) : ℝ) ≤ D := by
    intro v
    rw [card_neighborFinset_eq_degree]
    exact hD v
  rw [← card_image_of_injective (univ.filter (fun i => x i ∈ S ∧ y i ∈ T)) hinj]
  constructor
  · apply source_bound _ S (fun v => G.neighborFinset v) D hB
    intro e he
    obtain ⟨i,hi,rfl⟩ := mem_image.mp he
    exact ⟨_,(mem_filter.mp hi).2.1,y i,(G.mem_neighborFinset _ _).mpr
      ((hE _ _).mpr ⟨i,rfl⟩),rfl⟩
  · apply source_bound _ T (fun v => G.neighborFinset v) D hB
    intro e he
    obtain ⟨i,hi,rfl⟩ := mem_image.mp he
    exact ⟨_,(mem_filter.mp hi).2.2,x i,(G.mem_neighborFinset _ _).mpr
      ((hE _ _).mpr ⟨i,Sym2.eq_swap⟩),Sym2.eq_swap⟩

#print axioms oriented_sparse
#print axioms small_boxes
#print axioms cap_boxes
end Erdos585.Bands
