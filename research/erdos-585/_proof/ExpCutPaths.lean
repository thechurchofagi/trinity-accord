/- Apache-2.0. Optional cuts on an ordered family of matching edges.
   Keep every full block of length L and leave its short remainder alone.
   Every window of 2L consecutive slots contains one full block. -/
import ExpCutOptional
namespace Erdos585.ExpCut
open Finset
noncomputable section
variable {J E K V : Type} [Fintype J] [DecidableEq J] [DecidableEq E]
    [Fintype V] [DecidableEq V] {L : ℕ} {T : ℝ}

abbrev Group (n : J → ℕ) (L : ℕ) := Σ i : J, Fin (n i / L)

def block (n : J → ℕ) (L : ℕ) (e : J → ℕ → E) (q : Group n L) : Finset E :=
  (range L).image (fun r => e q.1 (q.2.val * L + r))

variable {n : J → ℕ} {e : J → ℕ → E}

omit [Fintype J] [DecidableEq J] in
private lemma slot_lt (q : Group n L) {r : ℕ} (hr : r < L) :
    q.2.val * L + r < n q.1 := by
  have h := (Nat.mul_le_mul_right L (show q.2.val + 1 ≤ n q.1 / L from q.2.isLt)).trans
    (Nat.div_mul_le_self _ _)
  rw [Nat.succ_mul] at h
  omega

omit [Fintype J] [DecidableEq J] in
private lemma block_size
    (hi : ∀ i j s t, s < n i → t < n j → e i s = e j t → i = j ∧ s = t)
    (q : Group n L) : L ≤ (block n L e q).card := by
  unfold block
  rw [card_image_of_injOn,card_range]
  intro s hs t ht he
  exact Nat.add_left_cancel (hi _ _ _ _ (slot_lt q (mem_range.mp hs))
    (slot_lt q (mem_range.mp ht)) he).2

omit [Fintype J] [DecidableEq J] in
private lemma block_disjoint
    (hi : ∀ i j s t, s < n i → t < n j → e i s = e j t → i = j ∧ s = t)
    (q q' : Group n L) (hne : q ≠ q') :
    Disjoint (block n L e q) (block n L e q') := by
  apply disjoint_left.mpr
  intro u hu hu'
  obtain ⟨s,hs,rfl⟩ := mem_image.mp hu
  obtain ⟨t,ht,he⟩ := mem_image.mp hu'
  rw [mem_range] at hs ht
  obtain ⟨h₁,h₂⟩ := hi _ _ _ _ (slot_lt q hs) (slot_lt q' ht) he.symm
  have h₃ : q.2.val = q'.2.val := by
    rcases lt_trichotomy q.2.val q'.2.val with h|h|h
    · have := Nat.mul_le_mul_right L h
      rw [Nat.succ_mul] at this
      omega
    · exact h
    · have := Nat.mul_le_mul_right L h
      rw [Nat.succ_mul] at this
      omega
  apply hne
  obtain ⟨i,r⟩ := q
  obtain ⟨j,r'⟩ := q'
  change i = j at h₁
  subst j
  rw [show r = r' from Fin.ext h₃]

omit [Fintype J] [DecidableEq J] in
private lemma hit_window (hL : 0 < L) {D : Finset E}
    (hh : ∀ q, (D ∩ block n L e q).card = 1) (i : J) (s : ℕ) (hs : s+2*L ≤ n i) :
    ∃ t, s ≤ t ∧ t < s+2*L ∧ e i t ∈ D := by
  have hlo : s < (s/L+1)*L := by
    by_contra! hn
    have := (Nat.le_div_iff_mul_le hL).mpr hn
    omega
  have hhi : (s/L+1+1)*L ≤ s+2*L := by
    rw [Nat.succ_mul,Nat.succ_mul]
    have := Nat.div_mul_le_self s L
    omega
  have hk : s/L+1 < n i / L := (Nat.le_div_iff_mul_le hL).mpr (hhi.trans hs)
  obtain ⟨u,hu⟩ := card_pos.mp (show 0 < (D ∩ block n L e ⟨i,⟨_,hk⟩⟩).card by rw [hh]; decide)
  obtain ⟨hd,hb⟩ := mem_inter.mp hu
  obtain ⟨r,hr,rfl⟩ := mem_image.mp hb
  rw [mem_range] at hr
  rw [Nat.succ_mul] at hhi
  exact ⟨(s/L+1)*L + r,by omega,by omega,hd⟩

theorem cut_paths (l r : E ↪ V) (hsep : ∀ i j, l i ≠ r j)
    (n : J → ℕ) (e : J → ℕ → E)
    (hi : ∀ i j s t, s < n i → t < n j → e i s = e j t → i = j ∧ s = t)
    (hL : 0 < L) (tests : Finset K) (W : K → V → ℝ) (B : K → ℝ)
    (hb : ∀ k ∈ tests, 0 ≤ B k) (hw : ∀ k ∈ tests, ∀ v, 0 ≤ W k v ∧ W k v ≤ B k)
    (ht : 2 ≤ T) (hn : (tests.card:ℝ) ≤ 2 * Real.exp T) :
    ∃ D : Finset E, (∀ u ∈ D, ∃ i t, t < n i ∧ e i t = u) ∧
      (∀ q, (D ∩ block n L e q).card = 1) ∧
      (∀ i s, s+2*L ≤ n i → ∃ t, s ≤ t ∧ t < s+2*L ∧ e i t ∈ D) ∧
      ∀ k ∈ tests, ∑ v ∈ ends l r D, W k v ≤ 2 * (∑ v, W k v) / L + 2*T^2*B k := by
  obtain ⟨D,hD,_,hh,hcost⟩ := optional_cuts l r hsep hL (block_size hi) (block_disjoint hi)
    tests W B hb hw (test_budget ht hn)
  refine ⟨D,?_,hh,hit_window hL hh,hcost⟩
  intro u hu
  obtain ⟨q,_,hq⟩ := mem_biUnion.mp (hD hu)
  obtain ⟨s,hs,he⟩ := mem_image.mp hq
  exact ⟨q.1,_,slot_lt q (mem_range.mp hs),he⟩

#print axioms cut_paths
end
end Erdos585.ExpCut
