/- Apache-2.0. Index the added edges by route and position. The two
   endpoint lists are obtained by prepending x and appending y. -/
import Swap
namespace Erdos585.Weave
open Finset Switching Wiring Router
variable {V I J : Type} {l r : I ↪ V} {x y : J ↪ V}
    {U D : Finset V} {N : ℕ} {ω : J → Fin (N+1) → I}

private lemma route_coordinates (hsep : ∀ i j, l i ≠ r j)
    (hu : ∀ v, v ∈ U ↔ (∃ i, l i = v) ∨ ∃ i, r i = v)
    (hd : Disjoint D U)
    (hde : ∀ v, v ∈ D ↔ (∃ i, x i = v) ∨ ∃ i, y i = v)
    (hne : ∀ i j, x i ≠ y j)
    (hinj : ∀ j k t s, ω j t = ω k s → j = k ∧ t = s) :
    ∃ f g : J × Fin (N+2) ↪ V, (∀ i j, f i ≠ g j) ∧
      (∀ j, f (j,0) = x j) ∧ (∀ j t, f (j,t.succ) = r (ω j t)) ∧
      (∀ j, g (j,Fin.last (N+1)) = y j) ∧ (∀ j t, g (j,t.castSucc) = l (ω j t)) := by
  have hx (j) : x j ∈ D := (hde _).mpr (.inl ⟨j,rfl⟩)
  have hy (j) : y j ∈ D := (hde _).mpr (.inr ⟨j,rfl⟩)
  have hl (i) : l i ∈ U := (hu _).mpr (.inl ⟨i,rfl⟩)
  have hr (i) : r i ∈ U := (hu _).mpr (.inr ⟨i,rfl⟩)
  have apart {a b : V} (ha : a ∈ D) (hb : b ∈ U) : a ≠ b :=
    fun e => disjoint_left.mp hd ha (e.symm ▸ hb)
  let f : J × Fin (N+2) → V :=
    fun p => Fin.cons (α := fun _ => V) (x p.1) (fun t => r (ω p.1 t)) p.2
  let g : J × Fin (N+2) → V :=
    fun p => Fin.snoc (α := fun _ => V) (fun t => l (ω p.1 t)) (y p.1) p.2
  have f₀ (j) : f (j,0) = x j := by simp [f]
  have f₁ (j) (t : Fin (N+1)) : f (j,t.succ) = r (ω j t) := by simp [f]
  have g₀ (j) : g (j,Fin.last (N+1)) = y j := by simp [g]
  have g₁ (j) (t : Fin (N+1)) : g (j,t.castSucc) = l (ω j t) := by simp [g]
  have hf : Function.Injective f := by
    rintro ⟨j,t⟩ ⟨k,s⟩ e
    cases t using Fin.cases <;> cases s using Fin.cases <;> simp only [f₀,f₁] at e
    · rw [x.injective e]
    · exact (apart (hx _) (hr _) e).elim
    · exact (apart (hx _) (hr _) e.symm).elim
    · obtain ⟨rfl,rfl⟩ := hinj _ _ _ _ (r.injective e)
      rfl
  have hg : Function.Injective g := by
    rintro ⟨j,t⟩ ⟨k,s⟩ e
    cases t using Fin.lastCases <;> cases s using Fin.lastCases <;> simp only [g₀,g₁] at e
    · rw [y.injective e]
    · exact (apart (hy _) (hl _) e).elim
    · exact (apart (hy _) (hl _) e.symm).elim
    · obtain ⟨rfl,rfl⟩ := hinj _ _ _ _ (l.injective e)
      rfl
  refine ⟨⟨f,hf⟩,⟨g,hg⟩,?_,f₀,f₁,g₀,g₁⟩
  rintro ⟨j,t⟩ ⟨k,s⟩
  change f (j,t) ≠ g (k,s)
  cases t using Fin.cases <;> cases s using Fin.lastCases <;> simp only [f₀,f₁,g₀,g₁]
  · exact hne _ _
  · exact apart (hx _) (hl _)
  · exact (apart (hy _) (hr _)).symm
  · exact (hsep _ _).symm

variable [DecidableEq V] [Fintype J] {A : Finset I}

theorem route_edges (hsep : ∀ i j, l i ≠ r j)
    (hu : ∀ v, v ∈ U ↔ (∃ i, l i = v) ∨ ∃ i, r i = v)
    (hd : Disjoint D U)
    (hde : ∀ v, v ∈ D ↔ (∃ i, x i = v) ∨ ∃ i, y i = v)
    (hne : ∀ i j, x i ≠ y j)
    (hinj : ∀ j k t s, ω j t = ω k s → j = k ∧ t = s)
    (hA : ∀ i, i ∈ A ↔ ∃ j t, ω j t = i) :
    ∃ M : Ed V, Pairs (D ∪ A.image l ∪ A.image r) M ∧
      ∀ e ∈ M, ∃ j, e = s(x j,l (ω j 0)) ∨ e = s(r (ω j (Fin.last N)),y j) ∨
        ∃ t : Fin N, e = s(r (ω j t.castSucc),l (ω j t.succ)) := by
  obtain ⟨f,g,hfg,f₀,f₁,g₀,g₁⟩ := route_coordinates hsep hu hd hde hne hinj
  have eq : ExpCut.ends f g univ = D ∪ A.image l ∪ A.image r := by
    ext v
    simp only [ExpCut.ends,mem_union,mem_image,mem_univ,true_and,hA,hde]
    constructor
    · rintro (⟨⟨j,t⟩,rfl⟩|⟨⟨j,t⟩,rfl⟩)
      · cases t using Fin.cases with
        | zero => exact .inl (.inl (.inl ⟨j,(f₀ _).symm⟩))
        | succ t => exact .inr ⟨_,⟨j,t,rfl⟩,(f₁ _ _).symm⟩
      · cases t using Fin.lastCases with
        | last => exact .inl (.inl (.inr ⟨j,(g₀ _).symm⟩))
        | cast t => exact .inl (.inr ⟨_,⟨j,t,rfl⟩,(g₁ _ _).symm⟩)
    · rintro (((⟨j,rfl⟩|⟨j,rfl⟩)|⟨_,⟨j,t,rfl⟩,rfl⟩)|⟨_,⟨j,t,rfl⟩,rfl⟩)
      · exact .inl ⟨_,f₀ j⟩
      · exact .inr ⟨_,g₀ j⟩
      · exact .inr ⟨_,g₁ j t⟩
      · exact .inl ⟨_,f₁ j t⟩
  have hpair := sides_pairs hfg univ
  rw [eq] at hpair
  refine ⟨_,hpair,?_⟩
  intro e he
  obtain ⟨⟨j,t⟩,_,rfl⟩ := mem_image.mp he
  refine ⟨j,?_⟩
  cases t using Fin.cases with
  | zero =>
    left
    rw [f₀,show (0 : Fin (N+2)) = (0 : Fin (N+1)).castSucc from rfl,g₁]
  | succ t =>
    right
    rw [f₁]
    cases t using Fin.lastCases with
    | last =>
      left
      rw [show (Fin.last N).succ = Fin.last (N+1) from rfl,g₀]
    | cast t =>
      exact .inr ⟨t,by rw [show t.castSucc.succ = t.succ.castSucc from rfl,g₁]⟩

#print axioms route_edges
end Erdos585.Weave
