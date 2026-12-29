/- Apache-2.0. The cut effect of one switch. -/
import Wires
import FactorCuts
namespace Erdos585.Router
open SimpleGraph Finset Energy Common
variable {V : Type*} [DecidableEq V] {E F D A : Ed V} {p : V → Bool}

lemma flat_union : Flat (E ∪ F) p ↔ Flat E p ∧ Flat F p :=
  ⟨fun h => ⟨h.restrict subset_union_left,h.restrict subset_union_right⟩,
    fun h u v he => (mem_union.mp he).elim (h.1 u v) (h.2 u v)⟩

lemma Switch.preserve (h : Switch D E F) (p : V → Bool) : weight E p = weight F p := by
  obtain ⟨l,x,r,b,A,B,hs,he,hf,rfl,rfl⟩ := h
  have count {l x r : V} {A B : Ed V} (hs : Segment D l x r A B) :
      weight A p + (p r).toNat = weight B p + (p l).toNat := by
    clear * - hs p
    induction hs with
    | tip => simp only [weight_one]; omega
    | wrap _ _ e f ih => rw [weight_add e,weight_add f]; omega
  have hc := count hs
  rw [weight_add he,weight_add hf]
  omega

variable [Fintype V] {G : SimpleGraph V} [DecidableRel G.Adj]

omit [DecidableEq V] in
lemma no_diag (h : E ⊆ G.edgeFinset) : ∀ e ∈ E, ¬ e.IsDiag :=
  fun _ he => G.not_isDiag_of_mem_edgeSet (mem_edgeFinset.mp (h he))

lemma deg_weight (h : E ⊆ G.edgeFinset) (v : V) [DecidableRel (Split.sub E).Adj] :
    (Split.sub E).degree v = weight E (fun z => decide (z = v)) := by
  have hsub : (Split.sub E).edgeFinset = E := by
    ext e
    rw [mem_edgeFinset,Split.sub,edgeSet_fromEdgeSet]
    exact ⟨And.left,fun he => ⟨he,no_diag h e he⟩⟩
  rw [← card_incidenceFinset_eq_degree,incidenceFinset_eq_filter,hsub,
      show #(E.filter fun e => v ∈ e) = ∑ e ∈ E, if v ∈ e then (1:ℕ) else 0 by simp,weight]
  apply sum_congr rfl
  intro e he
  have hne := no_diag h e he
  induction e using Sym2.inductionOn with
  | _ a b =>
    rw [Sym2.mk_isDiag_iff] at hne
    rcases Sym2.eq_iff.mp (ends_eq s(a,b)) with ⟨ha,hb⟩ | ⟨ha,hb⟩ <;>
      simp only [ha,hb,Sym2.mem_iff] <;>
      by_cases h₁ : a = v <;> by_cases h₂ : b = v <;> simp_all [eq_comm (a:=v)]

lemma Switch.replace (h : Switch D E F) (hd : Disjoint A E) (hd' : Disjoint A F)
    (hs : A ∪ E ⊆ G.edgeFinset) (ht : A ∪ F ⊆ G.edgeFinset)
    (hreg : RegularEdges (A ∪ E) 2) : RegularEdges (A ∪ F) 2 := by
  classical
  intro v
  have hw (p : V → Bool) : weight (A ∪ F) p = weight (A ∪ E) p := by
    unfold weight
    rw [sum_union hd',sum_union hd]
    exact congrArg _ (h.preserve p).symm
  rw [deg_weight ht v,hw,← deg_weight hs v]
  exact hreg v


/-- All cuts preserved by the chosen factor also respect the unused option. -/
lemma Switch.choose (h : Switch D E F) (hd : D ⊆ A) (he : Disjoint A E)
    (hf : Disjoint A F) (hcross : Disjoint E F)
    (hs : A ∪ E ⊆ G.edgeFinset) (ht : A ∪ F ⊆ G.edgeFinset)
    (hr : RegularEdges (A ∪ E) 2) :
    ∃ B : Ed V, (B = E ∨ B = F) ∧ RegularEdges (A ∪ B) 2 ∧
      ∀ q, Flat (A ∪ B) q → Flat (A ∪ E) q ∧ Flat F q := by
  by_cases hn : ∀ p, Flat (A ∪ E) p → Flat F p
  · exact ⟨E,.inl rfl,hr,fun q hq => ⟨hq,hn q hq⟩⟩
  push Not at hn
  obtain ⟨p,hp,hpn⟩ := hn
  obtain ⟨hpA,hpE⟩ := flat_union.mp hp
  refine ⟨F,.inr rfl,h.replace he hf hs ht hr,?_⟩
  intro q hq
  obtain ⟨hqA,hqF⟩ := flat_union.mp hq
  refine ⟨flat_union.mpr ⟨hqA,h.exclusion (hpA.restrict hd) (hqA.restrict hd) hpE hqF hpn ?_⟩,hqF⟩
  have hi : (A ∪ E) ∩ (A ∪ F) = A := by
    rw [← union_inter_distrib_left,disjoint_iff_inter_eq_empty.mp hcross,union_empty]
  have ho : (A ∪ E) \ (A ∪ F) = E := by
    ext e
    simp only [mem_sdiff,mem_union]
    have h₁ : e ∈ A → e ∉ E := fun h => Finset.disjoint_left.mp he h
    have h₂ : e ∈ E → e ∉ F := fun h => Finset.disjoint_left.mp hcross h
    grind
  have hpq : Flat ((A ∪ E) ∩ (A ∪ F)) (fun i => p i && q i) := by
    rw [hi]
    intro u v huv
    simp only [hpA _ _ huv,hqA _ _ huv]
  have hh := even_diff (F:=A ∪ F) hr (no_diag hs) _ hpq
  rw [ho] at hh
  exact hh

#print axioms Switch.preserve
#print axioms Switch.choose
end Erdos585.Router
