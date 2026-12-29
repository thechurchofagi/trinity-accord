/- Apache-2.0. Turn a near-uniform weighted bipartite graph into a
   doubly stochastic matrix. In particular its two sides have equal size. -/
import MixWalkPair
namespace Erdos585.Switching
open Finset SimpleGraph Common Bands
noncomputable section
variable {V I J : Type} [Fintype V] [DecidableEq V] {G : SimpleGraph V} [DecidableRel G.Adj]
    {p : V → Prop} {w : Sym2 V → ℝ} {d : ℝ}

def edgeP (G : SimpleGraph V) [DecidableRel G.Adj] (w : Sym2 V → ℝ) (d : ℝ) (u v : V) : ℝ :=
  if G.Adj u v then w s(u,v) / d else 0

omit [Fintype V] [DecidableEq V] in
lemma edgeP_symm (u v : V) : edgeP G w d u v = edgeP G w d v u := by
  simp only [edgeP,G.adj_comm u v,show s(u,v) = s(v,u) from Sym2.eq_swap]

omit [Fintype V] [DecidableEq V] in
lemma edgeP_support {u v : V} (h : edgeP G w d u v ≠ 0) : G.Adj u v := by
  by_contra hn
  exact h (ite_eq_right hn)

omit [DecidableEq V] in
lemma edgeP_bounds (hd : 0 < d)
    (hw : ∀ e∈G.edgeFinset, |w e - 1| ≤ 1/2) (u v : V) :
    (0 < edgeP G w d u v ↔ G.Adj u v) ∧
    (0 ≤ edgeP G w d u v ∧ edgeP G w d u v ≤ (4/d)/2) ∧
    (G.Adj u v → 1 ≤ 2*d*edgeP G w d u v) := by
  by_cases h : G.Adj u v
  · have hh := abs_le.mp ((hw _ (mem_edgeFinset.mpr (G.mem_edgeSet.mpr h))))
    have hh' : 0 < w s(u,v) := by linarith only [hh.1]
    rw [edgeP,ite_eq_left h]
    refine ⟨iff_of_true (by positivity) h,⟨by positivity,?_⟩,fun _ => ?_⟩
    · field_simp
      linarith only [hh.2]
    · field_simp
      linarith only [hh.1]
  · rw [edgeP,ite_eq_right h]
    exact ⟨iff_of_false (lt_irrefl _) h,⟨le_rfl,by positivity⟩,fun h' => (h h').elim⟩

omit [DecidableEq V] in
lemma edgeP_rows (hd : 0 < d)
    (hw : ∀ v, ∑ u ∈ G.neighborFinset v, w s(v,u) = d)
    (v : V) : ∑ u, edgeP G w d v u = 1 := by
  have h : univ.filter (G.Adj v) = G.neighborFinset v := by ext; simp
  rw [show (∑ u, edgeP G w d v u) = (∑ u ∈ univ.filter (G.Adj v), w s(v,u) / d)
    from (sum_filter _ _).symm,h,← sum_div,hw,div_self hd.ne']

omit [DecidableEq V] in
lemma edgeP_degree (_hd : 0 < d)
    (hw : ∀ e∈G.edgeFinset, |w e - 1| ≤ 1/2)
    (hs : ∀ v, ∑ u ∈ G.neighborFinset v, w s(v,u) = d)
    (v : V) : d/2 ≤ (G.degree v : ℝ) := by
  have hh : d ≤ ∑ _u ∈ G.neighborFinset v, (2:ℝ) := by
    rw [← hs v]
    apply sum_le_sum
    intro u hu
    have h := (mem_neighborFinset ..).mp hu
    have he := abs_le.mp ((hw _ (mem_edgeFinset.mpr (G.mem_edgeSet.mpr h))))
    linarith only [he.2]
  rw [sum_const,nsmul_eq_mul,card_neighborFinset_eq_degree] at hh
  linarith

variable [Fintype I] [Fintype J]
omit [DecidableEq V] in
lemma sum_embed (l : I ↪ V) (f : V → ℝ)
    (h : ∀ x, f x ≠ 0 → ∃ i, l i = x) : ∑ i, f (l i) = ∑ x, f x := by
  rw [← sum_map]
  apply sum_subset (subset_univ _)
  intro x _ hx
  by_contra hn
  obtain ⟨i,hi⟩ := h x hn
  exact hx (mem_map.mpr ⟨i,mem_univ _,hi⟩)

omit [DecidableEq V] in
lemma bip_sums (l : I ↪ V) (r : J ↪ V) (hl : ∀ v, (∃ i, l i = v) ↔ ¬ p v)
    (hr : ∀ v, (∃ i, r i = v) ↔ p v) (hb : ∀ i j, G.Adj i j → (p i ↔ ¬p j))
    (hs : ∀ v, ∑ u, edgeP G w d v u = 1) :
    (∀ i, ∑ j, edgeP G w d (l i) (r j) = 1) ∧
    (∀ j, ∑ i, edgeP G w d (l i) (r j) = 1) := by
  constructor
  · intro i
    refine (sum_embed r (edgeP G w d (l i)) ?_).trans (hs _)
    intro x hx
    exact (hr x).mpr (by
      by_contra hn
      exact (hl _).mp ⟨i,rfl⟩ ((hb _ _ (edgeP_support hx)).mpr hn))
  · intro j
    simp only [edgeP_symm (v:=r j)]
    refine (sum_embed l (edgeP G w d (r j)) ?_).trans (hs _)
    intro x hx
    exact (hl x).mpr ((hb _ _ (edgeP_support hx)).mp ((hr _).mp ⟨j,rfl⟩))

variable [DecidablePred p]

omit [DecidableEq V] in
theorem bip_labels (hb : ∀ i j, G.Adj i j → (p i ↔ ¬p j))
    (hs : ∀ v, ∑ u, edgeP G w d v u = 1) :
    ∃ (I : Type) (_ : Fintype I) (_ : DecidableEq I) (l r : I ↪ V),
      (∀ v, (∃ i, l i = v) ↔ ¬p v) ∧ (∀ v, (∃ i, r i = v) ↔ p v) := by
  classical
  let L := {x : V // ¬p x}
  let R := {x : V // p x}
  let l : L ↪ V := ⟨Subtype.val,Subtype.val_injective⟩
  let r : R ↪ V := ⟨Subtype.val,Subtype.val_injective⟩
  have hl (v : V) : (∃ i, l i = v) ↔ ¬p v :=
    ⟨by rintro ⟨i,rfl⟩; exact i.property,fun h => ⟨⟨v,h⟩,rfl⟩⟩
  have hr (v : V) : (∃ i, r i = v) ↔ p v :=
    ⟨by rintro ⟨i,rfl⟩; exact i.property,fun h => ⟨⟨v,h⟩,rfl⟩⟩
  obtain ⟨h₁,h₂⟩ := bip_sums l r hl hr hb hs
  have he : (Fintype.card L:ℝ) = Fintype.card R := by
    calc
      _ = ∑ i, ∑ j, edgeP G w d (l i) (r j) := by simp [h₁]
      _ = _ := by rw [sum_comm]; simp [h₂]
  let e : L ≃ R := Fintype.equivOfCardEq (Nat.cast_injective he)
  refine ⟨L,inferInstance,inferInstance,l,e.toEmbedding.trans r,hl,fun v => ⟨?_,?_⟩⟩
  · rintro ⟨i,rfl⟩
    exact (e i).property
  · intro hv
    obtain ⟨j,hj⟩ := (hr v).mpr hv
    exact ⟨e.symm j,show r (e (e.symm j)) = v by rw [e.apply_symm_apply,hj]⟩

#print axioms edgeP_bounds
#print axioms bip_labels
end
end Erdos585.Switching

