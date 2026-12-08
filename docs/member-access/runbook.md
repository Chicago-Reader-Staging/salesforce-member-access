# Test the member access route on staging

| Owner | Last reviewed | Systems | Escalation |
|---|---|---|---|
| Mike Thompson | 2026-12-08 | Stripe sandbox, staging site, Salesforce sandbox | Mike Thompson, mthompson@chicagoreader.com |

## Contents

- [Purpose](#purpose)
- [Before you start](#before-you-start)
- [How it works](#how-it-works)
- [Run a checkout](#run-a-checkout)
- [Process the staging queue](#process-the-staging-queue)
- [Check the result on staging](#check-the-result-on-staging)
- [Check the result in Salesforce](#check-the-result-in-salesforce)
- [Test a renewal with a test clock](#test-a-renewal-with-a-test-clock)
- [Test a cancellation, refund or dispute](#test-a-cancellation-refund-or-dispute)
- [Run a reconciliation](#run-a-reconciliation)
- [Verify](#verify)
- [Troubleshoot](#troubleshoot)
- [Clean up](#clean-up)
- [Reference](#reference)

## Purpose

A print subscriber pays for the Chicago Reader print edition through a Stripe Payment Link. This route gives that person member access on the website and a Membership record in Salesforce. Use this runbook to test the route on staging and to check each result.

Every journey, its expected result, its latest result and the evidence for it are in the [validation record](validation.md). Open launch blockers and decisions are in the same file.

## Before you start

You need the following access:

- A staging WordPress login with the Administrator role. A staging administrator adds it in **Users > Add New User**.
- The shared password for the staging site. The staging site asks for this password before it shows any page.
- A Stripe login with access to the **Subscriptions Staging sandbox** account. A Stripe account administrator invites you in **Settings > Team and security**.
- A Salesforce sandbox login with the **Member Access** permission set. A Salesforce administrator assigns the permission set in **Setup > Users**.
- A terminal with `curl`, to process the staging queue.
- The Salesforce CLI, `sf`, signed in to the sandbox, to clear Stripe app records. For the sign-in step, see the [README](../../README.md).

## How it works

One payment in Stripe starts two separate paths. The website and Salesforce each read the payment from Stripe on their own. Neither one sends data to the other.

Everything in this runbook runs on staging, the Stripe sandbox and the Salesforce sandbox. Nothing has been deployed to the live website or the live Salesforce org.

### The website path

1. A reader pays on the Payment Link. Stripe creates a Customer and a Subscription.
2. Stripe sends events to the staging webhook. The webhook checks each event's Stripe signature and saves the event.
3. The plugin's queue processes each saved event. It reads the Subscription's current state back from Stripe.
4. The plugin finds the reader's WordPress account by email, or creates one.
5. The plugin creates or updates a $0 site subscription to the **Chicago Reader Print Member** product.
6. Newspack Access Control opens gated posts to any reader with an active site subscription.

### The Salesforce path

1. The Stripe app in Salesforce receives the same payment from Stripe. It copies the Stripe Customer, Subscription, invoices and charges into Salesforce.
2. A Salesforce Flow finds the Contact by Stripe Customer ID, then by email, or creates one.
3. The Flow creates or updates a Membership on that Contact.

### Money flow

The reader's payment of $100.00 a year goes to the print Stripe account and stays there. On staging, that account is the Stripe sandbox, so no real money moves.

The website never holds money. Its site subscription is $0, and its renewal orders are $0. WooCommerce records no revenue from print members.

Salesforce records no amounts on the Membership. The Stripe app copies Stripe invoices and charges into Salesforce for reference.

### Status rules

Stripe decides access. The website and Salesforce follow the Stripe Subscription's status, as the following table shows:

| Stripe status | Site subscription | Member access | Salesforce Membership |
|---|---|---|---|
| `active` or `trialing` | Active | Yes | Active |
| `past_due`, `unpaid` or `paused` | On hold | No | Lapsed |
| `canceled` or `incomplete_expired` | Cancelled | No | Ended |
| `incomplete` | None created | No | Pending |
| `active`, without an approved print Price | On hold | No | Lapsed |

A cancellation set for the end of the billing period leaves the Stripe status `active`. Access stays until the period ends, and Salesforce fills in **Scheduled End**.

### Paying again and cancelling

A current member who opens the Payment Link again sees a normal checkout. If the member pays, Stripe creates a second Subscription, and the site and Salesforce each add a second record. This was decided on 2026-12-08.

A member cancels the print subscription in the Stripe customer portal, from the [customer portal login](https://billing.stripe.com/p/login/test_00w5kCaCtfBo6LG4w05wI00). Deleting the website account in **My Account > Account settings > Delete account** does not cancel it. Stripe keeps billing, and at the next renewal the plugin creates a new website account for the same email.

### What the plugin does

The Member Access module in the `chicago-reader-plugin` repository has these parts:

- **Webhook**: receives Stripe events at `/wp-json/chicago-reader/v1/stripe`. It rejects any request without a valid Stripe signature.
- **Worker**: processes saved events from the queue. A failed event retries after 1, 2, 4 and more minutes, up to 6 hours apart. After 5 failed attempts, the event goes to the failed list and the plugin emails the alert address.
- **Provisioner**: brings the site in line with one Stripe Subscription's current state.
- **Accounts**: finds or creates the reader's account. A checkout email that belongs to a staff account is a conflict, so the plugin leaves that account alone and emails the alert address.
- **Member subscription**: creates and updates the $0 site subscription.
- **Reconciler**: checks every print Subscription in Stripe against the site and repairs any difference. It is scheduled once a day.
- **Status map**: the status rules in the [Status rules](#status-rules) section.
- **Staging guard**: removes the live Mailchimp key from staging, so staging never reaches the Chicago Reader Mailchimp account.
- **Settings page**: **Settings > Member Access** in wp-admin. It shows the reconciliation status, failed events and conflicts.

### What the Salesforce Flows do

This repository holds the following Flows:

- **Member: On Stripe Customer**: when a Stripe Customer's shipping address or email changes, copies the change to the matching Contact.
- **Member: On Stripe Subscription**: when the Stripe app saves a Subscription, runs **Member: Sync Membership**.
- **Member: On Stripe Subscription Item**: when the Stripe app saves a Subscription's Price, runs **Member: Sync Membership**.
- **Member: Sync Membership**: finds or creates the Contact, and copies the Stripe Customer's name, email, Customer ID and address to it. It then creates or updates the Membership from the status rules. If two Contacts match, it changes neither and emails the alert address.

The Stripe app fails on `checkout.session.completed` events, so the Salesforce webhook endpoint does not subscribe to them. The Flows work from Customer and Subscription events only.

### How code reaches staging and live

The plugin code moves through three branches of `chicago-reader-plugin`:

| Branch | What a merge does |
|---|---|
| `trunk` | Deploys nothing. Pull request #11 targets this branch. |
| `alpha` | Deploys to staging. |
| `release` | Deploys to the live website. |

The member access branch, `feature/NOI-95-member-access`, was deployed to staging by hand for testing. A separate promotion to `alpha`, then to `release`, is still needed.

The Salesforce code deploys with the Salesforce CLI. For the deploy steps, see the [README](../../README.md).

## Run a checkout

A checkout tests the full route from the reader's side.

1. Open the [print subscription Payment Link](https://buy.stripe.com/test_00w5kCaCtfBo6LG4w05wI00). The checkout page shows **Subscriptions Staging sandbox** and $100.00 per year.
2. In **Email**, enter a new test address, such as `firstname.lastname.qa@example.com`.
3. Enter a name and a Chicago shipping address.
4. In **Card information**, enter a test card from the [Test cards](#test-cards) table.
5. Click **Subscribe**. Stripe shows the thank-you page.

## Process the staging queue

Staging runs its queue only on request, through an admin route. After a checkout or any change in Stripe, the queue holds the new events until someone processes them.

A staging administrator processes the queue through the plugin's admin route. A **Process queue** button for the settings page is not built yet, and is tracked in [NOI-116](https://linear.app/noisycreekwoo/issue/NOI-116).

To get an application password once, follow these steps:

1. In wp-admin, open **Users > Profile**.
2. In **Application Passwords**, enter a name, such as `staging queue`, and click **Add New Application Password**.
3. Copy the password that WordPress shows. WordPress shows it only once.

To process the queue, follow these steps:

1. In a terminal, run the following command. Replace `USERNAME` with your WordPress username and `APP_PASSWORD` with the application password.

   ```
   curl -X POST -u "USERNAME:APP_PASSWORD" -H "Content-Type: application/json" -d '{"limit":50}' https://chicagoreader.newspackstaging.com/wp-json/chicago-reader/v1/member-access/run-queue
   ```

2. Read the `ran` number in the response. It counts the jobs that ran.
3. Run the command again until `ran` is `0`. The queue is then empty.

## Check the result on staging

To check a test reader on staging, follow these steps:

1. Sign in to wp-admin on staging.
2. Open **Users**, and search for the test email. The reader's account appears in the list.
3. Open **WooCommerce > Subscriptions**, and search for the test email. The site subscription shows the status from the [Status rules](#status-rules) table.
4. Open **Settings > Member Access**. Any failed event or conflict for the reader appears in the lists on that page.

To check access as the reader, follow these steps:

1. For the checkout, use an email address with an inbox you open, such as a plus address on your work email.
2. On staging, sign in with that email. Newspack emails a sign-in code.
3. Enter the code. Staging signs you in as the reader.
4. Open the [gated test post](https://chicagoreader.newspackstaging.com/club-reader-stories/who-is-actually-buying-chicagos-vacant-lots/). A member sees the full post. A nonmember sees the paywall.

Staging email can land in spam. For details, see the [Troubleshoot](#troubleshoot) section.

## Check the result in Salesforce

To check a test reader in Salesforce, follow these steps:

1. Sign in to the [Salesforce sandbox](https://thefundforalternativejournalism--events.sandbox.my.salesforce.com).
2. In the App Launcher, open the **Membership** app.
3. Open **Contacts**, and search for the test email. The Contact shows the name, email and mailing address from Stripe.
4. On the Contact, find the **Memberships** list. Each Membership shows **Status**, **Stripe Status**, **Start Date**, **Scheduled End** and **End Date**.

To check whether Salesforce received an event, open **Stripe Events** in the **Membership** app. Each event shows a sync status of **synced**, **pending** or **failed**.

## Test a renewal with a test clock

A Payment Link always creates a new Stripe Customer. Stripe attaches a test clock to a Customer only at the moment it creates the Customer. Renewal tests therefore start with a new Customer on a test clock, made in the Stripe Dashboard.

To test a renewal, follow these steps:

1. In the Stripe sandbox Dashboard, search for **Test clocks**, and create a test clock.
2. On the test clock, add a Customer with a test email and the `4242 4242 4242 4242` card.
3. Add a Subscription to the **Chicago Reader Print Subscription** product at $100.00 per year.
4. [Process the staging queue](#process-the-staging-queue). The site subscription becomes **Active**.
5. Optional: To test a failed renewal, change the Customer's default card to the always-declined card from the [Test cards](#test-cards) table.
6. Advance the test clock one year and two hours. Stripe renews the Subscription and creates an invoice.
7. Advance the test clock four more hours. Stripe tries to collect the invoice.
8. [Process the staging queue](#process-the-staging-queue), then check staging and Salesforce.

A successful renewal leaves the site subscription **Active** and the Membership **Active**. A failed renewal puts the site subscription **On hold** and the Membership **Lapsed**.

To test the end of the retries, advance the test clock 40 days. In the test on 2026-12-08, Stripe tried the payment 9 times, then cancelled the Subscription. The site subscription becomes **Cancelled**, and the Membership becomes **Ended**.

A test clock moves only Stripe's time. The site's $0 renewal order follows the site's own date, so a test clock cannot test it.

## Test a cancellation, refund or dispute

Each of these actions starts in the Stripe sandbox Dashboard, on the test reader's Subscription or payment. After each action, [process the staging queue](#process-the-staging-queue), then check both systems.

| Action in Stripe | Site subscription | Member access | Salesforce Membership |
|---|---|---|---|
| Cancel immediately | Cancelled | No | Ended |
| Cancel at the end of the period | Active until the period ends | Yes, until the period ends | Active, with **Scheduled End** filled |
| Refund the full payment | Active | Yes | Active |
| Dispute the payment | Active | Yes | Active |
| Delete the Customer | Cancelled | No | Ended |

The refund and dispute results follow the project plan. The business has not signed off on them yet. For the open decision, see the [validation record](validation.md).

To create a dispute, pay with the dispute card from the [Test cards](#test-cards) table.

## Run a reconciliation

The reconciliation repairs any site subscription that no longer matches Stripe.

To run a reconciliation on staging, follow these steps:

1. In wp-admin, open **Settings > Member Access**.
2. Click **Run reconciliation now**.
3. [Process the staging queue](#process-the-staging-queue). The reconciliation runs in batches, so run the command until `ran` is `0`.
4. Reload **Settings > Member Access**. The reconciliation status shows the number of Subscriptions checked, changed and failed.

## Verify

A test passes when all three checks match the expected result for its journey:

1. In the Stripe sandbox Dashboard, the Subscription shows the expected status.
2. On staging, the site subscription and access match the [Status rules](#status-rules) table.
3. In Salesforce, the Membership status matches the same table.

Record each result in the [validation record](validation.md), with the Stripe Subscription ID, the WordPress user and subscription IDs, and the Salesforce Membership number.

## Troubleshoot

The following table lists problems found during testing:

| Symptom | Cause | Fix |
|---|---|---|
| Staging shows no account after a checkout | The staging queue has not run | [Process the staging queue](#process-the-staging-queue) |
| An event shows on the failed list in **Settings > Member Access** | The event failed 5 times | Click **Retry** on that event |
| Salesforce events stay **pending** | Stripe app sync settings were not saved after a reconnect | In the Stripe app's **Setup** tab, open **Sync Preferences** and click **Save** |
| Salesforce sync logs show "Claimable sandbox request rate limit exceeded" | The Stripe app is connected with the sandbox's original key, which has lower rate limits | Connect the Stripe app with a secret key made in the Stripe Dashboard, or claim the sandbox |
| Salesforce ignores a resent Stripe event | Salesforce already received that event ID | Make a new change in Stripe instead of resending |
| A staging alert email lands in spam | Staging's DNS breaks the email signature | Mark the email as not spam; live email is not affected |
| A reconciliation shows **Not finished** | The staging queue has not run | [Process the staging queue](#process-the-staging-queue) |

## Clean up

Test records stay in all three systems after a test. Give every test email the `.qa@example.com` ending, unless the test needs a sign-in. A search for `.qa@example.com` then finds every test record.

Clean up in the following order. Stripe goes first, because the plugin recreates any site account whose Stripe Subscription is still active.

1. In the Stripe sandbox Dashboard, open **Customers**, and search for the test email. Delete each test Customer. Stripe cancels the Customer's Subscriptions.
2. To remove a test clock, delete the test clock. Stripe deletes its Customers and Subscriptions.
3. [Process the staging queue](#process-the-staging-queue). The site cancels the matching site subscriptions.
4. In wp-admin, open **Users**, and search for the test email. Delete each test user. WordPress deletes the user's site subscriptions with the account.
5. In the Salesforce **Membership** app, open **Contacts**, and delete each test Contact. Its Memberships stay, with an empty **Contact** field.
6. Open **Memberships**, and delete the Memberships with an empty **Contact** field.

The Stripe app keeps its own copies of Stripe events and sync logs in Salesforce. To clear them, follow these steps for each object, `stripeGC__Stripe_Event__c` and `stripeGC__Sync_Log__c`:

1. Export the record IDs. This example uses the sync log object:

   ```
   sf data query --target-org reader-sandbox --query "SELECT Id FROM stripeGC__Sync_Log__c" --result-format csv > ids.csv
   ```

2. Delete those records in bulk:

   ```
   sf data delete bulk --target-org reader-sandbox --sobject stripeGC__Sync_Log__c --file ids.csv --wait 10
   ```

## Reference

The following sections list the systems, IDs, events, cards and settings that the route uses.

### Systems

The following table lists each system and where to open it:

| System | Name | Where |
|---|---|---|
| Stripe | Subscriptions Staging sandbox, `acct_1UibxWCXDJDxFRZh` | [Stripe sandbox Dashboard](https://dashboard.stripe.com/acct_1UibxWCXDJDxFRZh/test/dashboard) |
| Payment Link | Chicago Reader Print Subscription, $100.00 per year | [Print subscription Payment Link](https://buy.stripe.com/test_00w5kCaCtfBo6LG4w05wI00) |
| Customer portal | Login page for members to manage their Subscription | [Customer portal login](https://billing.stripe.com/p/login/test_00w5kCaCtfBo6LG4w05wI00) |
| Staging site | chicagoreader.newspackstaging.com | [Staging wp-admin](https://chicagoreader.newspackstaging.com/wp-admin/) |
| Salesforce | Sandbox of the Fund for Alternative Journalism org | [Salesforce sandbox](https://thefundforalternativejournalism--events.sandbox.my.salesforce.com) |
| Plugin code | `chicago-reader-plugin`, module `MemberAccess` | [Pull request #11](https://github.com/Chicago-Reader-Staging/chicago-reader-plugin/pull/11) |
| Salesforce code and these docs | `salesforce-member-access`, private | [salesforce-member-access on GitHub](https://github.com/Chicago-Reader-Staging/salesforce-member-access) |
| Tracking | Linear NOI-95 | [NOI-95 in Linear](https://linear.app/noisycreekwoo/issue/NOI-95) |

### IDs

The following table lists the IDs that tie the systems together:

| Item | ID |
|---|---|
| Annual print Price, $100.00 per year | `price_1UifLMCXDJDxFRZhf0go56oO` |
| Second approved Price, for journey J42 | `price_1UkShXCXDJDxFRZhw3HHEJsj` |
| Payment Link | `plink_1UifLaCXDJDxFRZhO3kPBeco` |
| Staging webhook endpoint | `we_1Uk6BeCXDJDxFRZhMECEEOGJ` |
| Salesforce webhook endpoint, managed by the Stripe app | `we_1UkRfCCXDJDxFRZh574PHyba` |
| Site product, **Chicago Reader Print Member** | `11072133` |
| Access Control gate, **Print members (staging test)** | `11072138` |
| Gated test post | `11071486` |

### Webhook events

The staging webhook receives the following Stripe events:

- `checkout.session.completed`
- `customer.subscription.created`, `customer.subscription.updated` and `customer.subscription.deleted`
- `customer.subscription.paused` and `customer.subscription.resumed`
- `invoice.paid` and `invoice.payment_failed`
- `customer.updated`

### Test cards

Use any future expiry date and any three-digit CVC with these cards:

| Card number | Result |
|---|---|
| `4242 4242 4242 4242` | Payment succeeds |
| `4000 0025 0000 3155` | Stripe asks for 3D Secure; click **Complete** in the test window |
| `4000 0000 0000 0002` | Payment declined |
| `4000 0000 0000 0259` | Payment succeeds, then Stripe opens a dispute |

For more cards, see [Stripe testing](https://docs.stripe.com/testing).

### Settings

Both systems keep their own list of approved Prices. The two lists must match.

| Setting | Staging, **Settings > Member Access** | Salesforce, **Member Access Setting** metadata |
|---|---|---|
| Approved Price IDs | `price_1UifLMCXDJDxFRZhf0go56oO` and `price_1UkShXCXDJDxFRZhw3HHEJsj` | The same two Prices |
| Mode | Test | Not applicable |
| Member product | `11072133` | Not applicable |
| Attempts before an event fails | 5 | Not applicable |
| Alert email | mthompson@chicagoreader.com | mthompson@chicagoreader.com |

The staging settings also hold the Stripe key and the webhook signing secret. The page never shows them.
