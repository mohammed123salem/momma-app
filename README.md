# Momma

A fashion store app in English and Arabic, built with Flutter, Firebase and a Node.js API.

**[Open the live demo](https://momma-app-2cff7.web.app)** · **[Download for Android](https://github.com/mohammed123salem/momma-app/releases/latest)** · [API source code](https://github.com/mohammed123salem/momma-api)

![Home in Arabic, home in dark mode, product page, cart, orders and order tracking](docs/screens.png)

The demo runs in any browser. Sign in with Google or create an account with your email. Orders are not real and no payment is taken. The API sleeps when nobody is using it, so the first order can take up to a minute.

## Features

- **Two languages:** English and Arabic, with a full right-to-left layout and search in both
- **Accounts:** email with a verification link, Google sign-in, password reset
- **Shopping:** categories, price filter, sorting, favorites, and a cart with undo
- **Orders:** checkout, live order tracking, cancelling, and rating after delivery
- **Stock:** each size has its own quantity, and sold-out items cannot be ordered
- **Delivery:** fees by area, and free delivery over an amount the shop chooses
- **Coupons:** percent or fixed discounts, with limits, an end date, and one use per customer
- **Error reports:** unexpected errors from Android, web and the server reach the admin, without personal details
- **Admin screen:** add and edit products with photos, manage stock, and update order status
- **Push notifications:** new orders reach the shop, and status changes reach the customer, in their language
- **Privacy:** a plain-language policy in both languages, and account deletion inside the app
- **Light and dark themes**
- **Runs on** Android and the web, from one codebase

## How it works

| Part | Built with | Job |
|---|---|---|
| App | Flutter | Screens and state, using `setState` and `StreamBuilder` |
| API | Node.js, Express | Creates, cancels and rates orders |
| Database | Cloud Firestore | Products, photos, carts, orders and live updates |
| Accounts | Firebase Authentication | Email and Google sign-in |
| Notifications | Firebase Cloud Messaging | Sent by the API to phones and browsers |
| Hosting | Firebase Hosting, Render | Web app and API |

Some decisions worth a look:

- **The server sets the price.** The app sends product ids and quantities. The API reads prices from the database, and Firestore rules stop the app from creating orders itself.
- **A retry never creates a second order.** Each order carries its own request id, so a lost connection is safe. See `placeOrder` in `lib/services/store_service.dart`.
- **Two people cannot buy the last item.** Stock is checked and taken in one database transaction, and cancelling an order puts it back.
- **Order status is live.** When the shop updates an order, the customer sees the tracker move without refreshing.
- **The shop opens even if the API is down.** Products fall back to Firestore.
- **The stitch pattern is drawn in code** with `CustomPainter`, one stitch at a time.

## Project structure

```
lib/
  l10n/      English and Arabic text
  models/    Product, cart, order, user
  services/  Accounts, store, API client, settings
  screens/   One folder per area of the app
  widgets/   Shared widgets
  theme/     Light and dark colors, type styles
```

## Run it yourself

You need Flutter 3.38 and your own Firebase project with Authentication (email and Google) and Firestore turned on.

```bash
flutter pub get
dart pub global activate flutterfire_cli
flutterfire configure --platforms=android,web
flutter run
```

Run the tests with `flutter test`.

Then publish `firestore.rules` in the Firebase console, and run the [API](https://github.com/mohammed123salem/momma-api) with your own service account. Start the app with `--dart-define=API_URL=<your API address>`.

## Limits

This is a portfolio project. The sample products and card payment are for demo only.

## Credits

Fonts: Bricolage Grotesque, Figtree and Cairo, under the SIL Open Font License.
