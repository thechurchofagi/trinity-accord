/- Apache-2.0. Manufacture all monitors, including the one-point
   marginals of every demand, from uniform path-length and congestion bounds. -/
import LinkRoute
import ExpCutOptional
namespace Erdos585.Link
open Finset
noncomputable section
variable {V K Ω I : Type} [DecidableEq V]
   {b a : ℝ} {tests : Finset K}
variable [DecidableEq I] {U : Finset I} {w : K → V → ℝ} {m : I → K → ℝ}
  {A : I → Finset Ω} {p : I → Ω → ℝ} {Y : I → Ω → Finset V}


variable [Fintype V] [Fintype K] [Fintype I] {ε R T : ℝ}

omit [DecidableEq I] in
lemma hit_bounds (hp : ∀ i, ∀ x ∈ A i, 0 ≤ p i x)
    (hs : ∀ i, ∑ x ∈ A i, p i x = 1)
    (hy : ∀ i, ∀ x ∈ A i, ((Y i x).card:ℝ) ≤ R)
    (huse : ∀ v, ∑ i, hit (A i) (p i) (Y i) v ≤ ε) (i : I) :
    (∀ v, 0 ≤ hit (A i) (p i) (Y i) v ∧ hit (A i) (p i) (Y i) v ≤ ε) ∧
    ∑ v, hit (A i) (p i) (Y i) v ≤ R := by
  have hhit (j : I) (v : V) : 0 ≤ hit (A j) (p j) (Y j) v := by
    refine sum_nonneg fun x hx => ?_
    split
    · exact hp j x hx
    · exact le_rfl
  refine ⟨fun v => ⟨hhit i v,(single_le_sum (f:=fun j => hit (A j) (p j) (Y j) v)
    (fun j _ => hhit j v) (mem_univ i)).trans (huse v)⟩,?_⟩
  have he := average (S:=A i) (p:=p i) (Y:=Y i) (fun _ => (1:ℝ))
  simp only [load,sum_const,nsmul_eq_mul,mul_one] at he
  rw [← he]
  exact (sum_le_sum (fun x hx => mul_le_mul_of_nonneg_left (hy i x hx) (hp i x hx))).trans_eq
    (by rw [← sum_mul,hs,one_mul])

theorem low_congestion [Nonempty Ω]
    (ht : 2 ≤ T) (hε : 0 < ε) (hr : 0 < R)
    (hi : (Fintype.card I:ℝ) ≤ Real.exp T) (hk : (Fintype.card K:ℝ) ≤ Real.exp T)
    (hp : ∀ i, ∀ x ∈ A i, 0 ≤ p i x) (hs : ∀ i, ∑ x ∈ A i, p i x = 1)
    (hy : ∀ i, ∀ x ∈ A i, ((Y i x).card:ℝ) ≤ R)
    (huse : ∀ v, ∑ i, hit (A i) (p i) (Y i) v ≤ ε)
    (hw : ∀ k v, 0 ≤ w k v ∧ w k v ≤ ε) (hw' : ∀ k, ∑ v, w k v ≤ R)
    (hbudget : (T^2+4)*(ε*R) ≤ 1/2) :
    ∃ f : I → Ω, (∀ i, f i ∈ A i) ∧
      (Set.univ : Set I).PairwiseDisjoint (fun i => Y i (f i)) ∧
      ∀ k, load (w k) (univ.biUnion fun i => Y i (f i)) < (T^2+4)*(ε*R) := by
  let W : I ⊕ K → V → ℝ := Sum.elim (fun i => hit (A i) (p i) (Y i)) w
  have hw'' (k : I ⊕ K) : (∀ v, 0 ≤ W k v ∧ W k v ≤ ε) ∧ ∑ v, W k v ≤ R := by
    cases k with
    | inl i => exact hit_bounds hp hs hy huse i
    | inr k => exact ⟨hw k,hw' k⟩
  let B := ε*R
  have hb : 0 < B := mul_pos hε hr
  let S := (univ : Finset (I ⊕ K))
  have ha : (S.card:ℝ) < Real.exp ((T^2*B)/B) := by
    rw [mul_div_cancel_right₀ _ hb.ne']
    have hh := ExpCut.test_budget (n:=S.card) ht (by
      unfold S
      rw [card_univ,Fintype.card_sum,Nat.cast_add]
      linarith only [hi,hk])
    rw [Real.exp_neg,← div_eq_mul_inv,div_lt_iff₀ (Real.exp_pos _),one_mul] at hh
    exact hh
  have hinc (i) (_ : i ∈ (univ : Finset I)) (k) (_ : k ∈ S) (x) (hx : x ∈ A i) :
      load (W k) (Y i x) ≤ B := by
    refine (sum_le_card_nsmul _ _ ε (fun v _ => ((hw'' k).1 v).2)).trans ?_
    rw [nsmul_eq_mul,mul_comm]
    exact mul_le_mul_of_nonneg_left (hy i x hx) hε.le
  rw [add_mul] at hbudget
  obtain ⟨f,hf,hd,hs'⟩ := route (U:=univ) (A:=A) (p:=p) (Y:=Y) (w:=W) hb ha
    (fun i _ => hp i) (fun i _ => hs i) (fun i _ => ⟨Sum.inl i,mem_univ _,rfl⟩)
    (fun k _ v => ((hw'' k).1 v).1) (fun k _ => (hw'' k).2) hinc huse hε.le hbudget
  rw [coe_univ] at hd
  refine ⟨f,fun i => hf i (mem_univ _),hd,fun k => ?_⟩
  rw [add_mul]
  exact hs' (Sum.inr k) (mem_univ _)

#print axioms low_congestion
end
end Erdos585.Link
