/- Apache-2.0. A small target neighborhood forces a dense induced set. -/
import LinkSupply

namespace Erdos585.Link
open Finset SimpleGraph Bands Switching Common
noncomputable section
variable {V : Type} [Fintype V] [DecidableEq V] {H : SimpleGraph V}
    [DecidableRel H.Adj] {d θ : ℝ} {b : ℕ} {U D X : Finset V}

private lemma grow_core {c : ℝ}
    (hh : c*#X < ∑ v ∈ X, (#(H.neighborFinset v ∩ X):ℝ)) :
    ∃ Z ⊆ X, Z.Nonempty ∧ ∀ v ∈ Z, c/2 ≤ (#(H.neighborFinset v ∩ Z):ℝ) := by
  let e (v w : V) : ℝ := if H.Adj v w then 1 else 0
  let f (Z : Finset V) (v : V) := ∑ w ∈ Z, e v w
  have deg (Z : Finset V) (v : V) : f Z v = (#(H.neighborFinset v ∩ Z):ℝ) := by
    have heq : Z.filter (H.Adj v) = H.neighborFinset v ∩ Z := by
      ext w
      simp [and_comm]
    simp [f,e,heq]
  let score (Z : Finset V) := (∑ v ∈ Z, f Z v) - c*#Z
  obtain ⟨Z,hZ,hmax⟩ := exists_max_image X.powerset score ⟨∅,empty_mem_powerset _⟩
  have hsub := mem_powerset.mp hZ
  have hpos : 0 < score Z := by
    apply lt_of_lt_of_le _ (hmax X (mem_powerset.mpr Subset.rfl))
    unfold score
    simp_rw [deg]
    exact sub_pos.mpr hh
  refine ⟨Z,hsub,ne_empty_iff_nonempty.mp ?_,?_⟩
  · intro h
    simp [h,score] at hpos
  intro v hv
  have hscore := hmax (Z.erase v) (mem_powerset.mpr ((erase_subset _ _).trans hsub))
  have he (w : V) : f Z w = f (Z.erase v) w + e v w := by
    unfold f
    have hs : e v w = e w v := by simp only [e,adj_comm (u:=v) (v:=w)]
    rw [hs,sum_erase_add _ _ hv]
  have hr : (∑ w ∈ Z, f Z w) = (∑ w ∈ Z.erase v, f (Z.erase v) w) + 2*f Z v := by
    have hs : (∑ w ∈ Z.erase v, e v w) = f Z v := by
      apply eq_of_sub_eq_zero
      have h := sum_erase_add Z (e v) hv
      have hz : e v v = 0 := by simp [e]
      rw [hz,add_zero] at h
      exact sub_eq_zero.mpr h
    calc
      _ = (∑ w ∈ Z.erase v, f Z w) + f Z v := (sum_erase_add _ _ hv).symm
      _ = (∑ w ∈ Z.erase v, (f (Z.erase v) w + e v w)) + f Z v := by
        exact congrArg (· + f Z v) (sum_congr rfl fun w _ => he w)
      _ = _ := by rw [sum_add_distrib,hs]; ring
  have hz : (#Z:ℝ) = #(Z.erase v)+ (1:ℝ) := by
    exact_mod_cast (card_erase_add_one hv).symm
  unfold score at hscore
  rw [hr,hz] at hscore
  rw [← deg]
  linarith only [hscore]

theorem grow_small_neighbors (hd : 0 < d) (hθ : 0 < θ)
    (hD : ∀ v, θ*d ≤ (#(H.neighborFinset v ∩ D):ℝ)) (hb : 1 ≤ b)
    (hY : #(U.biUnion fun x => H.neighborFinset x ∩ D) < b*#U) :
    ∃ Z ⊆ U ∪ (U.biUnion fun x => H.neighborFinset x ∩ D), Z.Nonempty ∧
      ∀ v ∈ Z, θ*d/(4*b) ≤ (#(H.neighborFinset v ∩ Z):ℝ) := by
  let Y := U.biUnion fun x => H.neighborFinset x ∩ D
  let X := U ∪ Y
  have hsize : #X < 2*b*#U := by
    have h' : #U ≤ b*#U := Nat.le_mul_of_pos_left _ hb
    have h := card_union_le U Y
    change #Y < b*#U at hY
    unfold X
    rw [Nat.mul_assoc]
    omega
  have hb' : 0 < (b:ℝ) := by exact_mod_cast hb
  have hsmall : θ*d/(2*b)*(#X:ℝ) < ∑ v ∈ X, (#(H.neighborFinset v ∩ X):ℝ) := by
    calc
      _ < θ*d/(2*b)*(2*b*#U) := mul_lt_mul_of_pos_left (by exact_mod_cast hsize) (by positivity)
      _ = ∑ _v ∈ U, θ*d := by rw [sum_const,nsmul_eq_mul]; field_simp
      _ ≤ ∑ v ∈ U, (#(H.neighborFinset v ∩ X):ℝ) := by
        apply sum_le_sum
        intro v hv
        apply (hD v).trans
        apply Nat.cast_le.mpr
        apply card_le_card
        intro w hw
        exact mem_inter.mpr ⟨(mem_inter.mp hw).1,
          mem_union_right _ (mem_biUnion.mpr ⟨v,hv,hw⟩)⟩
      _ ≤ _ := sum_le_sum_of_subset_of_nonneg subset_union_left (by intros; positivity)
  obtain ⟨Z,hz,hne,hc⟩ := grow_core hsmall
  exact ⟨Z,hz,hne,fun v hv => (by rw [show θ*d/(4*b) = θ*d/(2*b)/2 by ring]; exact hc v hv)⟩

#print axioms grow_small_neighbors
end
end Erdos585.Link
