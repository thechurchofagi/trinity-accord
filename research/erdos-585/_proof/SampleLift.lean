/- Apache-2.0. Compare weighted trial energy and mass to the actual induced graph. -/
import SampleForm

namespace Erdos585.Common
open Energy Bands Finset SimpleGraph
variable {V : Type*} [DecidableEq V] [Fintype V]

private lemma induced_neighbors (G : SimpleGraph V) [DecidableRel G.Adj]
    (S : Finset V) (v : ↥S) :
    let J := G.induce (↑S : Set V)
    (J.neighborFinset v).map (Function.Embedding.subtype (· ∈ S)) =
      (G.neighborFinset v.val).filter (· ∈ S) := by
  intro J
  ext u
  rw [mem_map, mem_filter]
  constructor
  · rintro ⟨z,hz,rfl⟩
    exact ⟨(G.mem_neighborFinset _ _).mpr ((J.mem_neighborFinset _ _).mp hz),z.property⟩
  · rintro ⟨hu,hm⟩
    exact ⟨⟨u,hm⟩,(J.mem_neighborFinset _ _).mpr ((G.mem_neighborFinset _ _).mp hu),rfl⟩

theorem induced_mass (G : SimpleGraph V) [DecidableRel G.Adj] (q : V → ℝ)
    (hq : ∀ i, 1 ≤ q i ∧ q i ≤ 3) (S : Finset V) (f : V → ℝ) :
    let J := G.induce (↑S : Set V)
    (∑ v : ↥S, (J.degree v:ℝ)*(f v.val)^2) ≤ sampleMass G q S f := by
  intro J
  let e : ↥S ↪ V := Function.Embedding.subtype (· ∈ S)
  unfold sampleMass
  rw [← sum_subset (subset_univ S) (fun i _ hi => by simp [bit,hi]),← sum_attach S,
    attach_eq_univ]
  apply sum_le_sum
  intro v _
  rw [show bit S v.val = 1 by simp [bit,v.property], mul_one]
  apply mul_le_mul_of_nonneg_right _ (sq_nonneg _)
  apply le_trans _ (le_mul_of_one_le_right (Nat.cast_nonneg _) (hq v.val).1)
  have he : (J.neighborFinset v).map e = (G.neighborFinset v.val).filter (· ∈ S) :=
    induced_neighbors G S v
  rw [← J.card_neighborFinset_eq_degree,← G.card_neighborFinset_eq_degree,← card_map e,he]
  exact Nat.cast_le.mpr (card_le_card (filter_subset _ _))

theorem induced_trial (G : SimpleGraph V) [DecidableRel G.Adj]
    (right : V → Prop) [DecidablePred right] (hs : ∀ v u, G.Adj v u → (right v ↔ ¬right u))
    (q : V → ℝ) (hq : ∀ i, 1 ≤ q i ∧ q i ≤ 3) (S : Finset V) (f : V → ℝ) :
    let J := G.induce (↑S : Set V)
    let p := fun v : ↥S => right v.val
    trialEnergy G q S f ≤ 9 * ∑ i : Links J p, (f (leftEnd i).val - f (rightEnd i).val)^2 := by
  intro J p
  let c := fun v i : ↥S => q v.val * q i.val * (f v.val-f i.val)^2
  have ht : trialEnergy G q S f = (∑ v : ↥S, ∑ i, if J.Adj v i then c v i else 0)/2 := by
    unfold trialEnergy
    congr 1
    rw [← sum_subset (subset_univ S) (fun i _ hi => by simp [bit,hi]),← sum_attach S,
      attach_eq_univ]
    apply sum_congr rfl
    intro v _
    have hv : J.neighborFinset v = univ.filter (J.Adj v) := by ext; simp
    rw [← sum_filter,← hv]
    have h : (∑ i ∈ G.neighborFinset v.val,
        bit S v.val * bit S i * q v.val * q i * (f v.val-f i)^2) =
        ∑ i ∈ (G.neighborFinset v.val).filter (· ∈ S), q v.val * q i * (f v.val-f i)^2 := by
      rw [sum_filter]
      apply sum_congr rfl
      intro i _
      by_cases hi : i ∈ S <;> simp [bit,hi,v.property]
    rw [h,← induced_neighbors G S v,sum_map]
    rfl
  have hd (v u : ↥S) : J.Adj v u → (p v ↔ ¬p u) := hs _ _
  obtain ⟨hE,hinj⟩ := links_exact hd
  have hn (i : Links J p) : leftEnd i ≠ rightEnd i := i.property.1.ne
  apply ht.le.trans
  apply (congrArg (fun t : ℝ => t / 2) (sum_oriented J leftEnd rightEnd hE hinj hn c)).le.trans
  rw [sum_div,mul_sum]
  apply sum_le_sum
  intro i _
  let x := (leftEnd i).val
  let y := (rightEnd i).val
  have hq' : q x * q y ≤ 9 :=
    (mul_le_mul (hq x).2 (hq y).2 (zero_le_one.trans (hq y).1) (by norm_num)).trans
      (by norm_num)
  change (q x * q y * (f x-f y)^2 + q y * q x * (f y-f x)^2)/2 ≤ 9 * (f x-f y)^2
  rw [mul_comm (q y) (q x), sub_sq_comm (f y) (f x), ← two_mul,mul_div_cancel_left₀ _ (by norm_num : (2:ℝ) ≠ 0)]
  exact mul_le_mul_of_nonneg_right hq' (sq_nonneg _)

#print axioms induced_trial
#print axioms induced_mass
end Erdos585.Common
