/- Apache-2.0. Detailed balance on perfect-matching and simple-cycle pairs. -/
import RevPairWord
namespace Erdos585.Switching
open Finset
noncomputable section
variable {I : Type} [DecidableEq I]

def reroute (x : I) (l : List I) (σ : Equiv.Perm I) : Equiv.Perm I :=
  (rotateBy x l).trans σ

theorem undo_reroute (x : I) (l : List I) (σ : Equiv.Perm I) :
    reroute x l.reverse (reroute x l σ) = σ := by
  ext i
  simp only [reroute,rotateBy_reverse, Equiv.trans_apply,Equiv.apply_symm_apply]

theorem reroute_off {x : I} {l : List I} (σ : Equiv.Perm I) {i : I}
    (hi : i ∉ x::l) : reroute x l σ i = σ i := by
  obtain ⟨hx,h⟩ := not_or.mp (mt List.mem_cons.mpr hi)
  rw [reroute,Equiv.trans_apply,rotateBy_other _ _ hx h]

theorem reroute_head {x y : I} {l : List I}
    (h : (x::l).Nodup) (hn : l ≠ []) (σ : Equiv.Perm I) :
    l.head? = some (σ.symm y) ↔ reroute x l σ x = y := by
  rw [rotateBy_head h hn, Option.some.injEq, Equiv.eq_symm_apply]
  rfl

private lemma row_identity {p : Matrix I I ℝ} (hm : ∀ i j, p i j < 1)
    (σ : Equiv.Perm I) (x : I) (l : List I) (i : I) :
    (p i (σ i)*(1-p i (σ i))) * (if i ∈ x::l then Q p σ i (rotateBy x l i) else 1) =
    (p i (reroute x l σ i)*(1-p i (reroute x l σ i))) *
      (if i ∈ x::l.reverse then Q p (reroute x l σ) i (rotateBy x l.reverse i) else 1) := by
  have hr : i ∈ x::l.reverse ↔ i ∈ x::l := by simp
  simp only [hr]
  by_cases hi : i ∈ x::l
  · simp only [ite_eq_left hi,Q,Matrix.of_apply,rotateBy_reverse,reroute,Equiv.trans_apply,
      Equiv.apply_symm_apply,Equiv.eq_symm_apply,eq_comm (a:=rotateBy x l i) (b:=i)]
    by_cases he : i = rotateBy x l i
    · rw [ite_eq_left he,ite_eq_left he,mul_zero,mul_zero]
    · rw [ite_eq_right he,ite_eq_right he]
      have h₁ : 0 < 1 - p i (σ i) := sub_pos.mpr (hm ..)
      have h₂ : 0 < 1 - p i (σ (rotateBy x l i)) := sub_pos.mpr (hm ..)
      field_simp
  · rw [ite_eq_right hi,ite_eq_right hi,reroute_off σ hi]

variable [Fintype I]

theorem detailed_balance {p : Matrix I I ℝ} (hm : ∀ i j, p i j < 1)
    (σ : Equiv.Perm I) (x : I) (l : List I) (h : (x::l).Nodup) :
    weight p σ * pathWt (Q p σ) x l x =
    weight p (reroute x l σ) * pathWt (Q p (reroute x l σ)) x l.reverse x := by
  have hr : (x::l.reverse).Nodup := by simpa using h
  rw [pathWt_rotate _ _ _ h,pathWt_rotate _ _ _ hr,weight,weight,
    ← prod_mul_distrib,← prod_mul_distrib]
  exact prod_congr rfl (fun i _ => row_identity hm σ x l i)

#print axioms undo_reroute
#print axioms reroute_head
#print axioms detailed_balance
end
end Erdos585.Switching
