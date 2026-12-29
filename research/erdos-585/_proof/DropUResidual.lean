/- Apache-2.0. The protected set and every permitted later deletion
   contribute to a single cut of the same ambient graph. -/
import DropU
import DropB
import PickCut

namespace Erdos585.Weave
open Common Energy Bands Switching Link Wiring Separate Finset SimpleGraph
noncomputable section
variable {V : Type} [Fintype V] [DecidableEq V] {H : SimpleGraph V}
    [DecidableRel H.Adj] {U : Finset V} {d q η δ T C : ℝ} {g : ℕ}
    {x y : Sym2 V → V} {p : V → Prop} [DecidablePred p] {F : (V → ℝ) → V → ℝ}

theorem residual_all (a : HamInput H d C T g) (hd : 2^400 ≤ d)
    (hd' : (144:ℝ)^1000000 ≤ d) (hη : 0 < η) (het : η ≤ δ) (hδ : δ ≤ 1/10^9)
    (ht : d ≤ T) (hT : 16*max 1 C/η ≤ T)
    (hb : ∀ i j, H.Adj i j → (p i ↔ ¬p j))
    (he : ∀ i ∈ H.edgeFinset, s(x i,y i) = i)
    (hp : ∀ i ∈ H.edgeFinset, ¬p (x i) ∧ p (y i))
    (hF : InvertibleBand H F) (hq : 0 < q) (hqt : q ≤ η/8)
    (hu : ∀ v, Link.load (W H v) U ≤ 4*q)
    (hz : ∀ f, zoneMass H U (F f) ≤ η/2 * massEn H (F f))
    (hi : ∀ f, en (inside H.edgeFinset x y U) x y (F f) ≤ (q/100000) * massEn H (F f))
    (hc : CutOK (H.induce (↑U : Set V)) (q*d))
    (B : Finset V) (hB : Leftover H d C T η δ p U B) :
    CutOK (H.induce (↑(univ \ (U ∪ B)) : Set V)) d := by
  have hd₀ : 0 < d := lt_of_lt_of_le (by positivity) hd
  have hpos (i) : 0 < H.degree i :=
    Nat.cast_pos.mp (lt_of_lt_of_le (by positivity) (ham_degrees a hd i).1)
  exact residual_cut a hd (hη.trans_le het) hδ hb he hp hB.1.1 hB.2.1
    (dropU_bound hpos hb he hp hF hη (het.trans hδ) hq hqt hu hz hi hc B)
    (dropB_bound a hd hd' hη het (hδ.trans (by norm_num)) ht hT hB.1.2.1 hB.1.2.2.1 he U)

#print axioms residual_all
end
end Erdos585.Weave
