/- Apache-2.0. No matching, path cover, switching reservoir, or
   alternating connection certificate is required in Sampled. -/
import LoomReserve
import LoomSplit
import LoomCover
namespace Erdos585.Weave
open Finset SimpleGraph Switching Wiring Separate Common
noncomputable section
variable {I V : Type} [Fintype V] [DecidableEq V]
    {H : SimpleGraph V} [DecidableRel H.Adj] {d C T η δ : ℝ} {u g : ℕ}
    {l r : I ↪ V} {σ : Equiv.Perm I} {Z : Finset I} {U W B : Finset V}
    {p : V → Prop} [DecidablePred p]
variable {q A d₀ : ℝ}

def Sizes (d C T d₀ A : ℝ) (g : ℕ) :=
  Scales d C T g ∧ Compatible d (d₀/2/2) ∧ TripleRule d₀ A T g ∧
  let E := 1001/999*A
  let M := 1001/999*E
  0 < M ∧ max (10^16) (max (160*M+1) (1/M)) ≤ T ∧
    1 ≤ 4*(E*T^2) ∧ 4*(E*T^2) ≤ T^4

theorem reserve_sample (a : HamInput H d C T g) (hs : Sizes d C T d₀ A g)
    (sample : Sampled H d C T η δ d₀ A) : Reserved H d C T η δ := by
  intro F hF
  obtain ⟨p,_,U,hb,hne,hreach,hload,hz,hgap,hcut,hfinish⟩ := sample F hF
  let J := H.induce (↑U : Set V)
  have hn : (Fintype.card ↥U:ℝ) ≤ Real.exp T := by
    rw [Fintype.card_coe]
    exact (Nat.cast_le.mpr (card_le_univ _)).trans a.1
  have hcy : Split.NoShort J g := by
    intro v q hq
    let f : J ↪g H := Embedding.induce (↑U : Set V)
    simpa only [Walk.length_map] using a.2.1 _ (q.map f.toHom) (hq.map f.injective)
  obtain ⟨ht,⟨hD,hcomp,hα⟩,htr,hA,hT,he,he'⟩ := hs
  obtain ⟨x,y,L,M,R,hd₁,hd₂,hd₃,hL,hM,hR⟩ :=
    htr J (fun i => p i.val) hn hcy (fun i j h => hb _ _ h) hgap hcut
  rw [show d₀/2 = 2*(d₀/2/2) by ring] at hR
  obtain ⟨I,_,_,_,l,r,σ,Z,hl,hr,hu,hcov,hres⟩ := loom_cover a hb hne ht.1 hD ht.2.1
    hcomp hA hT ht.2.2.1 hα he he' hd₁ hd₂ hd₃ hL hM hR
  exact ⟨p,inferInstance,U,I,inferInstance,inferInstance,inferInstance,l,r,σ,Z,
    hb,hl,hr,hu,hload,hz,hcov,hres,hreach,hfinish⟩

theorem hamilton_sample (a : HamInput H d C T g) (hs : Sizes d C T d₀ A g)
    (hv : Validated H d C T η δ) (sample : Sampled H d C T η δ d₀ A) :
    H.IsHamiltonian :=
  hamilton_of_reserve a hs.1 hv (reserve_sample a hs sample)

theorem sizes_large (hq : 0 < q) :
    ∃ M : ℝ, ∀ d : ℝ, M ≤ d → ∀ C A : ℝ, 1 ≤ A → ∃ b T₀ : ℝ, 0 < b ∧ 1 ≤ T₀ ∧
      ∀ T : ℝ, T₀ ≤ T → ∀ g : ℕ, b*Real.log T ≤ (g:ℝ) → Sizes d C T (q*d) A g := by
  obtain ⟨M,hM⟩ := scales_large
  obtain ⟨L,hL⟩ := compatible hq
  obtain ⟨B,_,hB⟩ := thirds
  refine ⟨max M (max L (B/q)),?_⟩
  intro d hd C A ha
  simp only [max_le_iff] at hd
  have hbase : B ≤ q*d := (div_le_iff₀' hq).mp hd.2.2
  obtain ⟨b₁,T₁,hb₁,ht₁,h₁⟩ := hM _ hd.1 C
  obtain ⟨b₂,T₂,_,_,h₂⟩ := hB _ hbase A (zero_le_one.trans ha)
  let E := 1001/999*A
  have he : 1 ≤ E := by unfold E; linarith only [ha]
  obtain ⟨T₃,h₃⟩ := price (A:=1001/999*E) he
  refine ⟨max b₁ b₂,max T₁ (max T₂ T₃),hb₁.trans_le (le_max_left ..),ht₁.trans (le_max_left ..),?_⟩
  intro T ht g hg
  simp only [max_le_iff] at ht
  rw [max_mul_of_nonneg _ _ (Real.log_nonneg (ht₁.trans ht.1)),max_le_iff] at hg
  exact ⟨h₁ _ ht.1 g hg.1,hL _ hd.2.1,h₂ _ ht.2.1 g hg.2,
    mul_pos (by norm_num) (zero_lt_one.trans_le he),h₃ _ ht.2.2⟩

#print axioms reserve_sample
#print axioms hamilton_sample
#print axioms sizes_large

end
end Erdos585.Weave
