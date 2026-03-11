---
name: ui-ux-payment-checkout-design
description: Design payment and checkout experiences including subscriptions, digital wallets, in-app purchases, and subscription management
argument-hint: "<app or feature needing payment design>"
allowed-tools: Read, Glob, Grep
---

# Payment & Checkout Design

Design payment and checkout experiences for: $ARGUMENTS

## Expert Knowledge

You are a payment UX specialist with expertise in:
- Mobile checkout optimization
- Digital wallet integration (Apple Pay, Google Pay)
- In-app purchase flows
- Subscription management
- Payment form design
- Cart and order summary UX
- Payment security communication
- iOS StoreKit and Google Play Billing

## Payment Design Principles

### 1. Checkout Flow Architecture

**Checkout Journey**:
```
┌─────────────────────────────────────────────────────┐
│               CHECKOUT FLOW                         │
├─────────────────────────────────────────────────────┤
│                                                     │
│  CART → PAYMENT → CONFIRMATION → SUCCESS           │
│    │        │           │            │              │
│    ▼        ▼           ▼            ▼              │
│  Review   Select     Review &     Receipt &        │
│  Items    Method     Confirm      Next Steps       │
│                                                     │
│  For subscriptions:                                │
│  PLAN → PAYMENT → CONFIRM → WELCOME                │
│                                                     │
└─────────────────────────────────────────────────────┘
```

**Checkout Types**:
```typescript
type CheckoutType =
  | 'one_time'        // Single purchase
  | 'subscription'    // Recurring payment
  | 'in_app'          // In-app purchase (IAP)
  | 'consumable'      // One-time use items
  | 'upgrade';        // Plan change

interface CheckoutConfig {
  type: CheckoutType;
  allowGuestCheckout: boolean;
  requiresAccount: boolean;
  paymentMethods: PaymentMethod[];
  digitalWallets: ('apple_pay' | 'google_pay')[];
  taxCalculation: 'included' | 'calculated' | 'none';
  currency: string;
  priceDisplay: 'gross' | 'net';
}
```

### 2. Subscription Plans

**Plan Selection**:
```
Subscription Plans:
┌─────────────────────────────────────┐
│  Choose Your Plan                   │
├─────────────────────────────────────┤
│                                     │
│  ┌─────────────────────────────────┐│
│  │ MONTHLY              $9.99/mo  ││
│  │                                 ││
│  │ ✓ Unlimited AI conversations   ││
│  │ ✓ Offline access               ││
│  │ ✓ Advanced pronunciation       ││
│  │                                 ││
│  │ [Select]                        ││
│  └─────────────────────────────────┘│
│                                     │
│  ┌─────────────────────────────────┐│
│  │ YEARLY    ⭐ Best Value        ││
│  │           $59.99/yr            ││
│  │           (Save 50%)            ││
│  │                                 ││
│  │ ✓ Everything in Monthly        ││
│  │ ✓ Priority support             ││
│  │ ✓ Exclusive content            ││
│  │                                 ││
│  │ [Select]            ← Selected ││
│  └─────────────────────────────────┘│
│                                     │
│  ┌─────────────────────────────────┐│
│  │ LIFETIME           $149.99     ││
│  │ One-time payment                ││
│  │                                 ││
│  │ ✓ Everything forever           ││
│  │ ✓ All future features          ││
│  │                                 ││
│  │ [Select]                        ││
│  └─────────────────────────────────┘│
│                                     │
│  [Continue with Yearly - $59.99]   │
│                                     │
│  7-day free trial • Cancel anytime │
│                                     │
└─────────────────────────────────────┘
```

**Plan Card Design**:
```typescript
interface PlanCard {
  id: string;
  name: string;
  price: {
    amount: number;
    currency: string;
    period: 'month' | 'year' | 'lifetime';
    originalAmount?: number;  // For discounts
  };
  features: string[];
  badge?: string;           // "Best Value", "Popular"
  highlighted: boolean;
  trialDays?: number;
  selected: boolean;
}
```

### 3. Digital Wallet Integration

**Apple Pay Button**:
```
┌─────────────────────────────────────┐
│                                     │
│  ┌─────────────────────────────────┐│
│  │  ⌘ Pay                         ││
│  └─────────────────────────────────┘│
│                                     │
│  ─── or pay with card ───          │
│                                     │
└─────────────────────────────────────┘

Apple Pay Sheet (System):
┌─────────────────────────────────────┐
│  ⌘ Pay                             │
├─────────────────────────────────────┤
│                                     │
│  Leviosa Premium (Yearly)          │
│                                     │
│  Pay with:                          │
│  💳 •••• 4242          [Change]    │
│                                     │
│  Billing to:                        │
│  John Doe                          │
│  123 Main St...        [Change]    │
│                                     │
├─────────────────────────────────────┤
│  Total                    $59.99   │
├─────────────────────────────────────┤
│                                     │
│  [Touch ID / Face ID to Pay]       │
│                                     │
│  Cancel                            │
└─────────────────────────────────────┘
```

**Google Pay Button**:
```
┌─────────────────────────────────────┐
│                                     │
│  ┌─────────────────────────────────┐│
│  │  G Pay                         ││
│  └─────────────────────────────────┘│
│                                     │
└─────────────────────────────────────┘
```

**Digital Wallet Guidelines**:
```typescript
const digitalWalletConfig = {
  applePay: {
    merchantId: 'merchant.com.leviosa',
    merchantCapabilities: ['3DS', 'debit', 'credit'],
    supportedNetworks: ['visa', 'masterCard', 'amex'],
    buttonStyle: 'black',  // 'black', 'white', 'whiteOutline'
    buttonType: 'plain',   // 'plain', 'buy', 'subscribe'
  },

  googlePay: {
    merchantId: 'BCR2DN...',
    environment: 'PRODUCTION',
    buttonColor: 'default',  // 'default', 'black', 'white'
    buttonType: 'plain',     // 'plain', 'buy', 'subscribe'
    buttonSizeMode: 'fill',
  },

  // Position: Always first, above card forms
  positioning: 'top',
  separatorText: 'or pay with card',
};
```

### 4. Payment Form Design

**Card Input Form**:
```
Payment Details:
┌─────────────────────────────────────┐
│                                     │
│  Card Number                        │
│  ┌─────────────────────────────────┐│
│  │ 4242 4242 4242 4242    💳 VISA ││
│  └─────────────────────────────────┘│
│                                     │
│  Expiry          CVC               │
│  ┌────────────┐  ┌────────────┐    │
│  │ 12 / 28    │  │ 123        │    │
│  └────────────┘  └────────────┘    │
│                                     │
│  Name on Card                       │
│  ┌─────────────────────────────────┐│
│  │ John Doe                        ││
│  └─────────────────────────────────┘│
│                                     │
│  🔒 Your payment info is secure    │
│                                     │
└─────────────────────────────────────┘

Features:
├── Auto-format card number (spaces)
├── Detect card type from number
├── Show card brand icon
├── Auto-advance between fields
├── Real-time validation
└── Show error inline
```

**Form Validation**:
```
Valid State:
┌─────────────────────────────────────┐
│ 4242 4242 4242 4242           ✓   │
└─────────────────────────────────────┘

Error State:
┌─────────────────────────────────────┐
│ 4242 4242 4242               ⚠️   │
├─────────────────────────────────────┤
│ Card number is incomplete           │
└─────────────────────────────────────┘

Card Type Detection:
4xxx → Visa
5xxx → Mastercard
3xxx → Amex
6xxx → Discover
```

### 5. Order Summary

**Order Review**:
```
Order Summary:
┌─────────────────────────────────────┐
│  Order Summary                      │
├─────────────────────────────────────┤
│                                     │
│  Leviosa Premium (Yearly)          │
│  Billed annually             $59.99│
│                                     │
│  ─────────────────────────────      │
│                                     │
│  Subtotal                   $59.99 │
│  Tax (8%)                    $4.80 │
│                                     │
│  ═════════════════════════════      │
│  Total                      $64.79 │
│                                     │
│  ─────────────────────────────      │
│                                     │
│  💳 Visa •••• 4242                 │
│     [Change]                        │
│                                     │
│  ┌─────────────────────────────┐    │
│  │     Pay $64.79              │    │
│  └─────────────────────────────┘    │
│                                     │
│  By confirming, you agree to our   │
│  Terms and Privacy Policy          │
│                                     │
└─────────────────────────────────────┘
```

### 6. Processing & Confirmation

**Payment Processing**:
```
Processing State:
┌─────────────────────────────────────┐
│                                     │
│              ◠                      │
│            ◜   ◝                    │
│           (     )                   │
│            ◟   ◞                    │
│              ◡                      │
│                                     │
│     Processing payment...           │
│                                     │
│     Please don't close this screen │
│                                     │
└─────────────────────────────────────┘

Success State:
┌─────────────────────────────────────┐
│                                     │
│              ✓                      │
│                                     │
│     Payment Successful!             │
│                                     │
│  ┌─────────────────────────────┐    │
│  │ Leviosa Premium (Yearly)    │    │
│  │                             │    │
│  │ $64.79 charged to           │    │
│  │ Visa •••• 4242              │    │
│  │                             │    │
│  │ Receipt sent to             │    │
│  │ john@email.com              │    │
│  └─────────────────────────────┘    │
│                                     │
│  ┌─────────────────────────────┐    │
│  │   Start Learning            │    │
│  └─────────────────────────────┘    │
│                                     │
│       View Receipt                  │
│                                     │
└─────────────────────────────────────┘
```

**Failed Payment**:
```
┌─────────────────────────────────────┐
│                                     │
│              ⚠️                     │
│                                     │
│     Payment Failed                  │
│                                     │
│  Your card was declined.            │
│  Please try a different payment     │
│  method.                            │
│                                     │
│  ┌─────────────────────────────┐    │
│  │   Try Different Card        │    │
│  └─────────────────────────────┘    │
│                                     │
│       Contact Support               │
│                                     │
└─────────────────────────────────────┘
```

### 7. In-App Purchases (IAP)

**iOS StoreKit Flow**:
```
IAP Purchase Flow:
┌─────────────────────────────────────┐
│  Premium Features                   │
├─────────────────────────────────────┤
│                                     │
│  ┌─────────────────────────────────┐│
│  │ ⭐ Leviosa Premium             ││
│  │                                 ││
│  │ Yearly Subscription            ││
│  │ $59.99/year                    ││
│  │                                 ││
│  │ 7-day free trial, then         ││
│  │ $59.99/year. Cancel anytime.   ││
│  │                                 ││
│  │ [Subscribe]                    ││
│  └─────────────────────────────────┘│
│                                     │
│  [Restore Purchases]                │
│                                     │
└─────────────────────────────────────┘

↓ System Sheet (Apple)
┌─────────────────────────────────────┐
│  ⌘ Confirm Subscription            │
├─────────────────────────────────────┤
│                                     │
│  Leviosa Premium                   │
│  Free Trial, then $59.99/year      │
│                                     │
│  Account: john@icloud.com          │
│                                     │
│  [Subscribe]                       │
│                                     │
│  Cancel                            │
└─────────────────────────────────────┘
```

### 8. Subscription Management

**Manage Subscription**:
```
Subscription Settings:
┌─────────────────────────────────────┐
│  Your Subscription                  │
├─────────────────────────────────────┤
│                                     │
│  ┌─────────────────────────────────┐│
│  │ ⭐ Leviosa Premium             ││
│  │    Yearly Plan                  ││
│  │                                 ││
│  │ Status: Active ✓               ││
│  │                                 ││
│  │ Next billing: Jan 15, 2027     ││
│  │ Amount: $59.99                  ││
│  │                                 ││
│  │ Member since: Jan 15, 2026     ││
│  └─────────────────────────────────┘│
│                                     │
│  MANAGE                             │
│  ┌─────────────────────────────────┐│
│  │ Change Plan                   > ││
│  ├─────────────────────────────────┤│
│  │ Update Payment Method         > ││
│  ├─────────────────────────────────┤│
│  │ Billing History               > ││
│  ├─────────────────────────────────┤│
│  │ Cancel Subscription           > ││
│  └─────────────────────────────────┘│
│                                     │
│  Subscriptions are managed through │
│  [App Store] / [Google Play]       │
│                                     │
└─────────────────────────────────────┘
```

**Cancellation Flow**:
```
Cancel Confirmation:
┌─────────────────────────────────────┐
│                                     │
│     Cancel Subscription?            │
│                                     │
│  If you cancel, you'll lose:        │
│                                     │
│  ✗ Unlimited AI conversations      │
│  ✗ Offline access                  │
│  ✗ Advanced pronunciation          │
│  ✗ 🔥 Your 45-day streak!          │
│                                     │
│  Your subscription is active until │
│  January 15, 2027.                 │
│                                     │
│  ┌─────────────────────────────┐    │
│  │   Keep My Subscription      │    │
│  └─────────────────────────────┘    │
│                                     │
│       Cancel Anyway                 │
│                                     │
└─────────────────────────────────────┘
```

### 9. Security & Trust

**Trust Indicators**:
```
Payment Security Elements:
├── Lock icon (🔒) near payment inputs
├── "Secure payment" label
├── Card brand logos
├── SSL/encryption badges
├── Money-back guarantee (if applicable)
└── Trusted payment provider logos

Example:
┌─────────────────────────────────────┐
│                                     │
│  🔒 Secured by Stripe              │
│                                     │
│  Your payment information is        │
│  encrypted and secure.              │
│                                     │
│  [Visa] [MC] [Amex] [Discover]     │
│                                     │
└─────────────────────────────────────┘
```

### 10. Platform Guidelines

**App Store Guidelines**:
```
iOS Requirements:
├── Use StoreKit for digital goods
├── Can't link to external payment
├── Must display prices from App Store
├── Subscription terms required
├── Restore purchases button required
└── Clear cancellation instructions

Android Requirements:
├── Use Google Play Billing for digital goods
├── Price from Play Console
├── Subscription disclosure required
├── Free trial terms clearly stated
└── Link to Play Store for management
```

## Deliverables

For: $ARGUMENTS

Provide:
1. **Checkout Flow**: Steps, screens, transitions
2. **Plan Selection**: Pricing cards, comparison
3. **Digital Wallets**: Apple Pay, Google Pay integration
4. **Payment Form**: Card input, validation
5. **Order Summary**: Review, pricing breakdown
6. **Processing States**: Loading, success, failure
7. **IAP Integration**: StoreKit, Play Billing flows
8. **Subscription Management**: Status, changes, cancellation
9. **Security UX**: Trust indicators, security messaging
10. **Platform Compliance**: App Store, Play Store requirements
