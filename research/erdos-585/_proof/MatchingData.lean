/- Apache-2.0. A single package of hypotheses suffices for every partial history.
   The ambient graph may contain vertices outside the two lists. -/
import GoodMass
import RevPairFirst
import RevPairLawProduct
import MixWalkPair
import PairTreeScale
namespace Erdos585.Switching
open Matrix Finset
noncomputable section
variable {I : Type} [Fintype I] [DecidableEq I] {A : Matrix I I ℝ}

open SimpleGraph
variable {V : Type} [Fintype V] [DecidableEq V] {H : SimpleGraph V} [DecidableRel H.Adj]
  {l r : I ↪ V} {p : Matrix I I ℝ} {a C : ℝ} {u t : ℕ} {S : Finset I}

structure MatchingData (H : SimpleGraph V) (l r : I ↪ V) (p : Matrix I I ℝ)
    (a C : ℝ) (u t : ℕ) : Prop where
  sep : ∀ i j, l i ≠ r j
  edge : ∀ i j, 0 < p i j → H.Adj (l i) (r j)
  bound : ∀ i j, 0 ≤ p i j ∧ p i j ≤ a/2
  rows : ∀ i, ∑ j, p i j = 1
  cols : ∀ j, ∑ i, p i j = 1
  gap : ∀ f g : I → ℝ, ∃ z : ℝ, (∑ i, (f i-z)^2) ≤ C * ∑ i, ∑ j, p i j * (f i-g j)^2
  girth : Split.NoShort H (4*u+4)
  low : 0 ≤ a
  high : a ≤ 1/1000000
  large : 1 ≤ C
  radius : 1 ≤ u
  time : 1 ≤ t
  mixes : 32*(Fintype.card I : ℝ)^2 ≤ Real.exp ((t:ℝ)/(4*C))
  small : (5*(t:ℝ))^3 * (1000*(u:ℝ)+1000)*a^u ≤ 1/100000

def SparseHistory (H : SimpleGraph V) [DecidableRel H.Adj] (l : I ↪ V)
    (u : ℕ) (S : Finset I) : Prop :=
  ∀ i k, 0 < k → k ≤ u →
    #(S.filter fun j => l j ∈ Energy.ball H (l i) (2*k)) ≤ 10*(4*k+1)

omit [DecidableEq I] [Fintype I] in
theorem SparseHistory.sub {R : Finset I} (h : SparseHistory H l u S)
    (hr : R ⊆ S) : SparseHistory H l u R := by
  intro i k hk hu
  exact (card_le_card (filter_subset_filter _ hr)).trans (h i k hk hu)

namespace MatchingData
variable (h : MatchingData H l r p a C u t)
include h

omit [DecidableEq I] [Fintype V] [DecidableEq V] [DecidableRel H.Adj] in
lemma lt_one (i j : I) : p i j < 1 := by linarith only [(h.bound i j).2,h.high]

omit [DecidableEq I] [Fintype V] [DecidableEq V] [DecidableRel H.Adj] in
lemma pos (i j : I) : 0 ≤ p i j := (h.bound i j).1

omit [DecidableEq I] [Fintype V] [DecidableEq V] [DecidableRel H.Adj] in
lemma loss : (5*(t:ℝ))^2 * a^u ≤ 1/10000 := by
  have ht : 1 ≤ (t:ℝ) := by exact_mod_cast h.time
  have ha := h.low
  have h₁ : (5*(t:ℝ))^2 ≤ (5*(t:ℝ))^3 :=
    pow_le_pow_right₀ (by linarith) (by decide)
  have h₂ := le_mul_of_one_le_right (by positivity : 0 ≤ (5*(t:ℝ))^3)
    (by linarith [Nat.cast_nonneg (α:=ℝ) u] : 1 ≤ 1000*(u:ℝ)+1000)
  exact (mul_le_mul_of_nonneg_right (h₁.trans h₂) (pow_nonneg ha u)).trans
    (h.small.trans (by norm_num))

theorem forward [Nonempty I] (hs : SparseHistory H l u S) (x : I)
    (σ : Equiv.Perm I) (he : ∀ i, 0 < p i (σ i)) :
    rate I t / 8 ≤ ∑ w ∈ goodWords x S t, pathWt (Q p σ) x w x := by
  obtain ⟨hb,hz,hrow,hμ,hstat,_⟩ := Q_props h.bound h.rows h.cols h.high h.large h.gap σ
  have hn := fun i j => (hb i j).1
  have hc := ap_columns hn hμ hstat
  let R : I ↪ V := σ.toEmbedding.trans r
  have hm (i : I) : H.Adj (l i) (R i) := h.edge i _ (he i)
  have hv (i j : I) (hh : 0 < Q p σ i j) : H.Adj (l i) (R j) := by
    apply h.edge i (σ j)
    apply lt_of_le_of_ne (h.pos i _)
    intro eq
    simp [Q,← eq] at hh
  obtain ⟨hd,ho,hi⟩ := pair_tree_sum l R (fun i j => h.sep i (σ j)) hm h.girth hb hz hv
    S hs hrow hc h.low h.high h.radius h.time h.small x
  have mx := Q_mixed h.bound h.rows h.cols h.high h.large h.gap h.mixes σ
  exact good_mass mx hn hrow hc hd (pow_nonneg h.low _) h.loss x S ho hi

omit [Fintype V] [DecidableEq V] [DecidableRel H.Adj] in
theorem backward [Nonempty I] (x z : I) (S : Finset I) (σ : Equiv.Perm I) :
    (∑ w ∈ (goodWords x S t).filter (fun w => w.head? = some z),
      pathWt (Q p σ) x w x) ≤ a * (20 * rate I t) := by
  obtain ⟨hb,_,hrow,_⟩ := Q_props h.bound h.rows h.cols h.high h.large h.gap σ
  have mx := Q_mixed h.bound h.rows h.cols h.high h.large h.gap h.mixes σ
  have hg : goodWords x S t ⊆ bag I (band t) := filter_subset _ _
  apply (first_move mx (fun i j => (hb i j).1) hrow hg x z).trans
  exact mul_le_mul_of_nonneg_right (hb x z).2 (by unfold rate; positivity)

#print axioms forward
#print axioms backward
end MatchingData
end
end Erdos585.Switching
