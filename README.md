# Salesforce member access

This Salesforce DX project turns print subscriptions in Stripe into Memberships on Salesforce Contacts. The Stripe app in Salesforce copies Stripe data into Salesforce. The Flows in this project read that data and keep each Contact's Membership in line with Stripe.

The website side of the same route lives in the `chicago-reader-plugin` repository. This repository also holds the docs for both sides:

- The [runbook](docs/member-access/runbook.md) explains the route and how to test it.
- The [validation record](docs/member-access/validation.md) holds every test result, its evidence and the open launch blockers.

## What the project holds

| Folder | Contents |
|---|---|
| `flows` | The 5 **Member:** Flows |
| `classes` | `MemberCheckoutEventParser` and its test |
| `objects` | The Membership object, the Member Access Setting metadata type, and fields added to Contact and to Stripe app objects |
| `customMetadata` | The approved Price IDs and the alert email |
| `applications`, `tabs`, `layouts` | The **Membership** app, its tab and the Memberships list on Contacts |
| `permissionsets` | **Member Access**, which gives a user the app and the objects |

## Deploy to the sandbox

To deploy, follow these steps:

1. Install the Salesforce CLI, `sf`.
2. Sign in to the sandbox with `sf org login web --alias reader-sandbox --instance-url https://test.salesforce.com`.
3. Check the deploy without changing the sandbox, and run the Apex tests: `sf project deploy validate --source-dir force-app --target-org reader-sandbox --test-level RunLocalTests`.
4. If the check passes, deploy the checked version with `sf project deploy quick --job-id <job-id>`, using the job ID from the check.

## Before a live deploy

The live Salesforce org has none of this project yet. Before the first live deploy, add these safeguards:

- A CI workflow that runs the validate step on every pull request.
- Pull request review before any merge to `main`. The organization's GitHub plan does not enforce branch protection on private repositories, so reviewers check this by hand.
- A deploy manifest, `package.xml`, that lists exactly what goes to the live org.
- A comparison of the manifest's contents with the version tested in the sandbox.
