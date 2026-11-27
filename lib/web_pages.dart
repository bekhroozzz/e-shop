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
}

class WebPage {
  const WebPage(this.group, this.title, this.path);

  final String group;
  final String title;
  final String path;
}

/// Profile links. Full address is [pageUrl], never a hardcoded host.
const webPages = <WebPage>[
  WebPage(AppText.info, 'Уход за изделием', '/tkani-i-uhod/'),
  WebPage(AppText.info, 'Оплата и доставка', '/delivery-payment/'),
  WebPage(AppText.info, 'Обмен и возврат', '/return/'),
  WebPage(AppText.info, 'Оферта', '/offer/'),
  WebPage(AppText.info, 'Политика конфиденциальности', '/privacy-policy/'),
  WebPage(AppText.info, 'Программа лояльности', '/bonus-terms/'),
  WebPage(
    AppText.info,
    'Правила применения сертификатов',
    '/gift-cards-policy/',
  ),
  WebPage(AppText.about, 'О бренде', '/about-company/'),
  WebPage(AppText.about, 'Сотрудничество', '/i-style/'),
  WebPage(AppText.about, 'Магазины', '/shops/'),
  WebPage(AppText.about, 'Контакты', '/contacts/'),
];

Uri pageUrl(String apiBaseUrl, String path) =>
    Uri.parse(apiBaseUrl).resolve(path);

bool opensInWebView(Uri base, Uri target) {
  final scheme = target.scheme;
  return (scheme == 'https' || scheme == 'http') && target.host == base.host;
}
