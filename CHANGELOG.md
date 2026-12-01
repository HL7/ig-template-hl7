# Change log

Changes that may affect implementation guide authors. Template-internal clean-up is not listed.

## Unreleased - changes since 1.0.0 (2025-10-01)

Also see the changes in the parent template, `fhir2.base.template` (ig-template-base2).

### Changes that may need action

- **New parent template:** The template now builds on `fhir2.base.template` (ig-template-base2) instead of `fhir.base.template`. All of the changes in the base2 change log now apply to guides using this template.
- **Jira specification file name:** An implementation guide id that does not produce a valid Jira specification file name is now reported as an error in the QA page instead of stopping the build. In that case the Jira specification file is neither checked nor proposed. A valid name starts with `CDA-`, `FHIR-`, `OTHER-` or `V2-`, has at most 50 characters and uses only letters, digits and `-`. If the name is derived from the id, set the `jira-code` parameter instead.
- **Package list:** The published package list is only looked up when the implementation guide canonical starts with `http://hl7.org/`.

### New features

- **Withdrawn guides:** `withdrawn` is now accepted as a package list status, and a publication request with mode `withdrawal` is treated as withdrawn.
- **Offline builds:** Jira and package list downloads are skipped when network access is prohibited.
- **Realm message:** The realm error message now lists `eu` as a valid realm.

### Fixes

- Matching of artifacts and pages against the existing Jira specification file was improved, including artifact names that contain round brackets, CRMI artifacts and evidence-based medicine artifacts.
- Special characters in the package list and publication request no longer break Jira file generation.
- The Jira QA messages no longer produce invalid output.
- Logo and stylesheet links are escaped.
