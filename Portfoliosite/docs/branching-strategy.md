# Branching and release strategy

This project uses a protected development branch for integration and a protected
main branch for production releases. Changes are introduced through pull
requests (PRs), reviewed, scanned, and tested before promotion.

## Branches

| Branch | Purpose | Changes allowed |
| --- | --- | --- |
| `main` | Production-ready code; source for the Cloud Manager production Full Stack pipeline. | PRs from `development` for releases, or from `hotfix/*` for urgent production fixes. No direct pushes. |
| `development` | Shared integration branch; source for the Cloud Manager non-production deployment pipeline. | PRs from `feature/*` and `bugfix/*`. No direct pushes. |
| `feature/<ticket>-<short-name>` | New functionality, branched from `development`. | Short-lived; merge to `development` by PR. |
| `bugfix/<ticket>-<short-name>` | Non-production bug fixes, branched from `development`. | Short-lived; merge to `development` by PR. |
| `hotfix/<ticket>-<short-name>` | Urgent production fixes, branched from `main`. | PR to `main`; after release, merge `main` back into `development` so the fix is retained. |

Use lowercase names and a ticket or issue identifier when available. Delete
short-lived branches after merging. Keep PRs focused and rebase or update them
so required checks run against the latest target branch.

## Change flow

1. Branch from `development` for feature or bug-fix work. Branch from `main`
   only for a production hotfix.
2. Open a PR to the appropriate target. Include the change summary, test
   evidence, and any authoring, deployment, Dispatcher, or rollback
   considerations.
3. Require an independent approval and all required automated checks before
   merging. Re-run checks after the last change; dismiss stale approvals when
   the PR changes after approval.
4. Deploy `development` to the Cloud Manager non-production environment.
   Require its Cloud Manager quality gates and configured custom functional
   and UI tests to pass before promoting a release.
5. Open a release PR from `development` to `main`. After approval and all
   required checks pass, merge it and run the Cloud Manager production Full
   Stack pipeline with the organization's production approvals.
6. For a hotfix, merge and release the approved `hotfix/*` PR to `main`, then
   merge `main` back into `development` through a PR.

Do not merge a release PR while the development deployment or its Cloud Manager
tests are failing. If Cloud Manager is configured to run applicable
environment-backed tests as a PR check, make that check required on the PR to
`development` as well. Otherwise, the development pipeline is a post-merge
integration gate and must pass before release promotion.

## Required PR review and checks

Protect both `development` and `main` in the source-control platform:

- Require PRs; disallow direct pushes, force pushes, and branch deletion.
- Require at least one approving review from someone other than the author.
- Require approval from relevant code owners where ownership rules are
  configured.
- Require all applicable status checks and require branches to be up to date
  before merging.
- Dismiss stale approvals after new commits and resolve all review
  conversations before merging.
- Use the PR Reviewer agent for a defect-focused review; its findings do not
  replace a human approval.

Make these automated checks required wherever the source-control and Cloud
Manager integration supports them:

1. **Build and AEM analysis:** run the full Maven build (`mvn clean install`)
   using the Java version in `.cloudmanager/java-version`. This project runs
   the AEM Analyzer as part of the Maven build.
2. **Code and security scanning:** require Cloud Manager Code Quality results
   for the relevant pipeline and OWASP-aligned security checks for source code,
   third-party dependencies, and exposed secrets. Cloud Manager Code Quality
   alone does not replace dedicated security scans. Do not merge with
   unremediated critical or high-severity security findings; document ownership
   and an approved exception for any accepted risk.
3. **Dispatcher validation:** validate Dispatcher configuration when
   `dispatcher/` changes, using Dispatcher Tools.
4. **Frontend checks:** run frontend lint/build checks when `ui.frontend/` or
   `ui.tests/` changes.
5. **Cloud runtime tests:** require the development Cloud Manager pipeline's
   custom functional and UI test steps to pass before release promotion.

Use branch protection or repository rulesets to enforce reviews and checks;
these controls are configured in the hosting platform and are not created by
this document. Configure Cloud Manager source branches, environments, pipeline
triggers, and quality gates separately. Set the actual required status-check
names after those integrations have been enabled.

## OWASP-aligned security gates

Apply the OWASP Top 10 as a minimum threat-review checklist to application
changes, including AEM-specific authorization and access control, input
validation, output encoding in HTL and client code, secure session and
authentication handling, dependency risk, security logging, and configuration
exposure. Include applicable OWASP ASVS controls in acceptance criteria for
security-sensitive features such as authentication, forms, and data handling.

Require these checks on PRs to `development` and `main`, and retain their
results with the PR or pipeline:

- **SAST:** scan Java, JavaScript/TypeScript, HTL, and relevant configuration
  for common application vulnerabilities.
- **SCA:** scan Maven and npm dependencies for known vulnerabilities and
  license-policy violations; update or mitigate vulnerable dependencies.
- **Secret scanning:** detect committed credentials, tokens, and private keys.
  Revoke exposed secrets immediately; removing them in a later commit is not
  sufficient.
- **Infrastructure/configuration review:** check Dispatcher filters, cache
  rules, access controls, OSGi configuration, and package filters for
  unintended exposure or privilege.
- **DAST:** run authenticated and unauthenticated tests against the
  non-production deployment for security-sensitive changes when an approved
  scanner and safe test account are available. Do not run intrusive scans
  against production.

Block merging on critical or high findings until fixed and rescanned. Triage
lower-severity findings, assign an owner and due date, and record any accepted
risk with security-owner approval. Do not suppress findings silently. Configure
the scanners and severity policy in the source-control and Cloud Manager
platforms; this strategy does not imply that a particular scanner is already
installed or that its status checks are already available.

## Test expectations

Add or update tests with the change; do not rely on a manual smoke test alone.

| Change area | Test location or gate | Minimum expectation |
| --- | --- | --- |
| Java services, Sling Models, and business logic | `core` unit tests in the Maven build | Cover changed behavior, valid and invalid inputs, and important edge cases. |
| Security-sensitive behavior | PR security scans and `it.tests` / Cypress tests as applicable | Verify authorization boundaries, rejected invalid input, safe output handling, and abuse cases relevant to the change; cover both permitted and denied access. |
| AEM behavior involving deployed content, author, or publish | `it.tests` custom functional tests | Exercise the affected behavior against the deployed AEM environment, using non-production test content and credentials supplied by the pipeline. |
| Author or publish user journeys | Cypress tests in `ui.tests/test-module` | Cover the changed critical journey and assert meaningful page or component behavior. Preserve the Cloud Manager-compatible JUnit reports. |
| Frontend | Frontend lint/build checks | Confirm the changed client code compiles and passes configured lint checks. |
| Dispatcher configuration | Dispatcher Tools validation | Validate changed rules and configuration before deployment. |
| Adaptive Forms | Relevant unit, functional, and UI tests | Verify changed form rendering, validation, submission behavior, and author/publish behavior as applicable. |

Use local AEM instances for local integration and UI-test development. Run
environment-dependent functional and UI tests in the Cloud Manager non-production
pipeline against its deployed AEM environment. Supply URLs and credentials
through the pipeline's secure configuration; never commit secrets or production
credentials. Keep these tests isolated, repeatable, and safe to run more than
once.

## Initial setup checklist

- Create `development` from the current production baseline and establish
  `main` as the production source branch.
- Apply the PR and status-check protections above to both long-lived branches.
- Configure the Cloud Manager non-production pipeline to deploy `development`
  and run its applicable code-quality, OWASP-aligned security, custom
  functional, and custom UI test gates.
- Configure the production Full Stack pipeline from `main`, with the required
  production approvals.
- Configure and enforce the organization's SAST, SCA, secret-scanning, and
  non-production DAST checks; define severity thresholds and an exception
  approval process.
- Connect Cloud Manager and source-control status checks where supported, then
  make their actual check names required in branch rules.
- Confirm scans, test reports, and failed-gate results are visible to reviewers
  before requiring them as merge checks.
