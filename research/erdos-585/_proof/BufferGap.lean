/- Apache-2.0. Select a sparse deletion reservoir and preserve the gap for
   every locally admissible trimming of it. -/
import BufferSelect
import BufferTransfer
import BufferTrim
import UniformPool

namespace Erdos585.Common
open Energy Bands Finset SimpleGraph
noncomputable section
universe u w
variable {V : Type u} [Fintype V] [DecidableEq V]

def Pool (F : Finset (Sym2 V)) (x y : Sym2 V → V) (right : V → Prop)
    [DecidablePred right] (U : Finset V) (D C : ℝ) : Prop :=
  (∀ v, (2*D^(-(1:ℝ)/24))*degAt F x y v ≤ neighborSum F x y (bit U) v ∧
    neighborSum F x y (bit U) v ≤ sparse D * degAt F x y v) ∧
  (∃ Z ⊆ U, LocalChoice F x y right Z D) ∧
  ∀ Z ⊆ U, LocalChoice F x y right Z D →
    EraseControl F x y Z (slack D) ∧ Poincare (kept F x y Z) x y (2*C)

def LowPool (F : Finset (Sym2 V)) (x y : Sym2 V → V) (U : Finset V) (D : ℝ) :=
  ∀ Z ⊆ U, ∀ f : V → ℝ, ∃ g : V → ℝ, vol F x y (f-g) ≤ 2 * en F x y f ∧
    en (F \ kept F x y Z) x y g ≤ slack D * en F x y f

theorem deletion_pool (D : ℝ) (m : ℕ) (hd : (2:ℝ)^3000 ≤ D) (hm : 1 ≤ m)
    (hbase : 20000*(m:ℝ) ≤ D) (c : ℝ) (hc : 1 ≤ c) :
    ∃ A T₀ : ℝ, 0 < A ∧ 1 ≤ T₀ ∧
    ∀ T : ℝ, T₀ ≤ T → ∀ g₀ : ℕ, A * Real.log T ≤ (g₀:ℝ) →
    ∀ {V : Type u} {B : Type w} [Fintype V] [DecidableEq V] [Nonempty V] [DecidableEq B]
      (G : SimpleGraph V) [DecidableRel G.Adj] (right : V → Prop) [DecidablePred right]
      (b : V → V → B), Context G right b m g₀ T →
      ∀ x y F, Near G x y right b F m D (c*T^2) →
        ∃ U, Pool F x y right U D (c*T^2) ∧ LowPool F x y U D ∧ UniformPool F x y right U D := by
  have hD : 0 < D := lt_of_lt_of_le (by positivity) hd
  let η := D^(-(1:ℝ)/24)
  have hη : 0 < η := Real.rpow_pos_of_pos hD _
  have hu : D ≤ bufferD D := le_mul_of_one_le_left hD.le (le_add_of_nonneg_right (by positivity))
  have hd' := (pow_le_pow_right₀ (by norm_num : (1:ℝ) ≤ 2) (by decide : 2000 ≤ 3000)).trans
    (hd.trans hu)
  obtain ⟨A,T₀,hA,hT₀,ha⟩ := buffer_selection.{u,w} (bufferD D) η hη m hd' hm (hbase.trans hu) c hc
  refine ⟨A,T₀,hA,hT₀,?_⟩
  intro T ht g₀ hg V B _ _ _ _ G _ right _ b H x y F K
  classical
  let J := Split.sub F
  obtain ⟨hcJ,hp,henergy⟩ := K.buffer_transfer H
  have hdeg (v : V) : |(J.degree v:ℝ)-D| ≤ η/2*D := by
    rw [← K.degree_eq]
    exact K.almost v
  obtain ⟨_,hdeg',hlim⟩ := buffer_bounds J hd hdeg
  obtain ⟨L,S,hL,hr,hbuf⟩ := ha T ht g₀ hg J right b hcJ hdeg' hp hlim
  obtain ⟨_,hs,hu',_⟩ := slack_rate hd
  have hpos (v : V) : 0 < J.degree v := by
    exact_mod_cast (lt_of_lt_of_le (div_pos (hD.trans_le hu) (by norm_num)) (hdeg' v).1)
  have hlow : LowPool F x y (univ \ S) D := by
    intro Z hZ f
    obtain ⟨a,hv,he⟩ := hL.decompose right K.sub_sides hpos f
    refine ⟨L a,?_,?_⟩
    · rw [(henergy f).1,vol,← degree_sum F x y (fun i => ((f-L a) i)^2)]
      simp only [K.degree_eq,Pi.sub_apply]
      exact hv
    · rw [(henergy f).1]
      apply ((henergy (L a)).2 Z).trans
      apply (hbuf Z hZ a).trans
      exact mul_le_mul (buffer_slack hd) he (sum_nonneg fun _ _ => sq_nonneg _)
        ((slack_rate hd).1.trans hs)
  refine ⟨univ \ S,⟨?_,K.buffer_trim hd hr,?_⟩,hlow,K.uniform_pool hd hr⟩
  · intro v
    rw [K.neighborSum_bit,K.degree_eq]
    exact buffer_rows J hd hdeg hr v
  intro Z hZ hlocal
  have hcon := hlocal.2.control hs (hlow Z hZ)
  have hc' : 0 ≤ c := zero_le_one.trans hc
  exact ⟨hcon,hcon.poincare hu' (by positivity) K.gap⟩

#print axioms deletion_pool
end
end Erdos585.Common
