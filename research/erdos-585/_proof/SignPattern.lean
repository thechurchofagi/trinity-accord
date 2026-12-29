/- Apache-2.0. Geometry, sign patterns and divergence. -/
import HighGraph
import SmoothWalk
import EdgeColumns
import ThirdForm
import ScaleBudget
import Press
import RectCost

namespace Erdos585.Bands
open Energy Rademacher Finset SimpleGraph Matrix
noncomputable section
variable {V I B J : Type*} [Fintype V] [DecidableEq V] [Fintype I] [DecidableEq B]
    {G : SimpleGraph V} [DecidableRel G.Adj]
    {x y : I → V} {right : V → Prop} [DecidablePred right] {b : V → V → B}
    {k m : ℕ} {r d D C β : ℝ}

def incident (x y : I → V) (v : V) := univ.filter fun i => x i = v ∨ y i = v
def blockOf (x y : I → V) (b : V → V → B) (i : I) := (y i,b (y i) (x i))

structure Pattern [DecidableEq J] (x y : I → V) (b : V → V → B) (F : Finset I)
    (a : I → ℝ) (tag : I → J) (ℓ : ℕ) (β : ℝ) : Prop where
  one : ∀ i ∈ F, |a i| = 1
  zero : ∀ i, i ∉ F → a i = 0
  size : ∀ j, #(univ.filter fun i => tag i = j) ≤ ℓ
  block : ∀ w c, |∑ i∈F.filter (fun i => blockOf x y b i = c), signs a tag w i| ≤ 1
  degree : ∀ w v, |∑ i∈incident x y v, signs a tag w i| ≤ β * ((incident x y v).card:ℝ)

def divg (G : SimpleGraph V) [DecidableRel G.Adj] (x y : I → V) (σ : I → ℝ) (v : V) :=
  (∑ i, σ i * grad x y (bit {v}) i) / (G.degree v:ℝ)

variable [DecidableEq J] {a : I → ℝ} {tag : I → J} {ℓ : ℕ} {F : Finset I}

omit [Fintype V] in
lemma Pattern.bound (p : Pattern x y b F a tag ℓ β) (i : I) : |a i| ≤ 1 := by
  by_cases h : i ∈ F
  · exact (p.one i h).le
  · simp [p.zero i h]

namespace Host
variable (H : Host G x y right b k r d D C)
include H
omit [DecidablePred right] in
lemma vol_degree (f : V → ℝ) : vol univ x y f = ∑ v, (G.degree v:ℝ) * (f v)^2 := by
  simpa only [load,vol,sq] using H.load_degree f f

omit [DecidablePred right] in
theorem degree_eq (v : V) : (incident x y v).card = G.degree v := by
  have ht : vol univ x y (bit {v}) = ((incident x y v).card:ℝ) := by
    unfold incident vol
    rw [← sum_boole]
    apply sum_congr rfl
    intro i _
    have hi := H.loopless i
    by_cases h : x i = v
    · have h' : y i ≠ v := fun e => hi (h.trans e.symm)
      simp [bit,h,h']
    · by_cases h' : y i = v <;> simp [bit,h,h']
  rw [H.vol_degree] at ht
  have he : (∑ u, (G.degree u:ℝ) * (bit {v} u)^2) = (G.degree v:ℝ) := by
    rw [sum_eq_single v]
    · simp [bit]
    · intro u _ hu; simp [bit,hu]
    · simp
  exact_mod_cast (ht.symm.trans he)

omit [DecidablePred right] in
theorem divergence (σ : I → ℝ) (f : V → ℝ) :
    (∑ i, σ i * grad x y f i) = load univ x y (divg G x y σ) f := by
  rw [H.load_degree]
  have he (v : V) : (G.degree v:ℝ) * (divg G x y σ v * f v) =
      ∑ i, σ i * grad x y (bit {v}) i * f v := by
    rw [← Finset.sum_mul,← mul_assoc,divg,mul_div_cancel₀ _
      (Nat.cast_pos.mpr (H.positive v)).ne']
  simp_rw [he]
  rw [sum_comm]
  apply sum_congr rfl
  intro i _
  simp only [grad,bit,mem_singleton,mul_sub,sub_mul,sum_sub_distrib]
  simp [mul_ite, ite_mul]

theorem div_bound (p : Pattern x y b F a tag ℓ β) (w : J → Bool) (v : V) :
    |divg G x y (signs a tag w) v| ≤ β := by
  have hp : 0 < (G.degree v:ℝ) := Nat.cast_pos.mpr (H.positive v)
  rw [divg,abs_div,abs_of_pos hp,div_le_iff₀ hp,← H.degree_eq]
  let c : ℝ := if right v then -1 else 1
  have he (i : I) : grad x y (bit {v}) i =
      if x i = v ∨ y i = v then c else 0 := by
    have hh := H.sides i
    by_cases h : x i = v
    · subst v; simp [grad,bit,(H.loopless i).symm,hh.1,c]
    · by_cases g : y i = v
      · subst v; simp [grad,bit,h,hh.2,c]
      · simp [grad,bit,h,g]
  have hc : |c| = 1 := by unfold c; split <;> norm_num
  have ht : ∑ i, signs a tag w i * grad x y (bit {v}) i =
      (∑ i ∈ incident x y v, signs a tag w i) * c := by
    unfold incident
    rw [Finset.sum_mul,sum_filter]
    apply sum_congr rfl
    intro i _
    rw [he]; split <;> simp
  rw [ht,abs_mul,hc,mul_one]
  exact p.degree w v

end Host

/-- Numerical hypotheses only. N is an integer upper degree bound, n the
    smoothing radius, k the separate projection radius, 2^K the matrix order. -/
structure Plan (I V : Type*) [Fintype I] [Fintype V]
    (k ℓ N n K t : ℕ) (r d D C β η ξ α R : ℝ) : Prop where
  bpos : 0 < β
  bone : β ≤ 1
  epos : 0 < η
  eb : η ≤ β
  ec : η * C ≤ β
  xpos : 0 ≤ ξ
  apos : 0 < α
  one : 1 ≤ R
  upper : D ≤ N
  radius : n ≤ k
  count : 8 * Fintype.card V ≤ 2^(2^K)
  dim : 8 * Fintype.card I ≤ 2^(2^K)
  cut : 2^K < 2^k
  base : (4*r*D*(1/d)^2) * (D/d) ≤ (1/4:ℝ)^2
  mix : 32*(ℓ:ℝ) ≤ β^2*d
  box : 4*r*D ≤ α^2
  high : 6*(4*α*R^2/d)+1/R ≤ 2*ξ
  tpos : 0 < t
  bucket : 2*(N+1)^2 ≤ 2^t
  rect : 16*(t:ℝ)*ℓ*D ≤ α^2
  tail : 8 * (↑(2^K:ℕ):ℝ) * (2*ℓ*(1/4:ℝ)^n/d) ≤ η^2
  localCost : 8 * (↑(2^K:ℕ):ℝ) *
    ((↑(4*ℓ*N*(N+1)^n:ℕ):ℝ) * (↑(4*N*(N+1)^n:ℕ):ℝ) *
       ((2+(n:ℝ)^2)^2 * loss k r d D C)) ≤ (β^2/2)^2

#print axioms Host.degree_eq
#print axioms Host.divergence
#print axioms Host.div_bound
end
end Erdos585.Bands
