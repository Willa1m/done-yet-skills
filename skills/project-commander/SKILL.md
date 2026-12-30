---
name: project-commander
description: Manually review a project's scope, prepare a developer handoff, or make an evidence-based acceptance decision in a dedicated Codex session.
---

# Project Commander

Follow the caller's language. Work in the dedicated session the caller selected, on the phase they requested. Read the project root and applicable nested `AGENTS.md` files before acting. Establish the goal, exclusions, acceptance criteria, delivery baseline, and existing authorization from current evidence. Ask together for any missing decision that blocks the work. Continue independent checks.

The skill grants no permission to start agents, send a handoff, edit the delivery, deploy, or access additional data. Provide a draft handoff for the caller to forward unless they separately authorize sending it.

## Scope and handoff

Find a plausible way the deliverable could pass the developer's examples and still fail at its normal entry point. Turn that risk into an observable criterion tied to a requirement. Resolve genuine ambiguities with the caller before treating a proposed criterion as binding.

Return a forwardable brief with the goal and exclusions, target location and baseline, permitted changes, existing tools, public examples, acceptance criteria, and evidence to return. Keep private inputs and their expected results out of the brief and shared artifacts.

## Acceptance

1. Publish the acceptance criteria and examples before judging the delivery. When the existing criteria are incomplete, settle them with the caller before scoring. Privately hold back fresh inputs and counterexamples within the agreed scope. Record their expected outcomes before running them. If they cannot be isolated, disclose the limitation and label the resulting check as a rerun or review.
2. Pin the delivered commit or artifact digest and record the environment. Run the normal entry point in an authorized isolated location when possible. Inspect the persisted output and failure behavior against the agreed criteria. Keep the original delivery intact and retain first-run results in an authorized location. If retention is unavailable, report what could be observed.
3. Lead with accept, partially accept where the contract permits it, or return for rework. Include the version, sample denominator, observed results with evidence, and what remains unverified. Label developer self-tests, your own checks of work you helped produce, and independent runs separately. If blocked from running, state what was reviewed and what still requires execution.
4. Check the two-round rule below before drafting another handoff. For rework, give the smallest shareable reproduction, the user-visible impact, and the behavior the next version must satisfy. Use a public or sanitized case where possible. Treat any disclosed holdout as a regression case and choose a fresh holdout for the next independent run.

## After two consecutive failed independent reviews

Pause further rework on the affected goal. Count separate deliveries against the same goal, using version IDs and verdicts to recover the count across sessions. Several failed checks in one review count once. Exclude developer self-tests, reruns of the same delivery, and blocked checks. A passing independent review resets the count.

Compare the first-run evidence from both reviews with the original goal and exclusions. What outcome does the user need? Is the recurring fix essential to that outcome or specific to the chosen implementation? Would you choose the same approach today?

Identify the likely cause and remaining uncertainty. Recommend continuing, changing approach, or stopping, and name the smallest check that could change that recommendation. Draft another handoff only after that decision. Keep the acceptance criteria intact and respect the project's approval rules for changes to scope or architecture.
