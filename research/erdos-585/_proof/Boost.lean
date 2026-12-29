/- Apache-2.0. An absent edge whose insertion forces global progress. -/
import Outside
namespace Erdos585.Posa
open Finset SimpleGraph
variable {V : Type*} [Fintype V] [DecidableEq V] {H : SimpleGraph V}
  {x y w : V} {p : H.Walk x y}

def Boost (H : SimpleGraph V) (x w : V) : Prop :=
  ¬ H.Adj x w ∧ ∀ K : SimpleGraph V, H ≤ K → K.Adj x w →
    K.IsHamiltonian ∨ ∃ a b : V, ∃ r : K.Walk a b, r.IsPath ∧
      ∀ i j (s : H.Walk i j), s.IsPath → s.length < r.length

theorem close_boost (hp : Longest p) (hc : H.Connected) (hn : ¬H.IsHamiltonian)
    (hl : 2 ≤ p.length) : Boost H x y := by
  refine ⟨fun ha => hn (hp.close hc hl ha),?_⟩
  intro K h ha
  by_cases hh : Longest (p.mapLe h)
  · exact .inl (hh.close (hc.mono h) (by simpa using hl) ha)
  · have h' : ¬ ∀ a b (r : K.Walk a b), r.IsPath → r.length ≤ (p.mapLe h).length :=
      fun hmax => hh ⟨hp.1.mapLe h,hmax⟩
    push Not at h'
    obtain ⟨a,b,r,hr,hgt⟩ := h'
    rw [Walk.length_mapLe] at hgt
    exact .inr ⟨a,b,r,hr,fun i j s hs => (hp.2 i j s hs).trans_lt hgt⟩

theorem Duo.boost {a b : V} {q : H.Walk x a} {r : H.Walk b w}
    (hd : Duo p q r) (hp : Longest p) : Boost H x w := by
  refine ⟨hd.open_left hp,?_⟩
  intro K h ha
  have hj := join_path (hd.left.mapLe h).reverse (hd.right.mapLe h).reverse
    (by simpa [Walk.support_mapLe_eq_support] using hd.sep) ha
  refine .inr ⟨_,_,_,hj,?_⟩
  intro i j s hs
  have := hp.2 i j s hs
  simp only [Walk.length_append,Walk.length_cons,Walk.length_reverse,Walk.length_mapLe]
  have := hd.len
  omega

def Opposite (H : SimpleGraph V) (σ : V → ℝ) (g : ℕ) : Prop :=
  ∀ k : ℕ, 2*k+2 ≤ g → ∃ A : Finset V, 2^k ≤ 3*A.card ∧
    ∀ x ∈ A, ∃ B : Finset V, 2^k ≤ 4*B.card ∧ ∀ w ∈ B, σ w = -σ x ∧ Boost H x w

#print axioms close_boost
#print axioms Duo.boost
end Erdos585.Posa
