/- Apache-2.0. Near-regular edge thinning. Center the excess penalty at each actual
   local mean so a systematic bias cannot swamp the variance. -/
import SparsePick
namespace Erdos585.Dense.Small
open Finset Erdos585.Dense
variable {V I : Type*} [DecidableEq I] {X : Finset V} {Y : Finset I}
    {h q : ℕ} {p : ℝ}
private lemma paid_edges (N : V → Finset I) (bad : Finset (Finset I)) (hb : ∀ B ∈ bad, B ⊆ Y)
    (hp : 0 ≤ p) (hp' : p ≤ 1) (hh : 256 ≤ h)
    (hsub : ∀ x ∈ X, N x ⊆ Y)
    (hmean : 63*(X.card:ℝ)*h ≤ 128*(p * Y.card))
    (hrow : ∀ x ∈ X, p * ((N x).card:ℝ) ≤ h)
    (hbad : ∑ B ∈ bad, p^B.card ≤ (X.card:ℝ)) :
    ∃ S ⊆ Y, (5/12:ℝ)*(9/8*h)*(X.card:ℝ) ≤
    (S.card:ℝ) - (↑(bad.filter (fun B => B ⊆ S)).card:ℝ) -
      ∑ x ∈ X, (4/(h:ℝ))*(((S ∩ N x).card:ℝ)-p*(N x).card)^2 := by
  have hpos : (0:ℝ) < h := by exact_mod_cast (by omega : 0 < h)
  let W := law Y p
  have hw : ∑ S ∈ Y.powerset, W S = 1 := law_mass _ _
  have hsize : ∑ S ∈ Y.powerset, W S * S.card = p*Y.card := by
    have hu := law_mean p (show Y ⊆ Y from Subset.rfl)
    refine Eq.trans (sum_congr rfl ?_) hu
    intro S hS
    rw [inter_eq_left.mpr (mem_powerset.mp hS)]
  have hcost : ∑ S ∈ Y.powerset, W S * (↑(bad.filter (fun B => B ⊆ S)).card:ℝ) ≤
      (X.card:ℝ) := by
    simp_rw [← sum_boole,mul_sum]
    rw [sum_comm]
    exact le_trans (sum_le_sum fun B hB => (law_hit (p:=p) (hb B hB)).le) hbad
  have hvar : ∑ S ∈ Y.powerset, W S * (∑ x ∈ X, (4/(h:ℝ))*(((S ∩ N x).card:ℝ)-p*(N x).card)^2)
      ≤ (X.card:ℝ)*4 := by
    simp_rw [mul_sum]
    rw [sum_comm]
    refine (sum_le_sum (g:=fun _ => (4:ℝ)) ?_).trans (by simp)
    intro x hx
    let B := N x
    have hb' : B ⊆ Y := hsub x hx
    have he : p * (B.card:ℝ) ≤ h := hrow x hx
    have hu := law_variance p hb'
    have hu' := hu.trans he
    calc
      _ = (4/(h:ℝ))*∑ S ∈ Y.powerset, W S * ((↑(S ∩ B).card:ℝ)-p*B.card)^2 := by
        rw [mul_sum]
        apply sum_congr rfl
        intro S _
        rw [mul_left_comm]
      _ ≤ (4/(h:ℝ))*h := mul_le_mul_of_nonneg_left hu' (by positivity)
      _ = 4 := div_mul_cancel₀ _ hpos.ne'
  by_contra! hfail
  have hw0 (S : Finset I) : 0 ≤ W S := law_nonneg hp hp'
  obtain ⟨S₀,hS₀,h₀⟩ : ∃ S ∈ Y.powerset, 0 < W S := by
    by_contra! ht
    exact one_pos.not_ge (hw ▸ (sum_nonpos ht : ∑ S ∈ Y.powerset, W S ≤ 0))
  have lt := sum_lt_sum (s:=Y.powerset)
    (fun S hS => mul_le_mul_of_nonneg_left (hfail S (mem_powerset.mp hS)).le (hw0 S))
    ⟨S₀,hS₀,mul_lt_mul_of_pos_left (hfail S₀ (mem_powerset.mp hS₀)) h₀⟩
  simp only [mul_sub,← mul_assoc,sum_sub_distrib] at lt
  simp only [← sum_mul,hw,hsize] at lt
  have hh' : (256:ℝ) ≤ h := by exact_mod_cast hh
  linarith only [lt,hcost,hvar,hmean,
    mul_le_mul_of_nonneg_left hh' (Nat.cast_nonneg X.card : (0:ℝ) ≤ X.card),
    Nat.cast_nonneg X.card (α:=ℝ)]

private lemma local_cap {r : ℕ} (hh : 16 ≤ h) {m : ℝ} (hm : m ≤ h) :
    (↑(min r (9*h/8)) : ℝ) ≤ (9/8 : ℝ)*h ∧
    (r:ℝ) - (4/(h:ℝ))*((r:ℝ)-m)^2 ≤ ↑(min r (9*h/8)) := by
  have hp : (0:ℝ) < h := by exact_mod_cast (show 0 < h by omega)
  have hlo : 17 * (h:ℝ) ≤ 16 * (↑(9*h/8 : ℕ) : ℝ) := by
    exact_mod_cast (show 17 * h ≤ 16 * (9*h/8) by omega)
  have hsq : (r:ℝ) - m - 1/16 * h ≤ (4/(h:ℝ))*((r:ℝ)-m)^2 := by
    rw [div_mul_eq_mul_div (4:ℝ) h, le_div_iff₀ hp]
    linarith only [sq_nonneg (8*((r:ℝ)-m) - h)]
  refine ⟨(cap_bound hh (le_refl r)).1,?_⟩
  rw [Nat.cast_min]
  refine le_min (sub_le_self _ (by positivity)) ?_
  linarith only [hm,hlo,hsq]

/-- Thin an almost regular incidence system and delete one element of each
    remaining forbidden configuration. -/
theorem thin_near_edges (N : V → Finset I) (bad : Finset (Finset I))
    (hb : ∀ B ∈ bad, B ⊆ Y ∧ B.Nonempty) (hh : 256 ≤ h) (hq : h ≤ q)
    (hsub : ∀ x ∈ X, N x ⊆ Y) (hmean : 63*X.card*q ≤ 128*Y.card)
    (hrow : ∀ x ∈ X, (N x).card ≤ q)
    (hbad : ∑ B ∈ bad, ((h:ℝ)/q)^B.card ≤ (X.card:ℝ)) :
    ∃ U ⊆ Y, (∀ B ∈ bad, ¬ B ⊆ U) ∧ (∀ x ∈ X, (↑(U ∩ N x).card:ℝ) ≤ 9/8*h) ∧
      (5/12:ℝ)*(9/8*h)*(X.card:ℝ) ≤ U.card := by
  classical
  have hq' : (0:ℝ) < q := by exact_mod_cast (by omega : 0 < q)
  have he : 63*(X.card:ℝ)*h ≤ 128*((h:ℝ)/q * Y.card) := by
    have h' : 63*(X.card:ℝ)*q ≤ 128*Y.card := by exact_mod_cast hmean
    rw [div_mul_eq_mul_div,mul_div_assoc',le_div_iff₀ hq']
    linarith only [mul_le_mul_of_nonneg_right h' (Nat.cast_nonneg h)]
  have hr (x) (hx : x ∈ X) : (h:ℝ)/q * (N x).card ≤ h :=
    (mul_le_mul_of_nonneg_left (Nat.cast_le.mpr (hrow x hx)) (by positivity : 0 ≤ (h:ℝ)/q)).trans_eq
      (div_mul_cancel₀ _ hq'.ne')
  obtain ⟨S,hSY,hS⟩ := paid_edges N bad (fun B hB => (hb B hB).1) (by positivity)
    ((div_le_one hq').mpr (by exact_mod_cast hq)) hh hsub he hr hbad
  obtain ⟨Z,hZ,hno,hz⟩ := avoid_labels S bad (fun B hB => (hb B hB).2)
  let L (x) := S ∩ N x
  have sel (x : V) : ∃ A ⊆ L x, A.card = min (L x).card (9*h/8) :=
    exists_subset_card_eq (min_le_left _ _)
  let K (x) := (sel x).choose
  let R := X.biUnion fun x => L x \ K x
  have bound (x : V) (hx : x ∈ X) : (↑(K x).card:ℝ) ≤ 9/8*h ∧
      (↑(L x \ K x).card:ℝ) ≤ 4/(h:ℝ)*((↑(L x).card:ℝ)-(h:ℝ)/q*(N x).card)^2 := by
    have aux := local_cap (r:=(L x).card) (h:=h) (by omega) (hr x hx)
    have hk : (K x).card = min (L x).card (9*h/8) := (sel x).choose_spec.2
    have hc : (↑(L x \ K x).card:ℝ) + (K x).card = (L x).card := by
      exact_mod_cast card_sdiff_add_card_eq_card (show K x ⊆ L x from (sel x).choose_spec.1)
    rw [← hk] at aux
    exact ⟨aux.1,by linarith only [hc,aux.2]⟩
  refine ⟨Z \ R,sdiff_subset.trans (hZ.trans hSY),
    fun B hB h => hno B hB (h.trans sdiff_subset),?_,?_⟩
  · intro x hx
    apply le_trans _ (bound x hx).1
    apply Nat.cast_le.mpr
    apply card_le_card
    intro i hi
    obtain ⟨hi₁,hi₂⟩ := mem_inter.mp hi
    obtain ⟨hiZ,hiR⟩ := mem_sdiff.mp hi₁
    by_contra hk
    exact hiR (mem_biUnion.mpr ⟨x,hx,mem_sdiff.mpr ⟨mem_inter.mpr ⟨hZ hiZ,hi₂⟩,hk⟩⟩)
  · have hc : (S.card:ℝ) ≤ Z.card + (↑(bad.filter (fun B => B ⊆ S)).card:ℝ) := by
      exact_mod_cast hz
    have hb' : (R.card:ℝ) ≤ ∑ x ∈ X, (4/(h:ℝ))*(((S ∩ N x).card:ℝ)-(h:ℝ)/q*(N x).card)^2 := by
      apply le_trans _ (sum_le_sum fun x hx => (bound x hx).2)
      rw [← Nat.cast_sum]
      exact Nat.cast_le.mpr card_biUnion_le
    have he' : (Z.card:ℝ) ≤ (↑(Z \ R).card:ℝ) + R.card := by
      exact_mod_cast (card_le_card_sdiff_add_card (s:=Z) (t:=R))
    linarith only [hc,he',hb',hS]

#print axioms thin_near_edges
end Erdos585.Dense.Small
