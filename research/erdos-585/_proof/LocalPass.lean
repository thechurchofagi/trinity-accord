/- Apache-2.0. Two localizations and application of the label method on the last ball. -/
import LowRadii
import SmallNear
import MildEdges
import TinyHost
open Finset SimpleGraph
namespace Erdos585.Dense
noncomputable section
variable {V W : Type} {G : SimpleGraph V} {J : SimpleGraph W} {q r h g : ℕ} {T : ℝ}

theorem HostCopy.push (hp : HostCopy J h T g) (hj : J ⊑ G) : HostCopy G h T g := by
  obtain ⟨U,hf,hd,hn,K,ha,p,hp,B,hb,b,hk,hr⟩ := hp
  exact ⟨U,hf,hd,hn,K,ha,p,hp,B,hb,b,hk.trans hj,hr⟩

theorem Nearly.first [Fintype V] (hs : (Fintype.card V:ℝ) ≤ Real.exp T)
    (hn : Nearly G q) (hh : 256 ≤ h) (hq : h ≤ q) (g : ℕ) :
    HostCopy G h T g ∨ Small.LocalDense G q h g := by
  obtain ⟨U,_,_,_,K,_,p,hk,hb,hd,he⟩ := hn
  have hs' : (Fintype.card U:ℝ) ≤ Real.exp T := by
    obtain ⟨f⟩ := hk
    exact (Nat.cast_le.mpr (Fintype.card_le_of_injective _ f.injective)).trans hs
  exact Small.host_or_local hk hs' p hb hq hd he hh g

theorem reroll [Fintype W] [DecidableEq W] [Nonempty W] [DecidableRel J.Adj]
    (p : W → Prop) (hb : ∀ u v, J.Adj u v → (p u ↔ ¬p v))
    (hr : 2^40 + 16*h^2 ≤ r)
    (hd : ∀ u, r^10 < J.degree u * (16*h^2) ∧ J.degree u ≤ r^10) :
    Nearly J r := by
  have hp : 0 < r := by omega
  have hu (v : W) : r^8 ≤ J.degree v := by
    by_contra! hsmall
    have he := Nat.mul_le_mul hsmall.le (show 16*h^2 ≤ r^2 from
      (show 16*h^2 ≤ r by omega).trans (Nat.le_pow (by decide)))
    rw [← pow_add] at he
    exact (hd v).1.not_ge he
  have he : r^8 * Fintype.card W ≤ J.edgeFinset.card*2 := by
    rw [mul_comm _ 2,← J.sum_degrees_eq_twice_card_edges,mul_comm]
    simpa using (sum_le_sum (s:=univ) (fun v _ => hu v))
  have hc : (2*16^2*(1024*r))^2 < r^8 := by
    calc
      _ = 2^38*r^2 := by ring
      _ < r*r^2 := Nat.mul_lt_mul_of_pos_right (by omega) (by positivity)
      _ = r^3 := by ring
      _ ≤ _ := Nat.pow_le_pow_right hp (by decide)
  exact near_of_edges p hb hp (fun u => (hd u).2) he (by rw [← pow_mul,← pow_mul]) hc

theorem second_pass (hd : Small.LocalDense G (r^10) h g)
    (hs : (↑((r^10+1)^g:ℕ) : ℝ) ≤ Real.exp T)
    (hh : 256 ≤ h) (hr : 2^40 + 16*h^2 ≤ r) (g' : ℕ) :
    HostCopy G h T g' ∨ Small.LocalDense G r h g' := by
  obtain ⟨U,_,_,_,K,_,p,hk,hv,hb,hdeg⟩ := hd
  have hhr : h ≤ r := (Nat.le_pow (by decide : 0 < 2)).trans (show h^2 ≤ r by omega)
  rcases Nearly.first ((Nat.cast_le.mpr hv).trans hs) (reroll p hb hr hdeg) hh hhr g' with hp|hp
  · exact .inl (hp.push hk)
  · obtain ⟨Y,hf,hd,hn,B,ha,b,hB,hh'⟩ := hp
    exact .inr ⟨Y,hf,hd,hn,B,ha,b,hB.trans hk,hh'⟩

#print axioms reroll
#print axioms second_pass
end
end Erdos585.Dense
