/- Apache-2.0. Condition two legs on a uniform meeting vertex.
   No upper mixing bound is needed for congestion. -/
import MeetLeg
namespace Erdos585.Coupling
open Finset Switching
noncomputable section
variable {E I F : Type} [Fintype E] [DecidableEq E]
    {P : Matrix E E ℝ} {k : ℕ}
variable [Fintype F] [Nonempty F] [Nonempty E]

abbrev Ticket (F E : Type) := E × (F × List E) × (F × List E)

def deck (F E : Type) [Fintype F] [Fintype E] [DecidableEq E] (k : ℕ) :=
  (univ : Finset E) ×ˢ (legs F E k ×ˢ legs F E k)

def chance (P : Matrix E E ℝ) (k : ℕ) (f g : F → E) (t : Ticket F E) :=
  law P k f t.1 t.2.1 * law P k g t.1 t.2.2 / Fintype.card E

def footprint (f g : F → E) (t : Ticket F E) :=
  seen f t.1 t.2.1 ∪ seen g t.1 t.2.2

def live (P : Matrix E E ℝ) (k : ℕ) (f g : F → E) :=
  (deck F E k).filter fun t => 0 < chance P k f g t

theorem Spread.prob (h : Spread P k) (f g : F → E) :
    ∑ t ∈ live P k f g, chance P k f g t = 1 := by
  have hn (t : Ticket F E) : 0 ≤ chance P k f g t :=
    div_nonneg (mul_nonneg (h.nn _ _ _) (h.nn _ _ _)) (by positivity)
  rw [live,sum_filter_of_ne (fun t _ ht => lt_of_le_of_ne (hn t) (Ne.symm ht))]
  unfold deck chance
  rw [sum_product]
  simp only [sum_product,← sum_div,← mul_sum,h.norm,mul_one,sum_const,nsmul_eq_mul,card_univ]
  field_simp

lemma Spread.conditional (h : Spread P k) (f g : F → E) (c v : E) :
    (∑ z ∈ legs F E k ×ˢ legs F E k,
      if v ∈ footprint f g (c,z) then chance P k f g (c,z) else 0) ≤
      (legCost P k f c v + legCost P k g c v) / Fintype.card E := by
  let p := law P k f c
  let q := law P k g c
  calc
    _ ≤ ∑ z ∈ legs F E k ×ˢ legs F E k,
         (((if v ∈ seen f c z.1 then p z.1 else 0) * q z.2 +
           p z.1 * (if v ∈ seen g c z.2 then q z.2 else 0)) / Fintype.card E) := by
      apply sum_le_sum
      intro z _
      have hn := mul_nonneg (h.nn f c z.1) (h.nn g c z.2)
      by_cases ha : v ∈ seen f c z.1 <;> by_cases hb : v ∈ seen g c z.2 <;>
        simp [footprint,chance,p,q,ha,hb]
      exact div_le_div_of_nonneg_right (le_add_of_nonneg_right hn) (by positivity)
    _ = _ := by
      simp only [p,q,sum_product,← sum_div,sum_add_distrib,← mul_sum,← sum_mul,h.norm,
        mul_one,one_mul,legCost]

variable [Fintype I]
theorem Spread.congestion (h : Spread P k) (f g : I → F → E)
    (hf : Function.Injective (fun a : I × F => f a.1 a.2))
    (hg : Function.Injective (fun a : I × F => g a.1 a.2)) (v : E) :
    (∑ i, Link.hit (live P k (f i) (g i)) (chance P k (f i) (g i))
      (footprint (f i) (g i)) v) ≤ 8*((k:ℝ)+2)/Fintype.card F := by
  have hi (i) : Link.hit (live P k (f i) (g i)) (chance P k (f i) (g i))
      (footprint (f i) (g i)) v ≤
      ∑ c, (legCost P k (f i) c v + legCost P k (g i) c v) / Fintype.card E := by
    unfold Link.hit
    apply le_trans (sum_le_sum_of_subset_of_nonneg (filter_subset _ _) ?_)
    · rw [deck,sum_product]
      exact sum_le_sum fun c _ => h.conditional _ _ c v
    · intro t _ _
      split
      · exact div_nonneg (mul_nonneg (h.nn _ _ _) (h.nn _ _ _)) (by positivity)
      · exact le_rfl
  apply le_trans (sum_le_sum (fun i _ => hi i))
  simp only [← sum_div,sum_add_distrib]
  refine le_trans (div_le_div_of_nonneg_right
    (add_le_add (h.all_legs f hf v) (h.all_legs g hg v)) (by positivity)) (le_of_eq ?_)
  field_simp
  ring

#print axioms Spread.prob
#print axioms Spread.congestion
end
end Erdos585.Coupling
