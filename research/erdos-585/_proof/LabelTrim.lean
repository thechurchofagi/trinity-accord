/- Apache-2.0. Deterministic pruning after sampling labels.
   Delete one representative of each surviving forbidden configuration,
   then thin the remaining incidences separately at each left vertex. -/
import DenseBands
import DenseCount

open Finset
namespace Erdos585.Dense

variable {V : Type*} [DecidableEq V]

/-- One deletion per forbidden set that actually occurs suffices. Labels
    occurring in several forbidden sets need only be removed once. -/
theorem avoid_labels (S : Finset V) (bad : Finset (Finset V))
    (hne : ∀ B ∈ bad, B.Nonempty) :
    ∃ Z : Finset V, Z ⊆ S ∧ (∀ B ∈ bad, ¬ B ⊆ Z) ∧
      S.card ≤ Z.card + (bad.filter (fun B => B ⊆ S)).card := by
  let F := bad.filter (fun B => B ⊆ S)
  have present (B : ↥F) : B.val.Nonempty := hne _ (mem_filter.mp B.property).1
  let pick (B : ↥F) := (present B).choose
  let R := F.attach.image pick
  refine ⟨S \ R,sdiff_subset,?_,?_⟩
  · intro B hb hsub
    let c : ↥F := ⟨B,mem_filter.mpr ⟨hb,hsub.trans sdiff_subset⟩⟩
    have hmem : pick c ∈ B := (present c).choose_spec
    exact (mem_sdiff.mp (hsub hmem)).2 (mem_image_of_mem pick (mem_attach F c))
  · have hcard : R.card ≤ F.card := card_image_le.trans_eq card_attach
    exact card_le_card_sdiff_add_card.trans (Nat.add_le_add_left hcard _)

/-- The integer cap is at least 17h/16 when h ≥ 16. Completing the
    square controls the excess by the deviation before any deletions. -/
lemma cap_bound {h r d : ℕ} (hh : 16 ≤ h) (hd : d ≤ r) :
    (↑(min d (9*h/8)) : ℝ) ≤ (9/8 : ℝ)*h ∧
    (d:ℝ) - (4/(h:ℝ))*((r:ℝ)-h)^2 ≤ ↑(min d (9*h/8)) := by
  have hp : (0:ℝ) < h := by exact_mod_cast (show 0 < h by omega)
  have hlo : 17 * (h:ℝ) ≤ 16 * (↑(9*h/8 : ℕ) : ℝ) := by
    exact_mod_cast (show 17 * h ≤ 16 * (9*h/8) by omega)
  have hhi : 8 * (↑(9*h/8 : ℕ) : ℝ) ≤ 9 * (h:ℝ) := by
    exact_mod_cast (show 8 * (9*h/8) ≤ 9 * h by omega)
  have hsq : (r:ℝ) - 17/16 * h ≤ (4/(h:ℝ))*((r:ℝ)-h)^2 := by
    rw [div_mul_eq_mul_div (4:ℝ) h, le_div_iff₀ hp]
    linarith only [sq_nonneg (8*((r:ℝ)-h) - h)]
  rw [Nat.cast_min]
  refine ⟨(min_le_right _ _).trans (by linarith only [hhi]),
    le_min (sub_le_self _ (by positivity)) ?_⟩
  have hdr : (d:ℝ) ≤ r := Nat.cast_le.mpr hd
  linarith only [hdr,hlo,hsq]

/-- No forbidden set remains. The cost of deleting labels is at most h
    per occurrence, and the further cost of enforcing the degree cap
    depends only on the original loads in S. -/
theorem trim {X S : Finset V} {N : V → Finset V} {h : ℕ}
    (bad : Finset (Finset V)) (hne : ∀ B ∈ bad, B.Nonempty)
    (hn : ∀ y ∈ S, N y ⊆ X ∧ (N y).card = h) (hh : 16 ≤ h) :
    ∃ (Z : Finset V) (M : V → Finset V), Z ⊆ S ∧ (∀ B ∈ bad, ¬ B ⊆ Z) ∧
      (∀ x ∈ X, M x ⊆ Z.filter (fun y => x ∈ N y) ∧ (↑(M x).card : ℝ) ≤ (9/8:ℝ)*h) ∧
      (S.card:ℝ)*h - (↑(bad.filter (fun B => B ⊆ S)).card:ℝ)*h -
        (∑ x ∈ X, (4/(h:ℝ))*((load S N x:ℝ)-h)^2) ≤ ∑ x ∈ X, (↑(M x).card:ℝ) := by
  obtain ⟨Z,hz,havoid,hcost⟩ := avoid_labels S bad hne
  have sel (x : V) : ∃ A ⊆ Z.filter (fun y => x ∈ N y), A.card = min (load Z N x) (9*h/8) :=
    exists_subset_card_eq (min_le_left _ _)
  let M (x : V) := (sel x).choose
  have bounds (x : V) : (↑(M x).card : ℝ) ≤ (9/8:ℝ)*h ∧
      (load Z N x:ℝ) - (4/(h:ℝ))*((load S N x:ℝ)-h)^2 ≤ ↑(M x).card := by
    unfold M
    rw [(sel x).choose_spec.2]
    exact cap_bound hh (load_mono (M := N) (N := N) hz (fun y _ => Subset.refl _) x)
  refine ⟨Z,M,hz,havoid,fun x _ => ⟨(sel x).choose_spec.1,(bounds x).1⟩,?_⟩
  have ht : ∑ x ∈ X, load Z N x = Z.card * h :=
    load_total (fun y hy => hn y (hz hy))
  have hsum := sum_le_sum (s := X) (fun x _ => (bounds x).2)
  rw [sum_sub_distrib, ← Nat.cast_sum, ht, Nat.cast_mul] at hsum
  apply le_trans _ hsum
  refine sub_le_sub ?_ le_rfl
  rw [← sub_mul]
  apply mul_le_mul_of_nonneg_right _ (Nat.cast_nonneg _)
  rw [sub_le_iff_le_add]
  exact_mod_cast hcost

#print axioms avoid_labels
#print axioms trim
end Erdos585.Dense
