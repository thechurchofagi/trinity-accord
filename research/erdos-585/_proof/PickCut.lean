/- Apache-2.0. A single ambient cut estimate for the protected sample,
   plus one for the routed vertices, suffices on the remainder. -/
import PickCutCtrl

namespace Erdos585.Weave
open Energy Common SimpleGraph Finset Bands Switching Separate Link
noncomputable section
variable {V : Type} [Fintype V] [DecidableEq V] {H : SimpleGraph V}
    [DecidableRel H.Adj] {d C T δ : ℝ} {g : ℕ}
    {p : V → Prop} [DecidablePred p] {x y : Sym2 V → V} {U B : Finset V}

theorem balance_of_weights {κ : ℝ} {w : Sym2 V → ℝ}
    (hw : ∀ i ∈ H.edgeFinset, |w i - 1| ≤ κ)
    (hs : ∀ v, ∑ u ∈ H.neighborFinset v, w s(v,u) = d)
    (he : ∀ i ∈ H.edgeFinset, s(x i,y i) = i)
    (hp : ∀ i ∈ H.edgeFinset, ¬p (x i) ∧ p (y i)) :
    Balance H.edgeFinset x y univ (side p) d κ := by
  have hside : Sides H.edgeFinset x y (side p) := fun i hi => by
    simp [side,(hp i hi).1,(hp i hi).2]
  have hi : ∀ v, (∑ i ∈ H.edgeFinset, w i*(grad x y (bit {v}) i)^2) = d := by
    intro v
    exact (incident_weight H x y he w v).trans (hs v)
  intro A _
  have hv (v : V) : (∑ i ∈ H.edgeFinset, w i * (bit {v} (x i) - bit {v} (y i))) = d * side p v := by
    rw [← hi v,sum_mul]
    apply sum_congr rfl
    intro i h
    rw [mul_assoc]
    congr 1
    have h := hside i h
    by_cases hx : x i = v <;> by_cases hy : y i = v <;>
      simp [grad,bit,hx,hy] at h ⊢ <;> linarith
  have hh : d * (∑ v ∈ A, side p v) =
      ∑ i ∈ H.edgeFinset, w i * (bit A (x i) - bit A (y i)) := by
    rw [mul_sum]
    simp_rw [← hv]
    rw [sum_comm (s:=A)]
    apply sum_congr rfl
    intro i _
    rw [← mul_sum]
    simp [bit,sum_sub_distrib]
  rw [hh,flow,← sum_sub_distrib,cut,mul_sum]
  refine (abs_sum_le_sum_abs _ _).trans (sum_le_sum ?_)
  intro i h
  rw [← one_sub_mul,abs_mul,abs_sub_comm]
  exact mul_le_mul_of_nonneg_right (hw i h) (abs_nonneg _)

private theorem residual_scalar {a b c z e f κ : ℝ} (ha : |a| ≤ κ * e)
    (hb : |b| ≤ 1/1000 * e + 100 * f) (hc : |c| ≤ 1/1000 * e + 3 * f)
    (hz : |z| ≤ f) (he : 0 ≤ e) (hf : f ≤ 40 * (4*δ) * e)
    (hκ : κ ≤ 1/1024) (hδ' : δ ≤ 1/10^9) : |a + b + c - z| ≤ 1/20 * (e-f) := by
  apply (abs_sub _ _).trans
  apply (add_le_add (abs_add_le _ _) hz).trans
  apply (add_le_add_left (add_le_add (abs_add_le _ _) hc) f).trans
  have hub : f ≤ 40 * (4*(1/10^9)) * e := hf.trans (mul_le_mul_of_nonneg_right
    (mul_le_mul_of_nonneg_left (mul_le_mul_of_nonneg_left hδ' (by norm_num)) (by norm_num)) he)
  linarith only [ha,hb,hc,he,hub,mul_le_mul_of_nonneg_right hκ he]

theorem residual_cut (a : HamInput H d C T g) (hd : 2^400 ≤ d) (hδ : 0 < δ)
    (hδ' : δ ≤ 1/10^9) (hb : ∀ i j, H.Adj i j → (p i ↔ ¬p j))
    (he : ∀ i ∈ H.edgeFinset, s(x i,y i) = i)
    (hp : ∀ i ∈ H.edgeFinset, ¬p (x i) ∧ p (y i))
    (hdis : Disjoint B U) (ha : Avoid H (U ∪ B) (4*δ))
    (hu : ∀ S, d * |∑ v ∈ S ∩ U, side p v| ≤ 1/1000 * cut H.edgeFinset x y S +
      100 * cut (H.edgeFinset \ kept H.edgeFinset x y (U ∪ B)) x y S)
    (hB : ∀ S, d * |∑ v ∈ S ∩ B, side p v| ≤ 1/1000 * cut H.edgeFinset x y S +
      3 * cut (H.edgeFinset \ kept H.edgeFinset x y (U ∪ B)) x y S) :
    CutOK (H.induce (↑(univ \ (U ∪ B)) : Set V)) d := by
  obtain ⟨hload,L,hL,hl⟩ := ha
  have hd₀ : 0 < d := lt_of_lt_of_le (by positivity) hd
  have hpos (v : V) : 0 < H.degree v :=
    Nat.cast_pos.mp (lt_of_lt_of_le (by positivity) (ham_degrees a hd v).1)
  have ctrl : EraseControl H.edgeFinset x y (U ∪ B) (4*δ) := by
    apply erase_on_oriented H he (U ∪ B) p L hb hpos hL (by positivity) hload
    intro f
    simpa only [energy_twice H p hb,mul_div_cancel_left₀ _ (by norm_num : (2:ℝ) ≠ 0),
      baseEn] using hl f
  obtain ⟨w,hw,hD⟩ := a.2.2.2
  apply (inside_cut_iff _ he hp).mpr
  intro S hS
  obtain ⟨R,hR,hloss⟩ := ctrl.extend_cut S hS
  let F := H.edgeFinset
  let K := kept F x y (U ∪ B)
  have hK : K ⊆ F := filter_subset _ _
  have hv (v : V) (h : v ∈ univ \ (U ∪ B)) : bit R v = bit S v := by
    rw [← hR]
    simp only [bit,mem_inter,h,and_true]
  have hf : flow K x y R = flow K x y S := by
    apply sum_congr rfl
    intro i hi
    rw [hv _ (mem_filter.mp hi).2.1,hv _ (mem_filter.mp hi).2.2]
  have hc : cut K x y R = cut K x y S := by
    apply sum_congr rfl
    intro i hi
    rw [hv _ (mem_filter.mp hi).2.1,hv _ (mem_filter.mp hi).2.2]
  have hsum : flow (F \ K) x y R + flow K x y R = flow F x y R := sum_sdiff hK
  have hcut : cut (F \ K) x y R + cut K x y R = cut F x y R := sum_sdiff hK
  have hdel : |flow (F \ K) x y R| ≤ cut (F \ K) x y R := abs_sum_le_sum_abs _ _
  have hnn : 0 ≤ cut F x y R := sum_nonneg (fun _ _ => abs_nonneg _)
  have hrest : R \ (R ∩ (U ∪ B)) = S := by rw [← hR]; ext; simp
  have htot := sum_sdiff (f:=side p) (s₁:=R ∩ (U ∪ B)) (s₂:=R) inter_subset_left
  rw [hrest,inter_union_distrib_left,sum_union
    (hdis.symm.mono inter_subset_right inter_subset_right)] at htot
  have h₁ : |d * ∑ v ∈ R ∩ U, side p v| ≤ 1/1000 * cut F x y R +
      100 * cut (F \ K) x y R := by rw [abs_mul,abs_of_pos hd₀]; exact hu R
  have h₂ : |d * ∑ v ∈ R ∩ B, side p v| ≤ 1/1000 * cut F x y R +
      3 * cut (F \ K) x y R := by rw [abs_mul,abs_of_pos hd₀]; exact hB R
  have hh := residual_scalar (balance_of_weights hw hD he hp R (subset_univ _))
    h₁ h₂ hdel hnn hloss (tau_small hd) hδ'
  have hval : flow K x y S - d * ∑ v ∈ S, side p v =
      flow F x y R - d * ∑ v ∈ R, side p v +
      d * ∑ v ∈ R ∩ U, side p v + d * ∑ v ∈ R ∩ B, side p v - flow (F \ K) x y R := by
    rw [← htot,← hsum,hf]
    ring
  change |flow K x y S - d * ∑ v ∈ S, side p v| ≤ 1/20 * cut K x y S
  rw [hval,← hc,show cut K x y R = cut F x y R - cut (F \ K) x y R by linarith only [hcut]]
  exact hh

#print axioms balance_of_weights
#print axioms residual_cut
end
end Erdos585.Weave
