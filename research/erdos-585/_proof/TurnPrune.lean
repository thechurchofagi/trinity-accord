/- Apache-2.0. Trim only the final s turns. Distinct pivot branches
   give disjoint sets of leaves, so no probability or history measure is needed. -/
import TurnFan
import TurnMove
namespace Erdos585.Separate
open SimpleGraph Finset Switching Wiring Router
variable {V : Type} [Fintype V] [DecidableEq V] {H : SimpleGraph V}
    [DecidableRel H.Adj]
    {A D L W S : Finset V} {Y Y₀ : Ed V} {x v z : V} {b s t h : ℕ}

    {C : V → Prop}

theorem full_fan (hg : Split.NoShort H (4*h+4)) (hb : Branch H b C)
    (ht : t ≤ h) : Fan H C ∅ b t 1 := by
  induction t with
  | zero =>
    intro x hx a
    refine ⟨{x},by simp,fun y hy => ?_⟩
    obtain rfl := mem_singleton.mp hy
    exact ⟨hx,notMem_empty _,.nil,.nil,by simp,fun ha => by simp [ha.ne.symm]⟩
  | succ n ih => exact fan_step hg hb ht (ih (by omega))

theorem prune_fan (hg : Split.NoShort H (4*h+4)) (hb : Branch H b C)
    (hs : s ≤ h) (hd : ∀ x, 2 * #(D ∩ Energy.ball H x (2*s)) ≤ b^s) :
    Fan H C D b s 2 := by
  intro x hx a
  obtain ⟨F,hF,hf⟩ := full_fan hg hb hs x hx a
  have hsub : F ∩ D ⊆ D ∩ Energy.ball H x (2*s) := by
    intro y hy
    obtain ⟨_,_,p,_,hl,_⟩ := hf y (mem_inter.mp hy).1
    exact mem_inter.mpr ⟨(mem_inter.mp hy).2,arc_ball_in p.reverse (by rw [Walk.length_reverse,hl])⟩
  refine ⟨F \ D,?_,?_⟩
  · have h₁ := card_le_card hsub
    have h₂ := hd x
    have h₃ := card_sdiff_add_card_inter F D
    omega
  · intro y hy
    obtain ⟨h₁,h₂⟩ := mem_sdiff.mp hy
    exact ⟨(hf y h₁).1,h₂,(hf y h₁).2.2⟩

theorem large_fan (hg : Split.NoShort H (4*h+4)) (hb : Branch H b C)
    (hs : s ≤ t) (ht : t ≤ h) (hd : ∀ x, 2 * #(D ∩ Energy.ball H x (2*s)) ≤ b^s) :
    Fan H C D b t 2 := by
  induction t,hs using Nat.le_induction with
  | base => exact prune_fan hg hb ht hd
  | succ k _ ih => exact fan_step hg hb ht (ih (by omega))

theorem candidates {F : Finset V} (hg : Split.NoShort H (4*h+4))
    (hdeg : ∀ i ∈ W, b+2 ≤ #(H.neighborFinset i ∩ W))
    (hs : s ≤ t) (ht : t ≤ h) (hd : ∀ i, 2 * #(F ∩ Energy.ball H i (2*s)) ≤ b^s)
    (hx : Fits H W Y₀ A D {x}) :
    Joined H W Y₀ A D ∨
    ∃ E : Finset V, b^t ≤ 2 * #E ∧ E ⊆ Energy.ball H x (2*t) ∧
      ∀ z ∈ E, z ∉ F ∧ Fits H W Y₀ A D {z} := by
  by_cases hj : Joined H W Y₀ A D
  · exact .inl hj
  obtain ⟨E,he,hE⟩ := large_fan hg (rotate_branch hdeg hj) hs ht hd x hx x
  refine .inr ⟨E,he,?_,fun z hz => ⟨(hE z hz).2.1,(hE z hz).1⟩⟩
  intro z hz
  obtain ⟨_,_,p,_,hl,_⟩ := hE z hz
  exact arc_ball_in p.reverse (by rw [Walk.length_reverse,hl])

#print axioms full_fan
#print axioms prune_fan
#print axioms large_fan
#print axioms candidates
end Erdos585.Separate
