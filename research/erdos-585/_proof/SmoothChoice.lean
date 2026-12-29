/- Apache-2.0. Eliminate the Poisson identity from the selection criterion.
   Only the size of the explicit residual and two low-form bounds remain. -/
import DemandData
import RestrictState
import SampleCore

namespace Erdos585.Common
open Energy Bands Finset SimpleGraph
noncomputable section
universe u w
variable {V : Type u} {B : Type w} [Fintype V] [DecidableEq V] [DecidableEq B]
    {G : SimpleGraph V} [DecidableRel G.Adj]
    {x y : Sym2 V → V} {right : V → Prop} [DecidablePred right] {b : V → V → B}
    {m g₀ : ℕ} {D c C γ : ℝ} {F R : Finset (Sym2 V)}

open Rademacher

def slack (D : ℝ) := D^(-(1:ℝ)/32)
def sparse (D : ℝ) := 32 * D^(-(1:ℝ)/24)

lemma slack_rate (hd : (2:ℝ)^3000 ≤ D) :
    0 ≤ sparse D ∧ sparse D ≤ slack D ∧ slack D ≤ 1/80 ∧
    2*(101*(4*slack D)+240*slack D) ≤ tau D := by
  have h1 : 1 ≤ D := (one_le_pow₀ (by norm_num : (1:ℝ)≤2)).trans hd
  have hp := zero_lt_one.trans_le h1
  have he : (2048:ℝ) ≤ D^((1:ℝ)/160) := by
    apply le_trans _ (Real.rpow_le_rpow (by positivity) hd
      (by norm_num : (0:ℝ) ≤ 1/160))
    rw [← Real.rpow_natCast_mul (by norm_num)]
    apply le_trans (show (2048:ℝ) = (2:ℝ)^((11:ℕ):ℝ) by norm_num).le
    exact Real.rpow_le_rpow_of_exponent_le (by norm_num) (by norm_num)
  have hl : 0 ≤ slack D := by unfold slack; positivity
  refine ⟨by unfold sparse; positivity,?_,?_,?_⟩
  · unfold sparse slack
    apply le_trans (mul_le_mul_of_nonneg_right (show 32 ≤ D^((1:ℝ)/160) by linarith only [he]) (by positivity : 0≤ D^(-(1:ℝ)/24)))
    rw [← Real.rpow_add hp]
    exact Real.rpow_le_rpow_of_exponent_le h1 (by norm_num)
  · have h : 80 ≤ D^((1:ℝ)/32) :=
      le_trans (by norm_num : (80:ℝ)≤2048)
        (he.trans (Real.rpow_le_rpow_of_exponent_le h1 (by norm_num)))
    rw [slack,neg_div,Real.rpow_neg hp.le,← one_div]
    exact one_div_le_one_div_of_le (by norm_num) h
  · have ht : D^((1:ℝ)/160) * slack D = tau D := by
      rw [slack,tau,← Real.rpow_add hp]; norm_num
    rw [← ht]; linarith only [mul_le_mul_of_nonneg_right he hl,hl]

section
variable {I : Type*} {E : Finset I} {u v : I → V} {Z : Finset V} {ρ : ℝ}

def step (E : Finset I) (u v : I → V) (z : V → ℝ) (i : V) :=
  neighborSum E u v z i / degAt E u v i

def residue (E : Finset I) (u v : I → V) (z a : V → ℝ) (i : V) :=
  z i - (a i - step E u v a i)

lemma residual_identity (h : ∀ i, 0 < degAt E u v i) (z a f : V → ℝ) :
    load E u v z f - load E u v (residue E u v z a) f =
      ∑ e ∈ E, grad u v f e * grad u v a e := by
  have ht : load E u v (step E u v a) f =
      ∑ i ∈ E, (a (v i) * f (u i) + a (u i) * f (v i)) := by
    rw [load,← degree_sum E u v (fun i => step E u v a i * f i)]
    have he (i : V) : degAt E u v i * (step E u v a i * f i) =
        neighborSum E u v a i * f i := by
      rw [step,← mul_assoc,mul_div_cancel₀ _ (h i).ne']
    simp_rw [he,neighborSum,sum_mul]
    rw [sum_comm]
    apply sum_congr rfl; intro i _
    simp [add_mul,ite_mul,sum_add_distrib]
  have hs : load E u v z f - load E u v (residue E u v z a) f =
      load E u v a f - load E u v (step E u v a) f := by
    unfold load residue
    rw [← sum_sub_distrib,← sum_sub_distrib]
    exact sum_congr rfl fun _ _ => by ring
  rw [hs,ht,load,← sum_sub_distrib]
  exact sum_congr rfl fun _ _ => by unfold grad; ring

variable [DecidableEq I]
def Tests (E : Finset I) (u v : I → V) (right : V → Prop) [DecidablePred right]
    (Z : Finset V) (D C : ℝ) : Prop :=
  (∀ f : V → ℝ, ∃ g : V → ℝ, vol E u v (f-g) ≤ 2 * en E u v f ∧
      en (E \ kept E u v Z) u v g ≤ slack D * en E u v f) ∧
  ∃ a : V → ℝ, (∀ i, |residue E u v (eraseSource E u v right Z D) a i| ≤
      4*slack D/(1+C)) ∧
    ∀ f : V → ℝ, ∃ g : V → ℝ,
      vol E u v (fun i => g i - f i) ≤ 2 * en E u v f ∧
      en E u v g ≤ en E u v f ∧ weighted E u v a g ≤ (4*slack D)^2 * en E u v g

theorem DemandData.pass (H : DemandData E u v right Z D (sparse D))
    (hd : (2:ℝ)^3000 ≤ D) (hc : 0 ≤ C) (hp : Poincare E u v C)
    (ht : Tests E u v right Z D C) :
    Poincare (kept E u v Z) u v (2*C) ∧
    Balance (kept E u v Z) u v (univ \ Z) (side right) D (tau D) := by
  obtain ⟨h₀,h₁,h₂,h₃⟩ := slack_rate hd
  have h4 := h₀.trans h₁
  have hs : DemandData E u v right Z D (slack D) :=
    ⟨H.sides,H.pos,h4,by linarith only [h₂],
      fun i => (H.degree i).trans (mul_le_mul_of_nonneg_right (div_le_div_of_nonneg_right h₁ (by norm_num)) H.pos.le),
      fun i => (H.neighbors i).trans (mul_le_mul_of_nonneg_right h₁ (H.positive i).le),
      H.parity⟩
  obtain ⟨hl,a,hr,ha⟩ := ht
  have e := H.control h₁ hl
  have hh := hs.demand _ a (by positivity : 0 ≤ 4*slack D/(1+C))
    (div_le_self (by positivity) (by linarith only [hc]))
    (by rw [div_mul_eq_mul_div,div_le_iff₀ (by positivity)]; linarith only [h4])
    hp hr (residual_identity H.positive _ a) ha
  refine ⟨e.poincare h₂ hc hp,?_⟩
  intro S hS
  exact (e.balance h₂ (by positivity) hh S hS).trans
    (mul_le_mul_of_nonneg_right h₃ (sum_nonneg fun _ _ => abs_nonneg _))
end

theorem Near.pass (H : Near G x y right b F m D C)
    (hd : (2:ℝ)^3000 ≤ D) (hc : 0 ≤ C) {Z : Finset V}
    (hz : DemandData F x y right Z D (sparse D)) (ht : Tests F x y right Z D C) :
    let A := univ \ Z
    let J := G.induce (↑A : Set V)
    ∃ x' y' : Sym2 ↥A → ↥A, ∃ U : Finset (Sym2 ↥A),
      State J x' y' (fun v => right v.val) (fun v u => b v.val u.val) U m D (2*C) ∧
      U.image (Sym2.map Subtype.val) = inside F x y A := by
  obtain ⟨hp,hb⟩ := hz.pass hd hc H.gap ht
  exact restrict_state G x y right b F H.sub H.ends H.sides H.size (univ \ Z) hp hb

#print axioms slack_rate
#print axioms residual_identity
#print axioms DemandData.pass
#print axioms Near.pass
end
end Erdos585.Common
