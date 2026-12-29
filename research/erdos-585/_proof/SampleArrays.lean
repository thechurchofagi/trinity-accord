/- Apache-2.0. Matrix representation of the three vertex sampling tests. -/
import WalshLevel

namespace Erdos585.Common
open Energy Bands Finset SimpleGraph Matrix
noncomputable section
variable {V : Type*} [Fintype V] [DecidableEq V]
    {G : SimpleGraph V} [DecidableRel G.Adj] {right : V → Prop} [DecidablePred right]

def sampleRow (q : V → ℝ) (X : Finset V) (v : V) (e : Links G right) : ℝ :=
  (if leftEnd e = v then bit X (rightEnd e) * q (rightEnd e) - 1 else 0) -
  (if rightEnd e = v then bit X (leftEnd e) * q (leftEnd e) - 1 else 0)

def sampleArray (G : SimpleGraph V) [DecidableRel G.Adj]
    (right : V → Prop) [DecidablePred right] (D : ℝ) (l : Fin 3) (X : Finset V) :
    Matrix (Links G right) (Links G right) ℝ :=
  if l = 0 then diagonal fun e =>
    bit X (leftEnd e) * invRate G D (leftEnd e) * bit X (rightEnd e) * invRate G D (rightEnd e)
  else if l = 1 then diagonal fun e =>
    bit (repairZone G D X) (leftEnd e) + bit (repairZone G D X) (rightEnd e)
  else Matrix.of fun i z => ∑ v, 1/(G.degree v:ℝ) *
    sampleRow (invRate G D) X v i * sampleRow (invRate G D) X v z

theorem sample_symm (G : SimpleGraph V) [DecidableRel G.Adj]
    (right : V → Prop) [DecidablePred right] (D : ℝ) (l : Fin 3) (X : Finset V) :
    (sampleArray G right D l X)ᵀ = sampleArray G right D l X := by
  unfold sampleArray
  split_ifs
  · exact diagonal_transpose _
  · exact diagonal_transpose _
  · ext i z
    rw [transpose_apply,of_apply,of_apply]
    exact sum_congr rfl fun _ _ => mul_right_comm _ _ _

section
variable (hs : ∀ v u, G.Adj v u → (right v ↔ ¬right u))
include hs

private lemma to_links (g : V → V → ℝ) :
    (∑ v, ∑ i ∈ G.neighborFinset v, g v i) =
      ∑ e : Links G right, (g (leftEnd e) (rightEnd e) + g (rightEnd e) (leftEnd e)) := by
  have he (v : V) : G.neighborFinset v = univ.filter (G.Adj v) := by ext; simp
  simp_rw [he,sum_filter]
  obtain ⟨h₁,h₂⟩ := links_exact hs
  exact sum_oriented G leftEnd rightEnd h₁ h₂ (fun i => i.property.1.ne) g

private lemma at_row (g : V → ℝ) (v : V) :
    (∑ e : Links G right, ((if leftEnd e = v then g (rightEnd e) else 0) +
      (if rightEnd e = v then g (leftEnd e) else 0))) =
    ∑ i ∈ G.neighborFinset v, g i := by
  rw [← to_links hs (fun z i => if z = v then g i else 0)]
  rw [sum_eq_single v]
  · simp
  · intro z _ hz
    simp [hz]
  · simp

private lemma row_eval (q : V → ℝ) (X : Finset V) (f : V → ℝ) (v : V) :
    (∑ e : Links G right, sampleRow q X v e * (f (leftEnd e) - f (rightEnd e))) =
      ∑ i ∈ G.neighborFinset v, (bit X i * q i - 1) * (f v - f i) := by
  rw [← at_row hs (fun i => (bit X i * q i - 1) * (f v - f i)) v]
  apply sum_congr rfl
  intro e _
  unfold sampleRow
  split_ifs with hx hy hy
  · rw [hx,hy]; ring
  · rw [hx]; ring
  · rw [hy]; ring
  · ring
end

omit [DecidableEq V] in
private lemma gram_form {I : Type*} [Fintype I] (d : V → ℝ) (r : V → I → ℝ) (h : I → ℝ) :
    h ⬝ᵥ ((Matrix.of fun i z => ∑ v, d v * r v i * r v z) *ᵥ h) =
      ∑ v, d v * (∑ i, r v i * h i)^2 := by
  calc
    _ = ∑ i, ∑ v, d v * (r v i * h i) * ∑ z, r v z * h z := by
      apply sum_congr rfl
      intro i _
      change h i * (∑ z, (∑ v, d v * r v i * r v z) * h z) = _
      simp_rw [sum_mul,mul_sum]
      rw [sum_comm]
      apply sum_congr rfl
      intro v _
      exact sum_congr rfl fun _ _ => by ring
    _ = _ := by
      rw [sum_comm]
      apply sum_congr rfl
      intro v _
      rw [← sum_mul,← mul_sum,sq,mul_assoc]

theorem sample_eval (G : SimpleGraph V) [DecidableRel G.Adj]
    (right : V → Prop) [DecidablePred right]
    (hs : ∀ v u, G.Adj v u → (right v ↔ ¬right u))
    (hp : ∀ v, 0 < G.degree v) (D : ℝ) (X : Finset V) (f : V → ℝ) (l : Fin 3) :
    let h := grad (leftEnd (G:=G) (right:=right)) rightEnd f
    h ⬝ᵥ (sampleArray G right D l X *ᵥ h) =
      if l=0 then trialEnergy G (invRate G D) X f
      else if l=1 then zoneMass G (repairZone G D X) f else driftCost G (invRate G D) X f := by
  intro h
  let q := invRate G D
  unfold sampleArray
  split_ifs
  · rw [trialEnergy,to_links hs (fun v i => bit X v * bit X i * q v * q i * (f v-f i)^2),
      Finset.sum_div]
    apply sum_congr rfl
    intro e _
    rw [mulVec_diagonal]
    dsimp only [q,h,grad]
    ring
  · rw [zoneMass,to_links hs (fun v i => bit (repairZone G D X) i*(f v-f i)^2)]
    apply sum_congr rfl
    intro e _
    rw [mulVec_diagonal]
    dsimp only [h,grad]
    ring
  · rw [gram_form (fun v => 1/(G.degree v:ℝ))
        (fun v (e : Links G right) => sampleRow q X v e) h,driftCost]
    apply sum_congr rfl
    intro v _
    have hv : (G.degree v:ℝ) ≠ 0 := by exact_mod_cast (hp v).ne'
    dsimp only [h,grad,q]
    rw [row_eval hs, drift]
    field_simp

omit [Fintype V] in
private lemma mask_bound {q : V → ℝ} (hq : ∀ v, 0 ≤ q v ∧ q v ≤ 3)
    (X : Finset V) (v : V) : 0 ≤ bit X v * q v ∧ bit X v * q v ≤ 3 := by
  by_cases hh : v ∈ X
  · simpa [bit,hh] using hq v
  · simp [bit,hh]

omit [Fintype V] [DecidableRel G.Adj] [DecidablePred right] in
private lemma sampleRow_abs {q : V → ℝ} (hq : ∀ v, 0 ≤ q v ∧ q v ≤ 3)
    (X : Finset V) (v : V) (e : Links G right) :
    |sampleRow q X v e| ≤ (if leftEnd e = v then 2 else 0) +
      (if rightEnd e = v then 2 else 0) := by
  have hn (u : V) : |bit X u*q u-1| ≤ 2 := by
    rw [abs_le]
    constructor <;> linarith only [(mask_bound hq X u).1,(mask_bound hq X u).2]
  apply (abs_sub _ _).trans
  apply add_le_add
  · split
    · exact hn _
    · simp
  · split
    · exact hn _
    · simp

private lemma diag_col {I : Type*} [Fintype I] [DecidableEq I] (a : I → ℝ) (z : I) :
    ∑ i, |diagonal a i z| = |a z| := by
  rw [sum_eq_single z]
  · rw [diagonal_apply_eq]
  · intro i _ h
    simp [diagonal_apply_ne _ h]
  · simp

theorem sample_col (G : SimpleGraph V) [DecidableRel G.Adj]
    (right : V → Prop) [DecidablePred right]
    (hs : ∀ v u, G.Adj v u → (right v ↔ ¬right u))
    (hp : ∀ v, 0 < G.degree v) (D : ℝ)
    (hq : ∀ v, 0 ≤ invRate G D v ∧ invRate G D v ≤ 3)
    (l : Fin 3) (X : Finset V) (z : Links G right) :
    (∑ i, |sampleArray G right D l X i z|) ≤ 32 := by
  unfold sampleArray
  split_ifs
  · rw [diag_col]
    rw [mul_assoc _ (bit X (rightEnd z)),abs_mul,
      abs_of_nonneg (mask_bound hq X (leftEnd z)).1,abs_of_nonneg (mask_bound hq X (rightEnd z)).1]
    exact (mul_le_mul (mask_bound hq X _).2 (mask_bound hq X _).2
      (mask_bound hq X _).1 (by norm_num)).trans (by norm_num)
  · rw [diag_col]
    dsimp only [bit]
    split_ifs <;> norm_num
  · let r (v : V) (i : Links G right) := sampleRow (invRate G D) X v i
    have hrow (v : V) : ∑ i, |r v i| ≤ (G.degree v:ℝ) * 2 := by
      apply le_trans (sum_le_sum (s:=univ) fun i _ => sampleRow_abs hq X v i)
      rw [at_row hs (fun _ => (2:ℝ)) v, sum_const,nsmul_eq_mul,card_neighborFinset_eq_degree]
    have hcol : ∑ v, |r v z| ≤ 4 := by
      apply le_trans (sum_le_sum (s:=univ) fun v _ => sampleRow_abs hq X v z)
      rw [sum_add_distrib,sum_ite_eq,sum_ite_eq]
      norm_num
    change (∑ i, |∑ v, 1/(G.degree v:ℝ) * r v i * r v z|) ≤ 32
    apply le_trans (sum_le_sum (s:=univ)
      (fun i _ => abs_sum_le_sum_abs (fun v => 1/(G.degree v:ℝ) * r v i * r v z) univ))
    rw [sum_comm]
    apply le_trans _ (show 2 * ∑ v, |r v z| ≤ 32 by linarith only [hcol])
    rw [mul_sum]
    apply sum_le_sum
    intro v _
    have hd : 0 < (G.degree v:ℝ) := by exact_mod_cast hp v
    simp only [abs_mul, abs_of_pos (one_div_pos.mpr hd)]
    rw [← sum_mul,← mul_sum]
    apply mul_le_mul_of_nonneg_right _ (abs_nonneg _)
    apply (mul_le_mul_of_nonneg_left (hrow v) (one_div_pos.mpr hd).le).trans
    rw [← mul_assoc,one_div_mul_cancel hd.ne',one_mul]

#print axioms sample_symm
#print axioms sample_eval
#print axioms sample_col
end
end Erdos585.Common
