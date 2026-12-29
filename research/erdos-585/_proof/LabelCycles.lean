/- Apache-2.0. Hit the label supports of all short cycles with a
   forbidden transition. The test is run on the original incidence graph. -/
import Incidence
namespace Erdos585.Dense
open Finset SimpleGraph Common
variable {V B : Type*} [DecidableEq V] [DecidableEq B] {X Y Z : Finset V}
  {N M : V → Finset V} {b : V → V → B} {g : ℕ} {bad : Finset (Finset V)}

def labels (Y : Finset V) (N : V → Finset V) (x : V) := Y.filter fun y => x ∈ N y

def valOf (X Y : Finset V) : (↥X ⊕ ↥Y) → V := Sum.elim Subtype.val Subtype.val

def tag (X Y : Finset V) (b : V → V → B) (i j : ↥X ⊕ ↥Y) : B :=
  b (valOf X Y i) (valOf X Y j)

/-- It is sufficient to hit a subset of the labels of each violation.
    Singletons can also discard labels whose blocks are too large. -/
structure Screen (X Y : Finset V) (N : V → Finset V) (b : V → V → B)
    (bad : Finset (Finset V)) (g : ℕ) : Prop where
  valid : ∀ S ∈ bad, S ⊆ Y ∧ S.Nonempty
  cap : ∀ y ∈ Y, {y} ∉ bad → ∀ j, #((N y).filter fun x => b y x = j) ≤ 4
  hits : ∀ v, isRight X Y v →
    ∀ p : (incidence X Y (labels Y N)).Walk v v, p.IsCycle → p.length ≤ g →
    ∀ a z, s(v,a) ∈ p.edges → s(v,z) ∈ p.edges → tag X Y b v a ≠ tag X Y b v z →
    ∃ S ∈ bad, ∀ y ∈ S, ∃ hy : y ∈ Y, Sum.inr (⟨y,hy⟩ : ↥Y) ∈ p.support

private def keep (hz : Z ⊆ Y) (hm : ∀ x ∈ X, M x ⊆ labels Z N x) :
    incidence X Z M →g incidence X Y (labels Y N) where
  toFun := Sum.map id (fun y => ⟨y.val,hz y.property⟩)
  map_rel' := by
    rintro (x|y) (u|v) h
    · exact False.elim h
    · exact mem_filter.mpr ⟨hz v.property,(mem_filter.mp (hm x x.property h)).2⟩
    · exact mem_filter.mpr ⟨hz y.property,(mem_filter.mp (hm u u.property h)).2⟩
    · exact False.elim h

theorem Screen.cycles (s : Screen X Y N b bad g)
    (hz : Z ⊆ Y) (hm : ∀ x ∈ X, M x ⊆ labels Z N x)
    (ha : ∀ A ∈ bad, ¬ A ⊆ Z) :
    Cycles (incidence X Z M) (isRight X Z) (tag X Z b) g := by
  let f := keep hz hm
  have hi : Function.Injective f := by
    rintro (x|y) (u|v) h
    · exact congrArg Sum.inl (Sum.inl.inj h)
    · cases h
    · cases h
    · exact congrArg Sum.inr (Subtype.ext (congrArg (valOf X Y) h))
  have he (u) : valOf X Y (f u) = valOf X Z u := by cases u <;> rfl
  intro v hv p hp hl a z h₁ h₂
  by_contra hn
  have hr : isRight X Y (f v) := by cases v <;> exact hv
  have hne : tag X Y b (f v) (f a) ≠ tag X Y b (f v) (f z) := by
    simp only [tag,he]
    exact hn
  obtain ⟨S,hs,ht⟩ := s.hits _ hr (p.map f) (hp.map hi) (by simpa using hl) (f a) (f z)
    (by rw [Walk.edges_map]; exact List.mem_map.mpr ⟨_,h₁,rfl⟩)
    (by rw [Walk.edges_map]; exact List.mem_map.mpr ⟨_,h₂,rfl⟩) hne
  apply ha S hs
  intro y hy
  obtain ⟨hY,hpY⟩ := ht y hy
  rw [Walk.support_map] at hpY
  obtain ⟨x,_,hxy⟩ := List.mem_map.mp hpY
  cases x with
  | inl u => cases hxy
  | inr u =>
    have ee : u.val = y := congrArg Subtype.val (Sum.inr.inj hxy)
    exact ee ▸ u.property

theorem Screen.blocks (s : Screen X Y N b bad g)
    (hz : Z ⊆ Y) (hm : ∀ x ∈ X, M x ⊆ labels Z N x)
    (ha : ∀ A ∈ bad, ¬ A ⊆ Z) [DecidableRel (incidence X Z M).Adj] :
    ∀ v, isRight X Z v → ∀ j, #(((incidence X Z M).neighborFinset v).filter
      fun u => tag X Z b v u = j) ≤ 4 := by
  rintro (x|y) hy j
  · exact False.elim hy
  have h := s.cap y.val (hz y.property) (fun h => ha _ h (singleton_subset_iff.mpr y.property)) j
  apply le_trans _ h
  apply card_le_card_of_injOn (valOf X Z)
  · rintro (x|v) hu
    · obtain ⟨he,hj⟩ := mem_filter.mp hu
      have hx : y.val ∈ M x.val := (mem_neighborFinset _ _ _).mp he
      exact mem_filter.mpr ⟨(mem_filter.mp (hm x x.property hx)).2,hj⟩
    · exact False.elim ((mem_neighborFinset _ _ _).mp (mem_filter.mp hu).1)
  · rintro (x|v) hx (u|w) hu hv
    · exact congrArg Sum.inl (Subtype.ext hv)
    · exact False.elim ((mem_neighborFinset _ _ _).mp (mem_filter.mp hu).1)
    · exact False.elim ((mem_neighborFinset _ _ _).mp (mem_filter.mp hx).1)
    · exact False.elim ((mem_neighborFinset _ _ _).mp (mem_filter.mp hx).1)

#print axioms Screen.cycles
#print axioms Screen.blocks
end Erdos585.Dense
