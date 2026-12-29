# API review process

For a new API, start by opening or finding an issue and discussing the proposal with the team before implementing it, as described in the [contribution workflow](contributing-workflow.md#suggested-workflow). The project does not currently document a separate, formal API-review checklist or approval process on this page.

To help that discussion, describe:

- The problem, intended callers and proposed public types and signatures.
- Relevant .NET APIs or standards, compatibility considerations and any intentional differences.
- Target hardware and firmware requirements, resource constraints, and whether native implementation or interop is required.
- Expected behavior, error cases, tests and documentation.

These are suggestions to make review easier, not additional approval requirements. Ask maintainers how to proceed for the specific proposal. Follow the [contribution workflow](contributing-workflow.md) for the issue, implementation and pull request; team members review pull requests before merge. See also the [versioning policy](versioning-policy.md).
