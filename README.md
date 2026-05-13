# VoucherHub SureGifts Assessment

This is a Flutter mobile app for the SureGifts VoucherHub assessment. It lets a user sign in, browse live SureGifts voucher products, add vouchers to cart, calculate the payable total, complete checkout, and view purchased vouchers.

## Setup

Install dependencies:

```bash
flutter pub get
```

Run the app:

```bash
flutter run
```

Run static analysis:

```bash
flutter analyze
```

Run tests:

```bash
flutter test
```

Build Android APK:

```bash
flutter build apk --release
```

APK output:

```text
build/app/outputs/flutter-apk/app-release.apk
```

Download APK:

[voucherhub-suregifts-assessment-release.apk](https://drive.google.com/file/d/16vt2PAOxzib2TtnY7mfsFm8CPpAs5hth/view?usp=share_link)

Validate iOS build:

```bash
flutter build ios --no-codesign
```

The iOS target has the SureGifts app name and icon configured. A signed IPA requires Apple signing credentials and provisioning.

## Test Account

```text
Email: test@mail.com
Password: Password1@
```

The login screen is prefilled with the assessment account for faster testing. Authentication still goes through the VoucherHub login endpoint and stores the returned token securely.

## Screenshots

| Onboarding | Login | Catalogue |
| --- | --- | --- |
| <img src="docs/screenshots/onboarding.png" width="220" alt="Onboarding screen" /> | <img src="docs/screenshots/login.png" width="220" alt="Login screen" /> | <img src="docs/screenshots/catalog.png" width="220" alt="Product catalogue screen" /> |

| Product Detail | Cart | Empty Cart |
| --- | --- | --- |
| <img src="docs/screenshots/product-detail.png" width="220" alt="Product detail screen" /> | <img src="docs/screenshots/cart.png" width="220" alt="Cart screen with item" /> | <img src="docs/screenshots/cart-empty.png" width="220" alt="Empty cart screen" /> |

| Checkout Result | Orders | Order Detail |
| --- | --- | --- |
| <img src="docs/screenshots/checkout-result.png" width="220" alt="Checkout result screen" /> | <img src="docs/screenshots/orders.png" width="220" alt="Order history screen" /> | <img src="docs/screenshots/order-detail.png" width="220" alt="Order detail screen" /> |

| Vouchers | Voucher Detail | Voucher Operations |
| --- | --- | --- |
| <img src="docs/screenshots/vouchers.png" width="220" alt="Voucher list screen" /> | <img src="docs/screenshots/voucher-detail.png" width="220" alt="Voucher detail screen" /> | <img src="docs/screenshots/voucher-operations.png" width="220" alt="Voucher operations screen" /> |

| Profile | Logout |
| --- | --- |
| <img src="docs/screenshots/profile.png" width="220" alt="Profile screen" /> | <img src="docs/screenshots/logout-dialog.png" width="220" alt="Logout confirmation dialog" /> |

## Architecture

The app is organized into three main areas:

```text
lib/src/core
lib/src/data
lib/src/features
```

`core` contains routing, dependency injection, secure storage, API setup, app theme, reusable widgets, and formatting helpers.

`data` contains the API response models and repositories.

`features` contains the app screens and state management for auth, onboarding, catalogue, cart, checkout, orders, vouchers, and profile/logout.

State management uses `flutter_bloc`. Each major flow has its own focused Cubit or BLoC so the app remains easy to test and maintain.

Networking uses Dio with:

- Bearer-token authorization.
- Request and response models.
- User-friendly error handling.
- Unauthorized-session handling.
- Timeout configuration.

Session persistence uses `flutter_secure_storage` for the JWT, token expiry, user profile, and onboarding state.

## Implemented Features

- Login and logout.
- Secure token persistence.
- Product catalogue from VoucherHub.
- Product detail screen.
- Fixed denomination and variable amount selection.
- Quantity selection.
- Add to cart.
- View cart items.
- Update cart quantity.
- Remove cart item.
- Clear cart.
- Calculate cart total.
- Checkout.
- Checkout result handling.
- Order history.
- Order detail.
- Voucher list.
- Voucher detail.
- Copy voucher code, PIN, and serial number.
- Redemption instructions.
- Voucher operations timeline.
- Profile screen.
- First-run onboarding guide with Next, Skip, and Get Started.
- Pull-to-refresh on the catalogue.
- Loading, empty, error, and retry states.
- SureGifts branding and app icon.

## API Integration

Base URL:

```text
https://assessment.suregifts.com.ng
```

The app integrates the live VoucherHub Swagger endpoints:

```text
POST /api/Auth/login
GET /api/suregifts/products
GET /api/suregifts/products/{productCode}
GET /api/cart
POST /api/cart/items
PUT /api/cart/items/{cartItemId}
DELETE /api/cart/items/{cartItemId}
GET /api/cart/total
POST /api/checkout
GET /api/vouchers
GET /api/vouchers/{voucherId}
```

The assessment PDF also mentions a few endpoints that are not currently exposed by the hosted Swagger API. The app has client methods ready for those routes and falls back to live data where needed:

- Cart clearing falls back to deleting each cart item.
- Checkout total falls back to `GET /api/cart/total`.
- Order history and order details are derived from voucher history grouped by `orderId`.
- Voucher operations are derived from voucher state when the operations endpoint is unavailable.

## Assumptions

- VoucherHub is the only backend the app talks to.
- Product, cart, checkout, and voucher data come from the API.
- Product queries are scoped to Nigeria and NGN by the backend.
- There is no refresh-token endpoint, so expired or unauthorized sessions return the user to login.
- Some voucher fields can be missing, so voucher detail screens handle optional values gracefully.
- iOS distribution requires signing outside this assessment build.

## Verification

Latest checks completed:

```text
flutter analyze: No issues found
flutter test: All tests passed
flutter build apk --release: Success
flutter build ios --no-codesign: Success
Android device QA: Completed
```

The prepared submission package is in:

```text
submission_package
```
