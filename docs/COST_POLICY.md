# Cost policy

**Zero additional cost for the prototype.** No purchases, no paid billing,
no paid infrastructure, no paid AI APIs.

## What M00 uses

| Component | Cost basis |
| --- | --- |
| GitHub Actions, standard `ubuntu-24.04` runners | GitHub's billing docs: "GitHub Actions usage is free for standard GitHub-hosted runners in public repositories, and for self-hosted runners." ([source](https://docs.github.com/en/actions/concepts/billing-and-usage)) |
| GitHub Releases for the public demo APK | Free for public repositories. |
| Workflow artifacts | Kept for 7 days (`retention-days: 7`). |
| Flutter SDK, Android SDK on the runner, Obtainium | Free and open source. |

## Billing risks and rules

- **Keep the demo repository public.** Private repositories consume the
  account's included Actions minutes and storage; beyond that, usage is billed
  if a payment method and spending limit allow it. Keep the Actions spending
  limit at $0 (the default for accounts without a payment method).
- Never switch `runs-on` to larger or paid runners (for example `-large`,
  GPU or macOS runners in private repositories).
- Every job has `timeout-minutes` so a hung build cannot run for hours.
- Concurrency cancels superseded runs.
- Do not add services that need a credit card, even on a free tier.

Re-check the official billing page before changing runners or repository
visibility, because terms change.
