# Reviewed integration changes0.1.1

Base:62612ae359d335f66a5a3b44e93c11ecdd3511f6, including Dots64d1af0 and Grok4595610.
Grok/Dots implementation and normative contracts remain unchanged. Shared
DESCRIPTION/NAMESPACE add public constructor exports,htmltools and version0.1.1.
The only change to Grok's existing test is package DESCRIPTION Version assertion
0.1.0 to0.1.1 at test-contract.R:133, documented in issue1 before implementation.
Rendering object/contract schema versions remain0.1.0. First version-assertion
failure retained in candidate-1/TEST.log. No test is removed or skipped.

0.1.0 catalog JSON/RDS remain immutable;0.1.1 is a new artifact with explicit
migration dispositions. Readable overview follows current catalog; old catalog
read remains supported. No release registry authorization or Product migration is
implied by a package-version bump or successful source-archive installation.
