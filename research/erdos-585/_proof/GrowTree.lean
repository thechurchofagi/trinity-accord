/- Apache-2.0. Simultaneously grow disjoint private trees, reserving
   the final layer in a second vertex pool. -/
import LinkSupply

namespace Erdos585.Link
open Finset SimpleGraph
noncomputable section
variable {V : Type} {S D J Z : Finset V} {b u n : ℕ}

private inductive Branch (f : ↥Z × Fin b ↪ V) (x : V) : V → Prop where
  | root : Branch f x x
  | step {i : ↥Z} (j : Fin b) : Branch f x i.val → Branch f x (f (i,j))

private lemma same_root {f : ↥Z × Fin b ↪ V}
    (hD : Disjoint S D) (hf : ∀ i j, f (i,j) ∈ D)
    {x y z : V} (hx : x ∈ S) (hy : y ∈ S)
    (px : Branch f x z) (py : Branch f y z) : x = y := by
  have inv {w : V} (h : Branch f y w) (i : ↥Z) (j : Fin b)
      (hw : w = f (i,j)) : Branch f y i.val := by
    cases h with
    | root => exact (disjoint_left.mp hD hy (hw ▸ hf i j)).elim
    | @step k l p =>
      obtain ⟨rfl,rfl⟩ := Prod.mk.inj (f.injective hw)
      exact p
  induction px with
  | root =>
    cases py with
    | root => rfl
    | @step i j _ => exact (disjoint_left.mp hD hx (hf i j)).elim
  | @step i j _ ih => exact ih (inv py i j rfl)

private def fork (b n : ℕ) : Fin (b^(n+1)) ≃ Fin (b^n) × Fin b :=
  Fintype.equivOfCardEq (by simp [pow_succ])

private def spread (f : ↥Z × Fin b ↪ V)
    (g : ↥S × Fin (b^n) ↪ V) (hg : ∀ t, g t ∈ Z) :
    ↥S × Fin (b^(n+1)) ↪ V where
  toFun t := f (⟨g (t.1,(fork b n t.2).1), hg _⟩, (fork b n t.2).2)
  inj' := by
    rintro ⟨i,a⟩ ⟨j,c⟩ h
    obtain ⟨h₁,h₂⟩ := Prod.mk.inj (f.injective h)
    obtain ⟨rfl,h₃⟩ := Prod.mk.inj (g.injective (congrArg Subtype.val h₁))
    exact Prod.ext rfl ((fork b n).injective (Prod.ext h₃ h₂))

variable [Fintype V] [DecidableEq V] {H : SimpleGraph V} [DecidableRel H.Adj]

private lemma zone_grow (hn : n ≤ u) : zone H S n ⊆ zone H S u := by
  intro x hx
  obtain ⟨y,hy,he⟩ := mem_biUnion.mp hx
  refine mem_biUnion.mpr ⟨y,hy,?_⟩
  induction hn with
  | refl => exact he
  | step _ ih => exact Energy.grow H _ _ ih

private lemma zone_adj {x y : V} (hx : x ∈ zone H S n) (h : H.Adj x y) :
    y ∈ zone H S (n+1) := by
  obtain ⟨z,hz,he⟩ := mem_biUnion.mp hx
  exact mem_biUnion.mpr ⟨z,hz,Energy.near H he h.symm⟩

theorem grow_tree_length (hu : 0 < u) (hD : Disjoint S D)
    (f g : ↥(zone H S (u-1)) × Fin b ↪ V)
    (hf : ∀ r i, f (r,i) ∈ D ∧ H.Adj r.val (f (r,i)))
    (hg : ∀ r i, g (r,i) ∈ J ∧ H.Adj r.val (g (r,i))) :
    ∃ X : ↥S → Finset V, ∃ leaf : ↥S × Fin (b^u) ↪ V,
      (∀ i, X i ⊆ D ∧ X i ⊆ zone H S u) ∧
      (Set.univ : Set ↥S).PairwiseDisjoint X ∧
      ∀ t, leaf t ∈ J ∧ ∃ p : H.Walk t.1.val (leaf t), p.length = u ∧
        ∀ v ∈ p.support, v = t.1.val ∨ v = leaf t ∨ v ∈ X t.1 := by
  classical
  obtain _ | u := u
  · omega
  let X := fun i : ↥S => (D ∩ zone H S (u+1)).filter (Branch f i.val)
  have hx (i : ↥S) : X i ⊆ D ∧ X i ⊆ zone H S (u+1) :=
    ⟨(filter_subset _ _).trans inter_subset_left, (filter_subset _ _).trans inter_subset_right⟩
  have hp : (Set.univ : Set ↥S).PairwiseDisjoint X := by
    intro i _ j _ hij
    refine disjoint_left.mpr fun z hzi hzj => hij (Subtype.ext ?_)
    exact same_root hD (fun r k => (hf r k).1) i.property j.property
      (mem_filter.mp hzi).2 (mem_filter.mp hzj).2
  have layer (n : ℕ) (hn : n ≤ u) :
      ∃ a : ↥S × Fin (b^n) ↪ V, ∀ t,
        a t ∈ zone H S n ∧ Branch f t.1.val (a t) ∧
        ∃ p : H.Walk t.1.val (a t), p.length = n ∧
          ∀ v ∈ p.support, v = t.1.val ∨ v ∈ X t.1 := by
    induction n with
    | zero =>
      rw [pow_zero]
      refine ⟨⟨fun t => t.1.val, fun _ _ he => Prod.ext (Subtype.ext he) (Subsingleton.elim _ _)⟩,?_⟩
      intro t
      refine ⟨mem_biUnion.mpr ⟨t.1.val,t.1.property,?_⟩, .root, .nil, rfl, ?_⟩
      · rw [Energy.ball,mem_singleton]; rfl
      · simp
    | succ n ih =>
      obtain ⟨a,ha⟩ := ih (by omega)
      have hZ (t) : a t ∈ zone H S u := zone_grow (by omega) (ha t).1
      refine ⟨spread f a hZ,?_⟩
      intro t
      let i := (t.1,(fork b n t.2).1)
      let r : ↥(zone H S u) := ⟨a i,hZ i⟩
      let j := (fork b n t.2).2
      obtain ⟨hz,hb,p,hl,hs⟩ := ha i
      obtain ⟨hd,he⟩ := hf r j
      have hz' : f (r,j) ∈ zone H S (n+1) := zone_adj hz he
      have hb' : Branch f t.1.val (f (r,j)) := .step j hb
      change H.Adj (a i) ((spread f a hZ) t) at he
      refine ⟨hz',hb',p.concat he,by simp [hl],?_⟩
      intro v hv
      rw [Walk.support_concat,List.mem_append,List.mem_singleton] at hv
      rcases hv with h | rfl
      · exact hs _ h
      · exact .inr (mem_filter.mpr ⟨mem_inter.mpr ⟨hd,zone_grow (by omega) hz'⟩,hb'⟩)
  obtain ⟨a,ha⟩ := layer u le_rfl
  refine ⟨X,spread g a (fun t => (ha t).1),hx,hp,?_⟩
  intro t
  let i := (t.1,(fork b u t.2).1)
  let r : ↥(zone H S u) := ⟨a i,(ha i).1⟩
  let j := (fork b u t.2).2
  obtain ⟨_,_,p,hl,hs⟩ := ha i
  obtain ⟨hj,he⟩ := hg r j
  change H.Adj (a i) ((spread g a (fun t => (ha t).1)) t) at he
  refine ⟨hj,p.concat he,by simp [hl],?_⟩
  intro v hv
  rw [Walk.support_concat,List.mem_append,List.mem_singleton] at hv
  rcases hv with h | h
  · exact (hs _ h).imp_right Or.inr
  · exact .inr (.inl h)

theorem grow_tree (hu : 0 < u) (hD : Disjoint S D)
    (f g : ↥(zone H S (u-1)) × Fin b ↪ V)
    (hf : ∀ r i, f (r,i) ∈ D ∧ H.Adj r.val (f (r,i)))
    (hg : ∀ r i, g (r,i) ∈ J ∧ H.Adj r.val (g (r,i))) :
    ∃ X : ↥S → Finset V, ∃ leaf : ↥S × Fin (b^u) ↪ V,
      (∀ i, X i ⊆ D ∧ X i ⊆ zone H S u) ∧
      (Set.univ : Set ↥S).PairwiseDisjoint X ∧
      ∀ t, leaf t ∈ J ∧ ∃ p : H.Walk t.1.val (leaf t),
        ∀ v ∈ p.support, v = t.1.val ∨ v = leaf t ∨ v ∈ X t.1 := by
  obtain ⟨X,leaf,hx,hp,h⟩ := grow_tree_length hu hD f g hf hg
  refine ⟨X,leaf,hx,hp,fun t => ?_⟩
  obtain ⟨hj,p,_,hs⟩ := h t
  exact ⟨hj,p,hs⟩

#print axioms grow_tree
end
end Erdos585.Link
