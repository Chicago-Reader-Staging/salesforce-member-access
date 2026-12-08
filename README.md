---
doc-type: technical
---

# Salesforce member access

This Salesforce DX project turns print subscriptions in Stripe into Memberships on Salesforce Contacts. The Stripe app in Salesforce copies Stripe data into Salesforce. The Flows in this project read that data and keep each Contact's Membership in line with Stripe.

The website side of the same route lives in the `chicago-reader-plugin` repository. The [member access runbook](https://github.com/Chicago-Reader-Staging/chicago-reader-plugin/blob/feature/NOI-95-member-access/docs/member-access/runbook.md) explains both sides and how to test them.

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
3. Run `sf project deploy start --target-org reader-sandbox`.

The live Salesforce org has none of this project yet.
