# Member access validation record

| Owner | Last updated | Environments |
|---|---|---|
| Mike Thompson | 2026-12-08 | Stripe sandbox, staging site, Salesforce sandbox |

This record holds every test result for the member access route, the evidence behind each one, and the items that block a live launch. For how to run a test, see the [runbook](runbook.md).

## Summary

The project plan defines 58 journeys, J01 to J58. On 2026-12-08, the results stood as follows:

| Result | Journeys |
|---|---|
| Passed | 56, of which 3 pass under decisions made on 2026-12-08: J13, J15 and J23 |
| Blocked | 1: J30 |
| Not run | 1: J28 |

All results come from staging, the Stripe sandbox and the Salesforce sandbox. Nothing has run on the live website or the live Salesforce org.

## Launch blockers and decisions

Each open item needs an outcome before the route goes live. Decided items stay in the table as a record.

| Item | Type | Owner | Status | Retest when |
|---|---|---|---|---|
| A current member can pay on the Payment Link again and get a second subscription. Stripe's one-subscription setting is not used. | Decision | Mike Thompson | Decided 2026-12-08 | Not applicable |
| Deleting the website account does not cancel the print subscription. The member cancels in the Stripe customer portal. Until then, Stripe keeps billing, Salesforce stays Active, and the plugin recreates the account at the next renewal or reconciliation. Newspack's delete warning says recurring payments are cancelled, which does not apply to the print subscription. | Decision | Mike Thompson | Decided 2026-12-08 | Not applicable |
| A full refund or a dispute leaves access on. | Policy decision | Mike Thompson | Decided 2026-12-08 | Not applicable |
| A Stripe email change updates Salesforce but never the WordPress login email. Each side keeps its own email. | Policy decision | Mike Thompson | Decided 2026-12-08 | Not applicable |
| J30: the $0 site renewal order. It follows the site's own date, 2027-12-08 for the test subscriptions. | Not testable on staging now | Mike Thompson | Blocked | On the renewal date, or on live |
| J28: commenting. Comments are closed on every staging post. | Run on the live site | Mike Thompson | Not run | After the live launch, where comments are open |
| An older duplicate Salesforce connector endpoint still subscribed to `checkout.session.completed`. The managed package rejected those deliveries before saving an event record, and both connector endpoints delivered every other event twice. The stale endpoint was deleted. The remaining endpoint excludes checkout events, and **Member: Sync Membership** now creates or updates the Contact from the synced Stripe Customer. A new-Contact test and an existing-Contact test both created one Active Membership and copied the complete name, email, Customer ID and two-line address. | Connector configuration | Mike Thompson | Resolved 2026-12-08 | Monitor the next live-like checkout |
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
| J13 | Current member opens the Payment Link again | Checkout shown; paying again adds a second site subscription | Second Active Membership | Passed under the 2026-12-08 decision | 2026-12-08 | Payment Link opened with `riley.nakamura.qa@example.com`; full checkout shown. Two subscriptions for one person: J46 |
| J14 | Former member pays again | Same account; new site subscription; old one stays cancelled | New Active Membership | Passed | 2026-12-08 | Stripe `sub_1UkRmtCXDJDxFRZh3q0j1U6D`; site user 762, subscription 11072162; Salesforce M-000024; earlier subscription 11072158 |
| J15 | Member with a failed payment opens the Payment Link | Checkout shown; paying again adds a second site subscription | Second Active Membership | Passed under the 2026-12-08 decision | 2026-12-08 | Same check as J13 |
| J16 | Signed-in reader pays | Stays signed in; access on the next page | Contact; Active Membership | Passed | 2026-12-08 | Stripe `sub_1UkTdyCXDJDxFRZhwH8jRyqr`; site user 786, subscription 11072188; Salesforce M-000043 |
| J17 | Reader signed in as email A pays with email B | Account A unchanged; new account for email B | Contact for email B | Passed | 2026-12-08 | Stripe `sub_1UkTf6CXDJDxFRZhjHLnRADm`; site user 788, subscription 11072189; Salesforce M-000044; account A is user 787 |
| J18 | Reader with an account under email A pays with email B | New account for email B | Contact for email B | Passed | 2026-12-08 | Stripe `sub_1UkSnMCXDJDxFRZhTWHI3eCJ`; site user 783, subscription 11072183; Salesforce M-000037; account A is user 779 |
| J19 | Reader pays with the same email in different capitals | Same account | One Contact | Passed | 2026-12-08 | Stripe `sub_1UkQsuCXDJDxFRZhqfxdHKQ5`; site user 759, subscription 11072156; Salesforce M-000019 |
| J20 | Staff member pays with a staff email | Staff account unchanged; no site subscription; conflict reported | Contact; Active Membership | Passed | 2026-12-08 | Stripe `sub_1UkQsrCXDJDxFRZhf5STXQGX`; site user 758; Salesforce M-000018; conflict logged |
| J21 | Author pays with the author email | Author account unchanged; no site subscription; conflict reported | Contact; Active Membership | Passed | 2026-12-08 | Stripe `sub_1UkSnoCXDJDxFRZhPHhEnPa1`; site user 780; Salesforce M-000038; conflict logged |
| J22 | Returning person gets a second Stripe Customer | Same account; second Customer ID linked | Same Contact; new Active Membership | Passed | 2026-12-08 | Former member Rowan Price; Stripe `sub_1UkW0YCXDJDxFRZh1gJGC0M0`, second Customer `cus_Vm48e0JiyjhoOM`; same site user 769, new subscription 11072193; same Contact with both Customer IDs, Salesforce M-000048 |
| J23 | Person who deleted the site account renews | Same Stripe Subscription keeps billing; renewal creates a new account | Membership stays Active | Passed under the 2026-12-08 decision | 2026-12-08 | Renewal created a new account; Salesforce Active. Stripe `sub_1UkSgSCXDJDxFRZhqsFi6ZQx`; site user 772, subscription 11072169; Salesforce M-000029; deleted user 770 |

### Journeys after joining

The following journeys start with an existing member:

| Journey | What happens | Expected on staging | Expected in Salesforce | Result | Date | Evidence |
|---|---|---|---|---|---|---|
| J24 | Member signs in with an emailed code | Signed in | Not applicable | Passed | 2026-12-08 | Stripe `sub_1UkTISCXDJDxFRZhJeSJz8MO`; site user 785, subscription 11072187; Salesforce M-000042 |
| J25 | Member opens a sign-in link on another network | Newspack refuses the link; the code works | Not applicable | Passed | 2026-12-08 | User 785; sign-in link refused from another IP address |
| J26 | Member signs in with a different email | No member access | Not applicable | Passed | 2026-12-08 | User 786 before it paid; paywall shown |
| J27 | Member opens a gated post | Full post shown | Not applicable | Passed | 2026-12-08 | Site user 785 signed in with an emailed code and saw the full gated post during J24 |
| J28 | Member comments | Comment accepted | Not applicable | Not run | Not applicable | Comments closed on every staging post; run on the live site after launch |
| J29 | Member opens **My Account** | Subscription shows; no price, card or cancel option | Not applicable | Passed | 2026-12-08 | User 785, subscription 11072187 |
| J30 | Renewal payment succeeds | $0 renewal order; access stays | Membership stays Active | Blocked | Not applicable | The $0 renewal runs on the site's own date, 2027-12-08. Stripe `sub_1UkPzjCXDJDxFRZhHXfXxNE8`; site user 755, subscription 11072152; Salesforce M-000014 |
| J31 | Renewal payment fails | On hold; paywall shown | Lapsed | Passed | 2026-12-08 | Stripe `sub_1UkQvbCXDJDxFRZhePxvxatb`; site user 764, subscription 11072160; Salesforce M-000021 |
| J32 | Member fixes the card and the retry succeeds | Active; access returns | Active | Passed | 2026-12-08 | Paid in the Dashboard. Stripe `sub_1UkQveCXDJDxFRZhFVotz9kq`; site user 763, subscription 11072159; Salesforce M-000022 |
| J33 | All retries fail | Cancelled | Ended | Passed | 2026-12-08 | Stripe `sub_1UkPzmCXDJDxFRZh5113ws9h`; site user 756, subscription 11072153; Salesforce M-000015 |
| J34 | Subscription cancelled immediately in Stripe | Cancelled; access ends | Ended | Passed | 2026-12-08 | Stripe `sub_1UkRmtCXDJDxFRZh3q0j1U6D`; site user 762, subscription 11072162; Salesforce M-000024 |
| J35 | Member cancels at the end of the period | Access stays until the period ends | Scheduled End filled | Passed | 2026-12-08 | Stripe `sub_1UkSgPCXDJDxFRZhGmss2UVE`; site user 769, subscription 11072166; Salesforce M-000028 |
| J36 | Member undoes the cancellation | Access stays | Scheduled End cleared | Passed | 2026-12-08 | Stripe `sub_1UkSgVCXDJDxFRZh12plJ75x`; site user 771, subscription 11072168; Salesforce M-000030 |
| J37 | Member changes the shipping address | WooCommerce address updated | Mailing address updated | Passed | 2026-12-08 | Stripe Customer `cus_Vlypha1k7SBHIm`, shipping changed to 1500 N Milwaukee Ave, Apt 4R; site user 760 WooCommerce shipping updated; Salesforce M-000016 Contact mailing street updated |
| J38 | Member changes email in Stripe | Login email unchanged; conflict reported | Contact email updated | Passed | 2026-12-08 | Stripe `sub_1UkFIWCXDJDxFRZh6gX4Ws3k`; site user 751; Salesforce M-000008 |
| J39 | Member changes the login email in **My Account** | Same account; access stays | Not applicable | Passed | 2026-12-08 | Stripe `sub_1UkTISCXDJDxFRZhJeSJz8MO`; site user 785, subscription 11072187; Salesforce M-000042 |
| J40 | Payment fully refunded | Access stays | Stays Active | Passed | 2026-12-08 | Refund `re_3UkQsmCXDJDxFRZh1pTsozk0` of $100.00 on Stripe `sub_1UkQsmCXDJDxFRZhi34KrNHv`; site user 757, subscription 11072155 stays active; Salesforce M-000017 Active |
| J41 | Payment disputed | Access stays | Stays Active | Passed | 2026-12-08 | Dispute `du_1UkW0CCXDJDxFRZhyt0yw4XM` on Stripe `sub_1UkW0DCXDJDxFRZhQkPERtnU`; site user 791, subscription 11072192 stays active; Salesforce M-000047 Active |
| J42 | Price changed to another approved Price | Access stays | Stays Active | Passed | 2026-12-08 | Stripe `sub_1UkSgVCXDJDxFRZh12plJ75x`; site user 771, subscription 11072168; Salesforce M-000030 |
| J43 | Stripe Customer deleted | Cancelled; access ends | Ended | Passed | 2026-12-08 | Stripe Customer `cus_Vm48LdD0RRfOpO` deleted, Subscription `sub_1UkVzuCXDJDxFRZhUQubOghN`; site user 790, subscription 11072191 cancelled, paywall shown; Salesforce M-000046 Ended |
| J44 | Site subscription cancelled by hand in wp-admin | Reconciliation restores access | No change | Passed | 2026-12-07 | Replaced with a new active subscription. Stripe `sub_1UkFIWCXDJDxFRZh6gX4Ws3k`; site user 751, subscription 11072144, replaced by 11072151 |
| J45 | Hand-added subscription during a reconciliation | Left alone | Not applicable | Passed | 2026-12-08 | Hand-added site subscription 11072176, user 778, unchanged by the reconciliation of 2026-12-08 21:34: status active, last modified 18:04 |
| J46 | One of two print subscriptions cancelled | Access stays | One Ended; one Active | Passed | 2026-12-07 | Stripe `sub_1UkFFmCXDJDxFRZh2vQ4BQMO`; site user 750, subscription 11072143; Salesforce M-000007; second Subscription `sub_1UkFSzCXDJDxFRZhOHDzWKW8`, Salesforce M-000011 |
| J47 | Member who also donates cancels the donation | Member access stays | No change | Passed | 2026-12-08 | Stripe `sub_1UkSoGCXDJDxFRZhOQ5bV7Tu`; site user 781, subscription 11072184; Salesforce M-000039; donation subscription 11072174 |
| J48 | Member who also donates loses the membership | Donation stays active; member access ends | Ended | Passed | 2026-12-08 | Stripe `sub_1UkSojCXDJDxFRZhMr5tW9rB`; site user 782, subscription 11072185; Salesforce M-000040; donation subscription 11072175 |
| J49 | Former member rejoins | Same account; new site subscription | New Active Membership | Passed | 2026-12-08 | Stripe `sub_1UkRmtCXDJDxFRZh3q0j1U6D`; site user 762, subscription 11072162; Salesforce M-000024 |
| J50 | Member deletes the account in **My Account** | Account removed | Stays Active | Passed | 2026-12-08 | Stripe keeps billing. Stripe `sub_1UkTj3CXDJDxFRZhl3Du8pky`; site user 789, subscription 11072190; Salesforce M-000045; user and subscription deleted. The 21:34 reconciliation then created user 792 and subscription 11072194 for the same Stripe Subscription |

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
| Payment Link checkout after the Salesforce checkout-event fix | Stripe `sub_1UkWsYCXDJDxFRZh64lidAeu`; site user 793, subscription 11072195, access; Salesforce M-000051 Active with name, Customer ID and address; no Stripe app errors | 2026-12-08 |

## Change log

- 2026-12-08: Removed the stale duplicate Salesforce connector endpoint. Verified the customer/subscription route for both a new Contact and an existing Contact, then removed the unused checkout-event Flow and parser.
- 2026-12-08: Rebuilt pull request #11 as member access only. The Stripe Account B removal, deploy changes and commit checks moved to pull requests #12, #13 and #14.
- 2026-12-08: Decided that refunds, disputes and Stripe email changes keep access and the login as they are; J28 moves to the live site.
- 2026-12-08: Ran a fresh Payment Link checkout after the checkout-event fix; removed the unused checkout-event fields.
- 2026-12-08: Traced the Stripe app errors to `checkout.session.completed`.
- 2026-12-08: Reran the 7 journeys without IDs, J22, J27, J37, J40, J41, J43 and J45; all passed. Recorded the decisions on paying twice and account deletion.
- 2026-12-08: First version, split from the runbook. Added evidence for each journey and the launch blockers table.
