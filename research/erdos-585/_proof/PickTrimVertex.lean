/- Apache-2.0. Adapted for the wider tolerance of the Hamiltonian input. -/
import PickTrimScale
namespace Erdos585.Bands
open Energy Common Rademacher Matrix Finset SimpleGraph
noncomputable section
variable {V I B J : Type*} [Fintype V] [DecidableEq V] [Fintype I] [DecidableEq B]
    [Fintype J] [DecidableEq J]
    {G : SimpleGraph V} [DecidableRel G.Adj]
    {x y : I → V} {right : V → Prop} [DecidablePred right] {b : V → V → B}
    {k : ℕ} {r d D C : ℝ}

lemma trim_vertex_scale (hd : (2:ℝ)^6000 ≤ D) :
    0 < trim_slack D ∧ trim_slack D ≤ 1 ∧ 2*trim_sparse D ≤ trim_slack D ∧
    4096 / Real.sqrt D ≤ (trim_slack D)^2 / 4 := by
  have hD : 0 < D := lt_of_lt_of_le (by positivity) hd
  have h1 : 1 ≤ D := (one_le_pow₀ (by norm_num : (1:ℝ) ≤ 2)).trans hd
  have h : (16384:ℝ) ≤ D^((1:ℝ)/192) := by
    apply le_trans _ (Real.rpow_le_rpow (by positivity) hd (by norm_num : (0:ℝ) ≤ 1/192))
    rw [← Real.rpow_natCast_mul (by norm_num)]
    exact (show (16384:ℝ) = 2^((14:ℕ):ℝ) by norm_num).le.trans
      (Real.rpow_le_rpow_of_exponent_le (by norm_num) (by norm_num))
  refine ⟨Real.rpow_pos_of_pos hD _, (trim_slack_rate hd).2.2.1.trans (by norm_num),?_,?_⟩
  · unfold trim_slack trim_sparse
    rw [← mul_assoc]
    apply (mul_le_mul_of_nonneg_right (show 2 * 32 ≤ D^((1:ℝ)/192) by linarith only [h])
      (by positivity : 0 ≤ D^(-(1:ℝ)/48))).trans
    rw [← Real.rpow_add hD,show (1:ℝ)/192+-1/48 = -1/64 by norm_num]
  · rw [div_le_div_iff₀ (Real.sqrt_pos_of_pos hD) (by norm_num),trim_slack,
        ← Real.rpow_mul_natCast hD.le,Real.sqrt_eq_rpow,← Real.rpow_add hD]
    exact (show (4096:ℝ)*4 ≤ 16384 by norm_num).trans (h.trans
      (Real.rpow_le_rpow_of_exponent_le h1 (by norm_num)))


#print axioms trim_vertex_scale
end
end Erdos585.Bands
/- Adapted from the Apache-2.0 implementation. Select one paired vertex signing for all vertex cuts. -/

namespace Erdos585.Bands
open Energy Common Rademacher Matrix Finset SimpleGraph
noncomputable section
variable {V I B J : Type*} [Fintype V] [DecidableEq V] [Fintype I] [DecidableEq I]
    [DecidableEq B] [Fintype J] [DecidableEq J]
    {G : SimpleGraph V} [DecidableRel G.Adj]
    {x y : I → V} {right : V → Prop} [DecidablePred right] {b : V → V → B}
    {s t N : ℕ} {r D C : ℝ}

theorem Host.trim_vertex_good (H : Host G x y right b ((32*t+64)*s) r (D/4) (4*D) C)
    (hd : (2:ℝ)^6000 ≤ D) (hs : 8 ≤ s) (hb : 1/(2:ℝ)^s ≤ trim_slack D)
    (hC : C ≤ ((2:ℝ)^s)^3) (hm : 8*(Fintype.card V * Fintype.card V) ≤ 2^(2^(s+4)))
    (hu : 4*D ≤ (N:ℝ)) (hN : N+1 ≤ 2^t)
    (hbase : (4*r*(4*D)*(1/(D/4))^2)*((4*D)/(D/4)) ≤ (1/4:ℝ)^2)
    (a : V → ℝ) (tag : V → J)
    (ha : ∀ u, |a u| ≤ 4) (ht : ∀ j, #(univ.filter fun u => tag u=j) ≤ 2)
    (hz : ∀ w v, |vr G a tag w v| ≤ 2*trim_sparse D)
    (hzero : ∀ w c, load univ x y (vr G a tag w) (fun _ => c) = 0) :
    ∃ w, ∀ T, |load univ x y (vr G a tag w) (bit T)| ≤ 100*trim_slack D * cut univ x y T := by
  obtain ⟨hβ,hβ₁,hsp,hpow⟩ := trim_vertex_scale hd
  have h4 : 4 ≤ D := (show (4:ℝ) = 2^2 by norm_num).le.trans
    ((pow_le_pow_right₀ (by norm_num) (by decide : 2 ≤ 6000)).trans hd)
  have hD : 0 < D := by linarith only [h4]
  let n := 8*s
  let k := (32*t+64)*s
  let η := 1/((2:ℝ)^s)^4
  let U := vt G a tag n
  let A := thirdForm x y U
  let ρ := (↑(4*2*N*(N+1)^n:ℕ):ℝ) * (↑(4*N*(N+1)^n:ℕ):ℝ) *
    ((2+(n:ℝ)^2)^2 * loss k r (D/4) (4*D) C)
  have hn : n+1 ≤ k := by
    have hh : 64*s ≤ k := Nat.mul_le_mul_right _ (by omega)
    unfold n; omega
  have hdim : 8 * Fintype.card I ≤ 2^(2^(s+4)) := by
    apply le_trans _ hm
    apply Nat.mul_le_mul_left
    rw [← Fintype.card_prod]
    apply Fintype.card_le_of_injective (fun i => (x i,y i))
    intro i j e
    exact H.inj (congrArg (fun p : V × V => s(p.1,p.2)) e)
  have hbase' : 4*r*(4*D)*(1/(D/4))^2 * 4 ≤ 1/2 := by
    rw [show (4*D)/(D/4) = 16 by field_simp; ring] at hbase
    linarith only [hbase]
  have hρ : 0 ≤ ρ := by
    have hl : 0 ≤ loss k r (D/4) (4*D) C := H.nonneg
    unfold ρ; positivity
  have hmom : 8 * (↑(2^(s+4):ℕ):ℝ) * ρ ≤ ((trim_slack D)^2/2)^2 :=
    cost_rate hs hN ((show 2 ≤ (2:ℕ)^8 by decide).trans (pow_le_pow_right₀ (by decide) hs)) (zero_le_one.trans H.rmin)
      (by linarith only [h4]) H.Dpos H.cpos hC hb hbase'
  have hcnt (l : ℕ) : 4 * (univ.filter (fun _ : V => 2^(s+4) = l)).card ≤ 2^l := by
    by_cases hl : 2^(s+4) = l
    · rw [← hl]
      simp only [filter_true,card_univ]
      apply le_trans _ hm
      exact Nat.mul_le_mul (by decide) (by simpa using Nat.le_mul_self (Fintype.card V))
    · simp [hl]
  have htail (v : V) : 8*(↑(2^(s+4):ℕ):ℝ)*(∑ j, (vc G a tag n v j)^2) ≤ η^2 :=
    (mul_le_mul_of_nonneg_left (H.vc_power a tag ha ht hbase n hn v)
      (by positivity)).trans (vertex_tail hs)
  have he : 0 < η := by unfold η; positivity
  have hbud := scale_budget (Fintype.card I) (vc G a tag n)
    (fun _ => s+4) (fun _ => 2^(s+4)) (fun _ => ρ) (fun _ => (trim_slack D)^2/2)
    (fun _ => η) (fun _ => by positivity) (fun _ => he)
    (fun _ => hρ) (fun _ => hdim) (fun _ => hmom) hcnt htail
  obtain ⟨L,P,hL,_,_,hfix,hrow,hc⟩ := H.low_projector
  have hU (v j) (h : ∀ u, tag u = j → ∀ i ≤ n, (W G ^ i) v u = 0) : U v j = 0 := by
    apply sum_eq_zero
    intro i hi
    apply sum_eq_zero
    intro u hu
    rw [h u (mem_filter.mp hu).2 _ (mem_range.mp hi),zero_mul]
  have hloc := H.vlocal tag N n hu ht U hU
    (fun w => H.vt_abs a tag w (fun v => (hz w v).trans (hsp.trans hβ₁)) n) P hrow hc
  obtain ⟨w,hw,hw'⟩ := joint_local (fun _ : Fin 3 => press P A) _ _ _ _ _ _
    (fun _ => by exact (show 0 < (trim_slack D)^2/2 by positivity)) (fun _ => he)
    (fun _ => press_symm P A (third_symm x y U)) (fun _ => press_pure P A (third_pure x y U))
    (fun _ => hloc) hbud
  have heta : η ≤ trim_slack D := (one_div_le_one_div_of_le (by positivity)
    (le_self_pow₀ (one_le_pow₀ (by norm_num)) (by decide : 4 ≠ 0))).trans hb
  have hetaC : η*C ≤ trim_slack D := by
    apply le_trans _ hb
    apply (mul_le_mul_of_nonneg_left hC he.le).trans
    unfold η; exact le_of_eq (by field_simp)
  refine ⟨w,smoothed_load univ x y (vr G a tag w) (run U w) (run (vc G a tag n) w)
    C (trim_slack D) η hβ.le he.le heta hetaC H.gap (fun v => (hz w v).trans hsp) hw'
      (hzero w) ?_ ?_⟩
  · intro f
    rw [vc_run,show U = vt G a tag n from rfl,vt_run]
    exact H.poisson n (vr G a tag w) f
  · intro f
    have hl := hL.split f
    refine ⟨L f,?_,?_,?_⟩
    · have hv : vol univ x y (fun v => L f v - f v) = vol univ x y (f-L f) := by
        apply sum_congr rfl
        intro i _
        simp only [Pi.sub_apply]
        ring
      rw [hv]
      exact (hL.high f).trans (mul_le_mul_of_nonneg_left
        (by linarith only [hl,en_pos univ x y (L f)]) (by norm_num))
    · linarith only [hl,en_pos univ x y (f-L f)]
    · have hv := (abs_le.mp (hw 0 (grad x y (L f)))).2
      rw [press_eval,hfix] at hv
      have hg : grad x y (L f) ⬝ᵥ grad x y (L f) = en univ x y (L f) := by
        simp only [grad,dotProduct,en,sq]
      rw [hg] at hv
      apply (third_eval x y U (trim_slack D)
        (fun v => (H.vt_power a tag ha ht hbase n (Nat.le_of_succ_le hn) v).trans hpow)
        w (L f)).trans
      change (trim_slack D)^2/2 * en univ x y (L f) + _ ≤ _
      unfold form
      unfold A at hv
      linarith only [hv]

#print axioms Host.trim_vertex_good
end
end Erdos585.Bands
