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
  static const sizeUnavailable = 'Размера нет';
  static const product = 'Товар';
  static const reviews = 'Отзывы';
  static const addToCart = 'Добавить в корзину';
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
  static const payment = 'Оплата';
  static const orders = 'Заказы';
  static const order = 'Заказ';
  static const orderReturn = 'Возврат';
  static const auth = 'Вход';
  static const personalData = 'Личные данные';
  static const loyalty = 'Лояльность';
  static const myCard = 'Моя карта';
  static const mailing = 'Рассылки';
  static const notifications = 'Уведомления';
  static const push = 'Пуш-уведомления';
  static const settings = 'Настройки';
  static const giftCard = 'Сертификат';
  static const fitting = 'Примерка';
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

Uri pageUrl(String apiBaseUrl, String path) =>
    Uri.parse(apiBaseUrl).resolve(path);

bool opensInWebView(Uri base, Uri target) {
  final scheme = target.scheme;
  return (scheme == 'https' || scheme == 'http') && target.host == base.host;
}
