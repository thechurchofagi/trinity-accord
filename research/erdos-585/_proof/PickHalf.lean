/- Apache-2.0. A single thinning controls both edge spaces before and after repair. -/
import PickDegree
import PickMean
namespace Erdos585.Pick
open Common Rademacher Bands Finset Matrix Energy SimpleGraph Link
noncomputable section

variable {V I : Type} [Fintype V] [DecidableEq V] [Fintype I] [DecidableEq I]
  {H : SimpleGraph V} [DecidableRel H.Adj] {A : Finset V} {D c T δ : ℝ} {g s n : ℕ}

set_option maxHeartbeats 800000 in
theorem half (G : SimpleGraph ↥A) [DecidableRel G.Adj] [Nonempty ↥A]
    (p : ↥A → Prop) [DecidablePred p] (N : V → Finset ↥A)
    (hd : 2^2000 ≤ D) (hc : 1 ≤ c) (ht : 1 ≤ T) (hδ : 0 < δ)
    (hn : D ≤ (2:ℝ)^n) (hC : c*T^2 ≤ ((2:ℝ)^s)^3) (hlen : 2*(16*s)+2 ≤ g)
    (hv : ∀ m : ℕ, (m:ℝ) ≤ Real.exp T → 8*(m*m) ≤ 2^(2^(s+4)))
    (hb : 3*Extra.width D n ≤ 2^s)
    (hcost : 8*(↑(2^(s+4):ℕ):ℝ)*spreadCost (Extra.width D n) (Extra.width D n)
      (4/((2:ℝ)^s)^13) ≤ allowance (Extra.width D n) ^ 2)
    (hb' : 3*fan D n ≤ 2^s)
    (hcost' : 8*(↑(2^(s+4):ℕ):ℝ)*spreadCost (fan D n) (fan D n)
      (4/((2:ℝ)^s)^13) ≤ price δ (fan D n) ^ 2)
    (hctx : Context G p (fun _ v => v) 1 g T)
    (htop : ∀ v, (G.degree v:ℝ) ≤ 9/16*D) (hgap : Gap G p (c*T^2))
    (hself : ∀ i, ∃ r, N r = G.neighborFinset i)
    (hg : ∀ v, D/3 ≤ (G.degree v:ℝ) ∧ (G.degree v:ℝ) ≤ D)
    (hr : ∀ r, D/3 ≤ (#(N r):ℝ) ∧ (#(N r):ℝ) ≤ D)
    (hcol : ∀ i, (#(univ.filter fun r => i ∈ N r):ℝ) ≤ D^2)
    (hH : ∀ v, (H.degree v:ℝ) ≤ D^2)
    (x y : I → V) (he : ∀ z, H.Adj (x z) (y z)) (hi : Function.Injective (fun z => (x z,y z)))
    (P : Matrix I I ℝ) (hp : ∀ i, ∑ t, (P i t)^2 ≤ 4/((2:ℝ)^s)^13)
    (hh : ∀ v, ∑ i, ((P *ᵥ v) i)^2 ≤ v ⬝ᵥ v)
    (hsize : 8*Fintype.card I ≤ 2^(2^(s+4))) :
    ∃ S : Finset ↥A, S.Nonempty ∧
      (∀ r, |(∑ i ∈ (N r).filter (· ∈ S), invRate G D i) - (#(N r):ℝ)| ≤
        D^(-(1:ℝ)/16)*(#(N r):ℝ)) ∧
      Gap (G.induce (↑S : Set ↥A)) (fun v => p v.val) ((216*c)*T^2) ∧
      ∀ l v, P *ᵥ v = v →
        v ⬝ᵥ (mat x y l (S.image Subtype.val) *ᵥ v) ≤
        rate l * (v ⬝ᵥ (mat x y l A *ᵥ v)) + δ * (v ⬝ᵥ v) := by
  let R := fun B : Finset ↥A => ∀ l v, P *ᵥ v = v →
    v ⬝ᵥ (mat x y l (guard G D N B) *ᵥ v) ≤
      rate l * (v ⬝ᵥ (mat x y l A *ᵥ v)) + δ * (v ⬝ᵥ v)
  have hbase : 20000*(↑(1:ℕ):ℝ) ≤ D := ((by norm_num : 20000*(↑(1:ℕ):ℝ) ≤ 2^16).trans
    (pow_le_pow_right₀ (by norm_num) (by decide : 16 ≤ 2000))).trans hd
  have hchoice := Extra.guarded_degree D 1 hd le_rfl hbase c hc ht hn hC hlen hv hb hcost
    G p _ hctx hg hgap N hr hcol hself R
  suffices ∃ S : Finset ↥A, S.Nonempty ∧
      (∀ r, |(∑ i ∈ (N r).filter (· ∈ S), invRate G D i) - (#(N r):ℝ)| ≤
        D^(-(1:ℝ)/16)*(#(N r):ℝ)) ∧
      Gap (G.induce (↑S : Set ↥A)) (fun v => p v.val) ((216*c)*T^2) ∧
      ∃ B, R B ∧ ∀ i, i ∉ Extra.patch G D N B → bit S i = bit B i by
    obtain ⟨S,hs,hu,hp',B,hB,hf⟩ := this
    exact ⟨S,hs,hu,hp',fun l v h =>
      (mask_mono x y (guard_bound G N B S hf) l v).trans (hB l v h)⟩
  apply hchoice
  intro U hu hm hz
  obtain ⟨Q,hq,hmat⟩ := mask_local G N hd hg hr hcol hH x y he hi U hu
  obtain ⟨z,hz₀,hz₁,hz₂⟩ := cheap δ hδ _ hmat hq hp hh hsize hb' hcost'
  refine ⟨z,hz₀,hz₁,?_⟩
  intro w hw
  exact mask_apply x y A _ (fun u => guard G D N (U u)) (hz₂ w hw) Subset.rfl
    (fun l i => mask_mean G N hd htop U hu hm hz l _ _ (he i).ne)

#print axioms half
end
end Erdos585.Pick
