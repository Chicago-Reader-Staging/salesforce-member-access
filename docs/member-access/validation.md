# Member access validation record

| Owner | Last updated | Environments |
|---|---|---|
| Mike Thompson | 2026-12-08 | Stripe sandbox, staging site, Salesforce sandbox |

This record holds every test result for the member access route, the evidence behind each one, and the items that block a live launch. For how to run a test, see the [runbook](runbook.md).

## Summary

The project plan defines 58 journeys, J01 to J58. On 2026-12-08, the results stood as follows:

| Result | Journeys |
|---|---|
| Passed | 53, of which 7 passed on 2026-12-07 without recorded IDs |
| Failed | 2: J13 and J15 |
| Blocked | 1: J30 |
| Not run | 1: J28 |
| Ran, with no agreed expected result | 1: J23 |

All results come from staging, the Stripe sandbox and the Salesforce sandbox. Nothing has run on the live website or the live Salesforce org.

## Launch blockers and decisions

Each item needs an outcome before the route goes live:

| Item | Type | Owner | Status | Retest when |
|---|---|---|---|---|
| A member who deletes the site account keeps paying in Stripe, Salesforce stays Active, and the plugin creates a new account at the next renewal. Found in J23 and J50. | Launch blocker | Mike Thompson | Open | A fix is built |
| The Payment Link lets a current member pay twice. Fix: Stripe's **Limit customers to one subscription** setting. The portal login page is on; the setting is not. | Launch blocker | Mike Thompson | Waiting on the Dashboard setting | The setting is on: rerun J13 and J15 |
| A full refund or a dispute leaves access on. The project plan set this; the business has not signed off. | Policy decision | Mike Thompson | Open | After sign-off |
| A Stripe email change updates Salesforce but never the WordPress login email. Each side keeps its own email. | Policy decision | Mike Thompson | Open | After sign-off |
| J23: a deleted site account renews. The plan left the expected result open. | Policy decision | Mike Thompson | Open | After the account deletion fix |
| J30: the $0 site renewal order. It follows the site's own date, 2027-12-08 for the test subscriptions. | Not testable on staging now | Mike Thompson | Blocked | On the renewal date, or on live |
| J28: commenting. Comments are closed on every staging post. | Not testable on staging | Mike Thompson | Not run | If comments open |
| 7 journeys passed on 2026-12-07 without recorded IDs: J22, J27, J37, J40, J41, J43 and J45. | Evidence gap | Mike Thompson | Open | Next test round |
| 11 Salesforce sync logs from 2026-12-08 17:03 say "Data Import Error". The cause is unknown. | Investigation | Mike Thompson | Open | After investigation |
| The staging queue needs an admin to process it. A **Process queue** button is tracked in [NOI-116](https://linear.app/noisycreekwoo/issue/NOI-116). | Tooling | Mike Thompson | Not built | Not applicable |
| The Salesforce repository has no CI check, no required review and no production deploy manifest. | Before a live Salesforce deploy | Mike Thompson | Open | Before the first live deploy |

## Journey results

Each table gives the expected result from the project plan, the result, the date and the evidence. Evidence names the Stripe Subscription, the site user and site subscription, and the Salesforce Membership.

### Journeys at checkout

The following journeys start at the Payment Link:

| Journey | What happens | Expected on staging | Expected in Salesforce | Result | Date | Evidence |
|---|---|---|---|---|---|---|
| J01 | New person pays by card | New reader account; active site subscription | New Contact; Active Membership | Passed | 2026-12-08 | Stripe `sub_1UkRx2CXDJDxFRZhGRUw9tPz`; site user 766, subscription 11072163; Salesforce M-000025 |
| J02 | New person pays with a 3D Secure card | Same as J01 | Same as J01 | Passed | 2026-12-08 | Stripe `sub_1UkRysCXDJDxFRZhnFZ12FTf`; site user 767, subscription 11072164; Salesforce M-000026 |
| J03 | Bank declines the new person's card | No account; no subscription | None | Passed | 2026-12-08 | Declined card, persona Skyler Adams; no Subscription, account or Membership |
| J04 | New person closes the Payment Link without paying | None | None | Passed | 2026-12-08 | Unpaid Checkout Session for `morgan.ellis.qa@example.com`; no account |
| J05 | New person pays, then closes the tab before the thank-you page | Account and access from the webhook | Same as J01 | Passed | 2026-12-08 | Stripe `sub_1UkSfTCXDJDxFRZhwxKWnwmf`; site user 768, subscription 11072165; Salesforce M-000027 |
| J06 | Newsletter subscriber pays with that email | Same account; site subscription added | Contact; Active Membership | Passed | 2026-12-08 | Stripe `sub_1UkSkuCXDJDxFRZh2VUAARun`; site user 773, subscription 11072177; Salesforce M-000031 |
| J07 | Registered reader pays with the account email | Same account; site subscription added | Contact; Active Membership | Passed | 2026-12-08 | Stripe `sub_1UkQsmCXDJDxFRZhi34KrNHv`; site user 757, subscription 11072155; Salesforce M-000017 |
| J08 | One-time donor pays with the donor email | Same account; donation unchanged; site subscription added | Contact; Active Membership | Passed | 2026-12-08 | Stripe `sub_1UkSlJCXDJDxFRZhyp0W8mEe`; site user 774, subscription 11072178; Salesforce M-000032; donation order 11072170 |
| J09 | Active recurring donor pays | Same account; donation subscription unchanged | Contact; Active Membership | Passed | 2026-12-08 | Stripe `sub_1UkSleCXDJDxFRZhGL2ROMpk`; site user 775, subscription 11072179; Salesforce M-000033; donation subscription 11072171 |
| J10 | Former recurring donor pays | Same account; cancelled donation unchanged | Contact; Active Membership | Passed | 2026-12-08 | Stripe `sub_1UkSm4CXDJDxFRZhAavRXyZn`; site user 776, subscription 11072180; Salesforce M-000034; donation subscription 11072172 |
| J11 | Donor with a failed donation payment pays | Same account; donation still on hold | Contact; Active Membership | Passed | 2026-12-08 | Stripe `sub_1UkSmUCXDJDxFRZhl0jDHXoJ`; site user 777, subscription 11072181; Salesforce M-000035; donation subscription 11072173 |
| J12 | Person with hand-added access pays | Hand-added subscription stays; Stripe-backed subscription added | Contact; Active Membership | Passed | 2026-12-08 | Stripe `sub_1UkSn1CXDJDxFRZhxJhwPtWb`; site user 778, subscription 11072182; Salesforce M-000036; hand-added subscription 11072176 |
| J13 | Current member opens the Payment Link again | Stripe sends the person to the customer portal | No change | Failed | 2026-12-08 | Before the one-subscription setting. Payment Link opened with `riley.nakamura.qa@example.com`; full checkout shown |
| J14 | Former member pays again | Same account; new site subscription; old one stays cancelled | New Active Membership | Passed | 2026-12-08 | Stripe `sub_1UkRmtCXDJDxFRZh3q0j1U6D`; site user 762, subscription 11072162; Salesforce M-000024; earlier subscription 11072158 |
| J15 | Member with a failed payment opens the Payment Link | Stripe sends the person to the customer portal | No change | Failed | 2026-12-08 | Before the one-subscription setting. Same check as J13 |
| J16 | Signed-in reader pays | Stays signed in; access on the next page | Contact; Active Membership | Passed | 2026-12-08 | Stripe `sub_1UkTdyCXDJDxFRZhwH8jRyqr`; site user 786, subscription 11072188; Salesforce M-000043 |
| J17 | Reader signed in as email A pays with email B | Account A unchanged; new account for email B | Contact for email B | Passed | 2026-12-08 | Stripe `sub_1UkTf6CXDJDxFRZhjHLnRADm`; site user 788, subscription 11072189; Salesforce M-000044; account A is user 787 |
| J18 | Reader with an account under email A pays with email B | New account for email B | Contact for email B | Passed | 2026-12-08 | Stripe `sub_1UkSnMCXDJDxFRZhTWHI3eCJ`; site user 783, subscription 11072183; Salesforce M-000037; account A is user 779 |
| J19 | Reader pays with the same email in different capitals | Same account | One Contact | Passed | 2026-12-08 | Stripe `sub_1UkQsuCXDJDxFRZhqfxdHKQ5`; site user 759, subscription 11072156; Salesforce M-000019 |
| J20 | Staff member pays with a staff email | Staff account unchanged; no site subscription; conflict reported | Contact; Active Membership | Passed | 2026-12-08 | Stripe `sub_1UkQsrCXDJDxFRZhf5STXQGX`; site user 758; Salesforce M-000018; conflict logged |
| J21 | Author pays with the author email | Author account unchanged; no site subscription; conflict reported | Contact; Active Membership | Passed | 2026-12-08 | Stripe `sub_1UkSnoCXDJDxFRZhPHhEnPa1`; site user 780; Salesforce M-000038; conflict logged |
| J22 | Returning person gets a second Stripe Customer | Same account; second Customer ID linked | Same Contact; new Active Membership | Passed; IDs not recorded | 2026-12-07 | Retest to record IDs |
| J23 | Person who deleted the site account renews | Not decided | Membership stays Active | Ran | 2026-12-08 | Renewal created a new account; Salesforce Active. Stripe `sub_1UkSgSCXDJDxFRZhqsFi6ZQx`; site user 772, subscription 11072169; Salesforce M-000029; deleted user 770 |

### Journeys after joining

The following journeys start with an existing member:

| Journey | What happens | Expected on staging | Expected in Salesforce | Result | Date | Evidence |
|---|---|---|---|---|---|---|
| J24 | Member signs in with an emailed code | Signed in | Not applicable | Passed | 2026-12-08 | Stripe `sub_1UkTISCXDJDxFRZhJeSJz8MO`; site user 785, subscription 11072187; Salesforce M-000042 |
| J25 | Member opens a sign-in link on another network | Newspack refuses the link; the code works | Not applicable | Passed | 2026-12-08 | User 785; sign-in link refused from another IP address |
| J26 | Member signs in with a different email | No member access | Not applicable | Passed | 2026-12-08 | User 786 before it paid; paywall shown |
| J27 | Member opens a gated post | Full post shown | Not applicable | Passed; IDs not recorded | 2026-12-07 | Retest to record IDs |
| J28 | Member comments | Comment accepted | Not applicable | Not run | Not applicable | Comments closed on every staging post |
| J29 | Member opens **My Account** | Subscription shows; no price, card or cancel option | Not applicable | Passed | 2026-12-08 | User 785, subscription 11072187 |
| J30 | Renewal payment succeeds | $0 renewal order; access stays | Membership stays Active | Blocked | Not applicable | The $0 renewal runs on the site's own date, 2027-12-08. Stripe `sub_1UkPzjCXDJDxFRZhHXfXxNE8`; site user 755, subscription 11072152; Salesforce M-000014 |
| J31 | Renewal payment fails | On hold; paywall shown | Lapsed | Passed | 2026-12-08 | Stripe `sub_1UkQvbCXDJDxFRZhePxvxatb`; site user 764, subscription 11072160; Salesforce M-000021 |
| J32 | Member fixes the card and the retry succeeds | Active; access returns | Active | Passed | 2026-12-08 | Paid in the Dashboard. Stripe `sub_1UkQveCXDJDxFRZhFVotz9kq`; site user 763, subscription 11072159; Salesforce M-000022 |
| J33 | All retries fail | Cancelled | Ended | Passed | 2026-12-08 | Stripe `sub_1UkPzmCXDJDxFRZh5113ws9h`; site user 756, subscription 11072153; Salesforce M-000015 |
| J34 | Subscription cancelled immediately in Stripe | Cancelled; access ends | Ended | Passed | 2026-12-08 | Stripe `sub_1UkRmtCXDJDxFRZh3q0j1U6D`; site user 762, subscription 11072162; Salesforce M-000024 |
| J35 | Member cancels at the end of the period | Access stays until the period ends | Scheduled End filled | Passed | 2026-12-08 | Stripe `sub_1UkSgPCXDJDxFRZhGmss2UVE`; site user 769, subscription 11072166; Salesforce M-000028 |
| J36 | Member undoes the cancellation | Access stays | Scheduled End cleared | Passed | 2026-12-08 | Stripe `sub_1UkSgVCXDJDxFRZh12plJ75x`; site user 771, subscription 11072168; Salesforce M-000030 |
| J37 | Member changes the shipping address | WooCommerce address updated | Mailing address updated | Passed; IDs not recorded | 2026-12-07 | Retest to record IDs |
| J38 | Member changes email in Stripe | Login email unchanged; conflict reported | Contact email updated | Passed | 2026-12-08 | Stripe `sub_1UkFIWCXDJDxFRZh6gX4Ws3k`; site user 751; Salesforce M-000008 |
| J39 | Member changes the login email in **My Account** | Same account; access stays | Not applicable | Passed | 2026-12-08 | Stripe `sub_1UkTISCXDJDxFRZhJeSJz8MO`; site user 785, subscription 11072187; Salesforce M-000042 |
| J40 | Payment fully refunded | Access stays | Stays Active | Passed; IDs not recorded | 2026-12-07 | Retest to record IDs |
| J41 | Payment disputed | Access stays | Stays Active | Passed; IDs not recorded | 2026-12-07 | Retest to record IDs |
| J42 | Price changed to another approved Price | Access stays | Stays Active | Passed | 2026-12-08 | Stripe `sub_1UkSgVCXDJDxFRZh12plJ75x`; site user 771, subscription 11072168; Salesforce M-000030 |
| J43 | Stripe Customer deleted | Cancelled; access ends | Ended | Passed; IDs not recorded | 2026-12-07 | Retest to record IDs |
| J44 | Site subscription cancelled by hand in wp-admin | Reconciliation restores access | No change | Passed | 2026-12-07 | Replaced with a new active subscription. Stripe `sub_1UkFIWCXDJDxFRZh6gX4Ws3k`; site user 751, subscription 11072144, replaced by 11072151 |
| J45 | Hand-added subscription during a reconciliation | Left alone | Not applicable | Passed; IDs not recorded | 2026-12-07 | Retest to record IDs |
| J46 | One of two print subscriptions cancelled | Access stays | One Ended; one Active | Passed | 2026-12-07 | Stripe `sub_1UkFFmCXDJDxFRZh2vQ4BQMO`; site user 750, subscription 11072143; Salesforce M-000007; second Subscription `sub_1UkFSzCXDJDxFRZhOHDzWKW8`, Salesforce M-000011 |
| J47 | Member who also donates cancels the donation | Member access stays | No change | Passed | 2026-12-08 | Stripe `sub_1UkSoGCXDJDxFRZhOQ5bV7Tu`; site user 781, subscription 11072184; Salesforce M-000039; donation subscription 11072174 |
| J48 | Member who also donates loses the membership | Donation stays active; member access ends | Ended | Passed | 2026-12-08 | Stripe `sub_1UkSojCXDJDxFRZhMr5tW9rB`; site user 782, subscription 11072185; Salesforce M-000040; donation subscription 11072175 |
| J49 | Former member rejoins | Same account; new site subscription | New Active Membership | Passed | 2026-12-08 | Stripe `sub_1UkRmtCXDJDxFRZh3q0j1U6D`; site user 762, subscription 11072162; Salesforce M-000024 |
| J50 | Member deletes the account in **My Account** | Account removed | Stays Active | Passed | 2026-12-08 | Stripe keeps billing. Stripe `sub_1UkTj3CXDJDxFRZhl3Du8pky`; site user 789, subscription 11072190; Salesforce M-000045; user and subscription deleted |

### Journeys when something breaks

The following journeys test failures outside the reader's control:

| Journey | What happens | Expected on staging | Expected in Salesforce | Result | Date | Evidence |
|---|---|---|---|---|---|---|
| J51 | Webhook down during a sign-up | Stripe resends; access once the webhook is back | Contact and Membership created | Passed | 2026-12-08 | Event resent by hand after the webhook came back. Stripe `sub_1UkSshCXDJDxFRZhiMRGv0FW`; site user 784, subscription 11072186; Salesforce M-000041 |
| J52 | Webhook down longer than Stripe resends | Reconciliation grants access | Contact and Membership created | Passed | 2026-12-08 | Stripe `sub_1UkQvYCXDJDxFRZhjMNKU3bi`; site user 765, subscription 11072161; Salesforce M-000023 |
| J53 | Events arrive out of order | Site matches Stripe | Salesforce matches Stripe | Passed | 2026-12-08 | Event `evt_1UkSokCXDJDxFRZhW2B3vJ4O` resent after the cancel; subscription 11072185 stayed cancelled |
| J54 | Payment Link on the wrong Stripe account | No access | None | Passed | 2026-12-08 | Event signed with another secret; HTTP 400 |
| J55 | Stripe app in Salesforce disconnected | Site access as normal | Catches up after reconnecting | Passed | 2026-12-08 | Salesforce M-000021 and M-000022 after the reconnect |
| J56 | Thank-you page served from the page cache | Page shows; no one signed in | Not applicable | Passed | 2026-12-08 | Response header `Batcache-Set`; no reader signed in |
| J57 | Mailchimp after a deploy | No Mailchimp connection | Not applicable | Passed | 2026-12-08 | Newspack newsletter provider `manual`; Mailchimp key empty |
| J58 | Revenue reports after all journeys | No member revenue in WooCommerce Analytics | Not applicable | Passed | 2026-12-08 | WooCommerce Analytics shows no revenue for product 11072133 |

### Other tests

The following tests are not journeys in the plan:

| Test | Result | Date |
|---|---|---|
| The same event sent twice | No change on the second event | 2026-12-07 |
| Subscription without an approved print Price | Ignored; no account | 2026-12-08 |
| Free trial | Access during the trial | 2026-12-07 |
| Approved Price removed from an active Subscription | Site on hold; Salesforce Lapsed | 2026-12-07 |
| Stripe rate limit | Events retried after 1 and 2 minutes | 2026-12-08 |
| Plugin deploy while the site is in use | No error pages during the swap | 2026-12-08 |

## Change log

- 2026-12-08: First version, split from the runbook. Added evidence for each journey and the launch blockers table.
