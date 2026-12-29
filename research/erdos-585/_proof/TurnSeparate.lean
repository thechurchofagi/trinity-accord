/- Apache-2.0. Simultaneous endpoint separation using the two
   quantitative local counts, with an arbitrary initial forest. -/
import TurnBill
import TurnStart
namespace Erdos585.Separate
open SimpleGraph Finset Switching Wiring Router
variable {V : Type} [Fintype V] [DecidableEq V] {H : SimpleGraph V}
    [DecidableRel H.Adj]
    {A D L W S : Finset V} {Y Y₀ : Ed V} {x v z : V} {b s t h : ℕ}
variable {R : V → Finset V} {q : ℝ} {τ : V → ℕ}
noncomputable section

variable {d T : ℝ} {u : ℕ} {X Z : Finset V}

set_option maxRecDepth 32000 in
theorem two_depths
    (hd : 2^400 ≤ d) (ht : 2 ≤ T) (hu : 0 < u) (hk : T^10000 ≤ d^u)
    (hn : (Fintype.card V:ℝ) ≤ Real.exp T)
    (hg : Split.NoShort H (4*(10000000*u)+4))
    (hmax : ∀ i, (H.degree i:ℝ) ≤ 2*d)
    (hmin : ∀ i ∈ W, d/2 ≤ (#(H.neighborFinset i ∩ W):ℝ))
    (hr : ∀ i, (#(R i):ℝ) ≤ (d^u)^2000)
    (hrefl : ∀ i, i ∈ R i) (hsym : ∀ i j, i ∈ R j ↔ j ∈ R i)
    (hdis : Disjoint X Z) (he : X ∪ Z = S)
    (hx : ∀ i, (#(X ∩ Energy.ball H i (2*100000*u)):ℝ) ≤ (d^u)^25000)
    (hz : ∀ i, (#(Z ∩ Energy.ball H i (2*10000000*u)):ℝ) ≤ (d^u)^2500000)
    (hf : Shape H W S Y₀) (hw : S ⊆ W) :
    Result H W R Y₀ := by
  subst S
  let b := ⌊d/5⌋₊
  let τ := depth X (100000*u) (10000000*u)
  have hd₀ : 0 < d := lt_of_lt_of_le (by positivity) hd
  obtain ⟨hb,hb',_,hs,hex,htot⟩ := turn_scale hd ht hu hk
  have hdeg (i) (hi : i ∈ W) : b+2 ≤ #(H.neighborFinset i ∩ W) := by
    exact_mod_cast hb'.trans (hmin i hi)
  have hlen (i) (_ : i ∈ X ∪ Z) : 10000*u ≤ τ i ∧ τ i ≤ 10000000*u := by
    unfold τ depth
    split <;> omega
  simp only [Nat.mul_assoc] at hx hz
  let q : ℝ := (d^u)^2000
  have hq : 0 < q := by unfold q; positivity
  have hm := both_classes hsym hr hq.le (turn_ball hd hmax u) hx (by positivity) hz
    (by positivity) hdis htot
  refine separate (s:=10000*u) (b:=⌊d/5⌋₊) (τ:=τ) (q:=q)
    (A:=X ∪ Z) (R:=R) hg hdeg hb ?_ ?_ ?_ ?_ hrefl hsym hlen hm hf hw
  · exact hq
  · exact hs
  · apply lt_of_le_of_lt hn
    apply Real.exp_lt_exp.mpr
    unfold q
    exact hex
  · exact hr

def restrict (W : Finset V) (R : V → Finset V) (i : V) : Finset V :=
  if i ∈ W then R i ∩ W else {i}

omit [Fintype V] in
theorem restrict_valid (hq : 1 ≤ q) (hr : ∀ i ∈ W, (#(R i ∩ W):ℝ) ≤ q)
    (hrefl : ∀ i ∈ W, i ∈ R i) (hsym : ∀ i ∈ W, ∀ j ∈ W, i ∈ R j ↔ j ∈ R i) :
    (∀ i, (#(restrict W R i):ℝ) ≤ q) ∧ (∀ i, i ∈ restrict W R i) ∧
    (∀ i j, i ∈ restrict W R j ↔ j ∈ restrict W R i) := by
  refine ⟨?_,?_,?_⟩
  · intro i
    by_cases hi : i ∈ W
    · simpa [restrict,hi] using hr i hi
    · simpa [restrict,hi] using hq
  · intro i
    by_cases hi : i ∈ W
    · simp [restrict,hi,hrefl i hi]
    · simp [restrict,hi]
  · intro i j
    by_cases hi : i ∈ W <;> by_cases hj : j ∈ W
    · simp [restrict,hi,hj,hsym i hi j hj]
    · have hn : i ≠ j := fun h => hj (h ▸ hi)
      simp [restrict,hi,hj,hn]
    · have hn : j ≠ i := fun h => hi (h ▸ hj)
      simp [restrict,hi,hj,hn]
    · simp [restrict,hi,hj,eq_comm]

theorem Result.restore (h : Result H W (restrict W R) Y₀) : Result H W R Y₀ := by
  obtain ⟨D,Y,hw,ha,hm,hy⟩ := h
  refine ⟨D,Y,hw,?_,hm,hy⟩
  intro i hi j hj hn hR
  exact ha i hi j hj hn (by simpa [restrict,hw hj,hw hi] using hR)

#print axioms two_depths
#print axioms restrict_valid
end
end Erdos585.Separate
