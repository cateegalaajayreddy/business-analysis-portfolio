# Acceptance Criteria — E-commerce Checkout Redesign

Format: Gherkin (Given/When/Then), traceable to `User_Stories.md`.

---

## US-101 — Checkout without an account

**AC1 — Guest checkout entry point**
```
Given I have items in my cart
When I click "Checkout"
Then I am presented with the option to "Checkout as Guest" or "Sign In"
And I am not required to create an account to proceed
```

**AC2 — Required guest information**
```
Given I choose "Checkout as Guest"
When I proceed to the shipping step
Then I am only asked for name, shipping address, email, and phone number
And no password or account fields are shown
```

---

## US-103 — See full price breakdown before payment

**AC1 — Itemized order summary**
```
Given I am on the checkout page with items in my cart
When the page loads
Then I see subtotal, shipping cost, estimated tax, discounts, and total
displayed before I reach the payment step
```

**AC2 — Real-time updates**
```
Given I change my shipping method or apply a promo code
When the change is submitted
Then the order summary updates within 1 second without a full page reload
```

---

## US-104 — Apply a promo code

**AC1 — Valid code**
```
Given I have a valid promo code
When I enter it in the promo code field and click "Apply"
Then the discount is reflected in the order summary immediately
And a confirmation message states the amount saved
```

**AC2 — Invalid or expired code**
```
Given I enter an invalid or expired promo code
When I click "Apply"
Then an inline error message explains the code could not be applied
And the order total remains unchanged
```

---

## US-105 — Multiple payment options

**AC1 — Payment method selection**
```
Given I am on the payment step
When the page loads
Then I can choose from at least: credit/debit card, digital wallet, and buy-now-pay-later
```

**AC2 — Payment failure handling**
```
Given my payment is declined
When the decline response is received
Then I see a clear, non-technical error message
And my cart contents and entered shipping details are preserved
And I can retry with the same or a different payment method
```

---

## US-107 — Immediate order confirmation

**AC1 — On-screen confirmation**
```
Given my payment is successfully processed
When I am redirected after payment
Then I see an order confirmation page with order number, items, total, and estimated delivery date
```

**AC2 — Email confirmation**
```
Given my order is successfully placed
When the confirmation page is displayed
Then a confirmation email is sent to the address on file within 5 minutes
And the email contains the same order details shown on screen
```

---

## US-108 — Recover an abandoned cart

**AC1 — Trigger condition**
```
Given a shopper added items to their cart and provided an email (e.g., at guest checkout step)
When the shopper leaves the site without completing checkout for 60 minutes
Then an abandoned cart reminder email is triggered
```

**AC2 — Email content and expiry**
```
Given the reminder email is sent
When the shopper opens it
Then it displays the cart contents with images, prices, and a direct "Resume Checkout" link
And the link restores the cart exactly as it was left, valid for 7 days
```

---

## US-109 — Single-page mobile checkout

**AC1 — Single scrollable flow**
```
Given I am on a mobile device (viewport width < 768px)
When I begin checkout
Then shipping, payment, and review sections appear as collapsible sections
on a single scrollable page rather than separate steps
```

**AC2 — Section validation**
```
Given I complete the shipping section on mobile
When I attempt to expand the payment section with required shipping fields incomplete
Then I am blocked with inline validation messages on the incomplete fields
```

---

## Definition of Done (applies to all stories above)
- Functionality matches acceptance criteria in staging environment
- Cross-browser tested (Chrome, Safari, Edge, Firefox — latest 2 versions)
- Mobile responsive down to 320px width
- Meets WCAG 2.1 AA accessibility standards
- Analytics events fired for funnel tracking (step viewed, step completed, error shown)
- No critical or high-severity defects open
- Product Owner sign-off obtained
