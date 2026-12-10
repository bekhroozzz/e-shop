# API notes

Source: `docs/api/openapi.json` (OpenAPI 3.0.0, title "Symfony Bitrix project", version 0.0.1).
203 paths. Read on 2026-11-27. Decisions that override this file are in `docs/decisions.md`.

Staging base URL is `https://test01.idol.ru`. The spec itself still has no `servers` entry. A read-only staging call was made on 2026-11-27. See "Live read".

The app uses the web paths (`/api/basket`, `/api/order`, `/api/catalog`, and the rest without `/api/mobile`). Call a `/api/mobile/...` route only when the web stack has no equivalent. The duplicate mobile routes are an MVP leftover.

Inventory of screens: `docs/parity.csv`. Column `diff_from_apk` stays `not compared` until screenshots land in `docs/reference/screens/`.

Scope for the app is the mobile store. Admin, ESB import, market exports, nginx export, and payment-provider callbacks are listed only so they are not picked up by accident. Production is not used.

## What the spec does not say

- The spec still has no `servers` entry. The host we call is the decision in `docs/decisions.md`, not something the file declares.
- `security` is Bearer JWT on the whole document. No operation clears it. That would make catalog, banners, and even provider callbacks require a user token, which is unlikely. Treat "which calls work anonymously" as unconfirmed until a staging call.
- Two parallel stacks exist for cart, orders, product extras, and favorites. Use the web stack. `/api/mobile/...` is a fallback only.
- `CatalogPageResponse` types `products` as an array of strings inside one catalog-body variant. The live list is `LinkedProducts` objects. `tool/prepare_openapi.py` overrides that before generation. See "Live read".

## Auth

Global scheme `Bearer`: HTTP bearer, format JWT.

Phone (tag `phone_auth`), the flow drawn as the profile CTA "Войти / зарегистрироваться":

1. `POST /api/auth/code` body `AuthDTO`: `phone` (pattern `\+79\d{9}.*`, example `+79000000000`), optional `duplicateByEmail` (boolean), optional `token` (string).
2. 200 `CodeSendSuccessResponse`: `success` (boolean), `timer` (integer), `email` (string or null).
3. `POST /api/auth/check` body `PhoneAuthCodeRequest`: `phone`, `code` (integer, described as 4 digits), `road` enum `main` | `cart` (default `main`).
4. 200 `AuthResponse`: `isNewUser`, `refreshTokenExpire` (integer, unit not documented), `token`, `user` (`UserResponse`), optional `success`.

There is a schema `PhoneAuthResponse` that also has `refreshToken` (string). `POST /api/auth/check` points at `AuthResponse`, which has no `refreshToken`. No refresh endpoint exists in the file. How the session is renewed is an open question in `docs/decisions.md`.

Live check on 2026-11-30, staging, test phone `+79324726364`. Values of the code, token, and profile are not stored here.

- `POST /api/auth/code` without `token` returned 200. Captcha was not required for this call. Body keys: `timer`, `success`, `email`, and an extra integer `code` that the schema does not list. `timer` was 30 and is a cooldown in seconds. `email` was already masked. The app does not copy `code` into the field.
- A second `POST /api/auth/code` inside that cooldown returned 400 with body `{}`. No message and no timer. The countdown the UI shows comes from the previous 200.
- `POST /api/auth/check` with a wrong code returned 400 `{"success":false,"message":"Неверный код подтверждения"}`. That is not `ValidationResponse` (no `errors`) and the body had no `timer`.
- `road: "cart"` is accepted. `road: "basket"` is rejected as a serialization error. The app sends `cart` when the route is opened with `road=cart` or `road=basket`.
- A successful check returned `success`, `isNewUser`, `refreshTokenExpire`, `token`, `user`. No `refreshToken`. `user.fields` is an object and some values are null (`shoe_size`, `clothing_size`). The generated reader skips those nulls; the schema has no null variant.

Other auth, not drawn on the July 2026 App page:

| Call | Role |
| --- | --- |
| `POST /api/auth/yandex-id` | Yandex ID token in, `AuthResponse` out. `road`: `main` or `cart`. |
| `GET /api/auth/sberid/challenge`, `GET /api/auth/sberid/challenge/mobile`, `POST /api/auth/sberid` | Sber ID. |
| `POST /api/auth/employee` | Employee by phone, JWT out. |
| `POST /api/auth/customer/code` | Send a code. Summary is truncated in the spec. |
| `POST /api/auth/webauthn/challenge`, `create`, `check`, `verify`, `GET/DELETE /api/auth/webauthn` | Passkeys. |

Guest cart token, separate from the user JWT:

- `POST /api/fuser` returns `FuserTokenResponse` `{ token, success }` and a response header `Fuser-Token`.
- The same name is a request header on basket and mobile cart calls.

Location headers used by catalog, basket, and order-info:

- `User-Location-Id` (integer, optional)
- `User-Location-Fias-Id` (string, optional)

Profile parity rows: `profile,Profile,guest` and `profile,Profile,logged in` and `profile,Auth,phone code`.

## Errors

There is no single error schema. Documented bodies:

| Schema | Body | Where it is referenced |
| --- | --- | --- |
| `ValidationResponse` | `errors[]` of `{ property, error }`, `success`, `message` | 400 on auth and several writes |
| `BaseErrorResponse` / `BaseErrorResponse2` | `success`, `message` | 400, 404, 500 on catalog, payments, fuser, main page |
| `AuthErrorResponse` | `success`, `message`, optional `timer` | Defined. Not wired as the 400 of `/api/auth/check` (that one uses `ValidationResponse`). |

`success: false` plus `message` is the common shape. Field-level errors add `errors`. No 401 body is documented. No offline or network-error contract (that stays a client state).

Checkout frame `55810:171086` shows a field error ("Имя или Фамилия не может содержать менее двух символов"). Whether that string comes from `errors[].error` or is client-side is not confirmed.

## Pagination

Four different mechanisms. Do not write one shared pager.

| Place | Request | Response |
| --- | --- | --- |
| Catalog listing `GET /api/catalog/?path=` | Required query `path`: catalog URL that already contains `q`, `sort`, `order`, `page`. Optional `showAllPages=Y` to include items before the requested page. `POST /api/catalog/` (`post_catalog_filter`) sends `CatalogRequest` and returns the same `CatalogPageResponse`. | `pagination` is an object whose values are integers (free-form map, not `Pagination`). |
| Search-like lists: `/api/catalog/by-ids/`, favorite full list, reviews | Query `page`, `size` ("items per page"). | `ProductSearchResult`: `size`, `from`, `total`, `pagination` again a map of integers. |
| Orders | Query `page`. | `Pagination` / `PaginationOrdersDTO`: `current`, `pages`, `total`. |
| Home `GET /api/main/page` | Query `page`, default 1, described as 1..5, next/prev "in a circle". | One `MainPageSlide`, 404 `BaseErrorResponse2` if that number is not active. This is not a product list. |

`GET /api/account/orders` declares the query parameter `page` twice. Spec defect.

## Endpoints by area

Parity column names match `docs/parity.csv` (`area` / `screen_or_feature`).

### Catalog and search

| Endpoint | Parity row |
| --- | --- |
| `GET /api/catalog/?path=` and `POST /api/catalog/` | catalog Product list, Filters |
| `GET /api/catalog/by-ids/?ids[]&full&size&page` | product cards when the client already has ids. `full=true` ignores stock. |
| `GET /api/catalog/popular/` | search idle (hypothesis) |
| `GET /api/search/?q=` | search typing / results |
| `GET /api/collection/categories`, `/api/collection`, `/api/collection/gender` | home categories strip, menu genders |
| `GET /api/menu`, `GET /api/menu/full` | menu |
| `GET /api/banners/?type&sectionCode` | home or catalog banners |
| `GET /api/lookbook/list`, `GET /api/lookbook/item?code=` | menu Menu - L, if that frame is lookbook |

### Product

| Endpoint | Parity row |
| --- | --- |
| `GET /api/catalog/product/{productCode}/` | product details success |
| `GET .../linked/{blockCode}/`, `GET .../blocks/` | blocks under the product page. Not matched to a specific frame yet. |
| `GET .../delivery/` and `POST /api/mobile/product/deliveries` | ProductPage : Available / City. Two endpoints, one UI. |
| `GET .../sketches-sizes` and `GET /api/mobile/product/{productId}/sketches-sizes` | size table. Code vs numeric id. |
| `GET .../installment` and `GET /api/mobile/product/{productId}/installment` | Dolyami / Podeli sheets |
| `GET /api/payment/dolyami/calculate-payments?price=`, `GET /api/payment/podeli/calculate-payments?price=` | same sheets, price schedule |
| `GET /api/catalog/product-reviews?article&size&page`, `POST .../create`, `POST .../update/{reviewId}`, `GET .../preset`, `GET .../modal` | reviews |
| `GET/POST /api/catalog/subscribe/` and `POST /api/catalog/subscribe/{productId}/` | size unavailable, coming soon |
| `GET/POST /api/catalog/viewed-products` | not drawn as its own screen |

### Cart

Call these. Guest calls also send `Fuser-Token` from `POST /api/fuser`.

| Endpoint | Parity row |
| --- | --- |
| `GET /api/basket`, `GET /api/basket/full` | cart items / empty |
| `POST /api/basket/add`, `POST /api/basket/add-bulk` | quick add, product add |
| `POST /api/basket/sync` | quantity, selection, delete, promo. The app waits 400ms and sends the batch. The response replaces the cart. |
| `GET/POST/DELETE /api/catalog/favorite-products` | favorite ids |
| `GET /api/catalog/favorite-products/full?size&page` | wishlist |

`/api/mobile/cart/...` and `/api/mobile/catalog/favorite-products` stay unused unless a web call cannot do the job.

### Checkout, payment, orders

Do not call create, pay, cancel, or repeat until that is explicitly allowed. Staging only. Whether test01 accepts test orders is still open.

| Endpoint | Parity row |
| --- | --- |
| `POST /api/delivery/intervals`, `GET /api/delivery/pickup-points/{deliveryId}` | courier slots, pickup, stores. Drawn on the old Design App page |
| `POST /api/payment/{orderNumber}`, `POST /api/payment/status/{orderNumber}` | payment |
| `POST /api/order`, `GET /api/order/final/{orderId}` | place order, thank-you screen |
| `GET /api/account/orders?page` | orders list. Drawn on the old page |
| `GET /api/account/order-info/{orderId}` | order details |
| `GET /api/account/last-order`, `DELETE /api/account/last-order/{orderId}` | home order-status widget (hide is the DELETE) |
| `POST /api/order/repeat/{orderId}`, `cancel/{orderId}`, `prolong/{orderId}` | actions on an order. Return UI has no matching endpoint. |
| `GET /api/pay-order/{orderNumber}/`, `GET /api/payment/{orderNumber}/qrcode` | extra payment calls. Success and failure frames are on the old Design App page |
| `GET/DELETE /api/account/cards` | saved card sheet on the old page (`Payment`) |

### Profile and the rest of the cabinet

| Endpoint | Parity row |
| --- | --- |
| `GET /api/user/current`, `POST /api/user/update`, `DELETE /api/user/` | personal data form, account deletion |
| `GET /api/user/sizes`, `GET /api/user/recommended-sizes` | clothing and shoe dropdowns use `GET /api/user/sizes` |
| `POST /api/user/request-change-phone/`, `POST /api/user/confirm-change-phone/` | phone code sheet on personal data |
| `GET /api/account/profile` | saved address names on the locality field. Create and edit are not on this frame. |

### Personal data live shape, 2026-11-30

`GET /api/user/current`: `gender` is `F` or `M`, `birthday` is `dd.MM.yyyy`, `phone` is `+79` and nine more digits. `fields` may include `is_employee`, `shoe_size`, `clothing_size`, `pd_pl_do_consent`. Nulls inside `fields` are dropped by the client.

`POST /api/user/update` sends the current form in one body: name, last name, birthday, email, phone written as `+7 (9XX) XXX-XX-XX`, gender, mailing, `shoeSize`, `clothingSize` (null when unset), and both `update*ProcessedAt` flags false. A new phone is included only after `POST /api/user/confirm-change-phone/`. The request and confirm calls use `+79` plus nine digits. Confirm's schema has no `timer`; the sheet uses 30 seconds unless the body has `timer`.

`GET /api/account/cards`: `systemName` (`MIR` and the other brands), `cardId`, `cardName` as a masked PAN. The row shows the brand mark and the last four digits.

`GET /api/account/profile`: `profiles[].name` is the saved address line shown in the locality field.
| `GET /api/loyalty/`, `POST /api/loyalty/register`, `GET /api/loyalty/history`, `GET /api/loyalty/next-offs` | loyalty card on the logged-in profile |
| `GET /api/employee/is-employee`, `GET /api/employee/card`, `POST /api/employee/unset` | employee card, "My card" row |
| `GET/POST /api/account/mailing` | mailing screen. `type_name` is `Email`, `Push`, or `СМС`. POST sends only the changed `{id, active}` |
| `GET /api/location/cities/`, `by-name/`, `detect/` | city picker |
| `GET /api/shops/`, `GET /api/shops/city/{cityId}`, `GET /api/shops/city-list` | stores row |
| `GET /api/pages/`, `GET /api/page/{code}/`, `GET /api/pages/{category}/` | not used for the profile info pages; those open the site in WebView |
| `POST /api/mobile/one-signal/user` | push registration. No permission frame. |

No endpoint was found for stories or for the in-app notifications list.

### Present in the spec, not in the first screen set

Gift cards (`/api/giftcard/...`), virtual fitting (`/api/fitting/...` and `/api/mobile/fitting/...`), magazine, survey, realtime, mindbox, SEO, metrics, subscribe-block. Leave them out until a frame or an APK flow asks for them.

## Still to check on the first staging call

1. `GET /api/catalog/?path=` answered 200 without `Authorization`. One path only: `/catalog/woman/odezhda/platya/`, taken from `detailPageUrl` in `GET /api/menu`. Other catalog calls are still unchecked.
2. Real JSON of a product inside `CatalogPageResponse` is below. Cart reads were not called.
3. Real JSON of `AuthResponse` after `/api/auth/check`: is `refreshToken` actually returned? There is still no refresh endpoint in the spec.
4. A sample 400 from `/api/auth/check` and from catalog filter, to see which error schema is live.
5. Whether test01 allows test orders. Not decided. Do not create one until it is.

## Live read

2026-11-27, staging, no `Authorization` header. Token values are not stored here.

`POST /api/fuser` returned 200. Body keys are `token` and `success`. `FuserTokenResponse` parses. The documented response header `Fuser-Token` was not present, and neither was `Set-Cookie`. The token is a JWT (`exp`, `fuser`, `iat`) and is only in the body. `GET /api/basket` without it returned 400; the same call with header `Fuser-Token` returned 200 and keys `basket`, `success`. The client stores that body token and sends it on later calls. Setting or clearing the bearer JWT does not remove it. The spec's logged-in scheme stays HTTP bearer (`Authorization`). This response did not set an HttpOnly cookie.

`GET /api/catalog/?path=/catalog/woman/odezhda/platya/` returned 200. Top-level keys match the schema: `catalogBody`, `seo`, `breadcrumbs`, `banners`. `banners` and `catalogBody.menu` were empty lists.

`catalogBody.products` is a list of `LinkedProducts` objects (`linkedProducts`, `linkedColors`, `moreColors`), not the `string[]` in `CatalogBodyPage`. `tool/prepare_openapi.py` points `products` at `LinkedProducts` and keeps only `CatalogBodyPage` on `catalogBody`, because both body variants match the same object once products are objects. The saved page is `test/fixtures/catalog_page.json`.

On that page, `Product2` also disagrees with the spec, and the same script overrides those fields:

- `images` and `etchingsImages` are sets of `medium` / `small` / `large` / `desktop`, each a list of `{ src, srcX2, srcX4, webp, webpX2, webpX4 }`.
- `dimensionGrid` is `{ id, note, grid, measureRules }`. Grid measures are `{ name, value }` and do not include `sketchNumber`.
- `templateLayout` is either an object whose values are those image sets (`vert_image` on this page) or an empty array.
- `sizes[].intSizeName` is JSON `null`. The spec says `string` and does not mark it nullable.

`catalogBody.pagination` on this response was `{ total, current, pages }`, all integers. The spec types it as a free-form integer map.

Also on this body, not compared field by field with the generated models: `sort` items `{ name, sort, order, selected }`, `filter` items `{ code, name, type, items[] }`, `tags` `{ selected, title, url, count }`, `templates` `{ view, productsAmount }`, `breadcrumbs` `{ title, link }`, `seo` `{ h1, title, description, keywords, canonical, url, seoText, noindex }`.

## Search and catalog filters

2026-11-28, staging, no `Authorization`.

`GET /api/catalog/popular/` returned 200. Top-level keys are `categories` and `products`. `categories` is `{ title, items[] }` with item keys `name` and `link`. `title` was `Популярные`. `products` has `size`, `from`, `total`, `pagination`, and `items`. Each item is a `LinkedProducts` card (`linkedProducts`, `linkedColors`, `moreColors`), not the `Map<string, string>` on `ProductSearchResult.items`. On these cards `dimensionGrid` and `templateLayout` are JSON lists, not the object shape from the dresses page. The client drops those two lists before parsing.

`GET /api/search/?q=платье` returned 200 with keys `elements`, `sections`, `count`. `elements` are the same `LinkedProducts` cards, not `Product`. `sections[]` has `name` and `sectionPageUrl` (and other Bitrix fields). `q=zzzzqq` returned `{ elements: [], sections: [], count: 0 }`.

`POST /api/catalog/` with `{ sort, order, page, filter: { color_group: ["1"] } }` returned 200 for the root catalog (`seo.h1` `Каталог`, `seo.url` `/catalog/?color_group[]=1&sort=new&order=desc`). The same body with query `path=/catalog/woman/odezhda/platya/` still returned the root catalog. A section stays in place only on `GET /api/catalog/?path=` when the path string itself contains the query: `/catalog/woman/odezhda/platya/?color_group[]=1&sort=new&order=desc` answered `Женские платья красного цвета`. A price object `{ from, to }` is not in the spec's filter oneOf, but `GET` with `price[from]=10000&price[to]=20000` inside `path` returned 200 and echoed `from` / `to` on the range filter.

`GET` with `page=2` or `PAGEN_1=2` inside that path returned `pagination.current` 1 and the same first product as page 1. `showAllPages=Y` as a sibling query also left `current` at 1 and `n` at 25. `POST` body `{ "page": 2 }` with `path=/catalog/woman/odezhda/platya/` stayed on page 1 of the dresses. `/page/2/` returned 404. The site HTML for that section has no `page` query, no `PAGEN`, and no next-page href. How to request page 2 is not in the spec or in these responses.

Checked on `/catalog/woman/odezhda/platya/` (baseline `total` 218, 25 cards, sort `default/desc`), 2026-11-28:

| Request inside `path` | `total` | What came back |
| --- | --- | --- |
| `size_group[]=s` | 178 | `checked` on S. URL keeps the query. |
| `collection[]=10777` (Распродажа) | 218 | Not checked. URL drops the query. |
| `constituents_group[]=alpaka` | 1 | `checked` on альпака. |
| `color_group[]=1` | 14 | `checked` on Красный. URL becomes `/krasnyy/`. |
| `price[from]=10000&price[to]=20000` | 104 | Range `from`/`to` echo 10000 and 20000. |
| `sort=new&order=desc` | 218 | Selected sort stays `default/desc`. URL drops the query. |
| `available[]=delivery` | 198 | `checked` on «Доступны для доставки». This list value is how delivery availability turns on. There is no switch field. |
| `available[]=pickup` | 176 | `checked` on «Доступны для самовывоза». |
| `/catalog/?q=idol` and `/catalog/woman/?q=idol` | 3390 and 2722 | `q` is dropped. `h1` is the unfiltered section. `GET /api/search/?q=idol` returns `count` 3, `sections` empty, three `LinkedProducts`. That call has no gender parameter. |

`POST` body `{ "sort": "price", "order": "asc" }` does select that sort, and the response URL is `/catalog/?sort=price&order=asc` for the whole catalog. The section `path` on that POST is not kept.

`GET /api/menu` returned 200 with keys `left`, `right`, `banners`, matching `MainMenuResponse`. `left` roots with `code` `woman` and `man`, plus `Лукбуки` at `/lookbooks/`. Children use `title`, `detailPageUrl`, `depthLevel`, `menuItems`. Woman banners are `{ type, mobileImage, desktopImage, url }` with no title.

`FilterTagItem` on the dresses page also has `selected` (boolean). A range filter carries `min`, `max`, `from`, `to` on the object, not in `items`. List items carry `title`, `value`, `checked`, and for color `hexCode`. Those keys are outside the generated `AbstractFilterView` and `FilterTagItem` fields; the client reads them from the leftover map.

## Home page

2026-11-28, `GET /api/main/page` with no query and no `Authorization`. Status 200. Top-level keys match `MainPageSlide`: `page`, `name`, `blocks`, `next`, `previous`. `page` was 1, `name` was `IDOL 1`. `next` and `previous` are `{ page, name }`.

`blocks` had four items. Their `type` values were `bigMedia`, `twoPhotos`, `productCollection`. The spec's oneOf matched several schemas for one object, because `BigMediaBlock` and `FourPhotosBlock` do not declare `type`. `tool/prepare_openapi.py` adds a discriminator on `type`. `bigMedia` is the live value and is not an example in the file. `fourPhotos` is only the same naming pattern as the other examples; this response did not contain it.

`bigMedia` is `{ type, media: { web, mobile }, id, link }`. Each media side is `{ url, mediaType }`. There is no caption, slide list, or pager in this response. `twoPhotos` is `{ type, id, photos, orientation }`. A photo `link` was JSON `null`, which the schema already allows. `productCollection` is `{ type, id, link, title, buttonText, products }`. `products` are the same `LinkedProducts` cards as the catalog. This response had no stories block and no categories block.

Saved as `test/fixtures/main_page.json`. Image URLs are the public CDN links from that response.


## Product page

2026-11-28, `GET /api/catalog/product/top-kroshe-iz-100-hlopka-id6261433100-50/` with `Fuser-Token`, no `Authorization`. Status 200. The operation in the spec has an empty `default` response and no schema, so none of these fields are generated.

Top-level keys: `name`, `article`, `productSeo`, `breadcrumbs`, `labels`, `media`, `price`, `oldPrice`, `colors`, `sizes`, `city`, `description`, `preview`, `available`, `careAndConsist`, `availableShops`, `deliveries`, `productSizeMeasures`, `rating`, `dimensionGrid`, `saleSoon`, `unavailableText`, `gender`, `points`, `fit`, `active`, `sketchImage`, `etchingsImages`, `fitting`, `certificates`.

On this item: `price` and `oldPrice` both 8990, `available` true, `saleSoon` false, `rating` 5, `labels` `["НОВИНКА"]`. `media` is `{ images[], video }`, not a list. A size is `{ id, name, available, country, types, choose, intSizeName, availableText }`. `careAndConsist` is `{ consist, care, careDetailed }`. `deliveries[]` is `{ name, dateFrom, dateTo, priceFrom, priceTo, code, icon, type }`. `colors[]` is `{ productId, name, hex, selected, available, url, image, availableText }`. `breadcrumbs[]` is `{ title, link }`. `unavailableText` is a sentence about subscribing when the item is gone.

The same call was not compared with a rendered screen: the original app opens a blank page titled «Товар». See `docs/screens/product.md`.

## Basket and favorites

2026-11-28. `POST /api/basket/add` without `User-Location-Id` answers 400 «Необходимо указать местоположение». The client sends Moscow `216` on every call until the city picker exists. Adding offer `42730` returns `{ success, basket: { products, sum } }`. A line carries `basketId`, `productId`, `price`, `basePrice`, `quantity`, `name`, `picture`, `canBuy`, `additionalInfo.artnumber`, `size`, `color`, `limit`. `FullBasketDTO` also requires `recalculated`, `allProductCount` and `chosenProductCount`; those keys were absent, so the generated model is not used.

`POST /api/basket/change` with `{ basketId, quantity }` raised the quantity of size M from 1 to 2. The same call for size S, whose `availableText` was «Последний», answered 400 «Нельзя изменить количество товара». `promoCode` on that call returned `promoApplied: false` and `promoError: «Промокод не действителен»`.

`GET` and `POST /api/catalog/favorite-products` for a guest answered 403 `Access Denied` on 2026-11-28. So a guest never calls it: the ids live on the device (`ApiSession.readFavorites`, key `favorites`, kept after logout) and the cards come from `GET /api/catalog/by-ids/?ids[]&full=true&size&page=1` (live body not seen; the parser also reads the catalog `images` object). After login one `POST` with `ids[]` sends them all and the local list is cleared; on failure they stay for the next login. `GET /api/catalog/favorite-products/full` was seen filled on 2026-12-06: `images` is an array of url strings, `dimensionGrid` is an object or `[]`, `templateLayout` is an object, null or `{vert_image: []}`, and a card holds several colors in `linkedProducts` with the saved one `selected: true`. The generated `Product2` cannot read it, so `readWishlist` parses the maps by hand.

## Cities

2026-11-30. `GET /api/location/cities/` returns `additionalInfo.related_locations` as an array of strings, and `code` may be null. `GET /api/location/cities/by-name/` may return `additionalInfo: null`. Generated `City.fromJson` rejects both, so the picker reads `id`, `name`, `locationName` and `fias` itself. The catalog is that first call, kept for the rest of the app session; a failed call is not kept. A query of 3+ characters, after a short pause, calls `by-name` with `city`.

## Checkout recalculation

2026-12-01. The checkout screen posts `POST /api/cart`. The body the app sends is `promotions` (`myCard`, `promoCode`, `loyalty` as strings), and, once a choice exists, `delivery.deliveryCode` plus `delivery.shipments[].shipmentCode` / `pickupPointId`, and `payment.paymentCode` / `cardId`.

The pasted response matches `OrderFieldsResponse` except `shipments[].availableOffers`: the spec and the generated `Shipment3` want a list of integers, and the body is a map of product id to quantity (`{"43237": 1, "43525": 1}`). `Delivery2.availableOffers` in that body is an empty list, which does match. The screen parses the map itself and does not call `OrderFieldsResponse.fromJson`. `userData.name` in the same body is a street address, with empty `email` and `phone`.

`POST /api/order` is not called.

## Courier intervals

2026-12-02. Saved addresses are `GET /api/account/profile?filter=true`. `properties[].value` is not a field on the generated profile property, so the checkout reads the JSON itself. `POST /api/delivery/intervals?myCard=false` sends `deliveryTypes` for every cart shipment code. Two parcels are `delivery_sf` and `delivery_sfs`, each with its own `byShipments` list. `combined` is one shared window (`from`/`to`/`date`) whose `shipments` still carry both parcel ids and their own hours. A `deliveryCode` or `service` containing `express` is the express row. A new street asks DaData `POST https://suggestions.dadata.ru/suggestions/api/4_1/rs/suggest/address` after 3 characters and a 400 ms pause, with `query`, `cityKladrId` and `region`, plus `locations.kladr_id` when the kladr is numeric. The checkout city label «Санкт-Петербург и ЛО» is not a DaData city: that query returns no rows, so the label's tail after « и » is dropped. The sample left `type` empty, so it is not sent. `buildingId` is `house_kladr_id`, or `kladr_id` when the house has none. Entrance, floor and comment are not in that body. Russian Post is cart code `post` and uses this same call with its own shipment codes.

## Generator input

`swagger_parser` 2.4.0 does not accept `docs/api/openapi.json` as written. `tool/prepare_openapi.py` writes `build/openapi.web.json` for the generator. The source file is not edited. The generated client is the web store only: `/api/mobile`, admin, import, ESB, and market exports are not included.

Repairs, none of which add response fields:

- `type: int` and `int|null` become `integer`.
- PHP type strings such as `array<string>|null` become an array or an object. The object cases follow the example sitting on the same property.
- Parameters and the `Fuser-Token` response header that have no schema become `type: string`, otherwise the generator drops the whole call. The spec does not declare those types.
- Duplicate parameters are removed, including the second `page` on `GET /api/account/orders`.
- Schema `default` values are removed when they are not a constant of the declared type.
- `POST /api/fitting/user/` has a request body with no content. The summary says the body is empty, so the body is dropped.
- Arrays with no `items` get an empty item schema.
- Catalog `products` become `LinkedProducts`. `Product2` image sets, `dimensionGrid`, `templateLayout`, and nullable `intSizeName` follow the live catalog page. `catalogBody` keeps `CatalogBodyPage` only.
- Main-page `blocks` get a `type` discriminator. `BigMediaBlock` gains `type: bigMedia`, which the live page sends and the spec does not declare.

## Place order

2026-12-04. `POST /api/order` takes the live `OrderCreateRequest2` body: `delivery` (`id`, `code`, `price`, `comment`, `shipments[].deliveryCode` and `pickupPointId`), `customer` (`fio`, `email`, `phone`), the chosen `payment` object including `id`, `saveCard`, `mailing`, `useMyCard`, `useLoyalty`, `promocode`, `callForConfirm`, `clientTimezone`. The response is a list. Two shipments are two objects. Each has `url` and `order.id`. `order.buyerData` may contain nested values, so the app reads only `id`, `url` and `payed`.

## Order final

2026-12-04. `GET /api/order/final/{orderId}` returns a list. The pasted body does not match the generated `OrderFinalResponse`: `additionalInfo` is an object `{loyaltyToAdd}`, and the spec says an array. `buyerData.shop` is an object, so `OrderDTO.buyerData` as `Map<String, String>` throws. The final screen reads the JSON itself. `timer` is a unix timestamp in seconds. `paymentText` is the sentence the countdown is appended to. A status name containing «отмен» is a cancelled shipment.

## Orders list

2026-12-05. `GET /api/account/orders?page=1&tab=online` returns `orders`, `tabsList` (`online` / `offline`) and `pagination` (`total`, `current`, `pages`). The spec query is only `page`, and `tabsList` is not on `OrdersResponse2`. `buyerData` contains nulls, so `OrderDTO4.fromJson` throws on `Map<String, String>`. The list reads the JSON itself and does not use the generated order. `paymentLink` may be an empty string. `giftCardData` is null or an object. Item `status` is null or a string and is not on `OrderItemDTO3`.
