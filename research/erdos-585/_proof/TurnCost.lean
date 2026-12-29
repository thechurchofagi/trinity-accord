/- Apache-2.0. A deterministic potential for completed labels. Its
   prepaid part depends only on the original unprocessed endpoints. -/
import TurnSum
import TurnPrune
namespace Erdos585.Separate
open SimpleGraph Finset Switching Wiring Router
variable {V : Type} [Fintype V] [DecidableEq V] {H : SimpleGraph V}
    [DecidableRel H.Adj]
    {A D L W S : Finset V} {Y Y₀ : Ed V} {x v z : V} {b s t h : ℕ}
variable {R : V → Finset V} {q : ℝ} {τ : V → ℕ}
noncomputable section

def charge (H : SimpleGraph V) [DecidableRel H.Adj] (R : V → Finset V)
    (s : ℕ) (i z : V) : ℝ := #(R z ∩ Energy.ball H i (2*s))

def budget (H : SimpleGraph V) [DecidableRel H.Adj] (R : V → Finset V)
    (b s t : ℕ) (x i : V) : ℝ :=
  (∑ z ∈ Energy.ball H x (2*t), charge H R s i z) / (b:ℝ)^t

def account (H : SimpleGraph V) [DecidableRel H.Adj] (R : V → Finset V)
    (b s : ℕ) (τ : V → ℕ) (A D : Finset V) (i : V) : ℝ :=
  (∑ z ∈ D, charge H R s i z) + 4 * (∑ x ∈ A, budget H R b s (τ x) x i) - 1/4

def Safe (H : SimpleGraph V) [DecidableRel H.Adj] (R : V → Finset V)
    (b s : ℕ) (τ : V → ℕ) (q : ℝ) (A D : Finset V) :=
  Link.potential univ q (account H R b s τ A D) ≤ ((univ : Finset V).card:ℝ)

lemma charge_nonneg (i z : V) : 0 ≤ charge H R s i z := Nat.cast_nonneg _

lemma budget_nonneg (x i : V) : 0 ≤ budget H R b s t x i :=
  div_nonneg (sum_nonneg fun z _ => charge_nonneg _ _) (by positivity)

theorem begin_safe (hq : 0 < q)
    (hs : ∀ i, (∑ x ∈ A, budget H R b s (τ x) x i) ≤ 1/16) :
    Safe H R b s τ q A ∅ := by
  unfold Safe Link.potential
  calc
    _ ≤ ∑ _i : V, (1:ℝ) := by
      refine sum_le_sum fun i _ => Real.exp_le_one_iff.mpr (div_nonpos_of_nonpos_of_nonneg ?_ hq.le)
      simp only [account,sum_empty,zero_add]
      linarith only [hs i]
    _ = _ := by simp

theorem Safe.drop {E : Finset V} (ha : Safe H R b s τ q (insert x A) D)
    (hq : 0 < q) (he : E ⊆ D) : Safe H R b s τ q A E := by
  unfold Safe Link.potential at *
  apply le_trans _ ha
  refine sum_le_sum fun i _ => Real.exp_le_exp.mpr (div_le_div_of_nonneg_right ?_ hq.le)
  unfold account
  refine sub_le_sub (add_le_add ?_ (mul_le_mul_of_nonneg_left ?_ (by norm_num : (0:ℝ) ≤ 4))) le_rfl
  · exact sum_le_sum_of_subset_of_nonneg he fun _ _ _ => charge_nonneg _ _
  · exact sum_le_sum_of_subset_of_nonneg (subset_insert x A) fun _ _ _ => budget_nonneg _ _

lemma blocked_cost (D : Finset V) (i : V) :
    (#(D.biUnion R ∩ Energy.ball H i (2*s)):ℝ) ≤ ∑ z ∈ D, charge H R s i z := by
  have h : D.biUnion R ∩ Energy.ball H i (2*s) ⊆
      D.biUnion (fun z => R z ∩ Energy.ball H i (2*s)) := by
    intro y hy
    obtain ⟨hy,hb⟩ := mem_inter.mp hy
    obtain ⟨z,hz,hr⟩ := mem_biUnion.mp hy
    exact mem_biUnion.mpr ⟨z,hz,mem_inter.mpr ⟨hr,hb⟩⟩
  unfold charge
  exact_mod_cast (card_le_card h).trans card_biUnion_le

theorem Safe.free (ha : Safe H R b s τ q A D) (hq : 0 < q) (hb : 1 ≤ (b:ℝ)^s)
    (hn : (Fintype.card V:ℝ) < Real.exp (((b:ℝ)^s / 4) / q)) (i : V) :
    2 * #(D.biUnion R ∩ Energy.ball H i (2*s)) ≤ b^s := by
  have ht := Link.potential_test hq ha (by rw [card_univ]; exact hn :
    ((univ : Finset V).card:ℝ) < Real.exp (((b:ℝ)^s / 4) / q)) (mem_univ i)
  unfold account at ht
  have hp : 0 ≤ ∑ x ∈ A, budget H R b s (τ x) x i := sum_nonneg fun _ _ => budget_nonneg _ _
  have hc := blocked_cost (H:=H) (R:=R) (s:=s) D i
  have h : 2 * (#(D.biUnion R ∩ Energy.ball H i (2*s)):ℝ) ≤ (b:ℝ)^s := by
    linarith only [ht,hp,hc,hb]
  exact_mod_cast h

#print axioms begin_safe
#print axioms Safe.drop
#print axioms Safe.free
end
end Erdos585.Separate
