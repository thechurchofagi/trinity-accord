/- Supplement to Twin.lean. Standard finite graph lemmas for the k = 2 upper bound.
   The K4,4 observation also occurs in Wang & Yu, Hexagon 2612.05410v1, Section 3. -/
import Twin
import Mathlib.Combinatorics.SimpleGraph.Bipartite
open Finset SimpleGraph
namespace Erdos585

variable {V W : Type*} {G : SimpleGraph V} {H : SimpleGraph W}

/-- Transfer a forbidden pair through any injective homomorphism. -/
theorem transfer_pair (h : HasTwoEdgeDisjointCyclesSameVertexSet H)
    (hHG : H ⊑ G) : HasTwoEdgeDisjointCyclesSameVertexSet G := by
  obtain ⟨f⟩ := hHG
  obtain ⟨u,v,p,q,hp,hq,hs,hd⟩ := h
  refine ⟨_,_,p.map f.toHom,q.map f.toHom,
    hp.map f.injective,hq.map f.injective,?_,?_⟩
  · rw [Walk.support_map, Walk.support_map]
    have hh : ∀ w, w ∈ p.support ↔ w ∈ q.support := Set.ext_iff.mp hs
    ext w
    simp only [Set.mem_ofPred_eq, List.mem_map, hh]
  · rw [Walk.edges_map, Walk.edges_map]
    exact List.Disjoint.map (Sym2.map.injective f.injective) hd

/-- For the Hamiltonicity step neither spanning graph has to be induced. -/
theorem pair_of_hamiltonian [Fintype W] [DecidableEq W] [Nontrivial W] {A B : SimpleGraph W}
    (ha : A.IsHamiltonian) (hb : B.IsHamiltonian)
    (hd : Disjoint A B) (hc : (A ⊔ B) ⊑ G) :
    HasTwoEdgeDisjointCyclesSameVertexSet G := by
  classical
  obtain ⟨v,p,hp⟩ := ha Fintype.one_lt_card.ne'
  obtain ⟨q,hq⟩ := hb.exists_isHamiltonianCycle v
  apply transfer_pair _ hc
  refine ⟨v,v,p.mapLe le_sup_left,q.mapLe le_sup_right,
    (Walk.isCycle_mapLe _).mpr hp.isCycle, (Walk.isCycle_mapLe _).mpr hq.isCycle,?_,?_⟩
  · rw [Walk.support_mapLe_eq_support, Walk.support_mapLe_eq_support]
    ext w
    simp [hp.mem_support w, hq.mem_support w]
  · rw [Walk.edges_mapLe_eq_edges, Walk.edges_mapLe_eq_edges]
    intro e he he'
    exact Set.disjoint_left.mp (disjoint_edgeSet.mpr hd)
      (p.edges_subset_edgeSet he) (q.edges_subset_edgeSet he')

abbrev K44 := completeBipartiteGraph (Fin 4) (Fin 4)
private abbrev L (i : Fin 4) : Fin 4 ⊕ Fin 4 := .inl i
private abbrev R (i : Fin 4) : Fin 4 ⊕ Fin 4 := .inr i

private def c₁ : K44.Walk (L 0) (L 0) :=
  .cons (v := R 0) (by rw [completeBipartiteGraph_adj]; decide) <| .cons (v := L 1) (by rw [completeBipartiteGraph_adj]; decide) <|
  .cons (v := R 1) (by rw [completeBipartiteGraph_adj]; decide) <| .cons (v := L 2) (by rw [completeBipartiteGraph_adj]; decide) <|
  .cons (v := R 2) (by rw [completeBipartiteGraph_adj]; decide) <| .cons (v := L 3) (by rw [completeBipartiteGraph_adj]; decide) <|
  .cons (v := R 3) (by rw [completeBipartiteGraph_adj]; decide) <| .cons (v := L 0) (by rw [completeBipartiteGraph_adj]; decide) .nil
private def c₂ : K44.Walk (L 0) (L 0) :=
  .cons (v := R 1) (by rw [completeBipartiteGraph_adj]; decide) <| .cons (v := L 3) (by rw [completeBipartiteGraph_adj]; decide) <|
  .cons (v := R 0) (by rw [completeBipartiteGraph_adj]; decide) <| .cons (v := L 2) (by rw [completeBipartiteGraph_adj]; decide) <|
  .cons (v := R 3) (by rw [completeBipartiteGraph_adj]; decide) <| .cons (v := L 1) (by rw [completeBipartiteGraph_adj]; decide) <|
  .cons (v := R 2) (by rw [completeBipartiteGraph_adj]; decide) <| .cons (v := L 0) (by rw [completeBipartiteGraph_adj]; decide) .nil

lemma pair_K44 : HasTwoEdgeDisjointCyclesSameVertexSet K44 := by
  refine ⟨_,_, c₁,c₂,?_,?_,?_,?_⟩
  · rw [Walk.isCycle_def, Walk.isTrail_def]
    exact ⟨by decide, by simp [c₁], by decide⟩
  · rw [Walk.isCycle_def, Walk.isTrail_def]
    exact ⟨by decide, by simp [c₂], by decide⟩
  · have h : ∀ x, x ∈ c₁.support ↔ x ∈ c₂.support := by decide
    exact Set.ext h
  · exact List.disjoint_toFinset_iff_disjoint.mp (by decide)

theorem no_K44 (h : ¬ HasTwoEdgeDisjointCyclesSameVertexSet G) :
    ¬ K44 ⊑ G := fun hc => h (transfer_pair pair_K44 hc)

/-- A 4-set with a perfect matching, counted once even when it has several. -/
def Marked (G : SimpleGraph V) (s : Finset V) : Prop :=
  ∃ f : Fin 4 ↪ V, (∀ i, f i ∈ s) ∧ G.Adj (f 0) (f 1) ∧ G.Adj (f 2) (f 3)

private abbrev A (i : Fin 4) : Fin 4 ⊕ Fin 3 := .inl i
private abbrev D (i : Fin 3) : Fin 4 ⊕ Fin 3 := .inr i
private abbrev links (i j : Fin 4 ⊕ Fin 3) : Prop :=
  (i.isLeft ∧ j.isRight) ∨ (i = A 0 ∧ j = A 1) ∨ (i = A 2 ∧ j = A 3)

/-- K₄,₃ plus two independent edges on the side of size four. -/
abbrev K43M := SimpleGraph.fromRel links

private def c₃ : K43M.Walk (A 0) (A 0) :=
  .cons (v := A 1) (by rw [fromRel_adj]; decide) <|
  .cons (v := D 0) (by rw [fromRel_adj]; decide) <|
  .cons (v := A 2) (by rw [fromRel_adj]; decide) <|
  .cons (v := D 1) (by rw [fromRel_adj]; decide) <|
  .cons (v := A 3) (by rw [fromRel_adj]; decide) <|
  .cons (v := D 2) (by rw [fromRel_adj]; decide) <|
  .cons (v := A 0) (by rw [fromRel_adj]; decide) .nil
private def c₄ : K43M.Walk (A 2) (A 2) :=
  .cons (v := A 3) (by rw [fromRel_adj]; decide) <|
  .cons (v := D 0) (by rw [fromRel_adj]; decide) <|
  .cons (v := A 0) (by rw [fromRel_adj]; decide) <|
  .cons (v := D 1) (by rw [fromRel_adj]; decide) <|
  .cons (v := A 1) (by rw [fromRel_adj]; decide) <|
  .cons (v := D 2) (by rw [fromRel_adj]; decide) <|
  .cons (v := A 2) (by rw [fromRel_adj]; decide) .nil

lemma pair_K43M : HasTwoEdgeDisjointCyclesSameVertexSet K43M := by
  refine ⟨_,_, c₃,c₄,?_,?_,?_,?_⟩
  · rw [Walk.isCycle_def, Walk.isTrail_def]
    exact ⟨by decide, by simp [c₃], by decide⟩
  · rw [Walk.isCycle_def, Walk.isTrail_def]
    exact ⟨by decide, by simp [c₄], by decide⟩
  · have h : ∀ x, x ∈ c₃.support ↔ x ∈ c₄.support := by decide
    exact Set.ext h
  · exact List.disjoint_toFinset_iff_disjoint.mp (by decide)

lemma mk_K43M {f : Fin 4 ↪ V} {g : Fin 3 → V} (hg : Function.Injective g)
    (hab : G.Adj (f 0) (f 1)) (hcd : G.Adj (f 2) (f 3))
    (hc : ∀ i j, G.Adj (f i) (g j)) : K43M ⊑ G := by
  let φ := Sum.elim f g
  have hi : Function.Injective φ := by
    rintro (i|i) (j|j) h
    · exact congrArg Sum.inl (f.injective h)
    · exact ((hc i j).ne h).elim
    · exact ((hc j i).ne h.symm).elim
    · exact congrArg Sum.inr (hg h)
  have hr : ∀ i j, links i j → G.Adj (φ i) (φ j) := by
    rintro i j (⟨hl,hr⟩ | ⟨rfl,rfl⟩ | ⟨rfl,rfl⟩)
    · cases i <;> cases j <;> simp at hl hr
      exact hc _ _
    · exact hab
    · exact hcd
  refine ⟨⟨⟨φ, ?_⟩, hi⟩⟩
  intro i j h
  rcases (fromRel_adj _ _ _).mp h with ⟨_, h|h⟩
  · exact hr _ _ h
  · exact (hr _ _ h).symm

section Finite
variable [Fintype V] [DecidableEq V] [DecidableRel G.Adj]

def common (G : SimpleGraph V) [DecidableRel G.Adj] (s : Finset V) : Finset V :=
  univ.filter (fun v => s ⊆ G.neighborFinset v)

lemma common_bound (h : ¬ HasTwoEdgeDisjointCyclesSameVertexSet G)
    {s : Finset V} (hs : s.card = 4) : (common G s).card ≤ 3 := by
  by_contra! ht
  obtain ⟨T,hT,hc⟩ := exists_subset_card_eq (show 4 ≤ (common G s).card by omega)
  apply no_K44 h
  refine completeBipartiteGraph_isContained_iff.mpr ⟨T,s,by simpa,by simpa,?_⟩
  intro v hv w hw
  exact (G.mem_neighborFinset v w).mp ((mem_filter.mp (hT hv)).2 hw)

lemma marked_bound (h : ¬ HasTwoEdgeDisjointCyclesSameVertexSet G)
    {s : Finset V} (hm : Marked G s) : (common G s).card ≤ 2 := by
  by_contra! ht
  obtain ⟨T,hT,hc⟩ := exists_subset_card_eq (show 3 ≤ (common G s).card by omega)
  let e : Fin 3 ≃ ↥T := Fintype.equivOfCardEq (by simp [hc])
  obtain ⟨f,hf,hab,hcd⟩ := hm
  apply h
  apply transfer_pair pair_K43M
  apply mk_K43M (g := fun j => (e j).val) (Subtype.val_injective.comp e.injective) hab hcd
  intro i j
  exact ((G.mem_neighborFinset _ _).mp ((mem_filter.mp (hT (e j).property)).2 (hf i))).symm


/-- Count vertex sets, not the number of matchings on each set. -/
noncomputable def markedCount (G : SimpleGraph V) : ℕ := by
  classical
  exact #((univ.powersetCard 4).filter (Marked G))

lemma incidences : ∑ v, (G.degree v).choose 4 =
    ∑ s ∈ (univ : Finset V).powersetCard 4, (common G s).card := by
  have hr : ∀ v, bipartiteAbove (fun w s => s ⊆ G.neighborFinset w)
      ((univ : Finset V).powersetCard 4) v = (G.neighborFinset v).powersetCard 4 := by
    intro v
    ext s
    simp [bipartiteAbove,mem_powersetCard,and_comm]
  have he := sum_card_bipartiteAbove_eq_sum_card_bipartiteBelow
    (s := univ) (t := (univ : Finset V).powersetCard 4) (fun w s => s ⊆ G.neighborFinset w)
  simp only [hr,card_powersetCard,card_neighborFinset_eq_degree] at he
  exact he

/-- Four-set incidence inequality with the matching correction. -/
theorem degree_bound (h : ¬ HasTwoEdgeDisjointCyclesSameVertexSet G) :
    (∑ v, (G.degree v).choose 4) + markedCount G ≤ 3 * (Fintype.card V).choose 4 := by
  classical
  rw [incidences]
  have he : (∑ s ∈ (univ : Finset V).powersetCard 4, ((common G s).card +
      (if Marked G s then 1 else 0))) ≤
      ∑ _s ∈ (univ : Finset V).powersetCard 4, 3 := by
    apply sum_le_sum
    intro s hs
    split
    · next hm => have hh := marked_bound h hm; omega
    · simpa using common_bound h (mem_powersetCard.mp hs).2
  simpa only [sum_add_distrib,sum_boole,Nat.cast_id,markedCount,sum_const,
    card_powersetCard,card_univ,smul_eq_mul, Nat.mul_comm] using he
end Finite

lemma binomial_segment (l k : ℕ) :
    l.choose 4 + k * l.choose 3 ≤ (l + k).choose 4 ∧
    (l + k).choose 4 ≤ l.choose 4 + k * (l + k).choose 3 := by
  induction k with
  | zero => simp
  | succ k ih =>
    have h₁ := Nat.choose_le_choose 3 (show l ≤ l + k by omega)
    have h₂ := Nat.choose_le_choose 3 (show l + k ≤ l + k + 1 by omega)
    have h₃ := Nat.mul_le_mul_left k h₂
    rw [← Nat.add_assoc, Nat.choose_succ_succ (l+k) 3, Nat.succ_mul, Nat.succ_mul]
    simp only [show Nat.succ 3 = 4 by rfl]
    omega

lemma tangent (d r : ℕ) :
    d * r.choose 3 + r.choose 4 ≤ d.choose 4 + r * r.choose 3 := by
  rcases Nat.le_total d r with h|h
  · obtain ⟨k,rfl⟩ := Nat.exists_eq_add_of_le h
    rw [Nat.add_mul]
    have h' := (binomial_segment d k).2
    omega
  · obtain ⟨k,rfl⟩ := Nat.exists_eq_add_of_le h
    rw [Nat.add_mul]
    have h' := (binomial_segment r k).1
    omega

/-- An edge-count upper bound for every integral choice of the slope parameter. -/
theorem edge_bound [Fintype V] [DecidableEq V] [DecidableRel G.Adj]
    (h : ¬ HasTwoEdgeDisjointCyclesSameVertexSet G) (r : ℕ) :
    2 * G.edgeFinset.card * r.choose 3 + Fintype.card V * r.choose 4 + markedCount G ≤
      3 * (Fintype.card V).choose 4 + Fintype.card V * (r * r.choose 3) := by
  have ht := Finset.sum_le_sum (s := univ) (fun v _ => tangent (G.degree v) r)
  rw [sum_add_distrib,sum_add_distrib,← Finset.sum_mul,
    G.sum_degrees_eq_twice_card_edges,sum_const,sum_const,card_univ,smul_eq_mul,smul_eq_mul] at ht
  have hh := degree_bound h
  omega

#print axioms pair_of_hamiltonian
#print axioms no_K44
#print axioms marked_bound
#print axioms degree_bound
#print axioms edge_bound
end Erdos585
