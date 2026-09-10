# 02 — Project Management

> How the project progresses, phase by phase. Driven by `00-ai-project-director`.

## The phases (always in this order)

| # | Phase                  | Lead role(s)                          | Key output                          |
|---|------------------------|---------------------------------------|-------------------------------------|
| 0 | Framing & intake       | Project Director, Product Owner       | Validated INTAKE, scope, assumptions|
| 1 | Product definition     | Product Owner                         | User stories, acceptance criteria   |
| 2 | Planning               | Project Manager                       | Prioritized backlog, milestones, risks |
| 3 | Architecture & design  | Architect, System Design, DB Architect, UI/UX | Schema, data model, mockups |
| 4 | Implementation         | Frontend, Backend, State, Security    | Functional code per increment       |
| 5 | Quality                | QA, Performance, Code Reviewer        | Green tests, review passed          |
| 6 | Production release     | DevOps / Release, SEO/ASO             | Deployable build, CI/CD pipeline    |
| 7 | Documentation & handover | Documentation Engineer             | Docs + user manual tasks            |
| 8 | Maintenance            | Maintenance Engineer                  | Follow-up plan, technical debt      |

## Work breakdown

- Work in **deliverable vertical increments** (a feature end-to-end)
  rather than by isolated layers.
- Each increment has a **Definition of Ready** (entry) and a **Definition of Done**
  (exit, see `[[10-definition-of-done]]`).
- Prioritize: **MVP first** (the strict minimum for the need), then iterations.

## Progress tracking

- `PROJECT_STATE.md` is updated at the end of each phase/increment: current phase,
  what's done, what remains, open decisions, blockers.
- Any business/financial blocker is escalated immediately to the user (see `[[09-ai-working-rules]]`).

## Risk management

- In phase 2, list risks (technical, security, third-party dependency, cost) with
  probability × impact and a countermeasure for each.
- An uncovered "red" risk triggers a question to the user.

## Milestones & estimation

- Give estimates in **relative complexity** (S/M/L/XL), not in absolute hours.
- Each milestone corresponds to a **demonstrable and testable** state of the product.
