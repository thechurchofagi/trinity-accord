/- Apache-2.0. Quantitative supply of opposite-side free endpoints. -/
import Boost
namespace Erdos585.Posa
open SimpleGraph Finset Energy Common Bands
variable {V : Type*} [Fintype V] [DecidableEq V] {G : SimpleGraph V}
  [DecidableRel G.Adj] {k g : ℕ}

theorem many_free {H : SimpleGraph V} {a b : V} {q : H.Walk a b} (hle : G ≤ H) (hp : Longest q) (hd : ∀ x, 16 ≤ G.degree x)
    (right : V → Prop) [DecidablePred right] (hb : ∀ x y, G.Adj x y → (right x ↔ ¬right y))
    (hg : Split.NoShort G g) (hk : 2*k+2 ≤ g) :
    ∀ σ : V → ℝ, (∀ u v, H.Adj u v → σ u = -σ v) →
    (∀ u, σ u = 1 ∨ σ u = -1) → (∑ i, σ i) = 0 → σ a = σ b →
    2^k ≤ 4 * (free q σ).card := by
  intro σ hs hpm hz hxy
  obtain ⟨B,hA,hB,hN⟩ := free_zone hp hs hpm hz hxy
  have ho : OrientedBalls G k 1 := by
    apply ball_orientation G right (fun _ y => y) k 1 hb le_rfl
    · intro x _ c
      have hs : ((G.neighborFinset x).filter (fun y => y = c)) ⊆ {c} :=
        fun _ hi => mem_singleton.mpr (mem_filter.mp hi).2
      exact_mod_cast (card_le_card hs).trans_eq (card_singleton _)
    · apply short_block
      intro x _ q hq hl
      exact ((hg _ q hq).not_ge (hl.trans hk)).elim

  have hi := local_lower (free q σ) B hA (G:=G) (fun i he j ha => hN i he j (hle ha)) hd
  by_contra! h
  have hu := small_sets G (by norm_num : (0:ℝ) < 1) (oriented_sparse G k 1 ho) B (hB.trans h)
  have h₂ : (B.card:ℝ) < 4 * ((free q σ).card:ℝ) := by exact_mod_cast hB
  linarith only [hi,hu,h₂]

variable {F : Finset (Sym2 V)} {x y : Sym2 V → V} {C d : ℝ} {right : V → Prop}
    [DecidablePred right]

theorem ready_free (hr : Ready G x y (side right) F C d (tau d) g)
    (hd : (2:ℝ)^3000 ≤ d) (hb : ∀ i j, G.Adj i j → (right i ↔ ¬right j))
    (hk : 2*k+2 ≤ g) {H : SimpleGraph V} (hs : Split.sub F ≤ H) {a b : V} {q : H.Walk a b} (hq : Longest q) :
    ∀ σ : V → ℝ, (∀ u v, H.Adj u v → σ u = -σ v) →
    (∀ u, σ u = 1 ∨ σ u = -1) → (∑ i, σ i) = 0 → σ a = σ b →
    2^k ≤ 4 * (free q σ).card := by
  classical
  have h16 : (2:ℝ)*(↑(16:ℕ):ℝ) ≤ d := (show (2:ℝ)*(↑(16:ℕ):ℝ) ≤ 2^5 by norm_num).trans
    ((pow_le_pow_right₀ (by norm_num : (1:ℝ) ≤ 2) (by decide : 5 ≤ 3000)).trans hd)
  obtain ⟨U,hu,hu'⟩ := regular_factor hr hd 16 h16
  have hle : Split.sub U ≤ Split.sub F := by
    intro i j h
    exact ⟨hu h.1,h.2⟩
  refine many_free hs hq ?_ right (fun i j hij => hb i j (Split.sub_le hr.1 hij)) hr.2.2.2.2.2 hk
  intro i
  have hi : (Split.sub U).degree i = 16 := hu' i
  exact hi.ge.trans (degree_le_of_le hle)

#print axioms many_free
#print axioms ready_free
end Erdos585.Posa
