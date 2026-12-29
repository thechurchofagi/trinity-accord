/- Apache-2.0. Remove the entire protected sample at once. Its induced
   balance and two low-energy tests suffice for all ambient cuts. -/
import DropUMass
import PickCutBase

namespace Erdos585.Weave
open Common Energy Bands Switching Link Wiring Separate Finset SimpleGraph
noncomputable section
variable {V : Type} [Fintype V] [DecidableEq V] {H : SimpleGraph V}
    [DecidableRel H.Adj] {U : Finset V} {d q η : ℝ}
    {x y : Sym2 V → V} {p : V → Prop} [DecidablePred p] {F : (V → ℝ) → V → ℝ}

omit [Fintype V] [DecidableEq V] in
private lemma dropU_decomp {I : Type} (R : Finset I) (r t : I → V) (f g : V → ℝ) :
    en R r t f ≤ 2*en R r t g + 4*vol R r t (f-g) := by
  rw [en,en,vol,mul_sum,mul_sum,← sum_add_distrib]
  refine sum_le_sum fun i _ => ?_
  simp only [Pi.sub_apply]
  linarith only [sq_nonneg (f (r i)-f (t i)-2*(g (r i)-g (t i))),
    sq_nonneg (f (r i)-g (r i)+(f (t i)-g (t i)))]

private lemma dropU_scalar {e m u v : ℝ} (hq : 0 < q) (hqt : q ≤ η/8) (het : η ≤ 1/10^9)
    (he : 0 ≤ e) (hm : 0 ≤ m) (hl : u ≤ 2*(q/100000*e) + 4*v)
    (hv : v ≤ 4*q*(4*m + 4*(η/2*e) + 16*q*(2*e))) :
    (21/20)*u ≤ q*(1/1000*e + 100*m) := by
  have hqe := mul_le_mul_of_nonneg_left (mul_le_mul_of_nonneg_right hqt he) hq.le
  have hee := mul_le_mul_of_nonneg_left (mul_le_mul_of_nonneg_right het he) hq.le
  linarith only [hl,hv,hqe,hee,mul_nonneg hq.le hm,mul_nonneg hq.le he]

theorem dropU_energy (hpos : ∀ v, 0 < H.degree v)
    (hb : ∀ i j, H.Adj i j → (p i ↔ ¬p j))
    (he : ∀ i ∈ H.edgeFinset, s(x i,y i) = i)
    (hF : InvertibleBand H F) (hη : 0 < η) (het : η ≤ 1/10^9)
    (hq : 0 < q) (hqt : q ≤ η/8)
    (hu : ∀ v, Link.load (W H v) U ≤ 4*q)
    (hz : ∀ f, zoneMass H U (F f) ≤ η/2 * massEn H (F f))
    (hi : ∀ f, en (inside H.edgeFinset x y U) x y (F f) ≤ (q/100000) * massEn H (F f))
    (B S : Finset V) :
    (21/20)*cut (inside H.edgeFinset x y U) x y S ≤
      q*(1/1000*cut H.edgeFinset x y S +
        100*cut (H.edgeFinset \ kept H.edgeFinset x y (U ∪ B)) x y S) := by
  let R := inside H.edgeFinset x y U
  obtain ⟨j,hv,hh⟩ := hF.1.decompose p hb hpos (bit S)
  have heq (f : V → ℝ) : baseEn H p f = massEn H f := by
    rw [massEn,energy_twice H p hb,mul_div_cancel_left₀ _ (by norm_num : (2:ℝ) ≠ 0)]
    rfl
  rw [heq,drop_mass_cut he] at hv
  rw [heq,heq,drop_mass_cut he] at hh
  have hl := (hi j).trans (mul_le_mul_of_nonneg_left hh (by positivity))
  have hzone := (hz j).trans (mul_le_mul_of_nonneg_left hh (by positivity))
  have hu' := dropU_volume he hpos hq hu B (bit S) (F j)
  rw [cut_bit] at hu'
  rw [← cut_bit R]
  refine dropU_scalar (v:=vol R x y (bit S-F j)) hq hqt het
    (sum_nonneg fun _ _ => abs_nonneg _) (sum_nonneg fun _ _ => abs_nonneg _) ?_ ?_
  · exact (dropU_decomp R x y (bit S) (F j)).trans (add_le_add
      (mul_le_mul_of_nonneg_left hl (by norm_num)) le_rfl)
  · exact hu'.trans (mul_le_mul_of_nonneg_left
      (add_le_add (add_le_add le_rfl (mul_le_mul_of_nonneg_left hzone (by norm_num)))
        (mul_le_mul_of_nonneg_left hv (by positivity))) (by positivity))

theorem dropU_bound (hpos : ∀ v, 0 < H.degree v)
    (hb : ∀ i j, H.Adj i j → (p i ↔ ¬p j))
    (he : ∀ i ∈ H.edgeFinset, s(x i,y i) = i)
    (hp : ∀ i ∈ H.edgeFinset, ¬p (x i) ∧ p (y i))
    (hF : InvertibleBand H F) (hη : 0 < η) (het : η ≤ 1/10^9)
    (hq : 0 < q) (hqt : q ≤ η/8)
    (hu : ∀ v, Link.load (W H v) U ≤ 4*q)
    (hz : ∀ f, zoneMass H U (F f) ≤ η/2 * massEn H (F f))
    (hi : ∀ f, en (inside H.edgeFinset x y U) x y (F f) ≤ (q/100000) * massEn H (F f))
    (hc : CutOK (H.induce (↑U : Set V)) (q*d))
    (B S : Finset V) :
    d * |∑ v ∈ S ∩ U, side p v| ≤ 1/1000 * cut H.edgeFinset x y S +
      100 * cut (H.edgeFinset \ kept H.edgeFinset x y (U ∪ B)) x y S := by
  let R := inside H.edgeFinset x y U
  have hcut : cut R x y (S ∩ U) = cut R x y S := by
    apply sum_congr rfl
    intro i hi
    obtain ⟨hx,hy⟩ := (mem_filter.mp hi).2
    simp [bit,hx,hy]
  have hf : |flow R x y (S ∩ U)| ≤ cut R x y (S ∩ U) := abs_sum_le_sum_abs _ _
  have hh := (inside_cut_iff U he hp).mp hc (S ∩ U) inter_subset_right
  have hs : |q*d*∑ v ∈ S ∩ U, side p v| ≤ (21/20)*cut R x y S := by
    rw [← hcut]
    have hh' := abs_sub _ _ |>.trans (add_le_add hf hh)
    rw [sub_sub_cancel] at hh'
    exact hh'.trans_eq (by ring)
  rw [abs_mul,abs_mul,abs_of_pos hq] at hs
  apply (mul_le_mul_iff_right₀ hq).mp
  rw [← mul_assoc]
  refine le_trans (mul_le_mul_of_nonneg_right
    (mul_le_mul_of_nonneg_left (le_abs_self d) hq.le) (abs_nonneg _)) ?_
  exact hs.trans (dropU_energy hpos hb he hF hη het hq hqt hu hz hi B S)

#print axioms dropU_energy
#print axioms dropU_bound
end
end Erdos585.Weave
