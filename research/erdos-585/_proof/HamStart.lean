/- Apache-2.0. Enter the bisection tree from a weighted graph without
   assuming regularity or prescribing any successful partition. -/
import Lemma62
import PersistentPath
namespace Erdos585.Switching
open Energy Posa SimpleGraph Finset Common Bands
noncomputable section
variable {V : Type} [Fintype V] [DecidableEq V] {H : SimpleGraph V}
    [DecidableRel H.Adj] {d T C : ℝ} {g u : ℕ}


variable {p : V → Prop} [DecidablePred p] {x y : Sym2 V → V} {F : Finset (Sym2 V)}

lemma reverse_weight {w : Sym2 V → ℝ} (hs : Sides F x y (side p))
    (hw : ∀ i ∈ F, |w i - 1| ≤ tau d)
    (he : ∀ v, (∑ i∈F, w i*(grad x y (bit {v}) i)^2) = d) :
    Balance F x y univ (side p) d (tau d) := by
  intro A _
  have hv (v : V) : (∑ i ∈ F, w i * (bit {v} (x i) - bit {v} (y i))) = d * side p v := by
    rw [← he v,sum_mul]
    apply sum_congr rfl
    intro i hi
    rw [mul_assoc]
    congr 1
    have h := hs i hi
    by_cases hx : x i = v <;> by_cases hy : y i = v <;>
      simp [grad,bit,hx,hy] at h ⊢ <;> linarith
  have hh : d * (∑ v ∈ A, side p v) =
      ∑ i ∈ F, w i * (bit A (x i) - bit A (y i)) := by
    rw [mul_sum]
    simp_rw [← hv]
    rw [sum_comm (s:=A)]
    apply sum_congr rfl
    intro i _
    rw [← mul_sum]
    simp [bit,sum_sub_distrib]
  rw [hh,flow,← sum_sub_distrib,cut,mul_sum]
  refine (abs_sum_le_sum_abs _ _).trans (sum_le_sum ?_)
  intro i hi
  rw [← one_sub_mul,abs_mul,abs_sub_comm]
  exact mul_le_mul_of_nonneg_right (hw i hi) (abs_nonneg _)

theorem ham_state (a : HamInput H d C T g) :
    ∃ (p : V → Prop) (_ : DecidablePred p) (x y : Sym2 V → V),
      (∀ i j, H.Adj i j → (p i ↔ ¬p j)) ∧
      State H x y p (fun _ v => v) H.edgeFinset (2^1) d (C*T^2) := by
  obtain ⟨_,_,⟨p,_,hb,hgap⟩,w,hw,hs⟩ := a
  have hsize (v : V) (_ : p v) (c : V) :
      (↑((H.neighborFinset v).filter (fun x => x = c)).card:ℝ) ≤ 2^1 := by
    have hs : ((H.neighborFinset v).filter (fun x => x = c)) ⊆ {c} :=
      fun _ hi => mem_singleton.mpr (mem_filter.mp hi).2
    exact (Nat.cast_le.mpr (card_le_card hs)).trans (by norm_num)
  obtain ⟨x,y,he,hside,hc,hg,_,hdeg⟩ :=
    present_edges H p (fun _ v => v) hb (by norm_num : (0:ℝ) ≤ 2^1) hsize hgap
  refine ⟨p,inferInstance,x,y,hb,Subset.rfl,he,hside,fun j => by exact_mod_cast hc j,
    hg,reverse_weight ?_ hw (fun v => (hdeg w v).trans (hs v))⟩
  intro i hi
  simp [side,(hside i hi).1,(hside i hi).2]

#print axioms ham_state
end
end Erdos585.Switching
