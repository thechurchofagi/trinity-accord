/- Apache-2.0. The repair guard contributes only its one-coordinate
   marginals. Distinct initial coordinates are independent. -/
import PickMask
namespace Erdos585.Pick
open Common Rademacher Bands Finset Matrix Energy SimpleGraph Link
noncomputable section
variable {V I : Type} [Fintype V] [DecidableEq V] [Fintype I] [DecidableEq I]
  {A : Finset V} {D : ℝ} {n : ℕ}

def rate (l : Fin 3) : ℝ := if l = 0 then 2/3 else 3/8
lemma rate_pos (l : Fin 3) : 0 < rate l := by unfold rate; split <;> norm_num

omit [Fintype V] in
private lemma guard_add (X P : Finset V) (u : V) :
    bit (X ∪ P) u ≤ bit X u + bit P u := by
  by_cases h : u ∈ X <;> by_cases h' : u ∈ P <;> norm_num [bit,h,h']

omit [Fintype V] in
private lemma guard_both (X P : Finset V) (u v : V) :
    bit (X ∪ P) u * bit (X ∪ P) v ≤ bit X u * bit X v + bit P u + bit P v := by
  by_cases h : u ∈ X <;> by_cases h' : u ∈ P <;>
    by_cases k : v ∈ X <;> by_cases k' : v ∈ P <;> norm_num [bit,h,h',k,k']

private lemma guard_null (G : SimpleGraph ↥A) [DecidableRel G.Adj] (N : V → Finset ↥A)
    (X : Finset ↥A) (u : V) (hu : u ∉ A) : bit (guard G D N X) u = 0 := by
  have hm : u ∉ guard G D N X := by
    intro h
    obtain ⟨i,_,rfl⟩ := mem_image.mp h
    exact hu i.property
  simp [bit,hm]

lemma mask_mean (G : SimpleGraph ↥A) [DecidableRel G.Adj] (N : V → Finset ↥A)
    (hd : 2^2000 ≤ D) (hg : ∀ v, (G.degree v:ℝ) ≤ 9/16*D)
    (X : ((↥A × Fin n) → Bool) → Finset ↥A)
    (hx : ∀ w w' v, (∀ j, w (v,j)=w' (v,j)) → bit (X w) v = bit (X w') v)
    (hm : ∀ v, |(∑ w, bit (X w) v) / (Fintype.card ((↥A × Fin n) → Bool):ℝ) -
      (G.degree v:ℝ)/D| ≤ 1/D)
    (hz : ∀ i, (∑ w, bit (Extra.patch G D N (X w)) i) ≤
      (Fintype.card ((↥A × Fin n) → Bool):ℝ) / D)
    (l : Fin 3) (u v : V) (hne : u ≠ v) :
    (∑ w, mask l (guard G D N (X w)) u v) / (Fintype.card ((↥A × Fin n) → Bool):ℝ) ≤
      rate l * mask l A u v := by
  let W := (Fintype.card ((↥A × Fin n) → Bool):ℝ)
  let P := fun w => Extra.patch G D N (X w)
  have hw : 0 < W := by unfold W; positivity
  have hd₀ : 0 < D := lt_of_lt_of_le (by positivity) hd
  have hi : 1/D ≤ 1/1024 := one_div_le_one_div_of_le (by norm_num)
    (((by norm_num : (1024:ℝ) ≤ 2^10).trans
      (pow_le_pow_right₀ (by norm_num) (by decide : 10 ≤ 2000))).trans hd)
  have hX (i) : (∑ w, bit (X w) i) / W ≤ 29/50 := by
    have h : (∑ w, bit (X w) i) / W - (G.degree i:ℝ) / D ≤ 1 / D := (abs_le.mp (hm i)).2
    linarith only [h,hi,(div_le_iff₀ hd₀).mpr (hg i)]
  have hP (i) : (∑ w, bit (P w) i) / W ≤ 1/1024 := by
    apply (div_le_div_of_nonneg_right (hz i) hw.le).trans
    change W / D / W ≤ _
    rw [div_right_comm,div_self hw.ne']
    exact hi
  have hU (z : V) : (∑ w, bit (guard G D N (X w)) z) / W ≤ (2/3) * bit A z := by
    by_cases h : z ∈ A
    · let i : ↥A := ⟨z,h⟩
      have hu w : bit (guard G D N (X w)) z = bit (X w ∪ P w) i :=
        lift_bit _ i
      simp_rw [hu]
      apply (div_le_div_of_nonneg_right (sum_le_sum fun w _ => guard_add (X w) (P w) i) hw.le).trans
      rw [sum_add_distrib,add_div,bit,ite_eq_left h]
      linarith only [hX i,hP i]
    · simp only [fun w => guard_null (D:=D) G N (X w) z h,sum_const_zero,zero_div,
        show bit A z = 0 by simp [bit,h],mul_zero,le_refl]
  by_cases hl : l = 0
  · simp only [mask,rate,hl,ite_true,sum_add_distrib,add_div,mul_add]
    exact add_le_add (hU u) (hU v)
  simp only [mask,rate,ite_eq_right hl]
  by_cases hu : u ∈ A
  · by_cases hv : v ∈ A
    · let i : ↥A := ⟨u,hu⟩
      let j : ↥A := ⟨v,hv⟩
      have hn : j ≠ i := fun h => hne (congrArg Subtype.val h.symm)
      have he w : bit (guard G D N (X w)) u = bit (X w ∪ P w) i := lift_bit _ i
      have he' w : bit (guard G D N (X w)) v = bit (X w ∪ P w) j := lift_bit _ j
      simp_rw [he,he']
      apply (div_le_div_of_nonneg_right (sum_le_sum fun w _ => guard_both (X w) (P w) i j) hw.le).trans
      have hxy := cube_cancel i (fun w => bit (X w) i) (fun w => bit (X w) j)
        (fun w w' h => hx w w' i h) (fun w w' h => hx w w' j (h _ hn))
      have hn' : 0 ≤ (∑ w, bit (X w) j)/W :=
        div_nonneg (sum_nonneg fun _ _ => by unfold bit; split <;> norm_num) hw.le
      have hb := mul_le_mul (hX i) (hX j) hn' (by norm_num)
      rw [sum_add_distrib,sum_add_distrib,add_div,add_div,hxy,mul_div_assoc,
        show bit A u = 1 by simp [bit,hu], show bit A v = 1 by simp [bit,hv]]
      unfold W at *
      linarith only [hb,hP i,hP j]
    · simp only [fun w => guard_null (D:=D) G N (X w) v hv,mul_zero,sum_const_zero,zero_div,
        show bit A v = 0 by simp [bit,hv],le_refl]
  · simp only [fun w => guard_null (D:=D) G N (X w) u hu,zero_mul,sum_const_zero,zero_div,
      show bit A u = 0 by simp [bit,hu],mul_zero,le_refl]

omit [Fintype V] in
lemma mat_sum (x y : I → V) (A : Finset V) (l : Fin 3) (v : I → ℝ) :
    v ⬝ᵥ (mat x y l A *ᵥ v) = ∑ i, mask l A (x i) (y i) * (v i)^2 := by
  apply sum_congr rfl
  intro i _
  rw [mat,mulVec_diagonal]
  ring

omit [Fintype V] in
lemma mask_mono (x y : I → V) {A B : Finset V} (hs : B ⊆ A) (l : Fin 3) (v : I → ℝ) :
    v ⬝ᵥ (mat x y l B *ᵥ v) ≤ v ⬝ᵥ (mat x y l A *ᵥ v) := by
  rw [mat_sum,mat_sum]
  have hb (S : Finset V) (u : V) : 0 ≤ bit S u := by unfold bit; split <;> norm_num
  have hm (u : V) : bit B u ≤ bit A u := by
    by_cases hu : u ∈ B
    · simp [bit,hu,hs hu]
    · rw [bit,ite_eq_right hu]
      exact hb _ _
  apply sum_le_sum
  intro i _
  apply mul_le_mul_of_nonneg_right _ (sq_nonneg _)
  unfold mask
  split
  · exact add_le_add (hm _) (hm _)
  · exact mul_le_mul (hm _) (hm _) (hb _ _) (hb _ _)

omit [Fintype V] in
lemma mask_apply {P : Matrix I I ℝ} (x y : I → V) (A B : Finset V)
    {J : Type} [Fintype J] [DecidableEq J]
    (X : (J → Bool) → Finset V) {δ : ℝ} {w : J → Bool}
    (ht : Tests P (fun l u => mat x y l (X u)) δ w)
    (hsub : B ⊆ X w)
    (hmean : ∀ (l : Fin 3) (i : I),
      (∑ u, mask l (X u) (x i) (y i)) / (Fintype.card (J → Bool):ℝ) ≤ rate l * mask l A (x i) (y i))
    (l : Fin 3) (v : I → ℝ) (hv : P *ᵥ v = v) :
    v ⬝ᵥ (mat x y l B *ᵥ v) ≤ rate l * (v ⬝ᵥ (mat x y l A *ᵥ v)) + δ * (v ⬝ᵥ v) := by
  have ha := (abs_le.mp (ht l v hv)).2
  have hm : (∑ u, v ⬝ᵥ (mat x y l (X u) *ᵥ v)) / (Fintype.card (J → Bool):ℝ) ≤
      rate l * (v ⬝ᵥ (mat x y l A *ᵥ v)) := by
    simp_rw [mat_sum x y]
    rw [sum_comm,sum_div,mul_sum]
    apply sum_le_sum
    intro i _
    rw [← sum_mul,mul_div_right_comm,← mul_assoc]
    exact mul_le_mul_of_nonneg_right (hmean l i) (sq_nonneg _)
  exact (mask_mono x y hsub l v).trans (by linarith only [ha,hm])

#print axioms mask_mean
#print axioms mask_mono
#print axioms mask_apply
end
end Erdos585.Pick
