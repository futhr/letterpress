/- A byte model for the two HTML output contexts. The decoder only needs
   to recognise the five entities the filter writes. -/
namespace Escape

abbrev Bytes := List Nat

def emit (attr : Bool) (x : Nat) : Bytes :=
  if x = 38 then [38,97,109,112,59]         -- &amp;
  else if x = 60 then [38,108,116,59]       -- &lt;
  else if x = 62 then [38,103,116,59]       -- &gt;
  else if attr && x == 34 then [38,113,117,111,116,59] -- &quot;
  else if attr && x == 39 then [38,35,51,57,59]        -- &#39;
  else [x]

def decode : Bytes → Bytes
  | 38::97::109::112::59::xs => 38 :: decode xs
  | 38::108::116::59::xs => 60 :: decode xs
  | 38::103::116::59::xs => 62 :: decode xs
  | 38::113::117::111::116::59::xs => 34 :: decode xs
  | 38::35::51::57::59::xs => 39 :: decode xs
  | x::xs => x :: decode xs
  | [] => []

def safe (attr : Bool) (x : Nat) : Bool :=
  x != 60 && x != 62 && (!attr || (x != 34 && x != 39))

private theorem step (attr : Bool) (x : Nat) (tail : Bytes) :
    decode (emit attr x ++ tail) = x :: decode tail ∧
    (emit attr x).all (safe attr) = true ∧
    1 ≤ (emit attr x).length ∧ (emit attr x).length ≤ 6 := by
  unfold emit
  cases attr <;> unfold safe <;> repeat' first | split | simp_all [decode]

theorem roundTrip (attr : Bool) (xs suffix : Bytes) :
    decode (xs.flatMap (emit attr) ++ suffix) = xs ++ decode suffix ∧
    (xs.flatMap (emit attr)).all (safe attr) = true ∧
    xs.length ≤ (xs.flatMap (emit attr)).length ∧
    (xs.flatMap (emit attr)).length ≤ 6 * xs.length := by
  induction xs with
  | nil => simp
  | cons x xs ih =>
    have h := step attr x (xs.flatMap (emit attr) ++ suffix)
    simp only [List.flatMap_cons, List.append_assoc, List.cons_append, List.length_append,
               List.length_cons, h.1, ih.1]
    refine ⟨trivial, ?_, ?_, ?_⟩
    · simp [List.all_append, h.2.1, ih.2.1]
    · rw [Nat.add_comm xs.length]
      exact Nat.add_le_add h.2.2.1 ih.2.2.1
    · rw [Nat.mul_add, Nat.mul_one, Nat.add_comm _ 6]
      exact Nat.add_le_add h.2.2.2 ih.2.2.2

end Escape

#print axioms Escape.roundTrip

def main : IO Unit := do
  for attr in [false, true] do
    for x in [:256] do
      IO.println (Escape.emit attr x)
