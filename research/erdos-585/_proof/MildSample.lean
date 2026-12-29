/- Apache-2.0. A dyadic row band and a single sample of columns.
   A quadratic cap estimate applies to the row incidences individually. -/
import Bernoulli
import DenseBands
open Finset
namespace Erdos585.Dense.Mild

variable {V : Type} [DecidableEq V] {s b d : ℕ} {X Y : Finset V}
    {N : V → Finset V}

/- The band keeps a 1/(b+1) share of the edges. -/
omit [DecidableEq V] in
lemma band (f : V → ℕ) (hd : ∀ x ∈ X, f x ≤ 2^b) :
    ∃ A ⊆ X, ∃ d : ℕ, 0 < d ∧ (∀ x ∈ A, d ≤ f x ∧ f x ≤ 2*d) ∧
      ∑ x ∈ X, f x ≤ (b+1)*∑ x ∈ A, f x := by
  let B (j : ℕ) := X.filter fun x => 2^j ≤ f x ∧ f x ≤ 2*2^j
  let w (j : ℕ) := ∑ x ∈ B j, f x
  obtain ⟨j,_,hm⟩ := exists_max_image (range (b+1)) w
    ⟨0,mem_range.mpr (by omega)⟩
  refine ⟨B j,filter_subset _ _,2^j,by positivity,fun _ hx => (mem_filter.mp hx).2,?_⟩
  have hi : ∑ x ∈ X, f x ≤ ∑ i ∈ range (b+1), w i := by
    unfold w B
    simp_rw [sum_filter]
    rw [sum_comm]
    apply sum_le_sum
    intro x hx
    by_cases he : f x = 0
    · rw [he];exact Nat.zero_le _
    let n := Nat.log 2 (f x)
    have h₁ : n < b+1 := (Nat.log_lt_iff_lt_pow (by decide) he).mpr (by
      rw [pow_succ]
      have := hd x hx
      have : 0 < 2^b := by positivity
      omega)
    have h₂ : 2^n ≤ f x := Nat.pow_log_le_self 2 he
    have h₃ : f x ≤ 2*2^n := by
      rw [mul_comm,← pow_succ]
      exact (Nat.lt_pow_succ_log_self (by decide) _).le
    exact (le_of_eq (ite_eq_left (And.intro h₂ h₃)).symm).trans
      (single_le_sum (f:=fun i => if 2^i ≤ f x ∧ f x ≤ 2*2^i then f x else 0)
        (fun _ _ => Nat.zero_le _) (mem_range.mpr h₁))
  exact hi.trans ((sum_le_sum hm).trans_eq (by rw [sum_const,smul_eq_mul,card_range]))

private lemma clip (r : ℕ) (a : ℝ) (ha : a ≤ s) :
    (s:ℝ)*r - ((r:ℝ)-a)^2 ≤ (s:ℝ)*↑(min r (2*s)) := by
  by_cases h : r ≤ 2*s
  · rw [min_eq_left h]
    exact sub_le_self _ (sq_nonneg _)
  rw [min_eq_right (le_of_not_ge h),Nat.cast_mul,Nat.cast_ofNat]
  have hr : (2:ℝ)*s ≤ r := by exact_mod_cast le_of_not_ge h
  have hh := mul_le_mul_of_nonneg_left
    (show (s:ℝ) ≤ (r:ℝ)-a by linarith) (show (0:ℝ) ≤ (r:ℝ)-a by linarith)
  linarith only [hh,mul_le_mul_of_nonneg_left ha (Nat.cast_nonneg s),
    sq_nonneg (s:ℝ)]

private lemma clipped_mean {p : ℝ} (hp : 0 ≤ p) (hp' : p ≤ 1)
    (hs : 2 ≤ s) {B : Finset V} (hb : B ⊆ Y) (hm : p*B.card ≤ s) :
    p*B.card ≤ 2 * ∑ S ∈ Y.powerset, law Y p S * ↑(min (S ∩ B).card (2*s)) := by
  have raw := sum_le_sum (s:=Y.powerset) (fun S _ =>
    mul_le_mul_of_nonneg_left (clip (S ∩ B).card _ hm) (law_nonneg (Y:=Y) (S:=S) hp hp'))
  simp only [mul_sub,show ∀ (a b : ℝ), a*((s:ℝ)*b) = (s:ℝ)*(a*b) from fun a b => mul_left_comm ..,
    sum_sub_distrib,← mul_sum,law_mean p hb] at raw
  have h : (2:ℝ) ≤ s := by exact_mod_cast hs
  apply le_of_mul_le_mul_left _ (show (0:ℝ)<s by linarith)
  linarith only [raw,law_variance p hb,
    mul_le_mul_of_nonneg_right h (show 0 ≤ p*B.card by positivity)]

lemma pick {p : ℝ} (hp : 0 ≤ p) (hp' : p ≤ 1)
    (hs : 2 ≤ s) (hm : ∀ x ∈ X, p*(load Y N x:ℝ) ≤ s)
    (hpay : (s:ℝ)*(X.card+p*Y.card) ≤
      8*(b+1:ℝ)* (p * (↑(∑ x ∈ X, load Y N x):ℝ))) :
    ∃ S ⊆ Y, s*(X.card+S.card) ≤
      16*(b+1)*∑ x ∈ X, min (load S N x) (2*s) := by
  let W := law Y p
  let score (S : Finset V) := ∑ x ∈ X, min (load S N x) (2*s)
  have hsize : ∑ S ∈ Y.powerset, W S * S.card = p * Y.card := by
    refine Eq.trans (sum_congr rfl ?_) (law_mean p (show Y ⊆ Y from Subset.rfl))
    intro S hS
    rw [inter_eq_left.mpr (mem_powerset.mp hS)]
  have hscore : p * (↑(∑ x ∈ X, load Y N x):ℝ) ≤
      2 * ∑ S ∈ Y.powerset, W S * (score S:ℝ) := by
    unfold score
    simp_rw [Nat.cast_sum,mul_sum]
    rw [sum_comm (s:=Y.powerset)]
    apply sum_le_sum
    intro x hx
    let B := Y.filter fun y => x ∈ N y
    apply (clipped_mean hp hp' hs (show B ⊆ Y from filter_subset _ _) (hm x hx)).trans_eq
    rw [mul_sum]
    apply sum_congr rfl
    intro S hS
    have he : S ∩ B = S.filter fun y => x ∈ N y := by
      ext y
      simp only [B,mem_inter,mem_filter]
      exact ⟨fun h => ⟨h.1,h.2.2⟩, fun h => ⟨h.1,mem_powerset.mp hS h.1,h.2⟩⟩
    rw [he]; rfl
  by_contra! hfail
  have hw : ∑ S ∈ Y.powerset, W S = 1 := law_mass _ _
  have hw0 (S : Finset V) : 0 ≤ W S := law_nonneg hp hp'
  obtain ⟨S₀,hS₀,h₀⟩ : ∃ S ∈ Y.powerset, 0 < W S := by
    by_contra! ht
    exact one_pos.not_ge (hw ▸ (sum_nonpos ht : ∑ S ∈ Y.powerset, W S ≤ 0))
  have hlt (S : Finset V) (hs' : S ∈ Y.powerset) :
      16*(b+1:ℝ)*score S < (s:ℝ)*(X.card+S.card) := by
    exact_mod_cast hfail S (mem_powerset.mp hs')
  have lt := sum_lt_sum (s:=Y.powerset)
    (fun S hS => mul_le_mul_of_nonneg_left (hlt S hS).le (hw0 S))
    ⟨S₀,hS₀,mul_lt_mul_of_pos_left (hlt S₀ hS₀) h₀⟩
  simp only [mul_left_comm (W _) (16*(b+1:ℝ)),mul_left_comm (W _) (s:ℝ),
    mul_add (W _),← mul_sum,sum_add_distrib,← sum_mul,hw,hsize,one_mul] at lt
  exact lt.not_ge (hpay.trans ((mul_le_mul_of_nonneg_left hscore
    (by positivity : (0:ℝ) ≤ 8*(b+1:ℝ))).trans_eq (by ring)))

#print axioms band
#print axioms pick
end Erdos585.Dense.Mild
