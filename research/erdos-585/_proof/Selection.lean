/- Apache-2.0. Choose a sample once, round it once, and split on one common type. -/
import FinishCommon

namespace Erdos585.Common
open Energy Bands Finset SimpleGraph
noncomputable section
universe u w
variable {V : Type u} {B : Type w} [Fintype V] [DecidableEq V] [DecidableEq B]
    {G : SimpleGraph V} [DecidableRel G.Adj]
    {x y : Sym2 V → V} {right : V → Prop} [DecidablePred right] {b : V → V → B}
    {m g₀ : ℕ} {D c C γ : ℝ} {F R : Finset (Sym2 V)}


def Rounds (G : SimpleGraph V) [DecidableRel G.Adj] (right : V → Prop) [DecidablePred right]
    (b : V → V → B) (d c T : ℝ) (a g₀ : ℕ) : Prop :=
  ∃ x y F, Near G x y right b F (2^a) (d*2^a) ((32*c)*T^2) ∧
    (∀ i∈G.edgeFinset, s(x i,y i)=i) ∧
    (∀ f, (1/32:ℝ)*en G.edgeFinset x y f ≤ en F x y f) ∧
    (∃ Z, LocalChoice F x y right Z (d*2^a)) ∧
    ∀ Z, LocalChoice F x y right Z (d*2^a) →
      (Tests F x y right Z (d*2^a) ((32*c)*T^2) ∨
       Prepared G right b x y F Z (2^a) (d*2^a) ((32*c)*T^2)) →
      Finish G right x y F Z d (stretch a (2*(32*c))*T^2) a g₀

def Stage (G : SimpleGraph V) [DecidableRel G.Adj] (right : V → Prop) [DecidablePred right]
    (b : V → V → B) (d c T : ℝ) (a g₀ : ℕ) :=
  let D := d * 2^a * 16
  (∃ S : Finset V, S.Nonempty ∧ Rows G S D) ∧
  ∀ S : Finset V, S.Nonempty → Rows G S D →
    let J := G.induce (↑S : Set V)
    let p := fun v : ↥S => right v.val
    let j := fun v u : ↥S => b v.val u.val
    Context J p j (2^a) g₀ T ∧ Sample J D ∧
      (Gap J p (c*T^2) → Rounds J p j d c T a g₀)

lemma degree_min {d : ℝ} (hd : (2:ℝ)^3000 ≤ d) (a : ℕ) :
    (2:ℝ)^3000 ≤ d*2^a ∧ (2:ℝ)^2000 ≤ d*2^a*16 := by
  have hd' : 0 ≤ d := le_trans (by positivity) hd
  have h₁ := hd.trans (le_mul_of_one_le_right hd'
    (one_le_pow₀ (by norm_num) : 1 ≤ (2:ℝ)^a))
  exact ⟨h₁, (pow_le_pow_right₀ (by norm_num : (1:ℝ) ≤ 2) (by decide : 2000 ≤ 3000)).trans
    (h₁.trans (le_mul_of_one_le_right (by positivity) (by norm_num)))⟩

theorem common_stage :
    ∃ M : ℝ, 2^3000 ≤ M ∧ ∀ d : ℝ, M ≤ d → ∀ a : ℕ, ∀ c : ℝ, 0 ≤ c →
    ∃ A T₀ : ℝ, 0 < A ∧ 1 ≤ T₀ ∧
    ∀ T : ℝ, T₀ ≤ T → ∀ g₀ : ℕ, A * Real.log T ≤ (g₀:ℝ) →
    ∀ {V : Type u} {B : Type w} [Fintype V] [DecidableEq V] [Nonempty V] [DecidableEq B]
    (G : SimpleGraph V) [DecidableRel G.Adj] (right : V → Prop) [DecidablePred right]
    (b : V → V → B), Context G right b (2^a) g₀ T →
    (∀ v, (d*2^a*16)/3 ≤ (G.degree v:ℝ) ∧ (G.degree v:ℝ) ≤ d*2^a*16) →
    Stage G right b d c T a g₀ := by
  obtain ⟨M,_,hm⟩ := sample_to_near.{u,w}
  obtain ⟨N,hN,hn⟩ := split_after_deletion.{u,w}
  refine ⟨max M N,hN.trans (le_max_right _ _),?_⟩
  intro d hd a c hc
  obtain ⟨h₁,h₂⟩ := max_le_iff.mp hd
  have hmin := (degree_min (hN.trans h₂) a).2
  have hd' : 0 ≤ d := le_trans (by positivity) (hN.trans h₂)
  have hM : M*(↑(2^a:ℕ):ℝ) ≤ d*2^a*16 := by
    push_cast
    exact (mul_le_mul_of_nonneg_right h₁ (by positivity)).trans
      (le_mul_of_one_le_right (by positivity) (by norm_num))
  obtain ⟨A,S,hA,hS,ha⟩ := hm _ _ (one_le_pow₀ (by norm_num)) hM c hc
  obtain ⟨E,L,_,_,he⟩ := hn d h₂ a (32*c) (by positivity)
  refine ⟨max A E,max S L,hA.trans_le (le_max_left _ _),hS.trans (le_max_left _ _),?_⟩
  intro T ht g₀ hg V B _ _ _ _ G _ right _ b H hdeg
  obtain ⟨hs,hl⟩ := max_le_iff.mp ht
  have hlog := Real.log_nonneg (hS.trans hs)
  have hA' := (mul_le_mul_of_nonneg_right (le_max_left A E) hlog).trans hg
  have hE' := (mul_le_mul_of_nonneg_right (le_max_right A E) hlog).trans hg
  refine ⟨row_round G hmin hdeg (row_sign G hmin hdeg), ?_⟩
  intro W hw hrow J p j
  let _ : Nonempty ↥W := hw.to_subtype
  have hk := H.restrict W
  have hw' := sample_rows G W hmin hdeg hrow
  refine ⟨hk,hw',?_⟩
  intro hp
  obtain ⟨x,y,F,hF,hxy,hq⟩ := ha T hs g₀ hA' J p j hk hw' hp
  rw [show d*2^a*16/16 = d*2^a by ring] at hF
  exact ⟨x,y,F,hF,hxy,hq,he T hl g₀ hE' J x y p j F hk hF⟩

theorem selection :
    ∃ M : ℝ, 2^3000 ≤ M ∧ ∀ d : ℝ, M ≤ d → ∀ a : ℕ, ∀ c : ℝ, 0 ≤ c →
    ∃ A T₀ : ℝ, 0 < A ∧ 1 ≤ T₀ ∧
    ∀ T : ℝ, T₀ ≤ T → ∀ g₀ : ℕ, A * Real.log T ≤ (g₀:ℝ) →
    ∀ {V : Type u} {B : Type w} [Fintype V] [DecidableEq V] [Nonempty V] [DecidableEq B]
    (G : SimpleGraph V) [DecidableRel G.Adj] (right : V → Prop) [DecidablePred right]
    (b : V → V → B), Context G right b (2^a) g₀ T →
    ∀ n : ℕ, (n:ℝ) = d*2^a*16 → G.IsRegularOfDegree n →
    ∃ A : Finset V, A.Nonempty ∧
      let J := G.induce (↑A : Set V)
      let p := fun v : ↥A => right v.val
      let j := fun v u : ↥A => b v.val u.val
      Context J p j (2^a) g₀ T ∧
      (∀ v, (n:ℝ)/3 ≤ (J.degree v:ℝ) ∧ (J.degree v:ℝ) ≤ n) ∧
      Gap J p (5000*T^2) ∧ Stage J p j d c T a g₀ := by
  obtain ⟨M,hM,hm⟩ := common_stage.{u,w}
  refine ⟨M,hM,?_⟩
  intro d hd a c hc
  obtain ⟨A,S,hA,hS,ha⟩ := hm d hd a c hc
  refine ⟨A,S,hA,hS,?_⟩
  intro T ht g₀ hg V B _ _ _ _ G _ right _ b H n hn hreg
  have hmin := (degree_min (hM.trans hd) a).2
  rw [← hn] at hmin
  obtain ⟨W,hw,hk,hdeg,hgap,_⟩ := core_rows H (hS.trans ht) hmin hreg
  let _ : Nonempty ↥W := hw.to_subtype
  refine ⟨W,hw,hk,hdeg,hgap,ha T ht g₀ hg _ _ _ hk ?_⟩
  rw [← hn]
  exact hdeg

#print axioms common_stage
#print axioms selection
end
end Erdos585.Common
