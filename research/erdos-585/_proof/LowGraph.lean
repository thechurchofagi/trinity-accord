/- Apache-2.0. From a short-cycle block condition to a uniform bound on
   each low gradient. The projection is chosen before the test function. -/
import UnitAdj
import EigenMap
import LowFrame
import ShortBlock
import BallOrientation

namespace Erdos585.Bands
open Energy Finset SimpleGraph Matrix
noncomputable section
variable {V I B : Type*} [Fintype V] [DecidableEq V] [Fintype I] [DecidableEq B]
    {G : SimpleGraph V} [DecidableRel G.Adj]
    {x y : I → V} {right : V → Prop} [DecidablePred right] {b : V → V → B}
    {k : ℕ} {r d D C : ℝ}

/-- Edge enumeration, degree range, bipartition and the local repetition
    requirement at every right-hand vertex of each short cycle. -/
structure Host (G : SimpleGraph V) [DecidableRel G.Adj] (x y : I → V)
    (right : V → Prop) (b : V → V → B) (k : ℕ) (r d D C : ℝ) : Prop where
  edges : ∀ v u, G.Adj v u ↔ ∃ i, s(x i,y i)=s(v,u)
  inj : Function.Injective (fun i => s(x i,y i))
  sides : ∀ i, ¬right (x i) ∧ right (y i)
  rmin : 1 ≤ r
  dpos : 0 < d
  Dpos : 0 ≤ D
  lower : ∀ v, d ≤ (G.degree v:ℝ)
  upper : ∀ v, (G.degree v:ℝ) ≤ D
  size : ∀ v, right v → ∀ c,
      (↑((G.neighborFinset v).filter (fun u => b v u = c)).card:ℝ) ≤ r
  cycle : ∀ v, right v → ∀ p : G.Walk v v, p.IsCycle → p.length ≤ 2*k+2 →
      ∀ a z, s(v,a) ∈ p.edges → s(v,z) ∈ p.edges → b v a = b v z
  cpos : 0 ≤ C
  gap : Poincare univ x y C

namespace Host
variable (H : Host G x y right b k r d D C)
include H

omit [DecidablePred right] [DecidableEq V] in
lemma loopless (i : I) : x i ≠ y i := by
  exact ((H.edges (x i) (y i)).mpr ⟨i,rfl⟩).ne

omit [DecidablePred right] [DecidableEq V] in
lemma positive (v : V) : 0 < G.degree v := by
  exact_mod_cast H.dpos.trans_le (H.lower v)

theorem orient : OrientedBalls G k r := by
  refine ball_orientation G right b k r ?_ H.rmin H.size
    (short_block G right b k H.cycle)
  intro v u h
  obtain ⟨i,hi⟩ := (H.edges _ _).mp h
  have hv := H.sides i
  rcases Sym2.eq_iff.mp hi with ⟨rfl,rfl⟩|⟨rfl,rfl⟩ <;> simp [hv.1,hv.2]

omit [DecidablePred right] in
lemma norm (f : V → ℝ) :
    vol univ x y f = scale G f ⬝ᵥ scale G f ∧
    en univ x y f = quad (normAdj G) (scale G f) :=
  graph_norm G x y H.edges H.inj H.loopless H.positive f

omit [DecidablePred right] in
theorem volume (f : V → ℝ) :
    d * mass univ f ≤ vol univ x y f ∧ vol univ x y f ≤ D * mass univ f := by
  rw [(H.norm f).1,dotProduct,mass,Finset.mul_sum,Finset.mul_sum]
  simp only [scale,← sq,mul_pow,Real.sq_sqrt (Nat.cast_nonneg _)]
  exact ⟨sum_le_sum fun v _ => mul_le_mul_of_nonneg_right (H.lower v) (sq_nonneg _),
    sum_le_sum fun v _ => mul_le_mul_of_nonneg_right (H.upper v) (sq_nonneg _)⟩

end Host

def loss (k : ℕ) (r d D C : ℝ) : ℝ :=
  4 * ((4*r*D*(1/d)^2)^k * (4:ℝ)^k * C / d)

structure Low (x y : I → V) (ρ : ℝ) (L : (V → ℝ) → (V → ℝ)) : Prop where
  lin : ∀ f g (a:ℝ), L (f - a • g) = L f - a • L g
  idem : ∀ f, L (L f) = L f
  split : ∀ f, en univ x y f = en univ x y (L f) + en univ x y (f - L f)
  high : ∀ f, vol univ x y (f - L f) ≤ 2 * en univ x y (f - L f)
  edge : ∀ f i, (grad x y (L f) i)^2 ≤ ρ * en univ x y (L f)

omit [DecidableEq V] in
private lemma scale_sub (G : SimpleGraph V) [DecidableRel G.Adj] (f g : V→ℝ) :
    scale G (f-g) = scale G f - scale G g := by
  funext v; simp [scale,mul_sub]

variable (H : Host G x y right b k r d D C)
include H

omit [DecidablePred right] [DecidableEq V] in
lemma Host.nonneg : 0 ≤ loss k r d D C := by
  have hr : 0 < r := zero_lt_one.trans_le H.rmin
  have hd := H.dpos
  have hD := H.Dpos
  have hC := H.cpos
  unfold loss
  positivity

private lemma Host.point (g w : V → ℝ)
    (he : (normAdj G ^ k) *ᵥ w = scale G g)
    (hw : w ⬝ᵥ w ≤ (4:ℝ)^k * (C * en univ x y g)) (v : V) :
    (g v)^2 ≤ (4*r*D*(1/d)^2)^k * (4:ℝ)^k * C / d * en univ x y g := by
  have hd := H.dpos
  have hD := H.Dpos
  have hr := zero_lt_one.trans_le H.rmin
  obtain ⟨hs,hz,hm⟩ := norm_adj_bounded G d hd H.lower
  have ha := walk_decay G (normAdj G) k r D (1/d) hr.le hD (by positivity) H.orient
    H.upper hs hz hm w v
  rw [he,scale] at ha
  simp only [mul_pow,Real.sq_sqrt (Nat.cast_nonneg _)] at ha
  rw [div_mul_eq_mul_div,le_div_iff₀ hd,mul_comm (g v ^ 2)]
  exact (mul_le_mul_of_nonneg_right (H.lower v) (sq_nonneg _)).trans
    (ha.trans ((mul_le_mul_of_nonneg_left hw (by positivity)).trans_eq (by ring)))

/-- Uniform under the original graph hypotheses. The cut-off 1/2 includes
    the constant mode. Negative eigenvalues can all be assigned to the high part. -/
theorem Host.low : ∃ L, Low x y (loss k r d D C) L := by
  have hs := (norm_adj_bounded G d H.dpos H.lower).1
  obtain ⟨P,hid,hfix,hdec,hinv⟩ := eigen_split_map _ hs k
  let L (f : V → ℝ) (v : V) :=
    (P *ᵥ scale G f) v / Real.sqrt (G.degree v:ℝ)
  have hsqrt (v : V) : 0 < Real.sqrt (G.degree v:ℝ) :=
    Real.sqrt_pos.mpr (by exact_mod_cast H.positive v)
  have hscale (f : V → ℝ) : scale G (L f) = P *ᵥ scale G f := by
    funext v
    exact mul_div_cancel₀ _ (hsqrt v).ne'
  refine ⟨L,?_,?_,?_,?_,?_⟩
  · intro f g a
    have hm : scale G (a • g) = a • scale G g := by
      funext v
      simp only [scale,Pi.smul_apply,smul_eq_mul]
      ring
    funext v
    simp only [L,scale_sub,hm,mulVec_sub,Matrix.mulVec_smul,
      Pi.sub_apply,Pi.smul_apply,smul_eq_mul]
    ring
  · intro f
    funext v
    change (P *ᵥ scale G (L f)) v / _ = _
    rw [hscale,hid]
  · intro f
    rw [(H.norm f).2,(H.norm (L f)).2,(H.norm (f - L f)).2,scale_sub,hscale]
    exact (hdec _).1
  · intro f
    rw [(H.norm (f - L f)).1,(H.norm (f - L f)).2,scale_sub,hscale]
    exact (hdec _).2
  · intro f i
    obtain ⟨a,ha⟩ := H.gap (L f)
    let g := L f - (fun _ => a)
    have hpg : P *ᵥ scale G g = scale G g := by
      unfold g
      rw [scale_sub,hscale,
        mulVec_sub,hid,hfix _ (norm_constant G H.positive a)]
    obtain ⟨w,hw,hn⟩ := hinv _ hpg
    have he : en univ x y g = en univ x y (L f) := by
      apply sum_congr rfl
      intro e _
      simp only [g,Pi.sub_apply]
      ring
    have hvol : scale G g ⬝ᵥ scale G g ≤ C * en univ x y g := by
      rw [← (H.norm g).1,he]; exact ha
    have hb := H.point g w hw (hn.trans (mul_le_mul_of_nonneg_left hvol (by positivity)))
    have hi : grad x y (L f) i = g (x i) - g (y i) := by
      simp only [grad,g,Pi.sub_apply]
      ring
    rw [hi,← he]
    unfold loss
    linarith only [hb (x i),hb (y i),sq_nonneg (g (x i)+g (y i))]

/-- The edge-space projection fixes all low gradients. Its ambient
dimension is the edge count, so no choice of a basis is required. -/
theorem Host.low_projector [DecidableEq I] :
    ∃ L P, Low x y (loss k r d D C) L ∧
      (P : Matrix I I ℝ)ᵀ = P ∧ (∀ i, ∃ f, P i = grad x y (L f)) ∧
      (∀ f, P *ᵥ grad x y (L f) = grad x y (L f)) ∧
      (∀ i, ∑ t, (P i t)^2 ≤ loss k r d D C) ∧
      (∀ v : I → ℝ, ∑ i, ((P *ᵥ v) i)^2 ≤ v ⬝ᵥ v) := by
  obtain ⟨L,h⟩ := H.low
  let T := fun f => grad x y (L f)
  have ht (f g : V → ℝ) (a : ℝ) : T (f-a • g) = T f - a • T g := by
    funext i
    simp only [T,grad,h.lin,Pi.sub_apply,Pi.smul_apply,smul_eq_mul]
    ring
  have he (f : V → ℝ) : en univ x y (L f) = T f ⬝ᵥ T f := by
    simp only [en,T,grad,dotProduct,sq]
  obtain ⟨P,hp⟩ := low_frame T ht _ H.nonneg (fun f i => by rw [← he]; exact h.edge f i)
  exact ⟨L,P,h,hp⟩

#print axioms Host.orient
#print axioms Host.low
#print axioms Host.low_projector
end
end Erdos585.Bands
