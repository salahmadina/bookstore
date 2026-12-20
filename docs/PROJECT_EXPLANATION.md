# Book Store App: Full Explanation

Read this file from top to bottom. The order is the same order the app runs, so each part only uses things you already learned.

---

## 1. What is the app?

A Flutter mobile app for a small bookstore (books, notebooks, pens).

| Feature | Where |
|---|---|
| Sign up / Login / Logout | Firebase Authentication |
| Browse products, search, filter by category | Home screen |
| Product details | Details screen |
| Favorites (heart) | Favorites screen |
| Cart (+ / - / delete / total) | Cart screen |
| Place an order and see old orders | Cart screen + Orders screen |

**Technologies**

- **Flutter / Dart**: draws the screens.
- **Firebase Auth**: knows who the user is (email + password).
- **Cloud Firestore**: the online database (products, cart, favorites, orders).
- **Provider**: shares data (cart, favorites) between screens, and redraws screens when it changes.
- **Assets**: product photos are stored inside the app (`assets/images/`), not on the internet.

---

## 2. Folder map

```
assets/images/        <- the 20 product photos (+ README with the names)
lib/
  main.dart           <- app starts here
  firebase_options.dart  <- Firebase keys (generated, do not edit)
  data/sample_products.dart   <- the 20 starting products
  models/             <- Product, CartItem (shape of the data)
  providers/          <- CartProvider, FavoritesProvider (app memory)
  services/           <- AuthService, ProductService (talk to Firebase)
  screens/            <- one file per screen
  widgets/            <- small reusable pieces (card, grid, image...)
  utils/              <- theme, validators, price formatting
test/widget_test.dart <- small automatic tests
firestore.rules       <- who may read/write the database
```

**Rule of thought** (good sentence for your presentation):

> *Screens only show things. Providers and services do the work. Models describe the data.*

---

## 3. The database (Firestore)

Firestore stores **collections** of **documents** (like folders of JSON files).

```
products/{productId}              <- shared by everyone
    title, author, price, category, image, description

users/{uid}                       <- one per user (uid = Firebase user id)
    name, email
    cart/{productId}              <- the user's cart
        title, image, price, quantity
    favorites/{productId}         <- the user's hearts
        addedAt
    orders/{orderId}              <- the user's old orders
        items: [ {title, image, price, quantity}, ... ]
        total, date
```

Why `cart/{productId}`: the document id **is** the product id, so a product can exist only once in a cart (we just change `quantity`).

---

## 4. Startup: `lib/main.dart`

```dart
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const MyApp());
}
```
| Line | Meaning |
|---|---|
| `async` | we use `await` inside |
| `ensureInitialized()` | prepares Flutter before doing async work |
| `Firebase.initializeApp(...)` | connects the app to our Firebase project using the keys in `firebase_options.dart` |
| `await` | wait until it finishes, before showing anything |
| `runApp(MyApp())` | draw the app |

```dart
MultiProvider(providers: [
  ChangeNotifierProvider(create: (_) => CartProvider()),
  ChangeNotifierProvider(create: (_) => FavoritesProvider()),
], child: MaterialApp(...))
```
This creates **one** CartProvider and **one** FavoritesProvider and puts them above the whole app, so any screen can read them.

```dart
home: StreamBuilder<User?>(
  stream: FirebaseAuth.instance.authStateChanges(),
  builder: (context, snapshot) {
    if (waiting) -> spinner
    if (snapshot.hasData) -> MainScreen()
    else -> LoginScreen()
```
- `authStateChanges()` is a **stream**: it sends a new value every time the user logs in or out.
- `StreamBuilder` rebuilds when a new value arrives.
- User logged in -> `MainScreen`. Not logged in -> `LoginScreen`.
- **This is why no screen ever navigates after login/logout**: the app switches by itself.

`theme: appTheme` applies the design from `utils/app_theme.dart` to every screen.

---

## 5. Login and Sign up (in the order you meet them)

### 5.1 `utils/validators.dart`: check what the user typed
Three small functions. Each returns an **error text**, or **null if OK** (this is what Flutter's `TextFormField` expects).

- `validateName`: not empty.
- `validateEmail`: not empty, and matches the pattern `text@text.text` with no spaces (`RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$')`).
- `validatePassword`: not empty and at least 6 characters (Firebase's minimum).

### 5.2 `services/auth_service.dart`: talk to Firebase Auth
Every function returns `String?` = **error message, or null if everything worked**. That keeps the screens simple.

**`signUp(name, email, password)`**
1. `createUserWithEmailAndPassword(...)`: creates the account. Firebase also logs the user in automatically.
2. `FirebaseFirestore...doc(uid).set({'name', 'email'})`: saves the name in `users/{uid}`, because Firebase Auth does not store a display name for us.
3. `return null` = success.
4. `on FirebaseException catch (e)`: if anything fails, return a friendly message.

**`login(email, password)`**: `signInWithEmailAndPassword`. Same idea.

**`logout()`**: `signOut()`. `main.dart` sees the change and shows the login screen.

**`_friendlyMessage(e)`**: a `switch` on `e.code`. Firebase's own text is long and technical ("The supplied auth credential is incorrect, malformed or has expired"), so we replace it:
- `invalid-credential`, `wrong-password`, `user-not-found` -> **"Wrong email or password"** (we do not say which one is wrong; this is also safer).
- `email-already-in-use`, `weak-password`, `invalid-email`, `too-many-requests`, `network-request-failed` -> short clear messages.
- anything else -> "Something went wrong, try again".

### 5.3 `widgets/app_text_field.dart`
One reusable text box (label, validator, optional hidden password, keyboard type). It has no styling code: the white rounded look comes from `inputDecorationTheme` in the theme. Used 6 times, written once.

### 5.4 `screens/login_screen.dart`
- `_formKey`: a handle to the `Form`, to run all validators together.
- `_email`, `_password`: controllers that hold the typed text.
- `_loading`: true while waiting for Firebase (button disabled, shows "Please wait...").
- `_login()`:
  1. `validate()`: if any field is wrong, stop (red messages appear).
  2. `_loading = true`.
  3. `await AuthService().login(...)`.
  4. `if (!mounted) return;`: if the screen was closed while waiting, do nothing (avoids a crash).
  5. `_loading = false`; if `error != null`, show it in a SnackBar.
  6. On success **nothing else**: `main.dart` opens the app by itself.
- `build`: a scrollable `Form` with logo, title, two `AppTextField`s, the button, and a "Sign Up" link that does `Navigator.push`.

### 5.5 `screens/signup_screen.dart`
Same as login with 4 fields. The confirm-password validator is an inline function: `value != _password.text ? 'Passwords do not match' : null`. On success it does `Navigator.pop(context)` to close the sign-up page (the app is already open behind it).

---

## 6. Models: the shape of the data

### `models/product.dart`
Fields: `id, title, author, category, description, image, price`. All `final` (never change after creation).
`Product.fromMap(id, data)` is a **factory constructor**: it turns a Firestore document (a `Map`) into a `Product`. `data['title'] ?? ''` means "if missing, use an empty text" so the app does not crash. `(data['price'] ?? 0).toDouble()` makes sure the price is a `double` even if Firestore stored an int.

### `models/cart_item.dart`
A product inside the cart: `id, title, image, price, quantity`.
- `fromMap(...)`: same idea as Product.
- `toMap()`: the opposite direction (object -> Map) used when saving an order.

We copy title/image/price into the cart instead of storing only the id, so the cart can be shown **without** reading the products again.

---

## 7. `data/sample_products.dart` and `services/product_service.dart`

`_img('alchemist')` returns `'assets/images/alchemist.jpg'`. The list `sampleProducts` has 20 maps: title, author, price, category, image, description.

`ProductService`:
- **`getProducts()`** returns a `Stream<List<Product>>`. `snapshots()` is a live connection: if a product changes in Firestore, every screen listening updates immediately. `.map(...)` converts each document into a `Product`.
- **`addSampleProductsIfEmpty()`**: checks if `products` has at least one document (`limit(1).get()`); if it is empty, it writes all 20 in **one batch** (all succeed or none). The document id is the file name (`alchemist`), so no duplicates are possible.

**Who calls it?** `MainScreen.initState` runs it **only when `kDebugMode` is true** (while you test with `flutter run`). A release APK never runs it, and there is no button for it in the app. To reload: delete the `products` collection in the Firebase console and run in debug once.

---

## 8. Providers: the app's memory

**Concept.** A `ChangeNotifier` holds data. When the data changes you call `notifyListeners()`. Every widget that did `context.watch<ThatProvider>()` is rebuilt. `context.read<...>()` gets the provider **without** listening (used inside button clicks).

### 8.1 `providers/cart_provider.dart`

**State:** `items` (the list of `CartItem`), `_cartSubscription`, `_authSubscription`.

**Constructor.** Starts listening to `authStateChanges()`:
- user logs **out**: cancel the old listener, empty `items`, `notifyListeners()`.
- user logs **in**: listen to `users/{uid}/cart` with `snapshots()`. Each time the cart changes in Firestore, rebuild `items` and `notifyListeners()`.

So **the cart on screen is always a copy of Firestore**. We never change `items` ourselves; we change Firestore and the stream brings the result back. One source of truth, no bugs of "screen says 2, database says 3".

**`dispose()`**: cancel both listeners (good habit, avoids leaks).

**`_cart`** (getter): shortcut to the logged-in user's cart collection.

**`total`**: `fold` goes over the items adding `price * quantity`.
**`count`**: adds all quantities (the red number on the cart icon).

**`add(product)`**: one call: `set({... 'quantity': FieldValue.increment(1)}, SetOptions(merge: true))`.
- If the document does not exist: it is created, quantity becomes 1.
- If it exists: only quantity goes +1.
`increment` happens **on the server**, so it is safe even when you tap fast.

**`changeQuantity(item, change)`**: new quantity = old + (+1 or -1). If it would be below 1 -> `remove`, else `update`.

**`remove(item)`**: deletes the document.

**`placeOrder()`**: 
1. nothing to do if the cart is empty.
2. Create a `batch` (a group of writes that succeed or fail **together**).
3. `batch.set(orders/new)`: items, total, date (`serverTimestamp` = the server's time, not the phone's).
4. `batch.delete(...)` for each cart item.
5. `commit()`. So we can never end with "order saved but cart not empty".

### 8.2 `providers/favorites_provider.dart`
Same pattern with a `Set<String> ids` (a set cannot contain duplicates).
- `isFavorite(id)`: `ids.contains(id)`.
- `toggle(id)`: if it is a favorite, delete the document; else create it. The stream updates the heart everywhere.

---

## 9. Screens, in the order the user sees them

### 9.1 `screens/main_screen.dart`: the frame with the bottom bar
- `_index`: which tab is selected (0 Home, 1 Favorites, 2 Cart, 3 Profile).
- `_pages`: the 4 screens. `body: _pages[_index]` shows the chosen one.
- `NavigationBar`: `onDestinationSelected: (i) => setState(() => _index = i)`.
- `context.watch<CartProvider>().count` feeds the `Badge` on the cart icon; it is hidden when the count is 0.
- `initState`: calls `addSampleProductsIfEmpty()` in debug mode only (see section 7).

### 9.2 `screens/home_screen.dart`
- State: `_search`, `_category`, `_categories`.
- `_productsStream = ProductService().getProducts()` is created **once** as a field. If we created it inside `build`, every keystroke would open a new Firestore connection.
- Search `TextField`: `onChanged` -> `setState(() => _search = value.trim().toLowerCase())`.
- Category chips: `ChoiceChip`, `selected: _category == c`.
- `StreamBuilder<List<Product>>`:
  - error -> show the error; no data yet -> spinner.
  - `where(...)`: **filter on the phone**: keep products whose title or author contains the search text AND the category matches ("All" matches everything).
  - empty result -> `EmptyState`, otherwise `ProductGrid`.

### 9.3 `widgets/product_grid.dart`
A `GridView.builder` with 2 columns, used by Home and Favorites. `builder` creates cards only for what is visible (fast with long lists).

### 9.4 `widgets/product_card.dart`
- `context.watch<FavoritesProvider>().isFavorite(id)` -> full or empty heart.
- `InkWell` makes the whole card tappable -> `Navigator.push(ProductDetailsScreen)`.
- `Stack`: photo, with the heart button on top (`Positioned`).
- Below: title, author, price (`formatPrice`).

### 9.5 `widgets/product_image.dart`
`Image.asset(path)` loads the photo from the app files. `errorBuilder` runs if the file does not exist and shows a grey box with the missing file name. Used in the card, details and cart so the logic exists once.

### 9.6 `screens/product_details_screen.dart`
Stateless: it receives the `Product`. Heart in the app bar (`toggle`), big photo with rounded corners (`ClipRRect`), category chip, title, author, price, description. Bottom button: `context.read<CartProvider>().add(product)` + a SnackBar "Added to cart".

### 9.7 `screens/cart_screen.dart`
- `context.watch<CartProvider>()`: the screen redraws whenever the cart changes.
- Empty -> `EmptyState`. Otherwise a `ListView.separated` of cards: photo, title, price, **- quantity +**, delete.
- Bottom panel: total and **Place Order**.
- `_placeOrder`: `try { await cart.placeOrder(); success message } catch { error message }`. The `ScaffoldMessenger` is taken **before** the `await`, which is the safe way to use `context` after waiting.

### 9.8 `screens/orders_screen.dart`
A `StreamBuilder` on `users/{uid}/orders` with `orderBy('date', descending: true)` (newest first). Each order is an `ExpansionTile`: the title shows the total, tap to open the list of items. `(order['date'] as Timestamp?)?.toDate()`: the date can be null for a moment right after saving (server time not arrived yet), so we handle it.

### 9.9 `screens/profile_screen.dart`
Shows name (from Firestore, via a `StreamBuilder` so it appears even if it was saved a moment after sign-up), email (from Firebase Auth), **Order History** and **Logout**.

### 9.10 `widgets/empty_state.dart`
Icon + message for empty lists. Used by Home, Favorites, Cart, Orders.

---

## 10. Design: `utils/app_theme.dart`
One `ThemeData` for the whole app:
- `colorSchemeSeed: Colors.teal`: Material 3 builds a whole palette from one color. **Change this one color to change the app.**
- `appBarTheme`, `cardTheme` (white, rounded, thin border), `inputDecorationTheme` (white rounded fields), `elevatedButtonTheme` (teal rounded buttons), `snackBarTheme` (floating).
Because of this, screens contain almost no colors/styles of their own.

`utils/format.dart`: `formatPrice(180)` -> `"180 EGP"`.

---

## 11. Security: `firestore.rules`
- `products`: readable by any logged-in user.
- `users/{userId}/...`: only that user (`request.auth.uid == userId`).
- Products are currently writable by any logged-in user because the sample data needed it. **Before release change it to `allow write: if false;`** (the debug seeding then needs the rule temporarily open).

---

## 12. Tests: `test/widget_test.dart`
Run `flutter test`. They check the validators, `formatPrice` and `Product.fromMap`. They do not need Firebase.

---

## 13. Three complete stories (great for the presentation)

**A. Add to cart.** Details screen -> button -> `CartProvider.add` -> `set(merge, increment)` in Firestore -> the cart stream fires -> `items` updated -> `notifyListeners()` -> cart badge and Cart screen redraw.

**B. Heart.** Card -> `FavoritesProvider.toggle` -> Firestore doc created/deleted -> stream -> `ids` updated -> every card/details screen showing that product redraws the heart; the Favorites screen shows/removes it.

**C. Order.** Cart screen -> Place Order -> one batch (create order + delete cart items) -> cart stream fires with an empty list -> empty cart shown; Orders screen (also a stream) shows the new order at the top.

## 14. Adding the photos
Open `assets/images/README.md`. Copy each photo with the exact file name. Then run `flutter run` again (a full restart, hot reload does not see new assets).
