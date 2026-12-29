/- Apache-2.0. Quantitative local obstruction if edge extraction fails. -/
import SmallBalls
namespace Erdos585.Dense.Small
open SimpleGraph Finset
noncomputable section
variable {V : Type} [Fintype V] [DecidableEq V] {J : SimpleGraph V} [DecidableRel J.Adj]
    {q g h : ℕ}

theorem ball_size (hd : ∀ u, J.degree u ≤ q) (v : V) (n : ℕ) :
    (ball J n v).card ≤ (q+1)^n := by
  induction n with
  | zero =>
    rw [pow_zero,card_le_one_iff]
    intro u w hu hw
    obtain ⟨p,hp⟩ := ball_mem.mp hu
    obtain ⟨s,hs⟩ := ball_mem.mp hw
    exact (p.eq_of_length_eq_zero (by omega)).symm.trans (s.eq_of_length_eq_zero (by omega))
  | succ n ih =>
    let A := ball J n v
    have ha : ball J (n+1) v ⊆ A ∪ A.biUnion (fun x => J.neighborFinset x) := by
      intro u hu
      obtain ⟨p,hp⟩ := ball_mem.mp hu
      by_cases hl : p.length ≤ n
      · exact mem_union_left _ (ball_mem.mpr ⟨p,hl⟩)
      have hn : ¬p.Nil := by rw [← Walk.length_eq_zero_iff]; omega
      exact mem_union_right _ (mem_biUnion.mpr ⟨p.penultimate,
        ball_mem.mpr ⟨p.dropLast,by rw [Walk.length_dropLast]; omega⟩,
        (J.mem_neighborFinset _ _).mpr (Walk.adj_penultimate hn)⟩)
    have hsum : #(A.biUnion (fun x => J.neighborFinset x)) ≤ A.card*q := by
      apply card_biUnion_le.trans
      exact sum_le_card_nsmul A _ q (fun x _ => by simpa using hd x)
    calc
      _ ≤ #A + #(A.biUnion (fun x => J.neighborFinset x)) := (card_le_card ha).trans (card_union_le _ _)
      _ ≤ #A + #A * q := Nat.add_le_add_left hsum _
      _ = #A * (q+1) := by ring
      _ ≤ _ := by rw [pow_succ]; exact Nat.mul_le_mul_right _ ih

private theorem degree_local (A : Finset V) (x : ↥A) :
    (J.induce (↑A : Set V)).degree x = #(J.neighborFinset x.val ∩ A) := by
  let K := J.induce (↑A : Set V)
  rw [← K.card_neighborFinset_eq_degree]
  apply card_bij (fun y _ => y.val)
  · intro y hy
    exact mem_inter.mpr ⟨(J.mem_neighborFinset _ _).mpr ((K.mem_neighborFinset _ _).mp hy),
      y.property⟩
  · exact fun _ _ _ _ he => Subtype.ext he
  · intro y hy
    obtain ⟨hj,ha⟩ := mem_inter.mp hy
    exact ⟨⟨y,ha⟩,(K.mem_neighborFinset _ _).mpr ((J.mem_neighborFinset _ _).mp hj),rfl⟩

/-- A small bipartite subgraph of controlled ratio of maximum to minimum degree. -/
def LocalDense {W : Type} (G : SimpleGraph W) (q h g : ℕ) : Prop :=
  ∃ (U : Type) (_ : Fintype U) (_ : DecidableEq U) (_ : Nonempty U)
    (K : SimpleGraph U) (_ : DecidableRel K.Adj) (p : U → Prop),
    K ⊑ G ∧ Fintype.card U ≤ (q+1)^g ∧
    (∀ u v, K.Adj u v → (p u ↔ ¬p v)) ∧
    ∀ u, q < K.degree u * (16*h^2) ∧ K.degree u ≤ q

theorem edge_or_local {W : Type} {G : SimpleGraph W} [Nonempty V] {T : ℝ}
    (hj : J ⊑ G) (hsize : (Fintype.card V:ℝ) ≤ Real.exp T)
    (r : V → Prop) (hbip : ∀ u v, J.Adj u v → (r u ↔ ¬r v))
    (hh : h ≤ q) (hr : J.IsRegularOfDegree q) (hpos : 0 < h) (g : ℕ) :
    EdgeInput G h T g ∨ LocalDense G q h g := by
  classical
  by_cases hs : SparseBalls J g (q/(16*h^2))
  · refine .inl (edge_input_of_balls hj hsize r hbip hh hr hs (hpos.trans_le hh) ?_)
    exact Nat.mul_div_le q _
  right
  unfold SparseBalls at hs
  push Not at hs
  obtain ⟨v,A,hs,hne,hd⟩ := hs
  let K := J.induce (↑A : Set V)
  refine ⟨↥A,inferInstance,inferInstance,hne.to_subtype,K,inferInstance,fun x => r x.val,
    (show K ⊑ J from ⟨Copy.induce J (↑A : Set V)⟩).trans hj,?_,fun x y hxy => hbip _ _ hxy,?_⟩
  · rw [Fintype.card_coe]
    exact (card_le_card hs).trans (ball_size (fun x => (hr.degree_eq x).le) v g)
  · intro u
    unfold K
    rw [degree_local]
    refine ⟨(Nat.div_lt_iff_lt_mul (by positivity)).mp (hd u.val u.property),?_⟩
    apply (card_le_card inter_subset_left).trans
    rw [card_neighborFinset_eq_degree,hr.degree_eq]

#print axioms ball_size
#print axioms edge_or_local
end
end Erdos585.Dense.Small
