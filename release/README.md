# Agentic SDLC Kit

A pipeline of twelve Agent Skills that carry a software project from "I have an
idea" to a deployed, verified, maintainable system — requirements, architecture,
UX, plan, repo, deployment, and then a per-feature build loop that runs for the
life of the project.

**Full documentation:** the
[README on GitHub](https://github.com/zeeshanhanif/agentic-sdlc-kit/blob/main/README.md).

## The skills

**Run once, in order:**

1. [`requirements-engineering`](https://github.com/zeeshanhanif/agentic-sdlc-kit/blob/main/README.md#requirements-engineering)
   — an SRS, use cases and a traceability matrix, from an area-by-area interview.
2. [`software-architecture`](https://github.com/zeeshanhanif/agentic-sdlc-kit/blob/main/README.md#software-architecture)
   — the architecture document, with C4 diagrams and ADRs, driven by quality
   attributes.
3. [`ux-foundations`](https://github.com/zeeshanhanif/agentic-sdlc-kit/blob/main/README.md#ux-foundations)
   — personas, navigation, the screen inventory, and the design system.
4. [`implementation-planning`](https://github.com/zeeshanhanif/agentic-sdlc-kit/blob/main/README.md#implementation-planning)
   — vertical feature slices in dependency order, starting with a walking
   skeleton.
5. [`project-scaffolding`](https://github.com/zeeshanhanif/agentic-sdlc-kit/blob/main/README.md#project-scaffolding)
   — a running, deploy-ready repo built with the official generators.
6. [`initial-deployment`](https://github.com/zeeshanhanif/agentic-sdlc-kit/blob/main/README.md#initial-deployment)
   — the live environments, continuous delivery and an operations floor; any
   time after scaffolding.

**Once per feature, in order:**

7. [`detailed-design`](https://github.com/zeeshanhanif/agentic-sdlc-kit/blob/main/README.md#detailed-design)
   — the feature's technical design and task list, against the live codebase.
8. [`ui-design`](https://github.com/zeeshanhanif/agentic-sdlc-kit/blob/main/README.md#ui-design)
   — screen specs bound to the design system, and the design manifest.
9. [`feature-implementation`](https://github.com/zeeshanhanif/agentic-sdlc-kit/blob/main/README.md#feature-implementation)
   — code, tests and one commit per task, up to developer-done.
10. [`acceptance-verification`](https://github.com/zeeshanhanif/agentic-sdlc-kit/blob/main/README.md#acceptance-verification)
    — an independent audit of the feature against its requirements.

**Across the pipeline:**

11. [`sdlc-orchestrator`](https://github.com/zeeshanhanif/agentic-sdlc-kit/blob/main/README.md#sdlc-orchestrator)
    — drives the per-feature loop and routes change requests and bugs.
12. [`pipeline-verify`](https://github.com/zeeshanhanif/agentic-sdlc-kit/blob/main/README.md#pipeline-verify)
    — read-only checks of the seams between documents, any time.

## More

- [Running the pipeline end to end](https://github.com/zeeshanhanif/agentic-sdlc-kit/blob/main/README.md#running-the-pipeline-end-to-end)
- [Other ways to install](https://github.com/zeeshanhanif/agentic-sdlc-kit/blob/main/README.md#install)
- [Changelog](https://github.com/zeeshanhanif/agentic-sdlc-kit/blob/main/CHANGELOG.md)

## License

Apache License 2.0. See the `LICENSE` and `NOTICE` files.
