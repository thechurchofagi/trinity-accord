/- Apache-2.0. Greedy union of near-disjoint perfect matchings. -/
import PetalBound
open Finset
namespace Erdos585.Dense.Petal
variable {V : Type*} [DecidableEq V] {X Y : Finset V} {N : V → Finset V}
  {h j q i : ℕ} {M : Finset (Finset V)}
noncomputable section

private lemma step (hq : 0 < q) (hm : M.Nonempty)
    (ht : ∀ y : V, 1024*q * #(M.filter (fun A => y ∈ A)) ≤ #M)
    {Z : Finset V} (hz : #Z ≤ q*j) :
    ∃ A ∈ M, 1024 * #(Z ∩ A) ≤ j := by
  obtain ⟨A,ha,hmin⟩ := exists_min_image M (fun A => #(Z ∩ A)) hm
  have hu : #M * #(Z ∩ A) ≤ ∑ y ∈ Z, #(M.filter (fun B => y ∈ B)) := by
    calc
      _ ≤ ∑ B ∈ M, #(Z ∩ B) := by
        rw [← smul_eq_mul,← sum_const]
        exact sum_le_sum hmin
      _ = _ := by
        simp_rw [← filter_mem_eq_inter,card_filter]
        rw [sum_comm]
  have hv := Nat.mul_le_mul_left (1024*q) hu
  rw [mul_sum] at hv
  have hh := hv.trans (sum_le_sum (s:=Z) (fun y _ => ht y))
  rw [sum_const,smul_eq_mul] at hh
  refine ⟨A,ha,le_of_mul_le_mul_left ?_ (Nat.mul_pos hq (card_pos.mpr hm))⟩
  calc
    q * #M * (1024 * #(Z ∩ A)) = 1024 * q * (#M * #(Z ∩ A)) := by ac_rfl
    _ ≤ #Z * #M := hh
    _ ≤ q*j * #M := Nat.mul_le_mul_right _ hz
    _ = _ := by ac_rfl

lemma grow (hq : 0 < q) (hm : M.Nonempty)
    (ht : ∀ y : V, 1024*q * #(M.filter (fun A => y ∈ A)) ≤ #M)
    (hmat : ∀ A ∈ M, A ∈ mats Y N j) (i : ℕ) (hi : i ≤ q) :
    ∃ Z ⊆ Y, (∀ y ∈ Z, ∃ A ∈ M, y ∈ A) ∧
      (∀ x, load Z N x ≤ i) ∧ #Z ≤ i*j ∧ 1023*(i*j) ≤ 1024*#Z := by
  induction i with
  | zero => exact ⟨∅,by simp [load]⟩
  | succ i ih =>
    obtain ⟨Z,hz,hz',hl,hc,hlo⟩ := ih (by omega)
    obtain ⟨A,ha,ha'⟩ := step hq hm ht (hc.trans (Nat.mul_le_mul_right j (by omega)))
    obtain ⟨hy,he,hp⟩ := mat_iff.mp (hmat A ha)
    have card := card_union_add_card_inter Z A
    rw [he] at card
    refine ⟨Z ∪ A,union_subset hz hy,?_,?_,?_,?_⟩
    · intro y hy'
      exact (mem_union.mp hy').elim (hz' y) (fun h => ⟨A,ha,h⟩)
    · intro x
      have h1 : load A N x ≤ 1 := by
        apply card_le_one.mpr
        intro u hu v hv
        exact pairwiseDisjoint_iff.mp hp (mem_filter.mp hu).1 (mem_filter.mp hv).1
          ⟨x,mem_inter.mpr ⟨(mem_filter.mp hu).2,(mem_filter.mp hv).2⟩⟩
      unfold load
      rw [filter_union]
      exact (card_union_le _ _).trans (Nat.add_le_add (hl x) h1)
    · rw [Nat.succ_mul i]; omega
    · rw [Nat.succ_mul i]; omega

theorem near_regular (hN : ∀ y ∈ Y, N y ⊆ X ∧ #(N y) = h)
    (hx : X.Nonempty) (hy : Y.Nonempty) (hh : 0 < h) (hq : 0 < q)
    (hs : ∀ x ∈ X, load Y N x ^ (2*h) * X.card ^ (2*h+1) ≤ (Y.card*h)^(2*h+1))
    (hc : (2*(8*h)^h*(1024*q))^2 * #X < #Y*h) :
    ∃ B ⊆ X, B.Nonempty ∧ ∃ Z ⊆ Y, (∀ y ∈ Z, N y ⊆ B) ∧
      (∀ x ∈ B, load Z N x ≤ q) ∧ 1023 * #B * q ≤ 1024 * #Z * h := by
  obtain ⟨B,M,j,hj,hm,hmat,ht⟩ := thin hN hx hy hh hs hc
  obtain ⟨Z,hz,hz',hl,_,hlo⟩ := grow hq hm ht (fun A ha => (hmat A ha).1) q le_rfl
  obtain ⟨A,ha⟩ := hm
  have he := support hN (hmat A ha).1
  rw [(hmat A ha).2] at he
  refine ⟨B,he.1,card_pos.mp (he.2.symm ▸ Nat.mul_pos hj hh),Z,hz,?_,fun x _ => hl x,?_⟩
  · intro y hy'
    obtain ⟨W,hw,hwy⟩ := hz' y hy'
    rw [← (hmat W hw).2]
    exact subset_biUnion_of_mem N hwy
  · rw [he.2]
    exact le_trans (le_of_eq (by ac_rfl : 1023*(j*h)*q = 1023*(q*j)*h))
      (Nat.mul_le_mul_right h hlo)

#print axioms near_regular
end
end Erdos585.Dense.Petal
