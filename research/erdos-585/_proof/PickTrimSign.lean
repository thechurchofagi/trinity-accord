/- Apache-2.0. Adapted for the wider tolerance of the Hamiltonian input. -/
import PickTrimPair
import PickTrimIntegral
import PickTrimTransfer
import PickTrimVertex
/- Adapted from the Apache-2.0 implementation. Balanced vertex signs on every even subset of a trim_sparse pool. -/

namespace Erdos585.Common
open Energy Bands Rademacher Finset SimpleGraph Matrix
noncomputable section
universe u w
variable {V : Type u} [Fintype V] [DecidableEq V]
    {B : Type w} [DecidableEq B] {G : SimpleGraph V} [DecidableRel G.Adj]
    {x y : Sym2 V → V} {right : V → Prop} [DecidablePred right] {b : V → V → B}
    {F : Finset (Sym2 V)} {m g₀ : ℕ} {D C T : ℝ} {U : Finset V}

private lemma near_host [DecidableRel (Split.sub F).Adj] (H : TrimNear G x y right b F m D C)
    (K : Context G right b m g₀ T) (hp : TrimPool F x y right U D C)
    (hm : 1 ≤ m) (hc : 0 ≤ C) (k : ℕ) (hlen : 2*k+2 ≤ g₀) :
    Host (Split.sub F) (fun i : ↥F => x i.val) (fun i => y i.val)
      right b k m (D/4) (4*D) C := by
  obtain ⟨_,_,_,M⟩ := hp.2.1
  obtain ⟨hsub,_,_⟩ := H.buffer_transfer K
  have hD := M.pos
  refine ⟨H.sub_edges,?_,fun i => H.sides _ i.property,by exact_mod_cast hm,
    by positivity,by positivity,?_,?_,hsub.blocks,
    fun v hv p hh hl => hsub.cycle v hv p hh (hl.trans hlen),hc,?_⟩
  · intro i j hij
    exact Subtype.ext (((H.ends _ i.property).symm.trans hij).trans (H.ends _ j.property))
  · intro v
    rw [← H.degree_eq]
    linarith only [M.half v,hD]
  · intro v
    rw [← H.degree_eq]
    linarith only [(abs_le.mp (M.degree v)).2,mul_le_mul_of_nonneg_right M.small hD.le,hD]
  · intro f
    obtain ⟨a,ha⟩ := H.gap f
    rw [vol,en,← sum_attach F,← sum_attach F (fun i => (f (x i)-f (y i))^2),
      attach_eq_univ] at ha
    exact ⟨a,ha⟩

theorem trim_vertex_signing (D : ℝ) (m : ℕ) (hd : (2:ℝ)^6000 ≤ D) (hm : 1 ≤ m)
    (hbase : 65536*(m:ℝ) ≤ D) (c : ℝ) (hc : 1 ≤ c) :
    ∃ A T₀ : ℝ, 0 < A ∧ 1 ≤ T₀ ∧
    ∀ T : ℝ, T₀ ≤ T → ∀ g₀ : ℕ, A * Real.log T ≤ (g₀:ℝ) →
    ∀ {V : Type u} {B : Type w} [Fintype V] [DecidableEq V] [DecidableEq B]
      (G : SimpleGraph V) [DecidableRel G.Adj] (right : V → Prop) [DecidablePred right]
      (b : V → V → B), Context G right b m g₀ T →
      ∀ x y F, TrimNear G x y right b F m D (c*T^2) →
        ∀ U, TrimPool F x y right U D (c*T^2) → TrimEvenWalk F x y U D := by
  let N := ⌈4*D⌉₊
  obtain ⟨t,ht⟩ := pow_unbounded_of_one_lt (N+1) (by decide : (1:ℕ)<2)
  obtain ⟨A,T₀,hA,hT₀,ha⟩ := scale_radius t ⌈1/trim_slack D⌉₊ c
  refine ⟨A,T₀,hA,hT₀,?_⟩
  intro T hT g₀ hg V B _ _ _ G _ right _ b K x y F H U hp A' hA' he
  classical
  obtain ⟨s,hs,hβ,hC,hg',hm'⟩ := ha T hT
  have hlen : 2*((32*t+64)*s)+2 ≤ g₀ := by exact_mod_cast hg'.trans hg
  have hD : 0 < D := lt_of_lt_of_le (by positivity) hd
  have hc' : 0 ≤ c := zero_le_one.trans hc
  have host := near_host H K hp hm (by positivity) _ hlen
  have hb : 1/(2:ℝ)^s ≤ trim_slack D := by
    rw [div_le_iff₀ (by positivity),mul_comm,← div_le_iff₀ (trim_vertex_scale hd).1]
    exact (Nat.le_ceil _).trans (by exact_mod_cast hβ)
  have hmix : (4*(m:ℝ)*(4*D)*(1/(D/4))^2)*((4*D)/(D/4)) ≤ (1/4:ℝ)^2 := by
    field_simp
    linarith only [hbase]
  obtain ⟨e,tag,htg,he₁,he₀,heq⟩ := vertex_pair A' he
  let σ := fun w i => e i * sgn w (tag i)
  let a := fun i => D * e i / degAt F x y i
  have hon (w) (i) (hi : i ∈ A') : |σ w i| = 1 := by
    unfold σ
    rw [abs_mul,he₁ i hi]; unfold sgn; split <;> norm_num
  have hoff (w) (i) (hi : i ∉ A') : σ w i = 0 := by simp [σ,he₀ i hi]
  have ha' (v) : |a v| ≤ 4 := by
    have hv : D/4 ≤ degAt F x y v := by rw [H.degree_eq]; exact host.lower v
    have hp' : 0 < degAt F x y v := lt_of_lt_of_le (by positivity) hv
    unfold a
    rw [abs_div,abs_mul,abs_of_pos hp',abs_of_pos hD,div_le_iff₀ hp']
    by_cases hv' : v ∈ A'
    · rw [he₁ v hv']; linarith only [hv]
    · rw [he₀ v hv',abs_zero]; linarith only [hp']
  let J := Split.sub F
  let X := fun i : ↥F => x i.val
  let Y := fun i : ↥F => y i.val
  have hload (w : V → Bool) (f : V → ℝ) : load univ X Y (vr J a tag w) f =
      load F x y (vr J a tag w) f := by
    unfold load
    rw [← sum_attach F,attach_eq_univ]
  have hz (w : V → Bool) : (∀ v, |vr J a tag w v| ≤ 2*trim_sparse D) ∧
      (∀ c, load univ X Y (vr J a tag w) (fun _ => c) = 0) ∧
      ∀ T, load univ X Y (vr J a tag w) (bit T) =
        ∑ i ∈ U, σ w i * (D * step F x y (bit T) i) := by
    have hv : vr J a tag w = W J *ᵥ (fun i => D * σ w i / degAt F x y i) := by
      unfold vr
      congr 1
      funext i
      unfold a σ; ring
    simp only [hload]
    rw [hv]
    exact H.pair_source hp hA' (σ w) (hon w) (hoff w) (heq w)
  obtain ⟨w,hw⟩ := host.trim_vertex_good hd hs hb hC (hm' _ K.size) (Nat.le_ceil _) ht.le
    hmix a tag ha' htg (fun w => (hz w).1) (fun w => (hz w).2.1)
  refine ⟨σ w,hon w,hoff w,?_,?_⟩
  · exact (sum_subset (subset_univ U) (fun i _ h => hoff w i (fun h' => h (hA' h')))).trans (heq w)
  · intro T _
    rw [← (hz w).2.2 T]
    apply (hw T).trans
    have he' : cut F x y T = cut univ X Y T := by
      unfold cut
      rw [← sum_attach F,attach_eq_univ]
    rw [he']

#print axioms trim_vertex_signing
end
end Erdos585.Common
