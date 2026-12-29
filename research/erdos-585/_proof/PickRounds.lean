/- Apache-2.0. All rounds tracked in the ambient graph. The error floor
   is chosen after fixing n and before choosing the graph. -/
import PickIter
namespace Erdos585.Pick
open Common Rademacher Bands Finset Matrix Energy SimpleGraph Link
noncomputable section

variable {V : Type} [Fintype V] [DecidableEq V] {H : SimpleGraph V}
    [DecidableRel H.Adj] {d C T c r ε τ : ℝ} {g : ℕ}
    {x y : Sym2 V → V} {p : V → Prop} [DecidablePred p]
    {F : (V → ℝ) → V → ℝ}

variable {n i : ℕ}

lemma run_rounds [Nonempty V] (a : HamInput H d C T g) (hd : 2^400 ≤ d)
    (hb : ∀ i j, H.Adj i j → (p i ↔ ¬p j))
    (he : ∀ i ∈ H.edgeFinset, s(x i,y i) = i)
    (hp : ∀ i ∈ H.edgeFinset, ¬p (x i) ∧ p (y i))
    (hF : InvertibleBand H F) (ha : Steps d n ε)
    (ht : 0 < τ) (hs : Schedule d C τ T g n) (hi : i ≤ n) :
    ∃ A, Extra.Good H A (d/2^i) (4^i*ε) (stage C i) T ∧
      ∀ l f, charge H x y A l (F f) ≤ limit l i τ * massEn H (F f) := by
  obtain ⟨h₁,h₂,h₃,h₄,h₅,h₆,_⟩ := ha
  induction i with
  | zero =>
    refine ⟨univ,?_,fun l f => charge_start he ht l _⟩
    simpa only [stage,pow_zero,div_one,one_mul] using
      good_start a hd hb he h₃ (by simpa using (upper h₃ (Nat.zero_le n)).trans h₄) h₅
  | succ i ih =>
    obtain ⟨A,hg,hmask⟩ := ih (Nat.le_of_succ_le hi)
    have hpos : 0 < d := lt_of_lt_of_le (by positivity) hd
    have hsmall : 0 < d/2^n := by positivity
    have hr : d/2^n ≤ 2*(d/2^i) := (lower hd (Nat.le_of_succ_le hi)).trans
      (le_mul_of_one_le_left (by positivity) one_le_two)
    have hε : (2*(d/2^i))^(-(1:ℝ)/16) ≤ 4^i*ε :=
      (Real.rpow_le_rpow_of_nonpos hsmall hr (by norm_num)).trans
        (h₆.trans (le_mul_of_one_le_left h₃.le (one_le_pow₀ (by norm_num))))
    obtain ⟨B,hB,hjoint⟩ := hs i hi a hd
      (h₂.trans (pow_le_pow_left₀ hsmall.le hr 2)) he hp hb hF (4^i*ε)
      hε ((upper h₃ (Nat.le_of_succ_le hi)).trans h₄) A hg
    refine ⟨B,?_,?_⟩
    · rw [show d/2^(i+1) = d/2^i/2 by rw [pow_succ]; field_simp,
        show (4:ℝ)^(i+1)*ε = 4*(4^i*ε) by rw [pow_succ',mul_assoc],
        show stage C (i+1) = 216 * stage C i by rw [stage,pow_succ',mul_assoc];rfl]
      exact hB
    · intro l f
      have hm : 0 ≤ massEn H (F f) := by unfold massEn; positivity
      apply (hjoint l f).trans
      apply (add_le_add_left (mul_le_mul_of_nonneg_left (hmask l f) (rate_pos l).le) _).trans
      rw [← mul_assoc,← add_mul]
      exact mul_le_mul_of_nonneg_right (limit_step l i ht) hm

#print axioms run_rounds
end
end Erdos585.Pick

