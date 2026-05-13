# VoucherHub Gift Card Integration Submission

## 1. Source Code Repository

The project is a Flutter mobile application for the SureGifts VoucherHub assessment.

Source code location:

```text
/Users/Apple/Desktop/confidential/assessments/suregifts
```

I have also prepared a source archive here:

```text
submission_package/suregifts_source.zip
```

## 2. README With Setup Instructions

Setup, architecture notes, assumptions, and build commands are documented in:

```text
README.md
```

Quick setup:

```bash
flutter pub get
flutter run
```

Validation commands:

```bash
flutter analyze
flutter test
```

Build commands:

```bash
flutter build apk --release
flutter build ios --no-codesign
```

## 3. Architecture Explanation

I structured the app around clear feature modules and a small data layer so the API remains the source of truth.

The main structure is:

```text
lib/src/core
lib/src/data
lib/src/features
```

`core` contains shared infrastructure such as routing, dependency injection, API configuration, secure storage, app theme, reusable widgets, and formatting helpers.

`data` contains the response models and repositories. The repositories wrap the API client and keep the rest of the app away from raw HTTP details.

`features` contains the user-facing flows: authentication, onboarding, catalogue, product detail, cart, checkout, orders, vouchers, and profile/logout.

State management is handled with `flutter_bloc`. I used focused Cubits/BLoCs instead of one large global state object:

```text
AuthBloc
OnboardingCubit
ProductsCubit
ProductDetailCubit
CartCubit
CheckoutCubit
OrderListCubit
OrderDetailCubit
VoucherListCubit
VoucherDetailCubit
```

Networking is handled with Dio in:

```text
lib/src/core/api/voucherhub_api.dart
```

The API client adds the bearer token automatically, maps API errors into user-friendly messages, handles request timeouts, and clears the session on unauthorized responses.

Secure session persistence is handled in:

```text
lib/src/core/storage/session_store.dart
```

The JWT, expiry time, signed-in user profile, and onboarding state are stored with `flutter_secure_storage`.

## 4. Assumptions Made

The assessment document lists some endpoints as examples, while the official instruction says to use the live Swagger API for the exact endpoints.

I checked the live Swagger endpoint:

```text
https://assessment.suregifts.com.ng/swagger/v1/swagger.json
```

These are the endpoints currently exposed by the live API:

```text
POST /api/Auth/login
GET /api/cart
POST /api/cart/items
PUT /api/cart/items/{cartItemId}
DELETE /api/cart/items/{cartItemId}
GET /api/cart/total
POST /api/checkout
GET /api/suregifts/products
GET /api/suregifts/products/{productCode}
GET /api/vouchers
GET /api/vouchers/{voucherId}
```

The app integrates all of the live endpoints above.

The assessment document also mentions these endpoints, but they currently return `404` on the hosted environment:

```text
DELETE /api/cart
POST /api/checkout/calculate-total
GET /api/orders
GET /api/orders/{orderId}
GET /api/vouchers/{voucherId}/operations
```

Instead of hard-coding fake responses, I handled those gaps with safe fallbacks:

`DELETE /api/cart`: the app attempts the endpoint if it becomes available, then falls back to deleting cart items one by one through the live item-delete endpoint.

`POST /api/checkout/calculate-total`: the app attempts the endpoint if it becomes available, then falls back to the live `GET /api/cart/total` endpoint.

`GET /api/orders` and `GET /api/orders/{orderId}`: the app attempts the endpoints if they become available, then derives order history and order detail from voucher history grouped by `orderId`.

`GET /api/vouchers/{voucherId}/operations`: the app attempts the endpoint if it becomes available, then derives a clear voucher operation timeline from the voucher state.

There is no refresh-token endpoint in the assessment API, so expired or unauthorized sessions are cleared and the user is returned to login.

iOS is configured and builds successfully without code signing. A signed IPA would require Apple signing credentials and provisioning.

## 5. Screenshots Or Screen Recording

Screenshots are included in:

```text
submission_package/screenshots
```

Included screenshots:

```text
02_catalog.png
05_orders.png
06_order_detail.png
07_vouchers.png
08_voucher_detail_top.png
09_voucher_operations.png
10_profile.png
```

Additional Android verification files are included in:

```text
submission_package/artifacts
```

## 6. APK, IPA, Or Runnable Build Instructions

Release APK:

```text
submission_package/app-release.apk
```

APK download:

```text
https://drive.google.com/file/d/16vt2PAOxzib2TtnY7mfsFm8CPpAs5hth/view?usp=share_link
```

The APK can also be rebuilt with:

```bash
flutter build apk --release
```

The output path after rebuilding is:

```text
build/app/outputs/flutter-apk/app-release.apk
```

iOS can be validated with:

```bash
flutter build ios --no-codesign
```

The iOS build output is:

```text
build/ios/iphoneos/Runner.app
```

## Functional Coverage

| Requirement | Status |
| --- | --- |
| Login with email and password | Done |
| Secure JWT storage | Done |
| Bearer token on protected requests | Done |
| Logout | Done |
| Product catalogue | Done |
| Product detail | Done |
| Product image, name, country/region, currency, and price info | Done |
| Fixed denomination selection | Done |
| Variable amount selection | Done |
| Quantity selection | Done |
| Add to cart | Done |
| View cart items | Done |
| Update quantity | Done |
| Remove item | Done |
| Clear cart | Done |
| Calculate total | Done |
| Checkout | Done |
| Checkout result and order summary | Done |
| Order history | Done |
| Order detail | Done |
| Voucher list | Done |
| Voucher detail | Done |
| Voucher code, PIN, serial number, and expiry display | Done |
| Copy voucher values | Done |
| Redemption instructions | Done |
| Voucher operations | Done |
| Profile/logout screen | Done |
| Loading states | Done |
| Empty states | Done |
| Retry/error states | Done |
| Pull-to-refresh | Done |
| Responsive mobile layout | Done |
| SureGifts branding and logo | Done |
| First-run onboarding guide | Done |

## Verification

Latest verification results:

```text
flutter analyze: No issues found
flutter test: All tests passed
Android release APK: Built successfully
iOS no-codesign build: Built successfully
Android device QA: Completed
Crash buffer: No crash captured
```

Live API smoke check:

| Endpoint | Result |
| --- | --- |
| `POST /api/Auth/login` | 200 |
| `GET /api/suregifts/products` | 200 |
| `GET /api/suregifts/products/{productCode}` | 200 |
| `GET /api/cart` | 200 |
| `GET /api/cart/total` | 200 |
| `GET /api/vouchers` | 200 |
| `GET /api/orders` | 404 on live API, handled with fallback |
| `POST /api/checkout/calculate-total` | 404 on live API, handled with fallback |
| `GET /api/vouchers/{voucherId}/operations` | 404 on live API, handled with fallback |

## Submission Package

The prepared package folder is:

```text
submission_package
```

It contains:

```text
README.md
SUBMISSION.md
app-release.apk
suregifts_source.zip
screenshots/
artifacts/
```
