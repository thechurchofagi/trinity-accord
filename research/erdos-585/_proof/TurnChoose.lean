/- Apache-2.0. Pay for a new permanent endpoint with one finite selection.
   The available endpoints, and their witnesses, may depend on every previous move. -/
import TurnCost
namespace Erdos585.Separate
open SimpleGraph Finset Switching Wiring Router
variable {V : Type} [Fintype V] [DecidableEq V] {H : SimpleGraph V}
    [DecidableRel H.Adj]
    {A D L W S : Finset V} {Y Y₀ : Ed V} {x v z : V} {b s t h : ℕ}
variable {R : V → Finset V} {q : ℝ} {τ : V → ℕ}
noncomputable section


def Apart (R : V → Finset V) (D : Finset V) :=
  ∀ i ∈ D, ∀ j ∈ D, i ≠ j → i ∉ R j

omit [Fintype V] [DecidableEq V] in
lemma Apart.sub {E : Finset V} (ha : Apart R D) (he : E ⊆ D) : Apart R E :=
  fun i hi j hj => ha i (he hi) j (he hj)

omit [Fintype V] in
lemma Apart.add (ha : Apart R D) (hs : ∀ i j, i ∈ R j ↔ j ∈ R i)
    (hf : z ∉ D.biUnion R) : Apart R (insert z D) := by
  intro i hi j hj hn he
  rcases mem_insert.mp hi with rfl|hi₁ <;> rcases mem_insert.mp hj with rfl|hj₁
  · exact hn rfl
  · exact hf (mem_biUnion.mpr ⟨j,hj₁,he⟩)
  · exact hf (mem_biUnion.mpr ⟨i,hi₁,(hs _ _).mp he⟩)
  · exact ha i hi₁ j hj₁ hn he

theorem Safe.choose {E : Finset V}
    (ha : Safe H R b s τ q (insert x A) D) (hx : x ∉ A)
    (hb : 0 < b) (hq : 0 < q) (hR : ∀ z, (#(R z):ℝ) ≤ q)
    (hn : b^(τ x) ≤ 2 * #E) (he : E ⊆ Energy.ball H x (2*τ x))
    (hd : ∀ z ∈ E, z ∉ D) :
    ∃ z ∈ E, Safe H R b s τ q A (insert z D) := by
  let p := fun _ : V => 1/(b:ℝ)^(τ x)
  have hp : (1:ℝ)/2 ≤ ∑ z ∈ E, p z := by
    simp only [p,sum_const,nsmul_eq_mul,mul_one_div]
    rw [div_le_div_iff₀ (by norm_num) (by positivity),one_mul,mul_comm (#E:ℝ)]
    exact_mod_cast hn
  have hm : ∀ i ∈ (univ : Finset V), 0 ≤ budget H R b s (τ x) x i ∧
      (∑ z ∈ E, p z * charge H R s i z) ≤ budget H R b s (τ x) x i := by
    intro i _
    refine ⟨budget_nonneg ..,?_⟩
    unfold p budget
    rw [← mul_sum,one_div,inv_mul_eq_div]
    exact div_le_div_of_nonneg_right
      (sum_le_sum_of_subset_of_nonneg he fun _ _ _ => charge_nonneg _ _) (by positivity)
  have hy : ∀ i ∈ (univ : Finset V), ∀ z ∈ E, 0 ≤ charge H R s i z ∧ charge H R s i z ≤ q :=
    fun i _ z _ => ⟨charge_nonneg i z,
      (Nat.cast_le.mpr (card_le_card inter_subset_left)).trans (hR z)⟩
  obtain ⟨z,hz,hv⟩ := Link.select_step hq (account H R b s τ (insert x A) D)
    (budget H R b s (τ x) x) (fun z i => charge H R s i z)
    E p (by intros; unfold p; positivity) hp hy hm
  have eq : account H R b s τ A (insert z D) =
      fun i => account H R b s τ (insert x A) D i + charge H R s i z -
        4 * budget H R b s (τ x) x i := by
    funext i
    simp only [account,sum_insert hx,sum_insert (hd z hz)]
    ring
  refine ⟨z,hz,?_⟩
  unfold Safe
  rw [eq]
  exact hv.trans ha

#print axioms Safe.choose
end
end Erdos585.Separate
