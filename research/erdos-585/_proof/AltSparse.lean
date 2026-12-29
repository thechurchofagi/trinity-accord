/- Apache-2.0. Select label sets while paying for both forbidden sets and
   local degree excess. A quadratic penalty suffices after edge trimming. -/
import SparsePick
import LabelTrim
namespace Erdos585.Dense
open Finset
variable {V : Type*} [DecidableEq V] {X Y : Finset V} {N : V → Finset V}
    {h q : ℕ} {p : ℝ}

private lemma paid_selection (bad : Finset (Finset V)) (hb : ∀ B ∈ bad, B ⊆ Y)
    (hp : 0 ≤ p) (hp' : p ≤ 1) (hh : 256 ≤ h)
    (hmean : 1023 * (X.card:ℝ) ≤ 1024 * (p * Y.card))
    (hrow : ∀ x ∈ X, p * (load Y N x:ℝ) ≤ h)
    (htot : ∑ x ∈ X, (load Y N x:ℝ) = (Y.card:ℝ)*h)
    (hbad : ∑ B ∈ bad, p^B.card ≤ (X.card:ℝ)/32) :
    ∃ S ⊆ Y, (5/12:ℝ)*(9/8*h)*((X.card:ℝ)+S.card) ≤
    (S.card:ℝ)*h - (↑(bad.filter (fun B => B ⊆ S)).card:ℝ)*h -
      ∑ x ∈ X, (4/(h:ℝ))*((load S N x:ℝ)-h)^2 := by
  have hpos : (0:ℝ) < h := by exact_mod_cast (by omega : 0 < h)
  let W := law Y p
  have hw : ∑ S ∈ Y.powerset, W S = 1 := law_mass _ _
  have hsize : ∑ S ∈ Y.powerset, W S * S.card = p * Y.card := by
    have hu := law_mean p (show Y ⊆ Y from Subset.rfl)
    refine Eq.trans (sum_congr rfl ?_) hu
    intro S hS
    rw [inter_eq_left.mpr (mem_powerset.mp hS)]
  have hcost : ∑ S ∈ Y.powerset, W S * (↑(bad.filter (fun B => B ⊆ S)).card:ℝ) ≤
      (X.card:ℝ)/32 := by
    simp_rw [← sum_boole,mul_sum]
    rw [sum_comm]
    exact le_trans (sum_le_sum fun B hB => (law_hit (p:=p) (hb B hB)).le) hbad
  have hvar : ∑ S ∈ Y.powerset, W S * (∑ x ∈ X, (4/(h:ℝ))*((load S N x:ℝ)-h)^2)
      ≤ (X.card:ℝ)*4 + 4*(X.card*h - p*(Y.card*h)) := by
    simp_rw [mul_sum]
    rw [sum_comm]
    refine (sum_le_sum (g:=fun x => (4:ℝ)+4*((h:ℝ)-p*load Y N x)) ?_).trans_eq ?_
    swap
    · rw [sum_add_distrib,← mul_sum,sum_sub_distrib,← mul_sum,htot]
      simp
    intro x hx
    let B := Y.filter (fun y => x ∈ N y)
    have hb' : B ⊆ Y := filter_subset _ _
    have he : p * (B.card:ℝ) ≤ h := hrow x hx
    have hu := law_variance p hb'
    have adjust (S : Finset V) :
        W S * ((↑(S ∩ B).card:ℝ)-h)^2 =
          W S * ((↑(S ∩ B).card:ℝ)-p*B.card)^2 +
          W S * (↑(S ∩ B).card:ℝ) * (2*(p*B.card-h)) +
          W S * ((h:ℝ)^2-(p*B.card)^2) := by ring
    have hv : ∑ S ∈ Y.powerset, W S * ((↑(S ∩ B).card:ℝ)-h)^2 ≤
        (h:ℝ) + h*((h:ℝ)-p*B.card) := by
      simp_rw [adjust]
      rw [sum_add_distrib,sum_add_distrib,← sum_mul,← sum_mul,hw]
      have hm : ∑ S ∈ Y.powerset, W S * (↑(S ∩ B).card:ℝ) = p*B.card := law_mean p hb'
      rw [hm]
      unfold W
      linarith only [hu,he,mul_nonneg (show 0 ≤ p*B.card by positivity) (sub_nonneg.mpr he)]
    have eq (S : Finset V) (hs : S ∈ Y.powerset) : load S N x = (S ∩ B).card := by
      unfold load
      apply congrArg Finset.card
      ext y
      simp only [B,mem_inter,mem_filter]
      exact ⟨fun h => ⟨h.1,mem_powerset.mp hs h.1,h.2⟩,fun h => ⟨h.1,h.2.2⟩⟩
    calc
      _ = (4/(h:ℝ))*∑ S ∈ Y.powerset, W S * ((↑(S ∩ B).card:ℝ)-h)^2 := by
        rw [mul_sum]
        apply sum_congr rfl
        intro S hS
        rw [eq S hS,mul_left_comm]
      _ ≤ (4/(h:ℝ))*(h+h*((h:ℝ)-p*B.card)) :=
        mul_le_mul_of_nonneg_left hv (by positivity)
      _ = 4 + 4*((h:ℝ)-p*B.card) := by field_simp
  by_contra! hfail
  have hw0 (S : Finset V) : 0 ≤ W S := law_nonneg hp hp'
  obtain ⟨S₀,hS₀,h₀⟩ : ∃ S ∈ Y.powerset, 0 < W S := by
    by_contra! ht
    exact one_pos.not_ge (hw ▸ (sum_nonpos ht : ∑ S ∈ Y.powerset, W S ≤ 0))
  have lt := sum_lt_sum (s:=Y.powerset)
    (fun S hS => mul_le_mul_of_nonneg_left (hfail S (mem_powerset.mp hS)).le (hw0 S))
    ⟨S₀,hS₀,mul_lt_mul_of_pos_left (hfail S₀ (mem_powerset.mp hS₀)) h₀⟩
  simp only [mul_sub,mul_add,← mul_assoc,sum_sub_distrib,sum_add_distrib] at lt
  let a : ℝ := 5/12*(9/8*h)
  have he (S : Finset V) (r : ℝ) :
      W S * (5/12) * (9/8) * (h:ℝ) * r = W S * r * a := by unfold a; ring
  simp only [he,← sum_mul,hw,hsize] at lt
  have hh' : (256:ℝ) ≤ h := by exact_mod_cast hh
  unfold a at lt
  linarith only [lt,mul_le_mul_of_nonneg_right hcost hpos.le,hvar,mul_le_mul_of_nonneg_right hmean hpos.le,
    mul_le_mul_of_nonneg_left hh' (Nat.cast_nonneg X.card : (0:ℝ) ≤ X.card)]

/-- Bernoulli thinning of an almost q-regular h-uniform labelled family.
    No regular subgraph theorem is required for the output. -/
theorem near_sparse_pick (bad : Finset (Finset V))
    (hb : ∀ B ∈ bad, B ⊆ Y ∧ B.Nonempty) (hh : 256 ≤ h) (hq : h ≤ q)
    (hn : ∀ y ∈ Y, N y ⊆ X ∧ (N y).card = h)
    (hr : ∀ x ∈ X, load Y N x ≤ q)
    (hl : 1023 * X.card * q ≤ 1024 * Y.card * h)
    (hbad : ∑ B ∈ bad, ((h:ℝ)/q)^B.card ≤ (X.card:ℝ)/32) :
    ∃ (Z : Finset V) (M : V → Finset V), Z ⊆ Y ∧ (∀ B ∈ bad, ¬ B ⊆ Z) ∧
      (∀ x ∈ X, M x ⊆ Z.filter (fun y => x ∈ N y) ∧ (↑(M x).card : ℝ) ≤ (9/8:ℝ)*h) ∧
      (5/12:ℝ)*(9/8*h)*((X.card:ℝ)+Z.card) ≤ ∑ x ∈ X, (↑(M x).card:ℝ) := by
  have hq' : (0:ℝ) < q := by exact_mod_cast (by omega : 0 < q)
  have hmean : 1023 * (X.card:ℝ) ≤ 1024 * ((h:ℝ)/q * Y.card) := by
    rw [div_mul_eq_mul_div,mul_div_assoc',le_div_iff₀ hq']
    rw [mul_comm (h:ℝ) _,← mul_assoc]
    exact_mod_cast hl
  have hrow (x) (hx : x ∈ X) : (h:ℝ)/q * load Y N x ≤ h :=
    (mul_le_mul_of_nonneg_left (Nat.cast_le.mpr (hr x hx)) (by positivity : 0 ≤ (h:ℝ)/q)).trans_eq
      (div_mul_cancel₀ _ hq'.ne')
  have htot : ∑ x ∈ X, (load Y N x:ℝ) = (Y.card:ℝ)*h := by exact_mod_cast load_total hn
  obtain ⟨S,hSY,hS⟩ := paid_selection bad (fun B hB => (hb B hB).1) (by positivity)
    ((div_le_one hq').mpr (by exact_mod_cast hq)) hh hmean hrow htot hbad
  obtain ⟨Z,M,hZ,hno,hm,hl⟩ := trim bad (fun B hB => (hb B hB).2)
    (fun y hy => hn y (hSY hy)) (by omega)
  refine ⟨Z,M,hZ.trans hSY,hno,hm,le_trans ?_ (hS.trans hl)⟩
  exact mul_le_mul_of_nonneg_left (add_le_add le_rfl
    (Nat.cast_le.mpr (card_le_card hZ))) (by positivity)

#print axioms near_sparse_pick
end Erdos585.Dense

