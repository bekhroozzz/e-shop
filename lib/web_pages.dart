import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import 'app_config.dart';
import 'core/api/api_error.dart';

class AppText {
  static const back = 'Назад';
  static const retry = 'Повторить';
  static const networkError = 'Нет соединения';
  static const info = 'Информация';
  static const about = 'О компании';
  static const widgetCatalog = 'Виджеты';
  static const buttonSample = 'Кнопка';
  static const fieldLabel = 'Имя';
  static const fieldHint = 'Введите имя';
  static const fieldError = 'Проверьте поле';
  static const productName = 'Брюки из итальянского хлопка';
  static const productPrice = '24 599 ₽';
  static const productOldPrice = '22 599 ₽';
  static const badgeNew = 'Новинка';
  static const badgeSale = '– 20%';
  static const emptySample = 'Здесь пока пусто';
  static const requestFailed = 'Не удалось выполнить запрос';
  static const home = 'Главная';
  static const catalog = 'Каталог';
  static const cart = 'Корзина';
  static const favorites = 'Избранное';
  static const profile = 'Профиль';
  static const cabinet = 'Личный кабинет';
  static const signIn = 'Войти / зарегистрироваться';
  static const logout = 'Выйти';
  static const helpSection = 'Помощь';
  static const contactsSection = 'Контакты';
  static const cityMoscow = 'Москва и область';
  static const myOrders = 'Мои заказы';
  static const deliveryAndPayment = 'Доставка и оплата';
  static const aboutCompany = 'О компании';
  static const loyaltyPrompt =
      'Чтобы оплачивать покупки бонусами войдите или зарегистрируйтесь в программе лояльности';
  static const telegram = 'Напишите в Telegram';
  static const telegramShort = 'Написать в Telegram';
  static const callPhone = 'Позвонить по телефону';
  static const writeMail = 'Написать на почту Help@idol.ru';
  static const search = 'Поиск';
  static const searchHint = 'Поиск по каталогу';
  static const youSearched = 'Вы искали';
  static const clearHistory = 'Очистить историю';
  static const interesting = 'Вам будет интересно';
  static const filterTitle = 'Фильтр';
  static const reset = 'Сбросить';
  static const showMore = 'Показать ещё';
  static const sort = 'Сортировка';
  static const menu = 'Меню';
  static const stories = 'Истории';
  static const filters = 'Фильтры';
  static const quickAdd = 'Быстрое добавление';
  static const sizeTable = 'Таблица размеров';
  static const chooseSize = 'Выберите размер';
  static const lastPiece = 'Последний';
  static const notifyArrival = 'Сообщить о поступлении';
  static const notifyStock = 'Уведомить о поступлении';
  static const yourName = 'Ваше имя';
  static const phoneNumber = 'Номер телефона';
  static const subscribe = 'Подписаться';
  static const nameShort = 'Минимум 2 символа';
  static const phoneInvalid = 'Укажите мобильный номер';
  static const emailInvalid = 'Укажите email';

  /// City is the location name as stored, without grammatical case.
  static String stockNotice(String size, String city) {
    final where = city.trim().isEmpty ? '' : ' в ${city.trim()}';
    final label = size.trim();
    if (label.isEmpty) return 'Мы уведомим вас, когда товар появится$where';
    return 'Мы уведомим вас, когда размер $label появится$where';
  }

  static const sizeUnavailable = 'Размера нет';
  static const product = 'Товар';
  static const reviews = 'Отзывы';
  static const addToCart = 'Добавить в корзину';
  static const addedToCart = 'Добавлен в корзину';
  static const addedInCart = 'Товар добавлен в корзину';
  static const alreadyInCart = 'Товар уже в корзине';
  static const chooseProduct = 'Выберите товар';
  static const colorLabel = 'Цвет';
  static const sizeLabel = 'Размер';
  static const goCart = 'Перейти в корзину';
  static const payAndDelivery = 'Оплата и доставка';
  static const productSizes = 'Размеры изделия';
  static const composition = 'Состав и уход';
  static const article = 'Арт.';
  static const wholeLook = 'Весь образ';
  static const cartEmpty = 'Вы ещё не добавили\nтовары в корзину';
  static const wishlistEmpty = 'В вашем вишлисте\nеще нет товаров';
  static const goCatalog = 'Перейти в каталог';
  static const novelties = 'Новинки';
  static const wishlist = 'Вишлист';
  static const selectAll = 'Выделить все';
  static const moveToWishlist = 'Переместить в вишлист';
  static const yourOrder = 'Ваш заказ';
  static const total = 'Итого';
  static const enterPromo = 'Введите промокод';
  static const goCheckout = 'Перейти к оформлению';
  static const goods = 'Товары';
  static const pieces = 'шт.';
  static const discount = 'Скидка';
  static const consentLead = 'Нажимая кнопку, Вы соглашаетесь c ';
  static const offerTerms = 'условиями оферты';
  static const consentMid = ' и ';
  static const privacyTerms = 'политикой конфиденциальности';
  static const share = 'Поделиться';
  static const unavailable = 'Нет в наличии';
  static const checkout = 'Оформление';
  static const checkoutTitle = 'Оформление заказа';
  static const yourItems = 'Ваши товары';
  static const unavailableItems = 'Недоступные товары';
  static const unavailableNote =
      'Можно оформить отдельным заказом, они будут ждать вас в корзине';
  static const recipient = 'Данные получателя';
  static const recipientMissing = 'Заполните данные получателя';
  static const recipientNote =
      'Укажите имя и фамилию как в паспорте. Для получения товара необходимо предоставить паспорт';
  static const paymentMethods = 'Способы оплаты';
  static const saveCard = 'Сохранить карту для будущих покупок';
  static const choosePoint = 'Выбрать пункт выдачи';
  static const otherPoint = 'Другой пункт выдачи';
  static const chooseStore = 'Выбрать магазин';
  static const otherStore = 'Другой магазин';
  static const selectPlace = 'Выбрать';
  static const mapTab = 'карта';
  static const listTab = 'список';
  static const withFitting = 'С примеркой';
  static const pointSearch = 'Поиск';
  static const lastItem = 'Последний товар';
  static const payMethod = 'Способ оплаты: ';
  static const payMethods = 'Способы оплаты: ';
  static const deliveryLead = 'Доставка: ';
  static const storageLead = 'срок хранения: ';
  static const deliveryTerms = 'Условия доставки: ';
  static const expectedDate = 'Ожидаемая дата доставки: ';
  static const noStores = 'Магазины не найдены';
  static const mapKeyMissing =
      'Добавьте ключ Яндекс MapKit в .env, чтобы открыть карту';
  static const cashAtPickup = 'Недоступно для пунктов выдачи';
  static const parcelsRest =
      ' — отправка с разных складов, оплата каждого отправления отдельно';
  static const streetHint = 'Улица*';
  static const streetLabel = 'Улица';
  static const apartment = 'Квартира';
  static const entrance = 'Подъезд';
  static const floorLabel = 'Этаж';
  static const addressComment = 'Комментарий';
  static const addAddress = 'Добавить новый адрес';
  static const editAddress = 'Изменить';
  static const chooseDate = 'Выберите дату';
  static const chooseTime = 'Выберите время';
  static const slotGone =
      'Интервал доставки больше недоступен, пожалуйста, выберите другую дату и время';
  static const dateGone =
      'Выбранная дата больше недоступна, пожалуйста, выберите другую дату';
  static const timeGone =
      'Выбранное время больше недоступно, пожалуйста, выберите другое время';
  static const courierUnavailable =
      'Доставка курьером по этому адресу недоступна';
  static const addressInvalid = 'Укажите корректный адрес дома';
  static const shipmentUnavailable = 'Доставка этого отправления недоступна';
  static const faster = 'Быстрее';
  static const sameDay = 'В один день';
  static const noFitting = 'без примерки';
  static const expressTitle = 'Экспресс-доставка без примерки';
  static const today = 'Сегодня';
  static const tomorrow = 'Завтра';
  static const withFittingPartial = 'С примеркой и частичным выкупом';
  static const withFittingOnly = 'С примеркой и без частичного выкупа';
  static const withoutFitting = 'Без примерки';
  static const pickupRequired =
      'Чтобы продолжить оформление заказа, необходимо выбрать пункт выдачи';
  static const storeRequired =
      'Чтобы продолжить оформление заказа, необходимо выбрать магазин';
  static const placeOrder = 'Оформить заказ';
  static const pay = 'Оплатить';
  static const thanksOrder = 'Спасибо за заказ';
  static const orderAwaiting = 'Заказ ожидает оплаты';
  static const orderPaid = 'Оплачен';
  static const orderExpired = 'Отменен';
  static const orderCancelled = 'Отменён';
  static const toOrder = 'Перейти к заказу';
  static const orderInfoLead = 'Вся информация о заказе доступна в ';
  static const orderInfoCabinet = 'Личном кабинете';
  static const orderInfoMail = ' и отправлена на вашу почту ';
  static const paymentDeclinedLead = 'Оплата ';
  static const paymentDeclinedWord = 'отклонена';
  static const paymentDeclinedRest =
      '. Проверьте введенные данные, достаточность средств на карте и повторите операцию';
  static const splitLead = 'Доставим';
  static const splitRest =
      'отправим с разных складов, оплата каждого отправления отдельно';
  static const orderRecipient = 'Получатель';
  static const bonusesToAdd = 'Будет начислено бонусов';
  static const orderFree = 'Бесплатно';
  static const deliveryOn = 'Доставка: ';
  static const deliveryDateLabel = 'Дата доставки: ';
  static const withFittingShort = 'с примеркой';
  static const porchWord = 'подъезд';
  static const floorWord = 'этаж';
  static const passportLead = 'При получении товара необходимо предоставить ';
  static const passportWord = 'паспорт';
  static const mailingLead = 'Я даю согласие на обработку ';
  static const personalDataLink = 'персональных данных';
  static const mailingRest = ' в целях получения маркетинговых коммуникаций';
  static const bonusLead = 'За заказ начислим';
  static const freeDelivery = 'бесплатно';
  static const deliveryCost = 'Доставка';
  static const noPoints = 'Пункты выдачи не найдены';
  static const checkoutEmpty = 'В корзине нет товаров для оформления';
  static const noDelivery =
      'К сожалению, в данный момент, мы не можем доставить товары в ваш населенный пункт. Вы можете выбрать ближайший крупный город.';
  static const payment = 'Оплата';
  static const orders = 'Заказы';
  static const order = 'Заказ';
  static const noOrders = 'Вы ещё не делали заказов';
  static const noStoreOrders = 'Здесь будут ваши розничные покупки';
  static const copied = 'Скопировано';
  static const orderReturn = 'Возврат';
  static const backToOrders = 'Назад к заказам';
  static const orderStore = 'Магазин';
  static const orderBuyer = 'Покупатель';
  static const orderSender = 'Отправитель';
  static const waitingPay = 'Ожидает оплаты или отменится через';
  static const deliverBy = 'Доставим: ';
  static const storeDays = 'Срок хранения: ';
  static const track = 'Отследить';
  static const howToGet = 'Как добраться';
  static const showOnMap = 'Показать на карте';
  static const attention = 'Внимание!';
  static const prolongNote = 'Заканчивается срок хранения заказа';
  static const prolong = 'Продлить';
  static const articleLead = 'Арт: ';
  static const cancelOrder = 'Отменить заказ';
  static const cancelTitle = 'Отмена заказа';
  static const cancelSubtitle = 'Подскажите причину отмены заказа';
  static const cancelReasons = [
    'Заказ больше не актуален',
    'Хочу оформить другой заказ',
    'Не устраивают условия доставки',
  ];
  static const cancelOther = 'Другое';
  static const cancelOtherHint = 'Укажите свою причину...';
  static const send = 'Отправить';
  static const purchaseReceipt = 'Чек покупки';
  static const returnReceipt = 'Чек возврата';
  static const repeatOrder = 'Повторить заказ';
  static const giftDate = 'Дата и время получения';
  static const giftPayment = 'Оплата сертификатом';
  static const chooseBank = 'Выберите банк для оплаты';
  static const otherBank = 'Выбрать другой банк';
  static const popularBanks = 'Показать популярные';
  static const ofOneOrder = 'одного из заказов';
  static const auth = 'Вход';
  static const authTitle = 'Вход или регистрация';
  static const authPhoneLead =
      'Введите номер телефона, мы отправим\nна него смс с кодом подтверждения';
  static const authSendCode = 'Отправить код';
  static const authConsentLead = 'Нажимая кнопку, Вы соглашаетесь c ';
  static const authConsentLink =
      'Правилами и политикой конфиденциальности Компании';
  static const authPhoneInvalid = 'Неверный номер телефона';
  static const authCodeLead = 'Введите код подтверждения\nиз смс ниже';
  static const authResend = 'Отправить код повторно';
  static const authSendEmail = 'Отправить код на ';
  static const authOr = 'или войти с помощью';
  static const authYandex = 'Яндекс ID';
  static const authSber = 'Сбер ID';
  static const personalData = 'Личные данные';
  static const myData = 'Мои данные';
  static const locality = 'Населенный пункт';
  static const fullName = 'Имя и фамилия';
  static const birthday = 'Дата рождения';
  static const birthdayInvalid = 'Проверьте дату рождения';
  static const email = 'Email';
  static const clothingSize = 'Размер одежды';
  static const shoeSize = 'Размер обуви';
  static const woman = 'Женщина';
  static const man = 'Мужчина';
  static const deleteAccount = 'Удалить аккаунт';
  static const delete = 'Удалить';
  static const cancel = 'Отмена';
  static const savedCards = 'Сохраненные карты';
  static const savedAddresses = 'Сохраненные адреса';
  static const newAddress = 'Новый адрес';
  static const confirm = 'Подтвердить';
  static const confirmPhone = 'Подтвердить номер';
  static const save = 'Сохранить';
  static const phoneConfirmTitle = 'Подтверждение номера';
  static const loyalty = 'Лояльность';
  static const myCard = 'My card';
  static const mailing = 'Рассылки';
  static const mailingTitle = 'Управление рассылками';
  static const mailingNote =
      'Уведомления об изменении статуса заказа будут приходить на почту и по SMS даже если вы отпишетесь от всех рассылок.';
  static const notifications = 'Уведомления';
  static const push = 'Пуш-уведомления';
  static const settings = 'Настройки';
  static const giftCard = 'Сертификат';
  static const fitting = 'Примерка';
  static const tryOn = 'Примерить';
  static const fittingUpload = 'Загрузить фото';
  static const fittingContinue = 'Продолжить';
  static const fittingRetry = 'Попробовать еще раз';
  static const fittingFromGallery = 'Выбрать из галереи';
  static const fittingFromCamera = 'Сделать фото';
  static const fittingOther = 'Загрузите другое фото';
  static const fittingLoading = 'Загружаем фото';
  static const fittingLoadingHint = 'Ещё немного и можно будет примерить...';
  static const fittingLead =
      'Загрузите фото в полный рост и посмотрите, как вещь будет выглядеть на вас. Фото нигде не публикуется, результат видите только вы';
  static const fittingMaking = 'Создаем образ';
  static const fittingMakingHint =
      'Окно можно закрыть, когда генерация будет завершена, мы пришлем вам уведомление';
  static const fittingNotStored = 'Мы не сохраняем результат примерки';
  static const fittingPhotoError =
      'Недопустимый формат или размер фото. Можно загрузить jpg, webp, png, heif/heic, размер не более 10Мб';
  static const fittingStartError = 'Не удалось запустить примерку';
  static const fittingTimeout = 'Превышено время ожидания';
  static const fittingFailed = 'Не удалось создать образ';
  static const fittingResultError = 'Не удалось загрузить результат';
  static const fittingReady = 'Ваш образ сгенерирован';
  static const fittingSee = 'Смотреть';
  static const care = 'Уход за изделием';
  static const paymentAndDelivery = 'Оплата и доставка';
  static const exchange = 'Обмен и возврат';
  static const offer = 'Оферта';
  static const privacy = 'Политика конфиденциальности';
  static const loyaltyTerms = 'Программа лояльности';
  static const giftCardRules = 'Правила применения сертификатов';
  static const brand = 'О бренде';
  static const cooperation = 'Сотрудничество';
  static const shops = 'Магазины';
  static const contacts = 'Контакты';
  static const women = 'Женщинам';
  static const men = 'Мужчинам';
  static const lookbooks = 'Лукбуки';
}

class WebPage {
  const WebPage(this.group, this.title, this.path);

  final String group;
  final String title;
  final String path;
}

/// Profile links. Full address is [pageUrl], never a hardcoded host.
const webPages = <WebPage>[
  WebPage(AppText.info, AppText.care, '/tkani-i-uhod/'),
  WebPage(AppText.info, AppText.paymentAndDelivery, '/delivery-payment/'),
  WebPage(AppText.info, AppText.exchange, '/return/'),
  WebPage(AppText.info, AppText.offer, '/offer/'),
  WebPage(AppText.info, AppText.privacy, '/privacy-policy/'),
  WebPage(AppText.info, AppText.loyaltyTerms, '/bonus-terms/'),
  WebPage(AppText.info, AppText.giftCardRules, '/gift-cards-policy/'),
  WebPage(AppText.about, AppText.brand, '/about-company/'),
  WebPage(AppText.about, AppText.cooperation, '/i-style/'),
  WebPage(AppText.about, AppText.shops, '/shops/'),
  WebPage(AppText.about, AppText.contacts, '/contacts/'),
];

Uri pageUrl(String apiBaseUrl, String path, {bool short = false}) {
  final uri = Uri.parse(apiBaseUrl).resolve(path);
  if (!short) return uri;
  return uri.replace(
    queryParameters: {...uri.queryParameters, 'short': 'true'},
  );
}

/// Profile info pages open the site inside the app, with the short layout.
String profileWebLocation(String title, String path) {
  return Uri(
    path: '/webview',
    queryParameters: {'title': title, 'path': path, 'short': 'true'},
  ).toString();
}

bool opensInWebView(Uri base, Uri target) {
  return target.scheme == 'https' && target.host == base.host;
}

/// The link comes from the server: only https leaves the app, anything else
/// throws.
Future<void> openPaymentLink(BuildContext context, String link) async {
  final target = Uri.tryParse(link);
  final relative = target == null || !target.hasScheme;
  if (!relative && !opensInWebView(Uri.parse(AppConfig.apiBaseUrl), target)) {
    if (target.scheme != 'https') {
      throw const ApiException(AppText.requestFailed);
    }
    await launchUrl(target, mode: LaunchMode.externalApplication);
    return;
  }
  if (!context.mounted) return;
  final path = relative
      ? link
      : '${target.path}${target.hasQuery ? '?${target.query}' : ''}';
  await context.push(
    Uri(
      path: '/webview',
      queryParameters: {'title': AppText.pay, 'path': path},
    ).toString(),
  );
}
