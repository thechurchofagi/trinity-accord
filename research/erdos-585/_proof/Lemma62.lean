/- Apache-2.0. Both conclusions of Lemma 6.2. The two covers need not
   coincide. There are no probabilistic hypotheses or path inputs. -/
import CoverSecond
namespace Erdos585.Switching
open SimpleGraph Finset Common
noncomputable section
variable {V W : Type} [Fintype V] [DecidableEq V] [Fintype W] [DecidableEq W]
  {H : SimpleGraph V} [DecidableRel H.Adj]
  {J : SimpleGraph W} [DecidableRel J.Adj] {T C D d : ℝ} {g : ℕ}

variable {I : Type} [Fintype I] [DecidableEq I] [Nonempty I]
    {l r : I ↪ W} {p : W → Prop} [DecidablePred p] {w : Sym2 W → ℝ} {h : ℕ}

def PathCovers (H : SimpleGraph V) [DecidableRel H.Adj] (e : W ↪ V) (J : SimpleGraph W)
    (l r : I ↪ W) (d T : ℝ) : Prop :=
  let u := pairRadius d T
  let K := d^u
  (∃ (σ : Equiv.Perm I) (Z : Finset I), (∀ i, J.Adj (l i) (r (σ i))) ∧
      WalkCover H (l.trans e) (r.trans e) σ Z K u) ∧
  (∃ (σ : Equiv.Perm I) (Z : Finset I), (∀ i, J.Adj (l i) (r (σ i))) ∧
      BallCover H (l.trans e) (r.trans e) σ Z K u)

theorem lemma62 {C₀ : ℝ} (a : HamInput H d C₀ T g) (hc₀ : 0 < C₀)
    (e : W ↪ V) (he : ∀ i j, J.Adj i j → H.Adj (e i) (e j))
    (hl : ∀ v, (∃ i, l i = v) ↔ ¬ p v) (hr : ∀ v, (∃ i, r i = v) ↔ p v)
    (hm : ∀ i, H.Adj (e (l i)) (e (r i))) (hx : ∀ i, ¬J.Adj (l i) (r i))
    (hb : ∀ i j, J.Adj i j → (p i ↔ ¬p j)) (hgap : Gap J p (C*T^2))
    (hw : ∀ f ∈ J.edgeFinset, |w f - 1| ≤ 1/2)
    (hs : ∀ v, ∑ v' ∈ J.neighborFinset v, w s(v,v') = D)
    (hd : 2^400 ≤ d) (hD : 4000000 ≤ D) (hdT : d ≤ T)
    (hcomp : 640^2*d ≤ D^2) (hc : 0 < C)
    (hT : max (10^16) (max (160*C+1) (1/C)) ≤ T)
    (hg : 10000000000*(40000/Real.log d + 16) * Real.log T ≤ (g:ℝ)) :
    PathCovers H e J l r d T := by
  let u := pairRadius d T
  have hd16 : 16 ≤ d :=
    le_trans ((show (16:ℝ) ≤ 2^4 by norm_num).trans
      (pow_le_pow_right₀ (by norm_num) (by decide : 4 ≤ 400))) hd
  have hd' : 0 < d := by linarith only [hd16]
  have hD' : 0 < D := by linarith only [hD]
  have hg' : (40000/Real.log d + 16) * Real.log T ≤ (g:ℝ) := by
    linarith only [hg,Nat.cast_nonneg (α:=ℝ) g]
  have hu : 4*(10000000000*u)+4 ≤ g := by
    have hg'' : (40000/Real.log d + 16) * Real.log T ≤ ((g/10000000000:ℕ):ℝ) + 1 := by
      have hx : (g:ℝ) ≤ 10000000000*((g/10000000000:ℕ):ℝ)+10000000000 := by
        exact_mod_cast (show g ≤ 10000000000*(g/10000000000)+10000000000 by omega)
      linarith only [hx,hg]
    have hy := (pair_radius_size (by linarith only [hd16] : 2 ≤ d)
      (by linarith only [hd16,hdT] : 2 ≤ T) (g:=g/10000000000+1)
        (by push_cast; exact hg'')).2.1
    unfold u
    omega
  have hp : (640/D)^2 ≤ 1/d := by
    rw [div_pow,div_le_div_iff₀ (by positivity) hd',one_mul]
    exact hcomp
  obtain ⟨law,hpair,hJ⟩ := pair_law_of_graph e he hl hr hm hx hb hgap hw hs a.1 a.2.1
    hd16 hD hdT (by linarith only [hcomp,hd16]) hc hT hg' hu
  have hsc := cover_scale hd hdT rfl hpair.low hp
  have hA (v : V) : H.degree v ≤ ⌈2*d⌉₊ :=
    Nat.cast_le (α:=ℝ) |>.mp ((ham_degrees a hd v).2.trans (Nat.le_ceil _))
  obtain ⟨w₁,w₂⟩ := ham_walk (u:=u) a hd hc₀ (by omega)
  obtain ⟨σ,Z,hσ,hcov⟩ := hpair.walk_cover hsc hA a.1 w₁ w₂
  obtain ⟨τ,Y,hτ,hball⟩ := hpair.ball_cover hsc hA a.1
  exact ⟨⟨σ,Z,(hJ σ).mp hσ,hcov⟩,⟨τ,Y,(hJ τ).mp hτ,hball⟩⟩

#print axioms lemma62
end
end Erdos585.Switching
