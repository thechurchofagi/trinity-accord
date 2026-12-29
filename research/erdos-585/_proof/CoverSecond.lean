/- Apache-2.0. The second path cover of Lemma 6.2. Split the true endpoints
   into disjoint classes and count them in every required ball. -/
import CoverFirst
namespace Erdos585.Switching
open SimpleGraph Finset Common Bands
noncomputable section
variable {V : Type} [Fintype V] [DecidableEq V] {H : SimpleGraph V}
    [DecidableRel H.Adj] {d T C : ℝ} {g u : ℕ}


variable {I : Type} [Fintype I] [DecidableEq I] {l r : I ↪ V} {law : Equiv.Perm I → ℝ}
    {A s : ℕ} {K δ : ℝ}

def BallCover (H : SimpleGraph V) [DecidableRel H.Adj] (l r : I ↪ V)
    (σ : Equiv.Perm I) (Z : Finset I) (K : ℝ) (u : ℕ) : Prop :=
  CoverWitness H l r σ Z ⌈K^500000⌉₊ (10000000000*u) (4002*u) ∧
  ∃ X Y : Finset V, Disjoint X Y ∧ X ∪ Y = ExpCut.ends l (σ.toEmbedding.trans r) Z ∧
    (∀ v, (#(X ∩ Energy.ball H v (2*100000*u)):ℝ) ≤ K^25000) ∧
    (∀ v, (#(Y ∩ Energy.ball H v (2*10000000*u)):ℝ) ≤ K^2500000)

omit [DecidableEq I] [Fintype I] [Fintype V] in
lemma ends_disjoint {σ : Equiv.Perm I} {Z Y : Finset I}
    (hs : ∀ i j, l i ≠ r j) (hd : Disjoint Z Y) :
    Disjoint (ExpCut.ends l (σ.toEmbedding.trans r) Z)
      (ExpCut.ends l (σ.toEmbedding.trans r) Y) := by
  apply Finset.disjoint_left.mpr
  intro x hx hy
  simp only [ExpCut.ends,mem_union,mem_image,Function.Embedding.trans_apply,
    Equiv.toEmbedding_apply] at hx hy
  rcases hx with ⟨i,hi,rfl⟩|⟨i,hi,rfl⟩ <;> rcases hy with ⟨j,hj,hj'⟩|⟨j,hj,hj'⟩
  · exact Finset.disjoint_left.mp hd hi (l.injective hj' ▸ hj)
  · exact hs _ _ hj'.symm
  · exact hs _ _ hj'
  · exact Finset.disjoint_left.mp hd hi (σ.injective (r.injective hj') ▸ hj)

lemma weighted_ball (Z : Finset V) (x : V) (r : ℕ) :
    (∑ v ∈ Z, if v ∈ Energy.ball H x r then (1:ℝ) else 0) =
      (#(Z ∩ Energy.ball H x r):ℝ) := by
  have e : (Z.filter fun v => v ∈ Energy.ball H x r) = Z ∩ Energy.ball H x r := by
    ext; simp
  rw [← sum_filter,e,sum_const,nsmul_eq_mul,mul_one]

theorem PairLaw.ball_cover (a : PairLaw H l r u (10000000000*u) law δ)
    (h : CoverScale T K δ u s A) (hA : ∀ v, H.degree v ≤ A)
    (hn : (Fintype.card V:ℝ) ≤ Real.exp T) :
    ∃ σ Z, 0 < law σ ∧ BallCover H l r σ Z K u := by
  have hu := h.radius
  have hk : 0 < K := lt_of_lt_of_le (by norm_num) h.large
  have hn' : ((univ : Finset (Bool × V)).card:ℝ) ≤ 2*Real.exp T := by
    rw [card_univ,Fintype.card_prod,Fintype.card_bool,Nat.cast_mul,Nat.cast_ofNat]
    exact mul_le_mul_of_nonneg_left hn (by norm_num)
  let rad : Bool → ℕ := fun b => if b then 2*10000000*u else 2*100000*u
  let f : Bool × V → V → ℝ :=
    fun z v => if v ∈ Energy.ball H z.2 (rad z.1) then 1 else 0
  have hf (z : Bool × V) (_ : z ∈ (univ : Finset (Bool × V))) (v : V) :
      0 ≤ f z v ∧ f z v ≤ 1 := by unfold f; split <;> norm_num
  have hr := h.risk a.low (Nat.cast_nonneg _) hn' (le_rfl : 500000 ≤ 500000)
  obtain ⟨σ,Z,Y,hσ,hd,hcov,hz,hy,_⟩ :=
    a.cover (by omega : 2*u ≤ 4002*u) (by omega) (by omega) hA
      (by positivity : 0 < 1/K^100000000) univ f (fun _ => 1)
      (fun _ _ => by norm_num) hf hr (by positivity) h.time hn'
  let E := ExpCut.ends l (σ.toEmbedding.trans r)
  have hs := cover_two h.large h.bounded (h.trials.trans h.bounded) h.cap h.cap'
  have eq (b : Bool) (x : V) (U : Finset V) :
      (∑ v ∈ U, f (b,x) v) = (#(U ∩ Energy.ball H x (rad b)):ℝ) := weighted_ball U x _
  have hu' (b : Bool) (x : V) : (∑ v, f (b,x) v) = (#(Energy.ball H x (rad b)):ℝ) := by
    rw [eq,univ_inter]
  have cap (x : V) (j : ℕ) : (#(Energy.ball H x (2*j*u)):ℝ) ≤ K^(4*j) :=
    (Nat.cast_le.mpr (Common.zone_ball_cap H A hA x _)).trans (cover_two_mass h.cap j)
  refine ⟨σ,Z ∪ Y,hσ,hcov,E Y,E Z,ends_disjoint a.sep hd.symm,?_,?_,?_⟩
  · unfold E ExpCut.ends
    rw [image_union,image_union]
    ac_rfl
  · intro x
    have ht := hy (false,x) (mem_univ _)
    rw [eq,hu'] at ht
    exact ht.trans (hs.1 _ (by positivity) (cap x 100000))
  · intro x
    have ht := hz (true,x) (mem_univ _)
    rw [eq,hu'] at ht
    exact ht.trans (hs.2 _ (by positivity) (cap x 10000000))

#print axioms PairLaw.ball_cover
end
end Erdos585.Switching
