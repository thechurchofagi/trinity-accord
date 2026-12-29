/- Apache-2.0. Restrict the smaller side of a bipartite graph. A
   single weighted inequality gives simultaneous control of the sample
   size and the number of labels with at least h surviving neighbors. -/
import Bernoulli
import DenseStart

namespace Erdos585.Dense.Tiny
open Finset SimpleGraph
variable {V : Type*} [DecidableEq V] {X Y B : Finset V} {p : ℝ} {h q K : ℕ}

lemma row_lower (hh : 256 ≤ h) (hp : 0 ≤ p) (hp' : p ≤ 1)
    (hs : B ⊆ X) (hm : 2*(h:ℝ) ≤ p*B.card) :
    3/4 ≤ ∑ S ∈ X.powerset, law X p S * (if h ≤ #(S ∩ B) then (1:ℝ) else 0) := by
  let μ := p*B.card
  have hh' : 256 ≤ (h:ℝ) := by exact_mod_cast hh
  have hm' : 16 ≤ μ := by unfold μ; linarith
  have hmpos : 0 < μ := by linarith
  have bound (S : Finset V) :
      4*μ ≤ 4*μ*(if h ≤ #(S ∩ B) then (1:ℝ) else 0) + ((↑(S ∩ B).card:ℝ) - μ)^2 := by
    split
    · rw [mul_one]
      exact le_add_of_nonneg_right (sq_nonneg _)
    · rename_i hlt
      have hs' : (↑(S ∩ B).card:ℝ) < h := by exact_mod_cast (lt_of_not_ge hlt)
      change 2*(h:ℝ) ≤ μ at hm
      have hsq : (μ/2)^2 ≤ (μ - ↑(S ∩ B).card)^2 :=
        pow_le_pow_left₀ (by positivity) (by linarith only [hm,hs']) 2
      rw [sub_sq_comm] at hsq
      linarith only [hsq,mul_le_mul_of_nonneg_right hm' hmpos.le]
  have hu := sum_le_sum (s:=X.powerset) (fun S _ =>
    mul_le_mul_of_nonneg_left (bound S) (law_nonneg hp hp' (S:=S) (Y:=X)))
  simp only [mul_add,← mul_assoc,sum_add_distrib,← sum_mul,law_mass] at hu
  have hv := law_variance p hs
  change ∑ S ∈ X.powerset, law X p S * ((↑(S ∩ B).card:ℝ)-μ)^2 ≤ μ at hv
  apply le_of_mul_le_mul_left _ (show 0 < 4*μ by positivity)
  rw [mul_sum]
  have hmul (S : Finset V) (t : ℝ) :
      4*μ*(law X p S * t) = law X p S * 4 * μ * t := by ring
  simp only [hmul]
  linarith only [hu,hv]

lemma pick (hh : 256 ≤ h) (hK : 0 < K) (hq : K ≤ q)
    (hc : X.card ≤ Y.card) (hy : Y.Nonempty)
    (N : V → Finset V) (hs : ∀ y ∈ Y, N y ⊆ X)
    (hm : ∀ y ∈ Y, 2*h*q ≤ K*(N y).card) :
    ∃ S ⊆ X, q*S.card < 2*K*#(Y.filter fun y => h ≤ #(S ∩ N y)) := by
  let p := (K:ℝ)/q
  have hq0 : (0:ℝ) < q := by exact_mod_cast hK.trans_le hq
  have hp : 0 ≤ p := by unfold p; positivity
  have hp' : p ≤ 1 := (div_le_one hq0).mpr (by exact_mod_cast hq)
  let W := law X p
  let T (S : Finset V) := Y.filter fun y => h ≤ #(S ∩ N y)
  have hsize : ∑ S ∈ X.powerset, W S * S.card = p * X.card := by
    refine Eq.trans (sum_congr rfl ?_) (law_mean p (show X ⊆ X from Subset.rfl))
    intro S hS
    rw [inter_eq_left.mpr (mem_powerset.mp hS)]
  have hgood : (Y.card:ℝ)*(3/4) ≤ ∑ S ∈ X.powerset, W S * (↑(T S).card:ℝ) := by
    simp only [T,← sum_boole,mul_sum]
    rw [sum_comm,← nsmul_eq_mul,← sum_const]
    apply sum_le_sum
    intro y hy'
    apply row_lower hh hp hp' (hs y hy')
    unfold p
    rw [div_mul_eq_mul_div,le_div_iff₀ hq0]
    exact_mod_cast hm y hy'
  have hK' : (0:ℝ) < K := by exact_mod_cast hK
  have hY : (0:ℝ) < Y.card := by exact_mod_cast card_pos.mpr hy
  have strict : (q:ℝ) * (∑ S ∈ X.powerset, W S * S.card) <
      2*(K:ℝ) * ∑ S ∈ X.powerset, W S * (↑(T S).card:ℝ) := by
    rw [hsize,← mul_assoc,show (q:ℝ)*p = K by unfold p;field_simp]
    linarith only [mul_le_mul_of_nonneg_left hgood hK'.le,
      mul_le_mul_of_nonneg_left (show (X.card:ℝ) ≤ Y.card by exact_mod_cast hc) hK'.le,
      mul_pos hK' hY]
  rw [mul_sum,mul_sum] at strict
  by_contra! hfail
  apply (not_le.mpr strict)
  apply sum_le_sum
  intro S hS
  rw [mul_left_comm,mul_left_comm (q:ℝ)]
  apply mul_le_mul_of_nonneg_left _ (law_nonneg hp hp')
  unfold T
  exact_mod_cast hfail S (mem_powerset.mp hS)

omit [DecidableEq V] in
lemma sides [Fintype V] [Nonempty V] (G : SimpleGraph V) [DecidableRel G.Adj]
    (r : V → Prop) (hb : ∀ u v, G.Adj u v → (r u ↔ ¬r v)) :
    ∃ X Y : Finset V, Disjoint X Y ∧ #X ≤ #Y ∧ Y.Nonempty ∧
      ∀ y ∈ Y, G.neighborFinset y ⊆ X := by
  classical
  let A := univ.filter r
  let B := univ.filter fun i => ¬r i
  have hAB : Disjoint A B := disjoint_left.mpr fun _ h₁ h₂ =>
    (mem_filter.mp h₂).2 (mem_filter.mp h₁).2
  have hs : 0 < A.card + B.card := by
    unfold A B
    rw [card_filter_add_card_filter_not,card_univ]
    exact Fintype.card_pos
  rcases _root_.le_total A.card B.card with le|le
  · refine ⟨A,B,hAB,le,card_pos.mp (by omega),?_⟩
    intro y hy x hx
    exact mem_filter.mpr ⟨mem_univ _,(hb x y ((G.mem_neighborFinset _ _).mp hx).symm).mpr
      (mem_filter.mp hy).2⟩
  · refine ⟨B,A,hAB.symm,le,card_pos.mp (by omega),?_⟩
    intro y hy x hx
    exact mem_filter.mpr ⟨mem_univ _,(hb y x ((G.mem_neighborFinset _ _).mp hx)).mp
      (mem_filter.mp hy).2⟩

def price (h : ℕ) := 32 * h^3

theorem labels [Fintype V] [Nonempty V] (G : SimpleGraph V) [DecidableRel G.Adj]
    (r : V → Prop) (hb : ∀ u v, G.Adj u v → (r u ↔ ¬r v))
    (hh : 256 ≤ h) (hd : ∀ u, q < G.degree u * (16*h^2) ∧ G.degree u ≤ q)
    (hq : price h ≤ q) :
    ∃ (S T : Finset V) (N : V → Finset V), Disjoint S T ∧ S.Nonempty ∧ T.Nonempty ∧
      (∀ y ∈ T, N y ⊆ S ∧ (N y).card = h ∧ ∀ x ∈ N y, G.Adj y x) ∧
      (∀ x ∈ S, load T N x ≤ q) ∧ q*S.card < 2*price h*T.card := by
  obtain ⟨X,Y,hdis,hsize,hy,hsub⟩ := sides G r hb
  have h0 : 0 < h := by omega
  have hm (y) (_ : y ∈ Y) : 2*h*q ≤ price h*(G.neighborFinset y).card := by
    rw [card_neighborFinset_eq_degree]
    apply (Nat.mul_le_mul_left (2*h) (hd y).1.le).trans
    exact le_of_eq (by unfold price; ring)
  have hp : 0 < price h := by unfold price; positivity
  obtain ⟨S,hS,hbound⟩ := pick hh hp hq hsize hy (fun y => G.neighborFinset y) hsub hm
  let T := Y.filter fun y => h ≤ #(S ∩ G.neighborFinset y)
  have ht : T ⊆ Y := filter_subset _ _
  have htpos : T.Nonempty := by
    change _ < _ * T.card at hbound
    exact card_pos.mp (Nat.pos_of_mul_pos_left (lt_of_le_of_lt (Nat.zero_le _) hbound))
  have sel (y : V) : ∃ A : Finset V, y ∈ T →
      A ⊆ S ∧ A.card = h ∧ ∀ x ∈ A, G.Adj y x := by
    by_cases hy' : y ∈ T
    · obtain ⟨A,ha,hc⟩ := exists_subset_card_eq (mem_filter.mp hy').2
      exact ⟨A,fun _ => ⟨ha.trans inter_subset_left,hc,
        fun _ hx => (G.mem_neighborFinset _ _).mp (mem_inter.mp (ha hx)).2⟩⟩
    · exact ⟨∅,fun he => (hy' he).elim⟩
  let N := fun y => (sel y).choose
  have hs (y : V) := (sel y).choose_spec
  obtain ⟨y,hyt⟩ := htpos
  have hn : S.Nonempty := by
    have hhS := card_le_card (hs y hyt).1
    rw [(hs y hyt).2.1] at hhS
    exact card_pos.mp (h0.trans_le hhS)
  refine ⟨S,T,N,hdis.mono hS ht,hn,⟨y,hyt⟩,hs,?_,hbound⟩
  intro x _
  have hne : T.filter (fun y => x ∈ N y) ⊆ G.neighborFinset x := by
    intro y hy'
    obtain ⟨hyt,hx⟩ := mem_filter.mp hy'
    exact (G.mem_neighborFinset _ _).mpr ((hs y hyt).2.2 x hx).symm
  exact (card_le_card hne).trans ((card_neighborFinset_eq_degree G x).le.trans (hd x).2)

#print axioms labels
end Erdos585.Dense.Tiny
