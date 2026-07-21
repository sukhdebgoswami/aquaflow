# AquaFlow — Customer Self-Service Panel (Web backend + Flutter App)

This delivery adds a **Sales/Customer side panel**: your existing customers can
log in from a Flutter mobile app, place new orders, see their order & invoice
history, and check their financial statement (ledger) — without touching your
admin panel's login.

## What's inside

```
aquaflow/                      <- your original website project + new additions
  database/migration_customer_app.sql   <- RUN THIS ONCE on your existing DB
  includes/customer_auth.php            <- new: mobile app token auth guard
  customer-api/                         <- new: all endpoints the Flutter app calls
  api/customer_order_list.php           <- new: staff sees incoming app orders
  api/customer_order_detail.php
  api/customer_order_accept.php         <- new: staff prices & converts an order to a real Chalan
  api/customer_order_reject.php
  order-requests.php                    <- new: staff page to review app orders
  assets/js/order-requests.js

flutter_customer_app/          <- the Flutter customer app (Dart source)
  lib/...
  pubspec.yaml
```

Nothing in your existing files was modified — everything above is additive, so
your current admin panel keeps working exactly as before.

## How it fits your existing data model

* Customers already exist in your `customers` table — they do **not** need to
  be re-created. This migration just adds a `pin_hash` column so an existing
  customer can log in to the app with **their phone number + a PIN**.
* A customer's app order does **not** touch stock or the ledger by itself. It
  lands in a new `order_requests` table with status `pending`. A staff member
  reviews it on the new **Order Requests** page (`order-requests.php`),
  confirms the final rate per item, and clicking **"Generate Chalan"** creates
  a real `chalans` row using the exact same logic as your existing
  `api/chalan_create.php` (same stock deduction, same ledger entry). This
  keeps pricing control with your staff, since customers usually don't know
  the day's live market rate.
* "Order History" in the app shows both: the customer's own order requests
  (with status: Pending / Processing / Fulfilled / Rejected / Cancelled) and
  their finalized invoices (Chalans) once staff accept an order.
* "Financial Report" in the app is their live ledger/statement — same numbers
  your `api/customer_ledger.php` shows your staff, filterable by date range.

## Setup steps

### 1. Backend (PHP + MySQL)

1. Upload the contents of the `aquaflow/` folder to your web host, merging it
   into your existing project folder (it will only ADD new files — nothing
   gets overwritten).
2. Run the migration once, after your existing `database/schema.sql`:
   ```
   mysql -u YOUR_DB_USER -p YOUR_DB_NAME < database/migration_customer_app.sql
   ```
   Or open `database/migration_customer_app.sql` in phpMyAdmin's **SQL** tab
   and run it against your live database.
3. Test it works: visit `https://yourdomain.com/aquaflow/customer-api/login.php`
   in a browser — you should see a JSON error like
   `{"ok":false,"error":"Method not allowed.","code":"ERROR"}` (that's correct;
   it's a POST-only endpoint, this just confirms the file is reachable).
4. Log in to your existing admin panel and open
   `https://yourdomain.com/aquaflow/order-requests.php` — this is the new page
   where your staff will review and accept orders placed from the app.
5. **Give each customer their PIN access**: nothing further is required on
   your side — the customer sets their own PIN the first time they open the
   app (see step 3 below). If you'd rather set it for them yourself, you can
   run this once per customer (replace values) in phpMyAdmin:
   ```sql
   UPDATE customers
   SET pin_hash = '$2y$10$replace_with_a_real_password_hash'
   WHERE id = 123;
   ```
   (Easier: just tell the customer to use "Set up your PIN" in the app — no
   manual DB work needed.)

### 2. Flutter app

You need Flutter installed (flutter.dev/docs/get-started/install). Then:

```bash
cd flutter_customer_app
flutter create . --platforms=android,ios     # scaffolds android/ & ios/ folders around the existing lib/
flutter pub get
```

1. Open `lib/config.dart` and set your real API URL:
   ```dart
   static const String apiBaseUrl = 'https://yourdomain.com/aquaflow/customer-api';
   ```
2. **Android only** — add internet permission. Open
   `android/app/src/main/AndroidManifest.xml` and make sure this line is
   inside the `<manifest>` tag (Flutter's release manifest doesn't always
   include it by default):
   ```xml
   <uses-permission android:name="android.permission.INTERNET" />
   ```
3. Run it:
   ```bash
   flutter run
   ```
   Or build a release APK:
   ```bash
   flutter build apk --release
   ```
   The APK will be at `build/app/outputs/flutter-apk/app-release.apk`.

### 3. First login (customer side)

1. Open the app → **"First time here? Set up your PIN"**.
2. Enter the mobile number the business already has on file for you, and
   choose a 4–6 digit PIN.
   * If the business has more than one customer profile under the same phone
     number (rare — e.g. you buy from two different Gaddis using this app),
     you'll be asked for the business's own mobile number too, to tell them
     apart.
3. Go back and log in with that phone number + PIN.

### 4. Daily flow

* **New Order** tab → add fish items (pick from the list or type a custom
  name), enter weight, optionally a note, and submit. Status starts as
  *Pending Review*.
* Staff reviews it on `order-requests.php`, sets the final rate per item and
  how much cash was paid, and clicks **Generate Chalan**. The order becomes
  *Fulfilled* and a real invoice/Chalan is attached to it.
* **Orders** tab shows all of a customer's requests and their status.
* **Ledger** tab shows their running balance — total purchases, total paid,
  and a full transaction list, filterable by date range.

## Security notes

* The app authenticates with a bearer token (not a cookie), issued on login
  and stored on-device. Tokens expire after 60 days of no use.
* A customer's app token can only ever reach `customer-api/*.php` endpoints —
  it is a completely separate identity space from your staff logins
  (`$_SESSION['user_id']`), so a leaked customer token can never be used to
  access your admin panel.
* PINs are hashed with `password_hash()` (bcrypt), never stored in plain text.
* Every request re-checks that the customer's account and the business are
  still active — disabling a customer or suspending a Gaddi takes effect
  immediately, even on an already-issued token.

## Bugs fixed during review (documented for transparency)

Two review passes were done before packaging:
1. The Dart API client originally expected a `{success, message, error_code}`
   response shape; the actual PHP backend returns `{ok, data}` /
   `{ok:false, error, code}` — fixed to match `includes/response.php` exactly.
2. Replaced PHP 7.4-only arrow functions (`fn($c) => ...`) with plain
   closures for broader shared-hosting PHP compatibility, and fixed a typo'd
   Dart helper method name (`Formatters.dateIso`) used by the ledger date
   filter.

All PHP files were checked for: balanced braces, matching `bind_param()` type
strings vs argument counts, matching `?` placeholder counts against bound
parameters, and column names/order verified against your actual
`database/schema.sql` (and cross-checked against your live SQL dump). All
Dart files were checked for: balanced braces, resolvable relative imports,
and consistent use of the two registered providers (`AuthProvider`,
`CartProvider`).
