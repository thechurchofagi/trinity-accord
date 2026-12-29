/- Apache-2.0. Deterministic reversal of one internal-vertex word. -/
import RevPair
namespace Erdos585.Switching
open Finset
noncomputable section
variable {I : Type} [DecidableEq I]

/-- Assign each vertex the role of its successor along x, l, x. -/
def rotateBy (x : I) : List I → Equiv.Perm I
  | [] => Equiv.refl I
  | i::l => (Equiv.swap x i).trans (rotateBy x l)

theorem rotateBy_append (x : I) (l s : List I) :
    rotateBy x (l ++ s) = (rotateBy x l).trans (rotateBy x s) := by
  induction l with
  | nil => rfl
  | cons i l ih =>
    rw [List.cons_append, rotateBy, ih, rotateBy]
    rfl

theorem rotateBy_reverse (x : I) (l : List I) :
    rotateBy x l.reverse = (rotateBy x l).symm := by
  induction l with
  | nil => rfl
  | cons i l ih =>
    rw [List.reverse_cons,rotateBy_append,ih,rotateBy,rotateBy,rotateBy]
    ext v
    simp only [Equiv.trans_apply, Equiv.refl_apply, Equiv.symm_trans_apply, Equiv.symm_swap]

theorem rotateBy_other (x : I) (l : List I) {v : I} (hx : v ≠ x) (hl : v ∉ l) :
    rotateBy x l v = v := by
  induction l with
  | nil => rfl
  | cons i l ih =>
    obtain ⟨hi,h⟩ := not_or.mp (mt List.mem_cons.mpr hl)
    rw [rotateBy,Equiv.trans_apply,Equiv.swap_apply_of_ne_of_ne hx hi,ih h]

theorem rotateBy_first {x i : I} {l : List I} (hx : i ≠ x) (hl : i ∉ l) :
    rotateBy x (i::l) x = i := by
  rw [rotateBy, Equiv.trans_apply, Equiv.swap_apply_left,rotateBy_other _ _ hx hl]

theorem rotateBy_head {x : I} {l : List I} (h : (x::l).Nodup) (hn : l ≠ []) :
    l.head? = some (rotateBy x l x) := by
  cases l with
  | nil => exact (hn rfl).elim
  | cons i l =>
    have hi : x ≠ i := (not_or.mp (mt List.mem_cons.mpr h.notMem)).1
    rw [rotateBy_first hi.symm h.of_cons.notMem]
    rfl

private lemma pathWt_rotate_aux (A : Matrix I I ℝ) (x : I) (l : List I)
    (h : (x::l).Nodup) (v : I) :
    pathWt A v l x = A v (rotateBy x l x) * ∏ i ∈ l.toFinset, A i (rotateBy x l i) := by
  induction l generalizing v with
  | nil => simp [pathWt, rotateBy]
  | cons i l ih =>
    obtain ⟨hxi,hx⟩ := not_or.mp ∘ mt List.mem_cons.mpr <| h.notMem
    have hi := h.of_cons.notMem
    have ht : (x::l).Nodup := List.nodup_cons.mpr ⟨hx,h.of_cons.of_cons⟩
    rw [pathWt,ih ht i,rotateBy_first (Ne.symm hxi) hi,List.toFinset_cons,
      prod_insert (by simpa using hi),rotateBy,Equiv.trans_apply, Equiv.swap_apply_right]
    congr 2
    apply prod_congr rfl
    intro j hj
    have hm := List.mem_toFinset.mp hj
    have hjx : j ≠ x := fun e => hx (e ▸ hm)
    have hji : j ≠ i := fun e => hi (e ▸ hm)
    rw [Equiv.trans_apply,Equiv.swap_apply_of_ne_of_ne hjx hji]

theorem pathWt_rotate [Fintype I] (A : Matrix I I ℝ) (x : I) (l : List I)
    (h : (x::l).Nodup) :
    pathWt A x l x = ∏ i, if i ∈ x::l then A i (rotateBy x l i) else 1 := by
  have hf : (univ.filter (fun i => i ∈ x::l)) = (x::l).toFinset := by
    ext i
    simp
  rw [← prod_filter,hf,List.toFinset_cons,prod_insert (by simpa using h.notMem)]
  exact pathWt_rotate_aux A x l h x

#print axioms rotateBy_reverse
#print axioms pathWt_rotate
end
end Erdos585.Switching
