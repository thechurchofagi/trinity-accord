/- Apache-2.0. The current graph and the original graph use the same cube word. -/
import PickMask
open Erdos585.Pick
namespace Erdos585.Extra
open Common Energy Bands Finset SimpleGraph Matrix
noncomputable section
variable {V R : Type} [Fintype R] [Fintype V] [DecidableEq V]
  {G : SimpleGraph V} [DecidableRel G.Adj] {S X : Finset V}
  {right : V → Prop} [DecidablePred right] {C D : ℝ}

theorem guarded_trial {s n : ℕ} {L : (V → ℝ) → V → ℝ}
    (hs : ∀ v u, G.Adj v u → (right v ↔ ¬right u))
    (hd : (2:ℝ)^2000 ≤ D) (hn : D ≤ (2:ℝ)^n)
    (hdeg : ∀ v, D/3 ≤ (G.degree v:ℝ) ∧ (G.degree v:ℝ) ≤ D)
    [DecidableEq R] (N : R → Finset V) (hrow : ∀ r, D/3 ≤ (#(N r):ℝ) ∧ (#(N r):ℝ) ≤ D)
    (hcol : ∀ i, (#(univ.filter fun r => i ∈ N r):ℝ) ≤ D^2)
    (P : Matrix (Links G right) (Links G right) ℝ)
    (hfix : ∀ f, P *ᵥ grad (Bands.leftEnd (G:=G) (right:=right)) Bands.rightEnd (L f) = grad (Bands.leftEnd (G:=G) (right:=right)) Bands.rightEnd (L f))
    (hp : ∀ i, ∑ t, (P i t)^2 ≤ 4/((2:ℝ)^s)^13)
    (hh : ∀ v, ∑ i, ((P *ᵥ v) i)^2 ≤ v ⬝ᵥ v)
    (hsize : 8*Fintype.card (Links G right) ≤ 2^(2^(s+4)))
    (hb : 3*width D n ≤ 2^s)
    (hc : 8*(↑(2^(s+4):ℕ):ℝ)*spreadCost (width D n) (width D n)
      (4/((2:ℝ)^s)^13) ≤ allowance (width D n) ^ 2)
    (R₀ : Finset V → Prop)
    (ha : ∀ U : ((V × Fin n) → Bool) → Finset V,
      (∀ w w' v, (∀ j, w (v,j)=w' (v,j)) → bit (U w) v = bit (U w') v) →
      (∀ v, |(∑ w, bit (U w) v) / (Fintype.card ((V × Fin n) → Bool):ℝ) -
        (G.degree v:ℝ)/D| ≤ 1/D) →
      (∀ i, (∑ w, bit (patch G D N (U w)) i) ≤ (Fintype.card ((V × Fin n) → Bool):ℝ) / D) →
        Cheap (fun w => R₀ (U w))) :
    ∃ X, Initial G right L D N X ∧ R₀ X := by
  have hD : 0 < D := lt_of_lt_of_le (by positivity) hd
  have he (i) : 1/3 ≤ (G.degree i:ℝ)/D ∧ (G.degree i:ℝ)/D ≤ 1 :=
    ⟨(le_div_iff₀ hD).mpr (by linarith only [(hdeg i).1]),(inv_bounds G hd hdeg i).1.2⟩
  have hpos (v) : 0 < G.degree v := by
    exact_mod_cast (lt_of_lt_of_le (by positivity : 0 < D/3) (hdeg v).1)
  obtain ⟨U,hu,hm⟩ := cube_sample hd (fun i => (G.degree i:ℝ)/D) he n hn
  have hz := patch_bound G hd hdeg N hrow hcol U hu hm
  obtain ⟨Q,hq,hmat⟩ := array_local G right hs hd hdeg N hrow hcol U hu
  obtain ⟨w,hw,hw'⟩ := joint (cheap (1/8192) (by norm_num) _ hmat hq hp hh hsize hb hc)
    (ha U hu hm hz)
  refine ⟨U w,?_,hw'⟩
  intro a
  let f := L a
  let v := grad (Bands.leftEnd (G:=G) (right:=right)) Bands.rightEnd f
  have hv : v ⬝ᵥ v = baseEn G right f := by simp only [v,dotProduct,grad,baseEn,sq]
  have htest (l : Fin 3) := hw l v (hfix a)
  have h₀ := htest 0
  have h₁ := htest 1
  have h₂ := htest 2
  have heval (u) (l : Fin 3) : v ⬝ᵥ (sampleArray G right D N l (U u) *ᵥ v) =
      if l=0 then trialEnergy G (invRate G D) (U u) f
      else if l=1 then zoneMass G (patch G D N (U u)) f else driftCost G (invRate G D) (U u) f :=
    sample_eval G right hs hpos D N (U u) f l
  simp only [heval,hv,ite_true,show (1:Fin 3) ≠ 0 by decide, show (2:Fin 3) ≠ 0 by decide,
    show (2:Fin 3) ≠ 1 by decide,ite_false] at h₀ h₁ h₂
  obtain ⟨htl,htu⟩ := abs_le.mp (trial_mean G right hs hd hdeg U hu hm f)
  obtain ⟨hwl,hwu⟩ := abs_le.mp h₀
  have hnn : 0 ≤ baseEn G right f := sum_nonneg fun _ _ => sq_nonneg _
  unfold baseEn at hnn hwl hwu h₁ h₂
  dsimp only [baseEn]
  refine ⟨?_,?_,?_,?_⟩
  · linarith only [hnn,htl,hwl]
  · linarith only [hnn,htu,hwu]
  · linarith only [(abs_le.mp h₂).2,drift_mean G right hs hd hdeg U hu hm f]
  · linarith only [(abs_le.mp h₁).2,zone_mean G right hs hd N U hz f]

#print axioms guarded_trial
end
end Erdos585.Extra

