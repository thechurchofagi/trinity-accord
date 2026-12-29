/- Apache-2.0. Combine the singleton exclusions for large blocks and
   the label sets of short trails with forbidden closing transitions. -/
import TrailHits
import HeavyBlocks
import Endpoints

namespace Erdos585.Dense
open Finset SimpleGraph

variable {V : Type} [Fintype V] [DecidableEq V] {G : SimpleGraph V}
    {X Y : Finset V} {N : V → Finset V} {h q c D g : ℕ} {T : ℝ}

/-- A uniform labelled family of constant load gives a screen once the
combined weight of its two types of exclusions is small enough. -/
theorem make_screen (hk : ¬K44 ⊑ G) (hv : (Fintype.card V:ℝ) ≤ Real.exp T)
    (hx : X.Nonempty) (hxy : Disjoint X Y)
    (hu : ∀ y ∈ Y, N y ⊆ X ∧ (N y).card = h ∧ ∀ x ∈ N y, G.Adj y x)
    (hr : ∀ x ∈ X, load Y N x = q)
    (hh : 0 < h) (hq : h ≤ q) (hc : 0 < c) (hd : q*h ≤ D*c)
    (hw : (18*(D:ℝ)^3 + (c:ℝ)*∑ i ∈ range (g+1), ((h:ℝ)^2)^i) * ((h:ℝ)/q) ≤ 1/32) :
    LabelInput G h T g := by
  have hfour (A : Finset V) (hA : A.card = 4) : (Y.filter fun y => A ⊆ N y).card ≤ 3 := by
    by_contra! hbig
    obtain ⟨B,hB,hcard⟩ := exists_subset_card_eq
      (show 4 ≤ (Y.filter fun y => A ⊆ N y).card from hbig)
    apply hk
    refine completeBipartiteGraph_isContained_iff.mpr ⟨B,A,by simpa,by simpa,?_⟩
    intro y hy x hax
    obtain ⟨hy',hby⟩ := mem_filter.mp (hB hy)
    exact (hu y hy').2.2 x (hby hax)
  have hN : ∀ y ∈ Y, N y ⊆ X ∧ (N y).card = h :=
    fun y hy => ⟨(hu y hy).1,(hu y hy).2.1⟩
  obtain ⟨b,Z,hz,hsize,hcap,hcode⟩ := petal_heavy_blocks hN hr hc hd hfour
  let p := (h:ℝ)/q
  have hp : 0 ≤ p := by unfold p; positivity
  obtain ⟨R,hR,ht,hcost⟩ := bad_trails hN hr hcode g p hp
  let L := Z.image fun y => ({y} : Finset V)
  refine ⟨hv,X,Y,N,V,inferInstance,b,L ∪ R,q,⟨?_,?_,?_⟩,hx,hxy,hq,hu,hr,?_⟩
  · intro S hS
    rcases mem_union.mp hS with hs|hs
    · obtain ⟨y,hy,rfl⟩ := mem_image.mp hs
      exact ⟨singleton_subset_iff.mpr (hz hy),singleton_nonempty _⟩
    · exact hR S hs
  · intro y hy hs
    exact hcap y hy (fun h => hs (mem_union_left _ (mem_image.mpr ⟨y,h,rfl⟩)))
  · intro v hv' r hr' hl a z ha hz' hne
    obtain ⟨S,hs,hS⟩ := trail_hits ht v hv' r hr' hl a z ha hz' hne
    exact ⟨S,mem_union_right _ hs,hS⟩
  · have hL : ∑ A ∈ L, p^A.card ≤ 18*(X.card:ℝ)*(D:ℝ)^3*p := by
      unfold L
      rw [sum_image singleton_injective.injOn]
      simp only [card_singleton,pow_one,sum_const,nsmul_eq_mul]
      exact mul_le_mul_of_nonneg_right (by exact_mod_cast hsize) hp
    have hq' : 0 < (q:ℝ) := Nat.cast_pos.mpr (hh.trans_le hq)
    have heq : (q:ℝ)*h*p = (h:ℝ)^2 := by
      unfold p
      field_simp
    rw [heq] at hcost
    calc
      ∑ A ∈ L ∪ R, p^A.card ≤ ∑ A ∈ L, p^A.card + ∑ A ∈ R, p^A.card := by
        rw [← sum_union_inter]
        exact le_add_of_nonneg_right (sum_nonneg fun _ _ => pow_nonneg hp _)
      _ ≤ _ := (add_le_add hL hcost).trans (by
        have hb := mul_le_mul_of_nonneg_left hw (Nat.cast_nonneg (α := ℝ) X.card)
        unfold p
        linarith only [hb])

#print axioms make_screen
end Erdos585.Dense
