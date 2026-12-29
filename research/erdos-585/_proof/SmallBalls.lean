/- Apache-2.0. Ball degeneracy as a sufficient condition for EdgeInput.
   A vertex with few remaining neighbours is removed at each step.
   Assigning extra transition mass towards those neighbours pays for the
   two orientations of every closed trail. -/
import SmallWalk

namespace Erdos585.Dense.Small
open SimpleGraph Finset
noncomputable section
variable {V : Type} [Fintype V] [DecidableEq V] {J : SimpleGraph V} [DecidableRel J.Adj]
    {q b g h : ℕ}

def ball (J : SimpleGraph V) (g : ℕ) (v : V) : Finset V := by
  classical
  exact univ.filter (NearRoot J v g)

omit [DecidableEq V] [DecidableRel J.Adj] in
lemma ball_mem {v u : V} : u ∈ ball J g v ↔ NearRoot J v g u := by
  classical
  simp [ball]

def SparseBalls (J : SimpleGraph V) [DecidableRel J.Adj] (g b : ℕ) :=
  ∀ v, ∀ A ⊆ ball J g v, A.Nonempty →
    ∃ u ∈ A, #(J.neighborFinset u ∩ A) ≤ b

theorem direct (hs : SparseBalls J g b) (v : V) :
    ∃ f : V → Finset V, (∀ x, (f x).card ≤ b) ∧
      ∀ x ∈ ball J g v, ∀ y ∈ ball J g v, J.Adj x y → y ∈ f x ∨ x ∈ f y := by
  suffices ∀ A ⊆ ball J g v, ∃ f : V → Finset V,
      (∀ x, (f x).card ≤ b) ∧ ∀ x ∈ A, ∀ y ∈ A, J.Adj x y → y ∈ f x ∨ x ∈ f y from
    this _ Subset.rfl
  intro A
  induction A using Finset.strongInductionOn with
  | _ A ih =>
    intro ha
    by_cases hne : A.Nonempty
    · obtain ⟨u,hu,hd⟩ := hs v A ha hne
      obtain ⟨f,hf,hc⟩ := ih (A.erase u) (erase_ssubset hu) ((erase_subset u A).trans ha)
      refine ⟨fun x => if x = u then J.neighborFinset u ∩ A else f x,?_,?_⟩
      · intro x
        dsimp only
        split
        · exact hd
        · exact hf x
      · intro x hx y hy hxy
        by_cases hxu : x = u
        · subst x
          exact .inl (by simpa using And.intro hxy hy)
        by_cases hyu : y = u
        · subst y
          exact .inr (by simpa using And.intro hxy.symm hx)
        simp only [ite_eq_right hxu,ite_eq_right hyu]
        exact hc x (mem_erase.mpr ⟨hxu,hx⟩) y (mem_erase.mpr ⟨hyu,hy⟩) hxy
    · rw [not_nonempty_iff_eq_empty.mp hne]
      exact ⟨fun _ => ∅,by simp,by simp⟩

theorem tilt_of_balls (hs : SparseBalls J g b) (hd : ∀ x, J.degree x ≤ q)
    (hq : 0 < q) (hc : 16*h^2*b ≤ q) : Tilt J g ((h:ℝ)/q) := by
  have hq' : (0:ℝ) < q := by exact_mod_cast hq
  have hc' : 16*(h:ℝ)^2*b ≤ q := by exact_mod_cast hc
  intro v
  obtain ⟨f,hf,he⟩ := direct hs v
  let t (x y : V) : ℝ := (1 + (if y ∈ f x then 16*(h:ℝ)^2 else 0)) / (4*q)
  have ht (x y) : (1:ℝ)/(4*q) ≤ t x y := by
    apply div_le_div_of_nonneg_right _ (by positivity)
    exact le_add_of_nonneg_right (by split <;> positivity)
  have hn (x y) : 0 ≤ t x y := (by positivity : (0:ℝ) ≤ 1/(4*q)).trans (ht x y)
  have out (x y) (hx : y ∈ f x) : ((h:ℝ)/q)^2 ≤ t x y * t y x := by
    have h₁ : 16*(h:ℝ)^2 / (4*q) ≤ t x y := by
      unfold t
      rw [ite_eq_left hx]
      apply div_le_div_of_nonneg_right _ (by positivity)
      exact le_add_of_nonneg_left (by norm_num)
    apply le_trans _ (mul_le_mul h₁ (ht y x) (by positivity) (hn x y))
    field_simp
    nlinarith
  refine ⟨t,hn,?_,?_⟩
  · intro x
    let N := J.neighborFinset x
    have hl : ((N.filter (· ∈ f x)).card:ℝ) ≤ b := by
      exact_mod_cast (card_le_card (show N.filter (· ∈ f x) ⊆ f x from fun _ h =>
        (mem_filter.mp h).2)).trans (hf x)
    have hd' : (N.card:ℝ) ≤ q := by
      exact_mod_cast (show N.card ≤ q by simpa [N] using hd x)
    unfold t
    rw [← sum_div, sum_add_distrib, ← sum_filter, sum_const,sum_const,nsmul_eq_mul,
      nsmul_eq_mul,div_le_iff₀ (by positivity)]
    change (N.card:ℝ) * 1 + ((N.filter (· ∈ f x)).card:ℝ) * (16 * (h:ℝ)^2) ≤ _
    linarith only [hd',hc',mul_le_mul_of_nonneg_right hl (by positivity : (0:ℝ) ≤ 16*(h:ℝ)^2)]
  · intro x y hx hy hxy
    rcases he x (ball_mem.mpr hx) y (ball_mem.mpr hy) hxy with hi|hi
    · exact out x y hi
    · rw [mul_comm]; exact out y x hi

theorem edge_input_of_balls {W : Type} {G : SimpleGraph W} [Nonempty V] {T : ℝ}
    (hj : J ⊑ G) (hsize : (Fintype.card V:ℝ) ≤ Real.exp T)
    (r : V → Prop) (hbip : ∀ u v, J.Adj u v → (r u ↔ ¬r v))
    (hh : h ≤ q) (hr : J.IsRegularOfDegree q)
    (hs : SparseBalls J g b) (hq : 0 < q) (hc : 16*h^2*b ≤ q) :
    EdgeInput G h T g := by
  obtain ⟨bad,h₁,h₂,h₃⟩ := bad_budget (by positivity)
    (tilt_of_balls hs (fun x => (hr.degree_eq x).le) hq hc)
  exact ⟨V,inferInstance,inferInstance,inferInstance,J,inferInstance,r,q,bad,
    hj,hsize,hbip,hh,hr,h₁,h₂,h₃⟩

#print axioms tilt_of_balls
#print axioms edge_input_of_balls
end
end Erdos585.Dense.Small
