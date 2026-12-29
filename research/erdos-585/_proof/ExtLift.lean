/- Apache-2.0. Ambient row counts and transport of the spectral
   inequality through two nested induced subgraphs. -/
import GrowPoolHalf

namespace Erdos585.Extra
open Common Energy Bands Finset SimpleGraph
noncomputable section
variable {V : Type} [Fintype V] [DecidableEq V]

def rows (H : SimpleGraph V) [DecidableRel H.Adj] (A : Finset V) (v : V) :
    Finset ↥A := univ.filter fun i => H.Adj v i.val

theorem row_card (H : SimpleGraph V) [DecidableRel H.Adj] (A : Finset V) (v : V) :
    #(rows H A v) = #(H.neighborFinset v ∩ A) := by
  rw [← card_image_of_injective _ (Subtype.val_injective (p := fun i => i ∈ A))]
  congr 1
  ext i
  simp only [mem_image,rows,mem_filter,mem_univ,true_and,mem_inter,mem_neighborFinset]
  constructor
  · rintro ⟨j,hj,rfl⟩
    exact ⟨hj,j.property⟩
  · rintro ⟨hi,h⟩
    exact ⟨⟨i,h⟩,hi,rfl⟩

omit [Fintype V] [DecidableEq V] in
theorem row_self (H : SimpleGraph V) [DecidableRel H.Adj] (A : Finset V) (i : ↥A) :
    rows H A i.val = (H.induce (↑A : Set V)).neighborFinset i := by
  ext j
  simp [rows]

theorem row_col (H : SimpleGraph V) [DecidableRel H.Adj] (A : Finset V) (i : ↥A) :
    #(univ.filter fun v => i ∈ rows H A v) = H.degree i.val := by
  rw [← card_neighborFinset_eq_degree]
  congr 1
  ext v
  simpa only [rows,mem_filter,mem_univ,true_and,mem_neighborFinset] using
    (show H.Adj v i.val ↔ H.Adj i.val v from ⟨Adj.symm,Adj.symm⟩)

theorem row_next (H : SimpleGraph V) [DecidableRel H.Adj] (A : Finset V)
    (S : Finset ↥A) (v : V) :
    #((rows H A v) ∩ S) = #(H.neighborFinset v ∩ S.image Subtype.val) := by
  rw [← card_image_of_injective _ (Subtype.val_injective (p := fun i => i ∈ A))]
  congr 1
  ext i
  simp only [mem_image,rows,mem_filter,mem_univ,true_and,mem_inter,mem_neighborFinset]
  constructor
  · rintro ⟨j,⟨hj,hs⟩,rfl⟩
    exact ⟨hj,j,hs,rfl⟩
  · rintro ⟨hi,j,hs,rfl⟩
    exact ⟨j,⟨hi,hs⟩,rfl⟩

private theorem gap_transport {U : Type} [Fintype U] [DecidableEq U]
    (G : SimpleGraph U) [DecidableRel G.Adj]
    (H : SimpleGraph V) [DecidableRel H.Adj]
    (e : U ≃ V) (he : ∀ i j, G.Adj i j ↔ H.Adj (e i) (e j))
    (p : U → Prop) [DecidablePred p] {c : ℝ}
    (hb : ∀ i j, G.Adj i j → (p i ↔ ¬p j)) (hp : Gap G p c) :
    ∃ (p' : V → Prop) (_ : DecidablePred p'),
      (∀ i j, H.Adj i j → (p' i ↔ ¬p' j)) ∧ Gap H p' c := by
  let p' (i) := p (e.symm i)
  let _ : DecidablePred p' := fun _ => inferInstanceAs (Decidable (p _))
  have hb' (i j) (h : H.Adj i j) : p' i ↔ ¬p' j :=
    hb _ _ ((he _ _).mpr (by simpa using h))
  have hr (i) : (G.neighborFinset i).map e.toEmbedding = H.neighborFinset (e i) := by
    ext z
    obtain ⟨j,rfl⟩ := e.surjective z
    simp [he]
  have hd (i) : G.degree i = H.degree (e i) := by
    rw [← card_neighborFinset_eq_degree,← card_neighborFinset_eq_degree,← hr,card_map]
  refine ⟨p',inferInstance,hb',?_⟩
  intro f
  let g := fun i => f (e i)
  obtain ⟨z,hz⟩ := hp g
  have hv : (∑ i, (G.degree i:ℝ)*(g i-z)^2) =
      ∑ j, (H.degree j:ℝ)*(f j-z)^2 := by
    simp_rw [hd]
    exact Equiv.sum_comp e (fun j => (H.degree j:ℝ)*(f j-z)^2)
  have he' : (∑ i : Links G p, (g (leftEnd i)-g (rightEnd i))^2) =
      ∑ j : Links H p', (f (leftEnd j)-f (rightEnd j))^2 := by
    apply mul_left_cancel₀ (show (2:ℝ) ≠ 0 by norm_num)
    rw [← energy_twice G p hb,← energy_twice H p' hb',
      ← Equiv.sum_comp e (fun j => ∑ v ∈ H.neighborFinset j, (f j-f v)^2)]
    apply sum_congr rfl
    intro i _
    rw [← hr,sum_map]
    rfl
  rw [hv,he'] at hz
  exact ⟨z,hz⟩

omit [Fintype V] in
theorem gap_next (H : SimpleGraph V) [DecidableRel H.Adj] (A : Finset V)
    (S : Finset ↥A) (p : ↥A → Prop) [DecidablePred p] {c : ℝ}
    (hb : ∀ i j : ↥A, H.Adj i.val j.val → (p i ↔ ¬p j))
    (hp : Gap ((H.induce (↑A : Set V)).induce (↑S : Set ↥A)) (fun i => p i.val) c) :
    let J := S.image Subtype.val
    ∃ (p' : ↥J → Prop) (_ : DecidablePred p'),
      (∀ i j : ↥J, H.Adj i.val j.val → (p' i ↔ ¬p' j)) ∧
        Gap (H.induce (↑J : Set V)) p' c := by
  intro J
  let f (i : ↥S) : ↥J := ⟨i.val.val,mem_image_of_mem _ i.property⟩
  have hf : Function.Bijective f := by
    constructor
    · intro i j h
      exact Subtype.ext (Subtype.ext (congrArg (fun z : ↥J => z.val) h))
    · intro j
      obtain ⟨i,hi,h⟩ := mem_image.mp j.property
      exact ⟨⟨i,hi⟩,Subtype.ext h⟩
  let e := Equiv.ofBijective f hf
  exact gap_transport ((H.induce (↑A : Set V)).induce (↑S : Set ↥A))
    (H.induce (↑J : Set V)) e (fun _ _ => Iff.rfl) (fun i => p i.val)
    (fun i j => hb i.val j.val) hp

#print axioms row_card
#print axioms row_self
#print axioms row_col
#print axioms row_next
#print axioms gap_next
end
end Erdos585.Extra
