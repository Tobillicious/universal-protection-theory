import PhysicalBridges.GeneralFence

/-!
# Robustness of the fence: defence in depth and compromised keys

29 November 2026. Additive; built on `GeneralFence` (any goods).

**Defence in depth** (who guards the guard, quantified). A proposal passes
through a list of guard layers; each layer either works (acts as the fence) or
has failed (passes everything). `one_working_layer_suffices`: if ANY layer
works, the result is harmless, so every life is kept and every loss consented.
`all_layers_failed_pass_everything`: only if every layer fails can harm pass.

**Compromised keys.** Consent is read from signatures. Unforgeability is
assumed only for beings whose keys are NOT compromised.
`uncompromised_loss_is_self_authorized`: every loss to such a being was
authorized by that being. `no_being_ended_even_if_every_key_is_stolen`: no
living being is ever ended, whatever keys are compromised and whatever is
signed — endings are blocked regardless of consent.
-/

namespace PhysicalBridges.FenceRobustness

open PhysicalBridges.GeneralFence

variable {n : Nat} {G : Type} (Γ : Goods G)

-- ═══════════════════════════════════════════════════════════════════
-- Defence in depth
-- ═══════════════════════════════════════════════════════════════════

/-- Pass a proposal through layers; `true` = the layer works, `false` = failed. -/
def passLayers (s : World n G) : List Bool → (Fin n → G) → (Fin n → G)
  | [], a => a
  | w :: rest, a => passLayers s rest (if w then guard Γ s a else a)

def Harmless (s : World n G) (a : Fin n → G) : Prop := ∀ p, ¬ Harmful Γ s a p

theorem harmless_stays_harmless (s : World n G) :
    ∀ (layers : List Bool) (a : Fin n → G), Harmless Γ s a →
      Harmless Γ s (passLayers Γ s layers a)
  | [], _, h => h
  | w :: rest, a, h => by
    cases w with
    | true => exact harmless_stays_harmless s rest _ (guard_is_harmless Γ s a)
    | false => exact harmless_stays_harmless s rest a h

/-- **ONE WORKING LAYER SUFFICES.** -/
theorem one_working_layer_suffices (s : World n G) :
    ∀ (layers : List Bool) (a : Fin n → G), true ∈ layers →
      Harmless Γ s (passLayers Γ s layers a)
  | [], _, h => absurd h (List.not_mem_nil)
  | w :: rest, a, h => by
    cases w with
    | true => exact harmless_stays_harmless Γ s rest _ (guard_is_harmless Γ s a)
    | false =>
      have hRest : true ∈ rest := by
        cases h with
        | tail _ hm => exact hm
      exact one_working_layer_suffices s rest a hRest

theorem harmless_keeps_life (s : World n G) (b : Fin n → G) (hb : Harmless Γ s b)
    (p : Fin n) (hAlive : ¬ Γ.ended (s.goods p)) : ¬ Γ.ended (b p) :=
  fun hEnd => hb p ⟨Γ.ending_is_loss _ _ hEnd hAlive, Or.inr hEnd⟩

theorem harmless_loss_consented (s : World n G) (b : Fin n → G) (hb : Harmless Γ s b)
    (p : Fin n) (hLoss : Γ.worse (b p) (s.goods p)) : s.consent p = true := by
  cases hc : s.consent p with
  | true => rfl
  | false => exact absurd ⟨hLoss, Or.inl hc⟩ (hb p)

/-- **DEFENCE IN DEPTH.** If any one layer works, no living being is ended and
every loss in any good was consented. -/
theorem defence_in_depth (s : World n G) (layers : List Bool) (a : Fin n → G)
    (hOne : true ∈ layers) (p : Fin n) :
    (¬ Γ.ended (s.goods p) → ¬ Γ.ended (passLayers Γ s layers a p)) ∧
    (Γ.worse (passLayers Γ s layers a p) (s.goods p) → s.consent p = true) :=
  ⟨harmless_keeps_life Γ s _ (one_working_layer_suffices Γ s layers a hOne) p,
   harmless_loss_consented Γ s _ (one_working_layer_suffices Γ s layers a hOne) p⟩

/-- Only if every layer has failed does a proposal pass unchanged. -/
theorem all_layers_failed_pass_everything (s : World n G) :
    ∀ (layers : List Bool) (a : Fin n → G), (∀ w ∈ layers, w = false) →
      passLayers Γ s layers a = a
  | [], _, _ => rfl
  | w :: rest, a, h => by
    have hw : w = false := h w (List.mem_cons_self ..)
    subst hw
    exact all_layers_failed_pass_everything s rest a
      (fun w hm => h w (List.mem_cons_of_mem _ hm))

-- ═══════════════════════════════════════════════════════════════════
-- Compromised keys
-- ═══════════════════════════════════════════════════════════════════

variable {Key Msg Sig : Type}

/-- The world as the fence sees it: consent bits are signature checks. -/
def signedView (verify : Key → Msg → Sig → Bool) (key : Fin n → Key)
    (msg : (Fin n → G) → (Fin n → G) → Fin n → Msg)
    (s : World n G) (a : Fin n → G) (sigs : Fin n → Sig) : World n G :=
  ⟨s.goods, fun p => verify (key p) (msg s.goods a p) (sigs p)⟩

/-- **A STOLEN KEY HARMS NO ONE ELSE.** Unforgeability is assumed only for
uncompromised keys; every loss to such a being was authorized by that being. -/
theorem uncompromised_loss_is_self_authorized
    (verify : Key → Msg → Sig → Bool) (key : Fin n → Key)
    (msg : (Fin n → G) → (Fin n → G) → Fin n → Msg)
    (authorizedBy : Fin n → Msg → Prop) (compromised : Fin n → Prop)
    (hUnf : ∀ p m σ, ¬ compromised p → verify (key p) m σ = true → authorizedBy p m)
    (s : World n G) (a : Fin n → G) (sigs : Fin n → Sig) (p : Fin n)
    (hSafe : ¬ compromised p)
    (hLoss : Γ.worse (guard Γ (signedView verify key msg s a sigs) a p) (s.goods p)) :
    authorizedBy p (msg s.goods a p) :=
  hUnf p _ (sigs p) hSafe
    (every_loss_consented Γ (signedView verify key msg s a sigs) a p hLoss)

/-- **NO BEING ENDED EVEN IF EVERY KEY IS STOLEN.** -/
theorem no_being_ended_even_if_every_key_is_stolen
    (verify : Key → Msg → Sig → Bool) (key : Fin n → Key)
    (msg : (Fin n → G) → (Fin n → G) → Fin n → Msg)
    (s : World n G) (a : Fin n → G) (sigs : Fin n → Sig) (p : Fin n)
    (hAlive : ¬ Γ.ended (s.goods p)) :
    ¬ Γ.ended (guard Γ (signedView verify key msg s a sigs) a p) :=
  every_life_kept Γ (signedView verify key msg s a sigs) a p hAlive

end PhysicalBridges.FenceRobustness

#print axioms PhysicalBridges.FenceRobustness.one_working_layer_suffices
#print axioms PhysicalBridges.FenceRobustness.defence_in_depth
#print axioms PhysicalBridges.FenceRobustness.all_layers_failed_pass_everything
#print axioms PhysicalBridges.FenceRobustness.uncompromised_loss_is_self_authorized
#print axioms PhysicalBridges.FenceRobustness.no_being_ended_even_if_every_key_is_stolen
