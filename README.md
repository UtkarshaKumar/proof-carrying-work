# Proof-carrying work: a missing price

A small, working Lean 4 example for a simple B2B rule:

> If any line in an order has no price, the order has no total. A missing price is never treated as zero.

This repository is a companion to an article on what mathematical verification can and cannot prove when agents deliver work. It is deliberately small so a reader can inspect the whole model and proof without learning a large proof library.

## What is here

- `MissingPrice.lean`: the model, the theorem, and two concrete examples.
- `AxiomCheck.lean`: prints the axioms the theorem depends on.
- `scripts/check.sh`: runs `lake build` and fails if the theorem depends on anything beyond Lean's standard axioms.
- `.github/workflows/check.yml`: runs the check on every push and pull request.

No Mathlib dependency is needed. The project uses Lean 4 core and builds in seconds.

## The model

Each line price is an `Option Nat`:

- `some 10` means the line has a known price of 10.
- `none` means the line has no price.

`orderTotal` sums known prices and returns `none` as soon as it reaches a missing price. The model is intentionally simple: one currency, whole-number amounts, no tax, discount, rounding or concurrency.

The main theorem is:

```lean
theorem missing_price_blocks_order
    (prices : List (Option Nat)) (h : none ∈ prices) :
    orderTotal prices = none
```

It says that for every list of line prices, if at least one line is `none`, the total is `none`. The proof is checked by Lean's kernel. It is not a test over a sample of orders.

The induction works in plain terms: an empty order cannot contain a missing price. If the first line is missing, `orderTotal` returns `none` immediately. If the first line has a price, the result depends only on the rest of the list. Repeating that argument covers a list of any length.

The two examples at the bottom of the file use `by decide` on concrete lists. The theorem above them covers all lists:

```lean
example : orderTotal [some 10, none, some 5] = none := by decide
example : orderTotal [some 0, some 5] = some 5 := by decide
```

A missing price blocks the total. A real zero price does not.

## Run it

Install Lean through [elan](https://github.com/leanprover/elan), then run:

```bash
./scripts/check.sh
```

The check was run locally with Lean 4.37.0-rc1 on 17 December 2026.

## What the proof shows

Lean checks that `orderTotal` satisfies the theorem for every input list allowed by the model. That covers an unbounded number of order lines and all combinations of known and missing prices.

The proof does not show that:

- production code implements this `orderTotal` function;
- the price lookup that produces each `Option Nat` is correct;
- tax, discounts, currency conversion, rounding or concurrency are handled correctly;
- the rule is the right business rule.

Those are separate questions. In the AWS work on Cedar, for example, properties are proved about an executable Lean model, while the production Rust implementation is checked against that model with differential testing. The proof covers the model. The connection between model and production code needs its own evidence.

## Why this example

A missing price is a useful first case because the real-world failure is quiet. Treating an absent price as zero can turn a data gap into a free line, a wrong invoice or a bad approval total. The rule is easy to explain to a product or finance team, and the proof is small enough to read in one sitting.

It also separates three things that often get mixed up:

1. What the specification says.
2. Whether the Lean model matches the specification.
3. Whether production code matches the Lean model.

The proof settles the second. It does not settle the first or the third. The model-to-production link needs separate evidence, such as differential testing or direct code verification.

## How this connects to contracts

A contract can require a formal acceptance clause: state the property, agree the assumptions, deliver the model and proof, and let the buyer check the proof with a small kernel. Checking is much cheaper than searching for the proof.

The buyer still needs to own or approve:

- the exact property being proved;
- the assumptions and simplifications in the model;
- the evidence that the model matches the delivered system;
- who maintains the proof when the rules change.

That is the practical shift. When agents produce more work than a person can review line by line, the review moves from checking every output to checking the specification, the assumptions, the proof that connects the model to the specification, and the evidence that connects the model to the delivered artifact.

## Context

Recent AWS examples of formal verification in production:

- [Proving the robustness of AWS Aurora's data distribution protocol in Lean 4](https://www.amazon.science/blog/proving-the-robustness-of-aws-auroras-data-distribution-protocol-in-lean-4), 14 December 2026
- [Formally verifying authorization decisions with Verus](https://www.amazon.science/blog/formally-verifying-authorization-decisions-with-verus), 10 December 2026
- [Lean Into Verified Software Development](https://aws.amazon.com/blogs/opensource/lean-into-verified-software-development), 8 April 2024
