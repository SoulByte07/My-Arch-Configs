# Example: Well-Framed Product Vision

This is a worked example showing what a solid vision doc looks like. It's concise, honest about what's unknown, and clear about what's in and out.

---

## Vision

Let any small business in India accept payments from any customer, anywhere, using nothing but a smartphone — with money in their bank account by the next morning.

## Problem Statement

Patchy internet, reliance on cash, and high card-reader costs mean millions of Indian small businesses (kirana stores, street vendors, service providers) can't take digital payments. When a customer wants to pay by card or UPI, the sale is lost. Current POS solutions cost ₹15,000+ upfront and need reliable power/internet.

The evidence: 63M MSMEs in India, only ~5% accept digital payments at point of sale. UPI usage is exploding (11B+ transactions/month) but isn't available for in-person business-to-business payments without a QR code setup the buyer and seller both understand.

## Value Proposition

Soundbox-style audio confirmation + a simple payment link the seller can text/share — no hardware, no monthly rental, no internet required at point of sale. The buyer pays how they want (card, UPI, wallet). The seller gets a voice confirmation in their local language.

## Target Audience

### Primary
Small retail shop owners in tier-2/3 Indian cities, age 30-55, comfortable with a basic feature phone or low-end Android, daily revenue ₹3,000-₹15,000.

### Others to consider
- Street food vendors (even lower tech comfort, higher churn)
- Freelance service providers (plumbers, electricians, tutors) — adjacent need, different usage pattern

---

## What We Might Build (Potential Capabilities)

### Capability 1: Payment Link via SMS/WhatsApp
- **What:** Seller enters amount → system generates a short link → seller shares via SMS or WhatsApp → buyer opens and pays with any method
- **Why it matters:** No app needed for buyer, no internet needed at the counter, works on any phone
- **Open questions:** Will rural users trust clicking a payment link? What about SIM swap fraud?

### Capability 2: Audio Confirmation (Soundbox Lite)
- **What:** Seller's phone speaks the payment confirmation in Hindi/Tamil/Bengali within 2 seconds of successful payment
- **Why it matters:** Trust signal. The soundbox is already familiar from PayTM. Sellers trust audio confirmations more than screen notifications.

### Capability 3: Daily Settlement Dashboard
- **What:** Simple SMS or WhatsApp summary at end of day — total collected, fees deducted, expected settlement time
- **Why it matters:** Merchants need to reconcile. Many don't check email or use apps.

### Other ideas considered
- NFC tap-to-pay — rejected because very few phones in target segment have NFC
- Storefront QR on printed material — useful but passive; doesn't help the "customer wants to pay right now" scenario

---

## Non-Goals

| Non-Goal | Rationale |
|----------|-----------|
| We will NOT build a consumer wallet | Competing with GPay/PhonePe is unwinnable. Accept their wallets instead. |
| We will NOT build an offline-first POS | Offline payment reconciliation is a fraud nightmare. Focus on online-with-retry. |
| We will NOT target enterprise or large retail | Their needs (inventory, GST reporting, terminal hardware) are a different product. |
| We will NOT handle cash withdrawal or micro-lending | Regulatory complexity doesn't match the core payment problem. |
| We will NOT support international payments | Cross-border FX and compliance are out of scope for an MVP. |

---

## Success Signals

| Signal | What to look for |
|--------|-----------------|
| Adoption | 1,000 merchants active (≥1 payment/week) within 3 months of soft launch |
| Stickiness | 70% of merchants who take their first payment are still active after 30 days |
| Payment success rate | >85% of initiated payments complete (baseline: ~70% for unoptimised payment links) |
| Seller NPS | >40 (given the target segment's baseline expectations) |

---

## Open Questions & Debates

- [ ] Should we build our own UPI integration or partner with an aggregator (Razorpay, Cashfree)?
- [ ] SMS costs ₹0.20-₹0.50 per message in India — would daily summaries be better as WhatsApp broadcast?
- [ ] What's the fraud model for a seller disputing a payment the customer says went through?
- [ ] Do we need a web dashboard, or is SMS/WhatsApp sufficient for merchant management?

---

## Risks & Concerns

| Risk | How we'd handle it |
|------|--------------------|
| UPI ecosystem moves fast — RBI could mandate changes that break our flows | Build abstracted payment layer; run on aggregator rails who handle compliance |
| Trust barrier — rural users won't click payment links from unknown numbers | Start with a known brand distribution partner (e.g., a bank or FMCG network) |
| Merchant education — sellers may struggle with even this simple flow | In-person onboarding via local agents; WhatsApp video walkthrough |
| Fraud — SIM swap or social engineering to intercept OTPs | Limit per-transaction value to ₹5,000 initially; flag unusual patterns |

---

## Supporting Context

### Competitive Landscape
- **PayTM Soundbox:** Hardware-based, ₹999 one-time, requires internet. Primarily for QR payments. Strong brand trust but doesn't solve the "customer wants to pay by card/UPI remotely" problem.
- **Google Pay / PhonePe:** Consumer apps. Merchants can display QR codes but there's no proactive "send payment request" flow for small sellers.
- **Pine Labs / Mswipe:** Full POS terminals. ₹15,000-₹25,000. Way too expensive. Enterprise-oriented.

### Constraints
- Regulatory: Must comply with RBI payment aggregation guidelines. Partner with an existing PA/PG.
- Platform: Mostly Android for merchants; buyers can be on any OS.
- Partnership: Payment aggregator takes 1-2% per transaction. Need to keep merchant pricing under 3%.

### Assumptions
- Sellers have a smartphone (feature phone won't work for the soundbox flow).
- Sellers are comfortable with WhatsApp (safe bet in India).
- Daily settlement via bank transfer is fast enough — no need for instant settlement (which adds cost).
