/- Apache-2.0. Every vertex one step inside the terminal zone admits
   distinct children, simultaneously for all vertices. -/
import GrowHallWalk

namespace Erdos585.Link
open Finset SimpleGraph Bands Switching Common
noncomputable section
variable {V : Type} [Fintype V] [DecidableEq V] {H : SimpleGraph V}
    [DecidableRel H.Adj] {d T C θ : ℝ} {g u b : ℕ} {S : Finset V}

set_option maxRecDepth 5000 in
theorem grow_expansion (a : HamInput H d C T g) (hd : 2^400 ≤ d) (hu : 0 < u)
    (hS : ∀ v, load ((W H ^ (100*u)) v) S ≤ 1/(d^u)^5)
    (D : Finset V) (hθ : 0 < θ) (hD : ∀ v, θ*d ≤ (#(H.neighborFinset v ∩ D):ℝ))
    (hb : 1 ≤ b) (hr : (8*(b:ℝ)/θ)^100 < d^3) :
    ∀ U ⊆ zone H S (u-1), b*#U ≤ #(U.biUnion fun x => H.neighborFinset x ∩ D) := by
  intro U hU
  by_contra! h
  have hd' : 0 < d := lt_of_lt_of_le (by positivity) hd
  obtain ⟨Z,hz,hne,hc⟩ := grow_small_neighbors hd' hθ hD hb h
  apply grow_no_core a hd hu hS hθ hb hr _ hne hc
  have he : u-1+1 = u := by omega
  refine hz.trans (union_subset ?_ ?_)
  · intro v hv
    obtain ⟨x,hx,hw⟩ := mem_biUnion.mp (hU hv)
    exact mem_biUnion.mpr ⟨x,hx,he ▸ Energy.grow H x (u-1) hw⟩
  · intro v hv
    obtain ⟨w,hw,ha⟩ := mem_biUnion.mp hv
    obtain ⟨x,hx,hw'⟩ := mem_biUnion.mp (hU hw)
    have he' := ((H.mem_neighborFinset w v).mp (mem_inter.mp ha).1).symm
    exact mem_biUnion.mpr ⟨x,hx,he ▸ Energy.near H hw' he'⟩

theorem grow_hall_of_expansion {B D : Finset V}
    (h : ∀ U ⊆ B, b*#U ≤ #(U.biUnion fun x => H.neighborFinset x ∩ D)) :
    ∃ child : ↥B × Fin b ↪ V, ∀ r i, child (r,i) ∈ D ∧ H.Adj r.val (child (r,i)) := by
  let N (i : ↥B × Fin b) := H.neighborFinset i.1.val ∩ D
  have hall (A : Finset (↥B × Fin b)) : #A ≤ #(A.biUnion N) := by
    let U := A.image (fun i => i.1.val)
    have hU : U ⊆ B := by
      intro x hx
      obtain ⟨i,_,rfl⟩ := mem_image.mp hx
      exact i.1.property
    have hsize : #A ≤ b*#U := by
      refine le_trans (b := (U ×ˢ (univ : Finset (Fin b))).card) ?_ (by simp [Nat.mul_comm])
      refine card_le_card_of_injOn (fun i : ↥B × Fin b => (i.1.val,i.2)) ?_ ?_
      · exact fun i hi => mem_product.mpr ⟨mem_image_of_mem _ hi,mem_univ _⟩
      · exact fun i _ j _ he => Prod.ext (Subtype.ext (congrArg Prod.fst he))
          (congrArg (fun i : V × Fin b => i.2) he)
    refine (hsize.trans (h U hU)).trans (card_le_card ?_)
    intro y hy
    obtain ⟨x,hx,hadj⟩ := mem_biUnion.mp hy
    obtain ⟨i,hi,rfl⟩ := mem_image.mp hx
    exact mem_biUnion.mpr ⟨i,hi,hadj⟩
  obtain ⟨f,hf,hm⟩ := (all_card_le_biUnion_card_iff_existsInjective' N).mp hall
  refine ⟨⟨f,hf⟩,?_⟩
  intro r i
  obtain ⟨ha,hd⟩ := mem_inter.mp (hm (r,i))
  exact ⟨hd,(H.mem_neighborFinset _ _).mp ha⟩

set_option maxRecDepth 5000 in
theorem grow_hall (a : HamInput H d C T g) (hd : 2^400 ≤ d) (_ht : 2 ≤ T)
    (_hu : u = Switching.pairRadius d T) (hu' : 0 < u)
    (hS : ∀ v, load ((W H ^ (100*u)) v) S ≤ 1/(d^u)^5)
    (D : Finset V) (hθ : 0 < θ) (hD : ∀ v, θ*d ≤ (#(H.neighborFinset v ∩ D):ℝ))
    (hb : 1 ≤ b) (hr : (8*(b:ℝ)/θ)^100 < d^3) :
    ∃ child : ↥(zone H S (u-1)) × Fin b ↪ V, ∀ r i,
      child (r,i) ∈ D ∧ H.Adj r.val (child (r,i)) :=
  grow_hall_of_expansion (grow_expansion a hd hu' hS D hθ hD hb hr)

#print axioms grow_expansion
#print axioms grow_hall
end
end Erdos585.Link
