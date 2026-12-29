/- Apache-2.0. Spread of possible endpoints without assuming a choice
   of rotations, an expansion oracle, or a prescribed regular graph. -/
import Rotate
import Locked
namespace Erdos585.Posa
open SimpleGraph Finset Energy Common Bands
variable {V : Type*} [Fintype V] [DecidableEq V] {G : SimpleGraph V}
  [DecidableRel G.Adj] {k g : ℕ}

lemma local_lower (A B : Finset V) (ha : A ⊆ B)
    (hn : ∀ x ∈ A, ∀ y, G.Adj x y → y ∈ B)
    (hd : ∀ x, 16 ≤ G.degree x) :
    16 * (A.card:ℝ) ≤ 2 * ((edgesOn G B).card:ℝ) := by
  have h (x : V) (hx : x ∈ A) : 16 ≤ localDeg G B x := by
    apply (hd x).trans
    rw [← G.card_incidenceFinset_eq_degree,G.incidenceFinset_eq_filter]
    apply card_le_card
    intro i hi
    obtain ⟨he,hx'⟩ := mem_filter.mp hi
    refine mem_filter.mpr ⟨mem_filter.mpr ⟨he,?_⟩,hx'⟩
    have he' : G.Adj (firstEnd i) (lastEnd i) := by
      rw [← G.mem_edgeSet,ends_eq]; exact mem_edgeFinset.mp he
    have hm : x ∈ s(firstEnd i,lastEnd i) := by rw [ends_eq]; exact hx'
    rcases Sym2.mem_iff.mp hm with rfl | rfl
    · exact ⟨ha hx,hn _ hx _ he'⟩
    · exact ⟨hn _ hx _ he'.symm,ha hx⟩
  have he := volume_eq G B (fun _ => 1)
  simp only [vol,one_pow,sum_const,nsmul_eq_mul,one_add_one_eq_two,mul_one] at he
  calc
    _ = ∑ _i ∈ A, (16:ℝ) := by rw [sum_const,nsmul_eq_mul,mul_comm]
    _ ≤ ∑ i ∈ A, (localDeg G B i:ℝ) := sum_le_sum fun i hi => by exact_mod_cast h i hi
    _ ≤ ∑ i ∈ B, (localDeg G B i:ℝ) :=
      sum_le_sum_of_subset_of_nonneg ha fun _ _ _ => by positivity
    _ = _ := by rw [← he,mul_comm]

theorem many {H : SimpleGraph V} {a b : V} {q : H.Walk a b} (hle : G ≤ H) (hp : Longest q) (hd : ∀ x, 16 ≤ G.degree x)
    (right : V → Prop) [DecidablePred right] (hb : ∀ x y, G.Adj x y → (right x ↔ ¬right y))
    (hg : Split.NoShort G g) (hk : 2*k+2 ≤ g) :
    2^k ≤ 3 * (ends q).card := by
  have ho : OrientedBalls G k 1 := by
    apply ball_orientation G right (fun _ y => y) k 1 hb le_rfl
    · intro x _ c
      have hs : ((G.neighborFinset x).filter (fun y => y = c)) ⊆ {c} :=
        fun _ hi => mem_singleton.mpr (mem_filter.mp hi).2
      exact_mod_cast (card_le_card hs).trans_eq (card_singleton _)
    · apply short_block
      intro x _ q hq hl
      exact ((hg _ q hq).not_ge (hl.trans hk)).elim
  have hi := local_lower (ends q) (zone q) (fun _ he => end_zone he)
    (G:=G) (fun _ he _ ha => neighbors hp he (hle ha)) hd
  have hu := zone_bound hp.1
  apply le_trans _ hu
  by_contra! h
  have hs := small_sets G (by norm_num : (0:ℝ) < 1) (oriented_sparse G k 1 ho) (zone q) h
  have h₁ : (0:ℝ) < (ends q).card := by
    exact_mod_cast card_pos.mpr (show (ends q).Nonempty from ⟨b,mem_ends.mpr ⟨q,.start hp.1⟩⟩)
  have h₂ : ((zone q).card:ℝ) ≤ 3 * ((ends q).card:ℝ) := by exact_mod_cast hu
  linarith

variable {F : Finset (Sym2 V)} {x y : Sym2 V → V} {C d : ℝ} {right : V → Prop}
    [DecidablePred right]

theorem ready_many (hr : Ready G x y (side right) F C d (tau d) g)
    (hd : (2:ℝ)^3000 ≤ d) (hb : ∀ i j, G.Adj i j → (right i ↔ ¬right j))
    (hk : 2*k+2 ≤ g) {H : SimpleGraph V} (hs : Split.sub F ≤ H) {a b : V} {q : H.Walk a b} (hq : Longest q) :
    2^k ≤ 3 * (ends q).card := by
  classical
  have h16 : (2:ℝ)*(↑(16:ℕ):ℝ) ≤ d := (show (2:ℝ)*(↑(16:ℕ):ℝ) ≤ 2^5 by norm_num).trans
    ((pow_le_pow_right₀ (by norm_num : (1:ℝ) ≤ 2) (by decide : 5 ≤ 3000)).trans hd)
  obtain ⟨U,hu,hu'⟩ := regular_factor hr hd 16 h16
  have hle : Split.sub U ≤ Split.sub F := by
    intro i j h
    exact ⟨hu h.1,h.2⟩
  apply many hs hq _ right (fun i j hij => hb i j (Split.sub_le hr.1 hij)) hr.2.2.2.2.2 hk
  intro i
  have hi : (Split.sub U).degree i = 16 := hu' i
  exact hi.ge.trans (degree_le_of_le hle)

#print axioms local_lower
#print axioms many
#print axioms ready_many
end Erdos585.Posa
