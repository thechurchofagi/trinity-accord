/- Apache-2.0. The means of the three quadratic tests on a single dyadic cube. -/
import CubeSample
import ZoneBound

namespace Erdos585.Common
open Energy Bands Finset SimpleGraph
noncomputable section
variable {V : Type*} [Fintype V] [DecidableEq V] {n : ℕ}

section
variable {W : Type*} [Fintype W] [Nonempty W]

private def av (a : W → ℝ) := (∑ w, a w) / (Fintype.card W:ℝ)

omit [Nonempty W] in
private lemma av_sum {I : Type*} (s : Finset I) (f : W → I → ℝ) :
    av (fun w => ∑ i ∈ s, f w i) = ∑ i ∈ s, av (fun w => f w i) := by
  unfold av
  rw [sum_comm,sum_div]

omit [Nonempty W] in
private lemma av_mul (a : W → ℝ) (t : ℝ) :
    av (fun w => a w * t) = av a * t := by
  unfold av
  rw [← sum_mul,div_mul_eq_mul_div]

private lemma av_sub_one (a : W → ℝ) :
    av (fun w => a w - 1) = av a - 1 := by
  unfold av
  rw [sum_sub_distrib,sum_const,card_univ,nsmul_eq_mul,mul_one,sub_div,
    div_self (by positivity)]

private lemma av_le (a : W → ℝ) (t : ℝ) (h : ∀ w, a w ≤ t) :
    av a ≤ t := by
  have hh := sum_le_sum (s := univ) (fun w _ => h w)
  rw [sum_const,card_univ,nsmul_eq_mul,mul_comm] at hh
  exact (div_le_iff₀ (by positivity : 0 < (Fintype.card W:ℝ))).mpr hh

end

private lemma independent {i j : V} (hne : i ≠ j)
    (a b : ((V × Fin n) → Bool) → ℝ)
    (ha : ∀ w w', (∀ k, w (i,k)=w' (i,k)) → a w = a w')
    (hb : ∀ w w', (∀ k, w (j,k)=w' (j,k)) → b w = b w') :
    av (fun w => a w * b w) = av a * av b := by
  unfold av
  rw [cube_cancel i a b ha (fun w w' h => hb w w' (h j hne.symm)),mul_div_assoc]

private lemma huge {D : ℝ} (hd : (2:ℝ)^2000 ≤ D) : 1048576 ≤ D := by
  apply le_trans _ hd
  exact (by norm_num : (1048576:ℝ) ≤ 2^20).trans
    (pow_le_pow_right₀ (by norm_num) (by decide))

theorem energy_twice (G : SimpleGraph V) [DecidableRel G.Adj] (right : V → Prop)
    [DecidablePred right] (hs : ∀ v u, G.Adj v u → (right v ↔ ¬right u)) (f : V → ℝ) :
    (∑ v, ∑ u ∈ G.neighborFinset v, (f v - f u)^2) =
      2 * ∑ i : Links G right, (f (leftEnd i)-f (rightEnd i))^2 := by
  obtain ⟨hE,hinj⟩ := links_exact hs
  have hh (v : V) : G.neighborFinset v = univ.filter (G.Adj v) := by ext; simp
  simp_rw [hh,sum_filter]
  rw [sum_oriented G leftEnd rightEnd hE hinj (fun i => i.property.1.ne)
    (fun v u => (f v-f u)^2),mul_sum]
  apply sum_congr rfl
  intro i _
  ring

theorem zone_mean (G : SimpleGraph V) [DecidableRel G.Adj] (right : V → Prop)
    [DecidablePred right] (hs : ∀ v u, G.Adj v u → (right v ↔ ¬right u))
    {D : ℝ} (hd : (2:ℝ)^2000 ≤ D) (X : ((V × Fin n) → Bool) → Finset V)
    (hz : ∀ i, (∑ w, bit (repairZone G D (X w)) i) ≤ (Fintype.card ((V × Fin n) → Bool):ℝ) / D)
    (f : V → ℝ) :
    (∑ w, zoneMass G (repairZone G D (X w)) f) / (Fintype.card ((V × Fin n) → Bool):ℝ) ≤
      1/8192 * ∑ i : Links G right, (f (leftEnd i)-f (rightEnd i))^2 := by
  have hD : 0 < D := by linarith only [huge hd]
  have hh (i : V) : av (fun w => bit (repairZone G D (X w)) i) ≤ 1/16384 := by
    unfold av
    apply (div_le_div_of_nonneg_right (hz i) (by positivity)).trans
    rw [div_right_comm,div_self (by positivity)]
    exact one_div_le_one_div_of_le (by norm_num) (by linarith only [huge hd])
  rw [show (1:ℝ)/8192 * ∑ i : Links G right, (f (leftEnd i)-f (rightEnd i))^2 =
    1/16384 * ∑ v, ∑ u ∈ G.neighborFinset v, (f v - f u)^2 by
      rw [energy_twice G right hs]; ring]
  change av (fun w => ∑ v, ∑ u ∈ G.neighborFinset v, bit (repairZone G D (X w)) u*(f v-f u)^2) ≤ _
  rw [av_sum,mul_sum]
  apply sum_le_sum
  intro v _
  rw [av_sum,mul_sum]
  apply sum_le_sum
  intro i _
  rw [av_mul]
  exact mul_le_mul_of_nonneg_right (hh i) (sq_nonneg _)

private lemma normalized (G : SimpleGraph V) [DecidableRel G.Adj]
    {D : ℝ} (hd : (2:ℝ)^2000 ≤ D)
    (hdeg : ∀ v, D/3 ≤ (G.degree v:ℝ) ∧ (G.degree v:ℝ) ≤ D)
    (X : ((V × Fin n) → Bool) → Finset V)
    (hm : ∀ v, |(∑ w, bit (X w) v) / (Fintype.card ((V × Fin n) → Bool):ℝ) -
      (G.degree v:ℝ)/D| ≤ 1/D) (v : V) :
    |av (fun w => bit (X w) v * invRate G D v) - 1| ≤ 1/1024 := by
  obtain ⟨hp,hq⟩ := inv_bounds G hd hdeg v
  have he : (G.degree v:ℝ)/D * invRate G D v = 1 := mul_one_div_cancel hp.1.ne'
  have hD : 0 < D := by linarith only [huge hd]
  rw [av_mul,← he,← sub_mul,he,abs_mul,abs_of_nonneg hq.1]
  apply (mul_le_mul (hm v) hq.2 hq.1 (by positivity)).trans
  rw [div_mul_eq_mul_div,div_le_iff₀ hD]
  linarith only [huge hd]

private lemma product_error {a b : ℝ} (ha : |a-1| ≤ 1/1024)
    (hb : |b-1| ≤ 1/1024) : |a*b-1| ≤ 1/8 := by
  have hu : |b| ≤ 2 := by rw [abs_le] at *; constructor <;> linarith
  rw [show a*b-1 = (a-1)*b + (b-1) by ring]
  apply (abs_add_le _ _).trans
  rw [abs_mul]
  linarith only [hb,mul_le_mul ha hu (abs_nonneg b) (by norm_num)]

theorem trial_mean (G : SimpleGraph V) [DecidableRel G.Adj] (right : V → Prop)
    [DecidablePred right] (hs : ∀ v u, G.Adj v u → (right v ↔ ¬right u))
    {D : ℝ} (hd : (2:ℝ)^2000 ≤ D)
    (hdeg : ∀ v, D/3 ≤ (G.degree v:ℝ) ∧ (G.degree v:ℝ) ≤ D)
    (X : ((V × Fin n) → Bool) → Finset V)
    (hx : ∀ w w' v, (∀ j, w (v,j) = w' (v,j)) → bit (X w) v = bit (X w') v)
    (hm : ∀ v, |(∑ w, bit (X w) v) / (Fintype.card ((V × Fin n) → Bool):ℝ) -
      (G.degree v:ℝ)/D| ≤ 1/D) (f : V → ℝ) :
    |(∑ w, trialEnergy G (invRate G D) (X w) f)/(Fintype.card ((V × Fin n) → Bool):ℝ) -
      ∑ i : Links G right, (f (leftEnd i)-f (rightEnd i))^2| ≤
      1/8 * ∑ i : Links G right, (f (leftEnd i)-f (rightEnd i))^2 := by
  let Y := fun (v : V) w => bit (X w) v * invRate G D v
  have hY (v : V) : |av (Y v)-1| ≤ 1/1024 := normalized G hd hdeg X hm v
  have hL (v : V) : ∀ w w', (∀ k, w (v,k)=w' (v,k)) → Y v w = Y v w' := by
    intro w w' hh
    simp [Y,hx w w' v hh]
  have ht (w) : trialEnergy G (invRate G D) (X w) f =
      (∑ v, ∑ i ∈ G.neighborFinset v, (Y v w * Y i w)*(f v-f i)^2)/2 := by
    unfold trialEnergy
    congr 1
    apply sum_congr rfl
    intro v _
    apply sum_congr rfl
    intro i _
    unfold Y
    ring
  have he := energy_twice G right hs f
  rw [← (div_eq_iff (by norm_num : (2:ℝ) ≠ 0)).mpr (he.trans (mul_comm _ _))]
  simp_rw [ht]
  rw [← sum_div, div_right_comm,← sub_div,abs_div,abs_of_pos (by norm_num : (0:ℝ) < 2),
      ← mul_div_assoc]
  apply div_le_div_of_nonneg_right _ (by norm_num)
  change |av (fun w => ∑ v, ∑ i ∈ G.neighborFinset v, (Y v w * Y i w)*(f v-f i)^2) - _| ≤ _
  rw [av_sum, ← sum_sub_distrib, mul_sum]
  apply (abs_sum_le_sum_abs _ _).trans
  apply sum_le_sum
  intro v _
  rw [av_sum, ← sum_sub_distrib, mul_sum]
  apply (abs_sum_le_sum_abs _ _).trans
  apply sum_le_sum
  intro i hi
  rw [av_mul, independent ((G.mem_neighborFinset _ _).mp hi).ne _ _ (hL v) (hL i),
    ← sub_one_mul,abs_mul,abs_of_nonneg (sq_nonneg (f v-f i))]
  exact mul_le_mul_of_nonneg_right (product_error (hY v) (hY i)) (sq_nonneg _)

private lemma diagonal_estimate (N : Finset V) (a : V → ℝ)
    (Y : V → ((V × Fin n) → Bool) → ℝ)
    (hL : ∀ v, ∀ w w', (∀ k, w (v,k)=w' (v,k)) → Y v w = Y v w')
    (hY : ∀ v, |av (Y v)| ≤ 1/1024)
    (hB : ∀ v w, |Y v w| ≤ 2) :
    av (fun w => (∑ i ∈ N, Y i w * a i)^2) ≤
      (4 + (N.card:ℝ)*(1/1024)^2) * ∑ i ∈ N, (a i)^2 := by
  let Z := fun i w => Y i w * a i
  have hZ (i : V) : av (Z i) = av (Y i) * a i := av_mul _ _
  have he (i j : V) :
      av (fun w => Z i w * Z j w) ≤
        av (Z i) * av (Z j) + if i = j then 4*(a i)^2 else 0 := by
    by_cases hij : i = j
    · subst j
      rw [ite_eq_left (rfl : i = i)]
      apply av_le
      intro w
      apply le_add_of_nonneg_of_le (mul_self_nonneg _)
      rw [← sq]; unfold Z; rw [mul_pow]
      apply mul_le_mul_of_nonneg_right _ (sq_nonneg _)
      exact sq_le_sq.mpr (by simpa using hB i w : |Y i w| ≤ |(2:ℝ)|) |>.trans (by norm_num)
    · rw [ite_eq_right hij,add_zero]
      have hloc (v : V) : ∀ w w', (∀ k, w (v,k)=w' (v,k)) → Z v w = Z v w' := by
        intro w w' h
        simp [Z,hL v w w' h]
      exact (independent hij _ _ (hloc i) (hloc j)).le
  have hsum : av (fun w => (∑ i ∈ N, Z i w)^2) ≤
      (∑ i ∈ N, av (Z i))^2 + 4*∑ i ∈ N, (a i)^2 := by
    have expd (b : V → ℝ) : (∑ i ∈ N, b i)^2 = ∑ i ∈ N, ∑ j ∈ N, b i * b j := by
      rw [sq,sum_mul]
      simp_rw [mul_sum]
    simp_rw [expd]
    rw [av_sum,mul_sum,← sum_add_distrib]
    apply sum_le_sum
    intro i hi
    rw [av_sum]
    apply (sum_le_sum (fun j _ => he i j)).trans
    rw [sum_add_distrib,sum_ite_eq,ite_eq_left hi]
  apply hsum.trans
  simp_rw [hZ]
  rw [add_mul,add_comm (4 * _)]
  apply add_le_add_left
  apply (sum_mul_sq_le_sq_mul_sq N (fun i => av (Y i)) a).trans
  apply mul_le_mul_of_nonneg_right _ (sum_nonneg fun _ _ => sq_nonneg _)
  have hv := sum_le_sum (s := N) (fun i _ =>
    sq_le_sq.mpr (show |av (Y i)| ≤ |(1:ℝ)/1024| by simpa using hY i))
  rw [sum_const,nsmul_eq_mul] at hv
  exact hv

theorem drift_mean (G : SimpleGraph V) [DecidableRel G.Adj] (right : V → Prop)
    [DecidablePred right] (hs : ∀ v u, G.Adj v u → (right v ↔ ¬right u))
    {D : ℝ} (hd : (2:ℝ)^2000 ≤ D)
    (hdeg : ∀ v, D/3 ≤ (G.degree v:ℝ) ∧ (G.degree v:ℝ) ≤ D)
    (X : ((V × Fin n) → Bool) → Finset V)
    (hx : ∀ w w' v, (∀ j, w (v,j) = w' (v,j)) → bit (X w) v = bit (X w') v)
    (hm : ∀ v, |(∑ w, bit (X w) v) / (Fintype.card ((V × Fin n) → Bool):ℝ) -
      (G.degree v:ℝ)/D| ≤ 1/D) (f : V → ℝ) :
    (∑ w, driftCost G (invRate G D) (X w) f)/(Fintype.card ((V × Fin n) → Bool):ℝ) ≤
      1/8192 * ∑ i : Links G right, (f (leftEnd i)-f (rightEnd i))^2 := by
  let Y := fun (v : V) w => bit (X w) v * invRate G D v - 1
  have hY (v : V) : |av (Y v)| ≤ 1/1024 := by
    unfold Y
    rw [av_sub_one]
    exact normalized G hd hdeg X hm v
  have hL (v : V) : ∀ w w', (∀ k, w (v,k)=w' (v,k)) → Y v w = Y v w' := by
    intro w w' hh
    simp [Y,hx w w' v hh]
  have hB (v : V) (w) : |Y v w| ≤ 2 := by
    have hb := (inv_bounds G hd hdeg v).2
    unfold Y bit
    split <;> rw [abs_le] <;> constructor <;> linarith only [hb.1,hb.2]
  rw [show (1:ℝ)/8192 * ∑ i : Links G right, (f (leftEnd i)-f (rightEnd i))^2 =
    1/16384 * ∑ v, ∑ u ∈ G.neighborFinset v, (f v - f u)^2 by
      rw [energy_twice G right hs]; ring]
  change av (fun w => ∑ v, (G.degree v:ℝ)*(drift G (invRate G D) (X w) f v)^2) ≤ _
  rw [av_sum,mul_sum]
  apply sum_le_sum
  intro v _
  let d := (G.degree v:ℝ)
  have hl : 1048576/3 ≤ d := by unfold d; linarith only [huge hd,(hdeg v).1]
  have hp : 0 < d := by linarith only [hl]
  let N := G.neighborFinset v
  let a := fun i => f v - f i
  have hh (w) : (G.degree v:ℝ)*(drift G (invRate G D) (X w) f v)^2 =
      (∑ i ∈ N, Y i w * a i)^2 * (1/d) := by
    change d * ((∑ i ∈ N, Y i w * a i)/d)^2 = _
    field_simp
  simp_rw [hh]
  rw [av_mul]
  apply (mul_le_mul_of_nonneg_right (diagonal_estimate N a Y hL hY hB) (by positivity : 0 ≤ 1/d)).trans
  rw [mul_right_comm, show (N.card:ℝ) = d by simp [N,d]]
  apply mul_le_mul_of_nonneg_right _ (sum_nonneg fun _ _ => sq_nonneg _)
  rw [mul_one_div,div_le_iff₀ hp]
  linarith only [hl]

#print axioms drift_mean

#print axioms zone_mean
#print axioms trial_mean
end
end Erdos585.Common
