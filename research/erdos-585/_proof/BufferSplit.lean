/- Apache-2.0. Projection in the full degree measure splits Dirichlet
energy orthogonally and controls the volume of the complementary part. -/
import SampleGap

namespace Erdos585.Common
open Energy Bands Finset SimpleGraph Matrix
noncomputable section
variable {V : Type*} [Fintype V] [DecidableEq V]

theorem Band.decompose {G : SimpleGraph V} [DecidableRel G.Adj]
    {L : (V → ℝ) → V → ℝ} (h : Band G L) (right : V → Prop) [DecidablePred right]
    (hs : ∀ v u, G.Adj v u → (right v ↔ ¬right u)) (hpos : ∀ v, 0 < G.degree v)
    (f : V → ℝ) : ∃ a, (∑ i, (G.degree i:ℝ)*(f i-L a i)^2) ≤ 2*baseEn G right f ∧
      baseEn G right (L a) ≤ baseEn G right f := by
  obtain ⟨a,ha⟩ := sample_projection G univ (fun _ => 1) (fun _ => zero_le_one) L h.lin f
  let g := L a
  let z := f - g
  have hz : liftH (fun _ => 1) univ (f-L a) = z := by
    funext i
    simp [liftH,bit,z,g]
  rw [hz] at ha
  have ho : scale G z ⬝ᵥ scale G g = 0 := ha _
  obtain ⟨b,hb⟩ := h.closed a
  have hm : scale G z ⬝ᵥ (normAdj G *ᵥ scale G g) = 0 := by
    unfold g
    rw [hb,ha]
  have ht : (normAdj G)ᵀ = normAdj G := (norm_adj_bounded G 1 (by norm_num)
    (fun v => by exact_mod_cast (show 1 ≤ G.degree v from hpos v))).1
  have hm' : scale G g ⬝ᵥ (normAdj G *ᵥ scale G z) = 0 := by
    rw [dotProduct_mulVec,← mulVec_transpose,ht,dotProduct_comm,hm]
  have hf : scale G f = scale G g + scale G z := by
    funext i
    simp only [scale,z,Pi.sub_apply,Pi.add_apply]
    ring
  obtain ⟨hE,hinj⟩ := links_exact hs
  have he (u : V → ℝ) : baseEn G right u = quad (normAdj G) (scale G u) :=
    (graph_norm G leftEnd rightEnd hE hinj (fun i => i.property.1.ne) hpos u).2
  have hadd : baseEn G right f = baseEn G right g + baseEn G right z := by
    rw [he,he,he,hf]
    simp only [quad,mulVec_add,add_dotProduct,dotProduct_add,
      dotProduct_comm (scale G g) (scale G z),ho,hm,hm']
    ring
  have hv : (∑ i, (G.degree i:ℝ)*(f i-L a i)^2) = scale G z ⬝ᵥ scale G z := by
    rw [scale_pair]
    apply sum_congr rfl
    intro i _
    rw [mul_assoc,sq]
    rfl
  have hhigh := h.high z ha
  have hn : 0 ≤ scale G z ⬝ᵥ scale G z := sum_nonneg fun _ _ => mul_self_nonneg _
  have hcost : scale G z ⬝ᵥ scale G z ≤ 2 * baseEn G right z := by
    rw [he,quad]
    linarith only [hhigh,hn]
  have hlow : 0 ≤ baseEn G right g := sum_nonneg fun _ _ => sq_nonneg _
  refine ⟨a,?_,?_⟩
  · rw [hv,hadd]
    linarith only [hcost,hlow]
  · exact le_trans (le_add_of_nonneg_right (sum_nonneg fun _ _ => sq_nonneg _)) hadd.ge

#print axioms Band.decompose
end
end Erdos585.Common
