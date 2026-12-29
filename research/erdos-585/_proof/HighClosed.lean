/- Apache-2.0. The large-load alternative has no remaining external input. -/
import FlowerFinish
import DetectionProof
import Order585
namespace Erdos585
open Filter Asymptotics Erdos585.Dense
theorem Dense.finite_sunflower : Bloom := bloom_of_detection detection_proof

theorem Dense.high_extraction : HighExtraction := high_of_detection detection_proof

theorem order_of_two_inputs (low : LowExtraction) (ham : NoStandoff) :
    (fun n : ℕ => (maxEdges n:ℝ)) =Θ[atTop] (fun n => (n:ℝ) * Real.log (Real.log n)) :=
  order_of_three_inputs low high_extraction ham

#print axioms Dense.finite_sunflower
#print axioms Dense.high_extraction
#print axioms order_of_two_inputs
end Erdos585
