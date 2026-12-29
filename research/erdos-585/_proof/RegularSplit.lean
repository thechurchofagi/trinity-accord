/- Apache-2.0. Split a regular graph on the full vertex type. Each part
admits positive near-unit edge weights of constant weighted degree. -/
import Branch
import WeightFlow
import Present

namespace Erdos585.Common
open Energy Bands Finset SimpleGraph
universe u w

section
variable {V : Type u} {B : Type w} [Fintype V] [DecidableEq V] [DecidableEq B]
    {G : SimpleGraph V} [DecidableRel G.Adj]
    {x y : Sym2 V → V} {right : V → Prop} [DecidablePred right] {b : V → V → B}
    {n g₀ : ℕ} {d C γ : ℝ} {F : Finset (Sym2 V)} {L : Finset (Finset (Sym2 V))}

theorem finalize (hd : 0 ≤ d)
    (h : Parts F n (fun U => State G x y right b U 1 d C ∧
      Ready G x y (side right) U C d (tau d) g₀) L) :
    Parts F n (fun U => Ready G x y (side right) U C d (tau d) g₀ ∧
      ∃ w : Sym2 V → ℝ, (∀ i ∈ U, |w i - 1| ≤ tau d) ∧
        ∀ v, (∑ i ∈ U.filter (fun i => x i = v ∨ y i = v), w i) = d) L := by
  refine ⟨h.card,h.cover,h.sep,?_⟩
  intro U hu
  obtain ⟨hne,hs,hready⟩ := h.good U hu
  exact ⟨hne,hready,weight_flow hs.oriented hs.bal (Real.rpow_nonneg hd _)⟩

lemma regular_balance (hs : Sides F x y (side right))
    (hdeg : ∀ v, vol F x y (bit {v}) = d) (hg : 0 ≤ γ) :
    Balance F x y univ (side right) d γ := by
  intro A _
  have hh : flow F x y A = ∑ v ∈ A, flow F x y {v} := by
    unfold flow
    rw [sum_comm (s := A) (t := F)]
    apply sum_congr rfl
    intro i _
    simp [bit,sum_sub_distrib]
  have he (v : V) : flow F x y {v} = d * side right v := by
    rw [(side_flow hs v).1,hdeg,mul_comm]
  rw [hh,mul_sum]
  simp only [he,sub_self,abs_zero]
  exact mul_nonneg hg (sum_nonneg fun _ _ => abs_nonneg _)

end

theorem regular_split :
    ∃ M : ℝ, 2^400 ≤ M ∧ ∀ d : ℝ, M ≤ d → ∀ a : ℕ, ∀ c : ℝ, 0 ≤ c →
    ∃ A T₀ : ℝ, 0 < A ∧ 1 ≤ T₀ ∧
    ∀ T : ℝ, T₀ ≤ T → ∀ g₀ : ℕ, A * Real.log T ≤ (g₀:ℝ) →
    ∀ {V : Type u} {B : Type w} [Fintype V] [DecidableEq V] [Nonempty V] [DecidableEq B]
      (G : SimpleGraph V) [DecidableRel G.Adj]
      (right : V → Prop) [DecidablePred right] (b : V → V → B),
    (Fintype.card V:ℝ) ≤ Real.exp T →
    (∀ v u, G.Adj v u → (right v ↔ ¬right u)) →
    (∀ v, (G.degree v:ℝ) = d * 2^a) →
    (∀ v, right v → ∀ j, (↑((G.neighborFinset v).filter (fun u => b v u = j)).card:ℝ) ≤ 2^a) →
    Cycles G right b g₀ →
    (∀ f : V → ℝ, ∃ z : ℝ, (∑ v, (G.degree v:ℝ)*(f v-z)^2) ≤
      c*T^2 * ∑ i : Links G right, (f (Bands.leftEnd i)-f (Bands.rightEnd i))^2) →
    ∃ x y : Sym2 V → V, ∃ L, Parts G.edgeFinset (2^a)
      (fun U => Ready G x y (side right) U (stretch a c * T^2) d (tau d) g₀ ∧
        ∃ w : Sym2 V → ℝ, (∀ i ∈ U, |w i - 1| ≤ tau d) ∧
          ∀ v, (∑ i ∈ U.filter (fun i => x i = v ∨ y i = v), w i) = d) L := by
  obtain ⟨M,hM,hm⟩ := split_all.{u,w}
  refine ⟨M,hM,?_⟩
  intro d hd a c hc
  have hd' : 0 ≤ d := (show (0:ℝ) ≤ 2^400 by positivity).trans (hM.trans hd)
  obtain ⟨A,T₀,hA,hT₀,h⟩ := hm d hd a c hc
  refine ⟨A,T₀,hA,hT₀,?_⟩
  intro T hT g₀ hg V B _ _ _ _ G _ right _ b hv hs hdeg hb hcy hp
  obtain ⟨x,y,he,hside,hsize,hgap,hvol,_⟩ :=
    present_edges G right b hs (show (0:ℝ) ≤ 2^a by positivity) hb hp
  have hsign : Sides G.edgeFinset x y (side right) := by
    intro i hi
    simp [side,(hside i hi).1,(hside i hi).2]
  have H : State G x y right b G.edgeFinset (2^a) (d*2^a) (c*T^2) :=
    ⟨Subset.rfl,he,hside,fun j => by exact_mod_cast hsize j,hgap,
      regular_balance hsign (fun v => (hvol v).trans (hdeg v)) (Real.rpow_nonneg (by positivity) _)⟩
  obtain ⟨L,hL⟩ := h T hT g₀ hg G x y right b G.edgeFinset hv hcy H
  exact ⟨x,y,L,finalize hd' hL⟩

#print axioms finalize
#print axioms regular_balance
#print axioms regular_split
end Erdos585.Common
