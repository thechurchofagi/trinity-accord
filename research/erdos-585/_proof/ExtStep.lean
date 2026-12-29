/- Apache-2.0. Transport a round of sampling back to the same ambient graph. -/
import ExtHalf
namespace Erdos585.Extra
open Common Finset SimpleGraph
noncomputable section
variable {V : Type} [Fintype V] [DecidableEq V]

def Good (H : SimpleGraph V) [DecidableRel H.Adj] (A : Finset V) (d ε C T : ℝ) :=
  A.Nonempty ∧
  (∀ v, (1-ε)*d ≤ (#(H.neighborFinset v ∩ A):ℝ) ∧
    (#(H.neighborFinset v ∩ A):ℝ) ≤ (1+ε)*d) ∧
  ∃ (p : ↥A → Prop) (_ : DecidablePred p),
    (∀ i j : ↥A, H.Adj i.val j.val → (p i ↔ ¬p j)) ∧
    Gap (H.induce (↑A : Set V)) p (C*T^2)

theorem single_round (d C : ℝ) (hd : 2^2000 ≤ 2*d) (hc : 1 ≤ C) :
    ∃ A T₀ : ℝ, 0 < A ∧ 1 ≤ T₀ ∧
    ∀ T : ℝ, T₀ ≤ T → ∀ g : ℕ, A * Real.log T ≤ (g:ℝ) →
    ∀ {V : Type} [Fintype V] [DecidableEq V]
      (H : SimpleGraph V) [DecidableRel H.Adj],
      (Fintype.card V:ℝ) ≤ Real.exp T → Split.NoShort H g →
      (∀ i, (H.degree i:ℝ) ≤ (2*d)^2) →
      ∀ ε : ℝ, (2*d)^(-(1:ℝ)/16) ≤ ε → ε ≤ 1/8 →
      ∀ U : Finset V, Good H U d ε C T →
      ∃ J ⊆ U, Good H J (d/2) (4*ε) (216*C) T := by
  obtain ⟨A,T₀,ha,ht₀,h⟩ := half_ambient d C hd hc
  refine ⟨A,T₀,ha,ht₀,?_⟩
  intro T ht g hg V _ _ H _ hn hcy hcol ε he he' U hU
  obtain ⟨hne,hr,p,inst,hb,hgap⟩ := hU
  let : Nonempty ↥U := hne.to_subtype
  let K := H.induce (↑U : Set V)
  have hsize : (Fintype.card ↥U:ℝ) ≤ Real.exp T := by
    rw [Fintype.card_coe]
    exact (Nat.cast_le.mpr (card_le_univ _)).trans hn
  have hshort : Split.NoShort K g := by
    intro v q hq
    let f : K ↪g H := Embedding.induce (↑U : Set V)
    simpa only [Walk.length_map] using hcy _ (q.map f.toHom) (hq.map f.injective)
  have hrows (v : V) : (1-ε)*d ≤ (#(rows H U v):ℝ) ∧
      (#(rows H U v):ℝ) ≤ (1+ε)*d := by
    rw [row_card]
    exact hr v
  have hdeg (i : ↥U) : (1-ε)*d ≤ (K.degree i:ℝ) ∧ (K.degree i:ℝ) ≤ (1+ε)*d := by
    have h₁ := hrows i.val
    rw [row_self,card_neighborFinset_eq_degree] at h₁
    exact h₁
  obtain ⟨S,hs,hsr,hsg⟩ := h T ht g hg K p hsize hshort hb hgap ε he he' hdeg
    (rows H U) (fun i => ⟨i.val,row_self H U i⟩) hrows
    (fun i => by rw [row_col]; exact hcol i.val)
  refine ⟨S.image Subtype.val,?_,hs.image _,?_,gap_next H U S p hb hsg⟩
  · intro i hi
    obtain ⟨j,_,rfl⟩ := mem_image.mp hi
    exact j.property
  · intro v
    have h₁ := hsr v
    rw [row_next] at h₁
    exact h₁

#print axioms single_round
end
end Erdos585.Extra
