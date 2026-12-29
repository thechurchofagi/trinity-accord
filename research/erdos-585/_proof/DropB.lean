/- Apache-2.0. Simultaneous cut bounds after any eligible deletion.
   This uses no regularity assumptions on the induced graph of survivors. -/
import DropBCut
namespace Erdos585.Weave
open Common Energy Bands Switching Link Wiring Finset SimpleGraph
noncomputable section
variable {V : Type} [Fintype V] [DecidableEq V] {H : SimpleGraph V}
    [DecidableRel H.Adj] {B : Finset V} {d C T η δ : ℝ} {g : ℕ}
    {x y : Sym2 V → V} {p : V → Prop} [DecidablePred p]

theorem dropB_sharp (a : HamInput H d C T g) (hd : 2^400 ≤ d)
    (hd' : (144:ℝ)^1000000 ≤ d) (hη : 0 < η) (he : η ≤ δ)
    (ht : d ≤ T) (hb : 16*max 1 C/η ≤ T) (hl : Level B p)
    (hm : ∀ i, Link.load (W H i) B ≤ η/2 + δ ∧
      Link.load ((W H ^ (100*pairRadius d T)) i) B ≤ 2/T^10)
    (hexy : ∀ i ∈ H.edgeFinset, s(x i,y i) = i) (U S : Finset V) :
    d*|∑ v ∈ S ∩ B, side p v| ≤ 56*δ*cut H.edgeFinset x y S +
      2*cut (H.edgeFinset \ kept H.edgeFinset x y (U ∪ B)) x y S := by
  obtain ⟨z,hz⟩ := neighbour_center a hd hd' hη he ht hb hm (bit S)
  rw [drop_mass_cut hexy S] at hz
  refine (drop_neighbour (le_trans (by positivity) hd) (fun v =>
    (ham_degrees a hd v).1) hl hexy U S z).trans ?_
  exact add_le_add_left ((mul_le_mul_of_nonneg_left hz (by norm_num : (0:ℝ) ≤ 8)).trans_eq
    (by ring)) _

theorem dropB_bound (a : HamInput H d C T g) (hd : 2^400 ≤ d)
    (hd' : (144:ℝ)^1000000 ≤ d) (hη : 0 < η) (he : η ≤ δ) (hδ : δ ≤ 1/100000)
    (ht : d ≤ T) (hb : 16*max 1 C/η ≤ T) (hl : Level B p)
    (hm : ∀ i, Link.load (W H i) B ≤ η/2 + δ ∧
      Link.load ((W H ^ (100*pairRadius d T)) i) B ≤ 2/T^10)
    (hexy : ∀ i ∈ H.edgeFinset, s(x i,y i) = i) (U S : Finset V) :
    d*|∑ v ∈ S ∩ B, side p v| ≤ 1/1000 * cut H.edgeFinset x y S +
      3*cut (H.edgeFinset \ kept H.edgeFinset x y (U ∪ B)) x y S := by
  refine (dropB_sharp a hd hd' hη he ht hb hl hm hexy U S).trans ?_
  apply add_le_add
  · exact mul_le_mul_of_nonneg_right (by linarith only [hδ])
      (sum_nonneg fun _ _ => abs_nonneg _)
  · exact mul_le_mul_of_nonneg_right (by norm_num)
      (sum_nonneg fun _ _ => abs_nonneg _)

#print axioms dropB_sharp
#print axioms dropB_bound
end
end Erdos585.Weave
