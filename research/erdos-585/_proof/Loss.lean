/- Apache-2.0. Weighted encoding of oversized residuals. -/
import PetalBin
import PetalCode
namespace Erdos585.Dense
open Finset
noncomputable section
variable {V I : Type*} [DecidableEq V] [DecidableEq I]
  {U : Finset V} {J L : Finset I} {F R : I → Finset V} {d k : ℕ}

theorem loss_bound (hd : 0 < d) (hk : 0 < k) (hf : Diffuse J F ((4*d^2)^2))
    (hl : L ⊆ J) (hr : ∀ i ∈ L, R i ⊆ F i) (hu : ∀ i ∈ L, R i ⊆ U)
    (hs : ∀ i ∈ L, (R i).card ≤ k) :
    (∑ X ∈ U.powerset, law U (1/(d:ℝ)) X * ((waste L R k X).card:ℝ)) ≤ (J.card:ℝ)/d := by
  let p : ℝ := 1/d
  have hd' : (1:ℝ) ≤ d := by exact_mod_cast hd
  have hp : p ≤ 1 := (div_le_one (by positivity : (0:ℝ) < d)).mpr hd'
  have hpos : 0 ≤ p := by unfold p; positivity
  let A := U.powerset.sigma (fun X => waste L R k X)
  let B (T : Finset V) := bin L R k (pick L R T)
  let C := U.powerset.sigma B
  let e : (Σ _ : Finset V, I) → (Σ _ : Finset V, I × Finset V) :=
    fun z => ⟨z.1 ∪ R z.2, z.2, R z.2 \ z.1⟩
  let undo : (Σ _ : Finset V, I × Finset V) → (Σ _ : Finset V, I) :=
    fun z => ⟨z.1 \ z.2.2,z.2.1⟩
  have hi : Function.LeftInverse undo e := by
    rintro ⟨X,i⟩
    have he : (X ∪ R i) \ (R i \ X) = X := by ext; simp; tauto
    simp [undo,e,he]
  have hc : A.image e ⊆ C := by
    intro z hz
    obtain ⟨⟨X,i⟩,h,rfl⟩ := mem_image.mp hz
    obtain ⟨hX,hi'⟩ := mem_sigma.mp h
    obtain ⟨hL,hw⟩ := mem_filter.mp hi'
    refine mem_sigma.mpr ⟨mem_powerset.mpr (union_subset (mem_powerset.mp hX) (hu i hL)),?_⟩
    refine mem_biUnion.mpr ⟨scraps L R X i,mem_filter.mpr ⟨mem_powerset.mpr
      sdiff_subset,hw⟩,mem_biUnion.mpr ⟨i,mem_filter.mpr ⟨hL,scraps_sub hL⟩,?_⟩⟩
    exact mem_image.mpr ⟨R i \ X,mem_powerset.mpr sdiff_subset,rfl⟩
  let f (z : Σ _ : Finset V, I) := law U p z.1
  let g (z : Σ _ : Finset V, I × Finset V) := (d:ℝ)^k * law U p z.1
  have hstep : ∑ a ∈ A, f a ≤ ∑ b ∈ C, g b := by
    apply sum_le_sum_of_injOn e hi.injective.injOn hc
    · rintro ⟨X,i⟩ ha
      have hL := (mem_filter.mp (mem_sigma.mp ha).2).1
      exact law_enlarge hd subset_union_left
        ((card_union_le X (R i)).trans (Nat.add_le_add_left (hs i hL) _))
    · exact fun _ _ _ => mul_nonneg (by positivity) (law_nonneg hpos hp)
  unfold A C at hstep
  rw [sum_sigma,sum_sigma] at hstep
  simp only [f,g,sum_const,nsmul_eq_mul] at hstep
  simp_rw [mul_comm (law U (1/(d:ℝ)) _)]
  refine hstep.trans ?_
  calc
    _ ≤ ∑ T ∈ U.powerset, ((J.card:ℝ)/d) * law U p T := by
      apply sum_le_sum
      intro T _
      rw [← mul_assoc]
      apply mul_le_mul_of_nonneg_right _ (law_nonneg hpos hp)
      rw [le_div_iff₀ (by positivity),mul_assoc,← pow_succ]
      exact_mod_cast bin_bound hd hk hf hl hr hs _ (pick_size hs T)
    _ = _ := by rw [← mul_sum,law_mass,mul_one]

#print axioms loss_bound
end
end Erdos585.Dense
