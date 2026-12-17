/-!
# A missing price blocks the order total

Models a simple B2B order total where each line price may be known or missing.
The theorem proves that if any line has no price, the order has no total.
A real zero price is still allowed.
-/

/-- Sum known prices, and return `none` as soon as one line has no price. -/
def orderTotal : List (Option Nat) → Option Nat
  | [] => some 0
  | none :: _ => none
  | some price :: rest =>
      match orderTotal rest with
      | none => none
      | some total => some (price + total)

/-- If any line price is missing, the order total is missing. -/
theorem missing_price_blocks_order
    (prices : List (Option Nat)) (h : none ∈ prices) :
    orderTotal prices = none := by
  induction prices with
  | nil => simp at h
  | cons price rest ih =>
      cases price with
      | none => simp [orderTotal]
      | some price =>
          simp only [List.mem_cons] at h
          rcases h with hEq | hRest
          · cases hEq
          · simp [orderTotal, ih hRest]

/-- A concrete order with one missing line has no total. -/
example : orderTotal [some 10, none, some 5] = none := by decide

/-- A real zero price is not treated as a missing price. -/
example : orderTotal [some 0, some 5] = some 5 := by decide
