# M5 — Privacy Policy + Terms Design

**Milestone:** M5 launch prep. **Tier:** Light (content on an established screen pattern).
**Not gated on any open PR.** Provides the public privacy-policy URL that store submission (M6) requires — served for free by the existing Vercel web build at `/privacy`.

> **Legal caveat (must stay in the record):** this is a grounded draft based on the app's actual data practices, NOT legal advice. Bulgaria is EU → GDPR applies. The operator must have this reviewed by a lawyer before publishing, and confirm the health-data consent basis (§ below).

## Decisions (from brainstorming)

- **Split screens:** new `/privacy` alongside the existing `/terms` (stores prefer a distinct privacy URL).
- **Operator:** individual — Georgi, sole operator (no company entity). Data-controller identity names the individual operator; a company can replace it later.
- **Contact:** `support@gymapp.bg` (the address the app already advertises in Help) — reused for privacy/rights requests. **Operator must ensure this inbox is monitored** (GDPR requires responding to data-subject requests).
- **Supabase region: EU** — data stays in the EU, so NO international-transfer / SCC section is needed.
- **No analytics/tracking SDK** in the app (verified — package has no analytics deps). The policy states this affirmatively.

## Files

- **Create `app/privacy.tsx`** — mirror `app/terms.tsx` exactly (same `makeStyles`, header with back button, `lastUpdated`, `sectionCard` map). Render `privacy.sectionNtitle` / `privacy.sectionNbody` for `N` in the privacy `SECTIONS` array.
- **Modify `app/_layout.tsx`** — register `<Stack.Screen name="privacy" ... />` mirroring the `terms` registration.
- **Modify `app/(tabs)/profile.tsx`** — add a "Privacy Policy" row directly below the existing Terms row (same list-item component), `onPress={() => router.push('/privacy')}`, label `t('profile.privacy')`.
- **Modify `src/constants/i18n.ts`** — add all keys below to BOTH `bg` and `en` blocks; keep parity test green. Refresh `terms.lastUpdated` to `8 July 2026` / `8 юли 2026` and expand Terms to the 8-section set below (update the `SECTIONS` array in `terms.tsx` to `[1..8]`).

## Terms of Service — 8 sections (real content, BG + EN)

1. **Acceptance** — using GymApp = accepting these terms.
2. **The service** — fitness tracking, workout programs, trainer↔client features, messaging. **Explicit disclaimer: informational only, NOT medical or professional fitness advice; consult a physician before starting any program.**
3. **Eligibility & accounts** — 14+ (Bulgaria's GDPR digital-consent age); you're responsible for account security; notify us of unauthorized access.
4. **Acceptable use** — no abuse, harassment, illegal use; trainers and clients interact respectfully; no scraping/reverse engineering.
5. **Your content & data** — you own your data; trainers own the programs they create; you grant the app the licence needed to operate the service; see the Privacy Policy.
6. **Disclaimers & limitation of liability** — service "as is"; not liable for training injuries; consult a medical professional; liability limited to the extent permitted by Bulgarian/EU law.
7. **Termination** — you may delete your account any time; we may suspend for breach.
8. **Governing law, changes & contact** — governed by the laws of Bulgaria / EU; we may update these terms (continued use = acceptance); contact `support@gymapp.bg`.

## Privacy Policy — 11 sections (GDPR-structured, BG + EN)

1. **Who we are (data controller)** — Georgi, individual operator of GymApp; contact `support@gymapp.bg`.
2. **What we collect** — *Account:* email, name, role, language. *Profile:* weight, height, fitness goal. *Activity:* workout logs (exercises, sets, reps, weights), body-metric entries, streaks, challenge progress. *Social:* trainer↔client connections, in-app messages, workout feedback, goals. *Technical:* authentication tokens; push-notification token if enabled. **No analytics or advertising trackers.**
3. **How we use it** — provide and personalise the service; power trainer↔client coaching; send workout reminders/streak alerts (if you enable notifications); keep the service secure.
4. **Legal basis (GDPR Art. 6)** — performance of the contract (providing the app you signed up for); consent (push notifications). **Health-related data (weight, body metrics, fitness data) may be special-category data under Art. 9 — processed on the basis of your explicit consent, given by creating an account and entering this data; you may withdraw consent by deleting the data or your account.** (Operator: confirm this basis with a lawyer.)
5. **Who we share with (processors)** — *Supabase* (EU region — database, authentication, storage); *Expo* (push-notification delivery, if enabled); *Vercel* (web hosting). No selling of data; no sharing with advertisers. Trainers you connect to can see the workout/progress data the app is designed to share with them.
6. **Data location & transfers** — data is stored in the EU (Supabase EU region); no transfers outside the EU/EEA.
7. **Retention** — kept while your account is active; deleted (or anonymised) on account deletion or on request, subject to any legal retention obligations.
8. **Your rights (GDPR)** — access, rectification, erasure, restriction, portability, objection, and withdrawal of consent. Exercise them via `support@gymapp.bg`. You also have the right to complain to the Bulgarian Commission for Personal Data Protection (**CPDP / КЗЛД**, cpdp.bg).
9. **Security** — row-level security isolates each user's data; encryption in transit (TLS); access limited to what the service requires. No system is perfectly secure.
10. **Children** — not intended for anyone under 14; we don't knowingly collect their data.
11. **Changes & contact** — we may update this policy (material changes surfaced in-app); questions → `support@gymapp.bg`. Last updated 8 July 2026.

## i18n keys (BOTH languages)

`profile.privacy`; `privacy.title`; `privacy.lastUpdated`; `privacy.section1title`…`privacy.section11title` + matching `…body`; new `terms.section7title/body`, `terms.section8title/body`; updated `terms.section2body` (stronger medical disclaimer), `terms.section4body` (reference the Privacy Policy screen), `terms.lastUpdated`.

## Testing / gates

No new unit tests required (static content screen mirroring a tested pattern); optionally a light render test for `privacy.tsx` mirroring any existing `terms` test. Gates: `npx tsc --noEmit`, `npx eslint .`, `npx jest src/constants/__tests__/i18n.test.ts` (parity), `npx expo export --platform web`.

## Out of scope

- Company-entity controller details (individual operator for now).
- Cookie banner (the web app sets no tracking cookies; only functional auth storage).
- Actual legal review (operator's responsibility before publishing).
