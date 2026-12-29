/- Apache-2.0. One deletion, followed by all rounds on the same type. -/
import SmoothChoice
import LocalDemand
import RegularSplit

namespace Erdos585.Common
open Energy Bands Finset SimpleGraph
noncomputable section
universe u w
variable {V : Type u} {B : Type w} [Fintype V] [DecidableEq V] [DecidableEq B]
    {G : SimpleGraph V} [DecidableRel G.Adj]
    {x y : Sym2 V → V} {right : V → Prop} [DecidablePred right] {b : V → V → B}
    {m g₀ : ℕ} {D c C γ : ℝ} {F R : Finset (Sym2 V)}


def LocalChoice (F : Finset (Sym2 V)) (x y : Sym2 V → V) (right : V → Prop)
    [DecidablePred right] (Z : Finset V) (D : ℝ) :=
  (univ \ Z : Finset V).Nonempty ∧ DemandData F x y right Z D (sparse D)

def Finish (G : SimpleGraph V) [DecidableRel G.Adj] (right : V → Prop) [DecidablePred right]
    (x y : Sym2 V → V) (F : Finset (Sym2 V)) (Z : Finset V) (d C : ℝ) (a g₀ : ℕ) :=
  let A := univ \ Z
  let J := G.induce (↑A : Set V)
  ∃ x' y' : Sym2 ↥A → ↥A, ∃ U : Finset (Sym2 ↥A), ∃ L,
    U.image (Sym2.map Subtype.val) = inside F x y A ∧
    Parts U (2^a) (fun R =>
      Ready J x' y' (side (fun v => right v.val)) R C d (tau d) g₀ ∧
      ∃ w : Sym2 ↥A → ℝ, (∀ i ∈ R, |w i - 1| ≤ tau d) ∧
        ∀ v, (∑ i ∈ R.filter (fun i => x' i = v ∨ y' i = v), w i) = d) L

def Prepared (G : SimpleGraph V) [DecidableRel G.Adj] (right : V → Prop) [DecidablePred right]
    (b : V → V → B) (x y : Sym2 V → V) (F : Finset (Sym2 V)) (Z : Finset V)
    (m : ℕ) (D C : ℝ) :=
  let A := univ \ Z
  let J := G.induce (↑A : Set V)
  ∃ x' y' : Sym2 ↥A → ↥A, ∃ U : Finset (Sym2 ↥A),
    State J x' y' (fun v => right v.val) (fun v u => b v.val u.val) U m D (2*C) ∧
      U.image (Sym2.map Subtype.val) = inside F x y A

theorem split_after_deletion :
    ∃ M : ℝ, 2^3000 ≤ M ∧ ∀ d : ℝ, M ≤ d → ∀ a : ℕ, ∀ c : ℝ, 0 ≤ c →
    ∃ A T₀ : ℝ, 0 < A ∧ 1 ≤ T₀ ∧
    ∀ T : ℝ, T₀ ≤ T → ∀ g₀ : ℕ, A * Real.log T ≤ (g₀:ℝ) →
    ∀ {V : Type u} {B : Type w} [Fintype V] [DecidableEq V] [Nonempty V] [DecidableEq B]
    (G : SimpleGraph V) [DecidableRel G.Adj] (x y : Sym2 V → V)
    (right : V → Prop) [DecidablePred right] (b : V → V → B) (F : Finset (Sym2 V)),
    Context G right b (2^a) g₀ T →
    Near G x y right b F (2^a) (d*2^a) (c*T^2) →
    (∃ Z, LocalChoice F x y right Z (d*2^a)) ∧
    ∀ Z, LocalChoice F x y right Z (d*2^a) →
      (Tests F x y right Z (d*2^a) (c*T^2) ∨
       Prepared G right b x y F Z (2^a) (d*2^a) (c*T^2)) →
      Finish G right x y F Z d (stretch a (2*c)*T^2) a g₀ := by
  obtain ⟨M,_,hm⟩ := split_all.{u,w}
  refine ⟨max (2^3000) M,le_max_left _ _,?_⟩
  intro d hd a c hc
  obtain ⟨hd₁,hd₂⟩ := max_le_iff.mp hd
  have hpos : 0 ≤ d := le_trans (by positivity) hd₁
  have hD := hd₁.trans (le_mul_of_one_le_right hpos
    (one_le_pow₀ (by norm_num) : 1 ≤ (2:ℝ)^a))
  obtain ⟨A,T₀,hA,hT₀,h⟩ := hm d hd₂ a (2*c) (by positivity)
  refine ⟨A,T₀,hA,hT₀,?_⟩
  intro T hT g₀ hg V B _ _ _ _ G _ x y right _ b F K H
  refine ⟨H.local_demand hD,?_⟩
  intro Z hZ he
  obtain ⟨xs,ys,U,hs,hi⟩ : Prepared G right b x y F Z (2^a) (d*2^a) (c*T^2) :=
    he.elim (H.pass hD (by positivity) hZ.2) id
  let _ : Nonempty ↥(univ \ Z) := hZ.1.to_subtype
  have J := K.restrict (univ \ Z)
  rw [← mul_assoc] at hs
  obtain ⟨L,hL⟩ := h T hT g₀ hg _ xs ys _ _ U J.size J.cycle hs
  exact ⟨xs,ys,U,L,hi,finalize hpos hL⟩

#print axioms split_after_deletion
end
end Erdos585.Common
