part of 'checkout_screen.dart';

class _DeliveryBlock extends StatelessWidget {
  const _DeliveryBlock({
    required this.state,
    required this.delivery,
    required this.onCity,
    required this.onDelivery,
    required this.onPoint,
    required this.onTip,
    required this.pointKey,
    required this.courierKey,
    this.region = '',
    this.loadAddresses,
    this.loadIntervals,
    this.suggest,
  });

  final CheckoutState state;
  final String region;
  final CheckoutDelivery? delivery;
  final VoidCallback onCity;
  final ValueChanged<String> onDelivery;
  final ValueChanged<String> onPoint;
  final void Function(BuildContext anchor, String key, String size) onTip;
  final GlobalKey Function(String code) pointKey;
  final GlobalKey<CourierFormState> courierKey;
  final Future<List<CourierAddress>> Function()? loadAddresses;
  final Future<CourierIntervals> Function(Map<String, Object?> body)?
  loadIntervals;
  final Future<List<AddressHit>> Function(String query)? suggest;

  @override
  Widget build(BuildContext context) {
    final data = state.data;
    final shipments = delivery == null
        ? const <CheckoutShipment>[]
        : activeShipments(delivery!);
    final split = delivery != null && splitDelivery(delivery!);
    final courier = isCourier(delivery?.code);
    final noDelivery = data.deliveries.isEmpty;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (!noDelivery) ...[
          _Cards(
            children: [
              for (final item in data.deliveries)
                _RadioCard(
                  key: Key('delivery-${item.code}'),
                  title: item.name,
                  caption: deliveryCaption(item),
                  selected: delivery?.code == item.code,
                  onTap: () => onDelivery(item.code),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.s12),
        ],
        _Line(
          icon: 'assets/icons/profile_pin.svg',
          text: data.cityName,
          onTap: onCity,
        ),
        if (noDelivery) ...[
          const SizedBox(height: AppSpacing.s12),
          const AppNotice(
            child: Text(AppText.noDelivery, style: AppTextStyles.textS),
          ),
        ],
        if (delivery?.payAttention != null &&
            delivery!.payAttention != AppText.recipientNote &&
            !split) ...[
          const SizedBox(height: AppSpacing.s12),
          AppNotice(
            child: Text(delivery!.payAttention!, style: AppTextStyles.textS),
          ),
        ],
        if (split && !courier) ...[
          const SizedBox(height: AppSpacing.s12),
          AppNotice(
            child: Text.rich(
              TextSpan(
                style: AppTextStyles.textS,
                children: [
                  TextSpan(
                    text: parcelsLead(shipments.length),
                    style: _mediumS,
                  ),
                  const TextSpan(text: AppText.parcelsRest),
                ],
              ),
            ),
          ),
        ],
        const SizedBox(height: AppSpacing.s12),
        if (courier)
          CourierForm(
            key: courierKey,
            delivery: delivery!,
            items: data.items,
            unavailable: data.unavailable,
            cityName: data.cityName,
            region: region,
            onTip: onTip,
            keyFor: pointKey,
            loadAddresses: loadAddresses,
            loadIntervals: loadIntervals,
            suggest: suggest,
          )
        else if (shipments.isEmpty)
          _Goods(
            title: AppText.yourItems,
            items: data.items,
            shipment: 'order',
            onTip: onTip,
          )
        else
          for (var i = 0; i < shipments.length; i++) ...[
            if (i > 0) const SizedBox(height: AppSpacing.s24),
            _Goods(
              title: shipmentTitle(delivery!, shipments[i], i),
              items: itemsFor(shipments[i], data.items),
              shipment: shipments[i].code,
              onTip: onTip,
              dimIds: _dimIds(
                delivery!,
                selectedPoint(
                  state.saved,
                  state.draft,
                  shipments[i].code,
                  delivery!.code,
                  shareStore: isStoreDelivery(delivery!.code) && !split,
                ),
              ),
            ),
            if (asksForPoint(delivery!.code)) ...[
              const SizedBox(height: AppSpacing.s12),
              _PointSlot(
                key: pointKey(shipments[i].code),
                store: isStoreDelivery(delivery!.code),
                loading: state.refreshing,
                point: selectedPoint(
                  state.saved,
                  state.draft,
                  shipments[i].code,
                  delivery!.code,
                  shareStore: isStoreDelivery(delivery!.code) && !split,
                ),
                showError:
                    state.showPickupError &&
                    selectedPoint(
                          state.saved,
                          state.draft,
                          shipments[i].code,
                          delivery!.code,
                          shareStore: isStoreDelivery(delivery!.code) && !split,
                        ) ==
                        null,
                onTap: () => onPoint(shipments[i].code),
              ),
            ],
          ],
        if (asksForPoint(delivery?.code) && shipments.isEmpty) ...[
          const SizedBox(height: AppSpacing.s12),
          _PointSlot(
            key: pointKey(delivery!.code),
            store: isStoreDelivery(delivery!.code),
            loading: state.refreshing,
            point: null,
            showError: state.showPickupError && state.draft.points.isEmpty,
            onTap: () => onPoint(delivery!.code),
          ),
        ],
        if (!courier && !split && data.unavailable.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.s24),
          _Goods(
            title: AppText.unavailableItems,
            note: AppText.unavailableNote,
            items: data.unavailable,
            shipment: 'unavailable',
            faded: true,
            onTip: onTip,
          ),
        ],
      ],
    );
  }
}

class _Goods extends StatelessWidget {
  const _Goods({
    required this.title,
    required this.items,
    required this.shipment,
    required this.onTip,
    this.note,
    this.faded = false,
    this.dimIds,
  });

  final String title;
  final String? note;
  final List<CheckoutItem> items;
  final String shipment;
  final bool faded;

  /// Ids the chosen store can hand over. Anything else is drawn at 10%.
  final Set<String>? dimIds;
  final void Function(BuildContext anchor, String key, String size) onTip;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title.toUpperCase(), style: AppTextStyles.textMSemibold),
        if (note != null) ...[
          const SizedBox(height: AppSpacing.s2),
          Text(
            note!,
            style: AppTextStyles.textS.copyWith(color: AppColors.textSecondary),
          ),
        ],
        const SizedBox(height: AppSpacing.s12),
        Wrap(
          spacing: AppSpacing.s2,
          runSpacing: AppSpacing.s2,
          children: [
            for (final item in items)
              ItemThumb(
                key: Key('item-$shipment-${item.productId}'),
                url: item.picture,
                quantity: item.quantity,
                opacity:
                    dimIds != null && !dimIds!.contains('${item.productId}')
                    ? 0.1
                    : 1,
                wash: faded,
                onTap: item.size.isEmpty
                    ? null
                    : (anchor) => onTip(
                        anchor,
                        '$shipment-${item.productId}',
                        item.size,
                      ),
              ),
          ],
        ),
      ],
    );
  }
}

class _Tip extends StatelessWidget {
  const _Tip(this.size);

  final String size;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ColoredBox(
          color: AppColors.controlPrimary,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.s8),
            child: Text(
              size,
              style: AppTextStyles.textS.copyWith(
                color: AppColors.textInversion,
              ),
            ),
          ),
        ),
        const Padding(
          padding: EdgeInsets.only(left: AppSpacing.s16),
          child: CustomPaint(size: Size(8, 4), painter: _Tail()),
        ),
      ],
    );
  }
}

class _Tail extends CustomPainter {
  const _Tail();

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width / 2, size.height)
      ..close();
    canvas.drawPath(path, Paint()..color = AppColors.controlPrimary);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _PointSlot extends StatelessWidget {
  const _PointSlot({
    super.key,
    required this.point,
    required this.showError,
    required this.onTap,
    required this.store,
    this.loading = false,
  });

  final SavedPoint? point;
  final bool showError;
  final VoidCallback onTap;
  final bool store;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    final chosen = point;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (chosen != null) ...[
          Text(chosen.title.toUpperCase(), style: _mediumS),
          if (chosen.metro != null) ...[
            const SizedBox(height: AppSpacing.s4),
            Row(
              children: [
                Container(
                  width: AppSpacing.s8,
                  height: AppSpacing.s8,
                  decoration: BoxDecoration(
                    color: _metroPaint(chosen.metroColor),
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: AppSpacing.s4),
                Expanded(
                  child: Text(chosen.metro!, style: AppTextStyles.textM),
                ),
              ],
            ),
          ],
          if (chosen.address.isNotEmpty)
            Text(chosen.address, style: AppTextStyles.textM),
          if (chosen.hours != null)
            Text(
              chosen.hours!,
              style: AppTextStyles.textM.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          if (chosen.deliveryLine != null)
            Text(chosen.deliveryLine!, style: _pointDetail),
          if (chosen.note != null)
            Text(chosen.note!, style: AppTextStyles.textM),
          if (chosen.rules != null)
            Text(
              '${AppText.deliveryTerms}${chosen.rules}',
              style: _pointDetail,
            ),
          if (chosen.payments != null)
            Text(
              '${AppText.payMethods}${chosen.payments}',
              style: _pointDetail,
            ),
          if (chosen.attention != null) ...[
            const SizedBox(height: AppSpacing.s8),
            AppNotice(
              child: Text(chosen.attention!, style: AppTextStyles.textS),
            ),
          ] else if (!store) ...[
            const SizedBox(height: AppSpacing.s8),
            AppNotice(
              child: Text.rich(
                TextSpan(
                  style: AppTextStyles.textS,
                  children: [
                    const TextSpan(text: AppText.passportLead),
                    TextSpan(text: AppText.passportWord, style: _mediumS),
                  ],
                ),
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.s8),
        ],
        AppButton(
          label: pointButtonLabel(
            store ? 'omni' : 'pickup',
            chosen: chosen != null,
          ),
          view: chosen == null
              ? AppButtonView.primary
              : AppButtonView.secondary,
          small: true,
          expand: true,
          loading: loading,
          onPressed: onTap,
        ),
        if (showError) ...[
          const SizedBox(height: AppSpacing.s8),
          Text(
            store ? AppText.storeRequired : AppText.pickupRequired,
            style: AppTextStyles.textM.copyWith(color: AppColors.error),
          ),
        ],
      ],
    );
  }
}

class _Recipient extends StatelessWidget {
  const _Recipient({
    required this.name,
    required this.phone,
    required this.email,
    required this.mailing,
    required this.checked,
    required this.onMailing,
  });

  final TextEditingController name;
  final TextEditingController phone;
  final TextEditingController email;
  final bool mailing;
  final bool checked;
  final ValueChanged<bool> onMailing;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppText.recipient.toUpperCase(),
          style: AppTextStyles.textMSemibold,
        ),
        const SizedBox(height: AppSpacing.s2),
        Text(
          AppText.recipientNote,
          style: AppTextStyles.textS.copyWith(color: AppColors.textSecondary),
        ),
        const SizedBox(height: AppSpacing.s12),
        _Field(icon: 'assets/icons/profile_user.svg', controller: name),
        const SizedBox(height: AppSpacing.s12),
        _Field(
          icon: 'assets/icons/profile_phone.svg',
          controller: phone,
          type: TextInputType.phone,
        ),
        const SizedBox(height: AppSpacing.s12),
        _Field(
          icon: 'assets/icons/profile_mail.svg',
          controller: email,
          type: TextInputType.emailAddress,
        ),
        if (mailing) ...[
          const SizedBox(height: AppSpacing.s12),
          _Mailing(checked: checked, onChanged: onMailing),
        ],
      ],
    );
  }
}

class _Mailing extends StatefulWidget {
  const _Mailing({required this.checked, required this.onChanged});

  final bool checked;
  final ValueChanged<bool> onChanged;

  @override
  State<_Mailing> createState() => _MailingState();
}

class _MailingState extends State<_Mailing> {
  late final _link = TapGestureRecognizer()
    ..onTap = () => _open(context, AppText.privacy, '/privacy-policy/');

  @override
  void dispose() {
    _link.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final style = AppTextStyles.textS.copyWith(color: AppColors.textSecondary);
    return GestureDetector(
      onTap: () => widget.onChanged(!widget.checked),
      behavior: HitTestBehavior.opaque,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(AppSpacing.s2),
            child: Container(
              width: AppSpacing.s12,
              height: AppSpacing.s12,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                border: Border.all(color: AppColors.controlSecondary),
              ),
              child: widget.checked
                  ? SvgPicture.asset(
                      'assets/icons/check.svg',
                      width: AppSpacing.s12,
                      height: AppSpacing.s12,
                    )
                  : null,
            ),
          ),
          const SizedBox(width: AppSpacing.s4),
          Expanded(
            child: Text.rich(
              TextSpan(
                style: style,
                children: [
                  const TextSpan(text: AppText.mailingLead),
                  TextSpan(
                    text: AppText.personalDataLink,
                    style: style.copyWith(decoration: TextDecoration.underline),
                    recognizer: _link,
                  ),
                  const TextSpan(text: AppText.mailingRest),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Payments extends StatelessWidget {
  const _Payments({
    required this.payments,
    required this.chosen,
    required this.cashBlocked,
    required this.saveCard,
    required this.onPayment,
    required this.onSaveCard,
  });

  final List<CheckoutPayment> payments;
  final CheckoutPayment? chosen;
  final bool cashBlocked;
  final bool saveCard;
  final ValueChanged<CheckoutPayment> onPayment;
  final ValueChanged<bool> onSaveCard;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppText.paymentMethods.toUpperCase(),
          style: AppTextStyles.textMSemibold,
        ),
        const SizedBox(height: AppSpacing.s12),
        _Cards(
          children: [
            for (final payment in payments)
              _RadioCard(
                key: Key('payment-${payment.key}'),
                title: payment.name,
                caption: paymentCaption(payment, cashBlocked: cashBlocked),
                badge: payment.shortLabel,
                selected: chosen?.key == payment.key,
                enabled: paymentEnabled(payment, cashBlocked: cashBlocked),
                onTap: () {
                  if (!paymentEnabled(payment, cashBlocked: cashBlocked)) {
                    return;
                  }
                  onPayment(payment);
                },
              ),
          ],
        ),
        if (showsSaveCard(chosen)) ...[
          const SizedBox(height: AppSpacing.s12),
          Row(
            children: [
              Expanded(
                child: Text(AppText.saveCard, style: AppTextStyles.textS),
              ),
              AppSwitch(
                key: const Key('save-card'),
                on: saveCard,
                onTap: () => onSaveCard(!saveCard),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

class _Summary extends StatelessWidget {
  const _Summary({
    required this.data,
    required this.draft,
    required this.refreshing,
    required this.promo,
    required this.promoOpen,
    required this.onPromoOpen,
    required this.onPromo,
    required this.onPay,
  });

  final CheckoutData data;
  final CheckoutDraft draft;
  final bool refreshing;
  final TextEditingController promo;
  final bool promoOpen;
  final VoidCallback onPromoOpen;
  final VoidCallback onPromo;
  final VoidCallback onPay;

  @override
  Widget build(BuildContext context) {
    final count = data.totalProducts > 0
        ? data.totalProducts
        : data.items.fold<int>(0, (sum, item) => sum + item.quantity);
    final bonus = bonusLine(data.loyaltyToAdd);
    return ColoredBox(
      color: AppColors.backgroundSecondary,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.s20,
          AppSpacing.s24,
          AppSpacing.s20,
          AppSpacing.s24,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              AppText.yourOrder.toUpperCase(),
              style: AppTextStyles.textMSemibold,
            ),
            const SizedBox(height: AppSpacing.s16),
            _Money(
              '${AppText.goods}: $count ${AppText.pieces}',
              formatRubles(data.totalBasePrice),
            ),
            if (data.totalDiscount > 0) ...[
              const SizedBox(height: AppSpacing.s4),
              _Money(AppText.discount, '– ${formatRubles(data.totalDiscount)}'),
            ],
            const SizedBox(height: AppSpacing.s4),
            _Money(AppText.deliveryCost, formatRubles(data.deliveryPrice)),
            const SizedBox(height: AppSpacing.s8),
            const Divider(
              height: 1,
              thickness: 1,
              color: AppColors.controlBorder,
            ),
            if (promoOpen)
              TextField(
                controller: promo,
                style: AppTextStyles.textS,
                cursorColor: AppColors.textPrimary,
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => onPromo(),
                decoration: InputDecoration(
                  hintText: AppText.enterPromo,
                  hintStyle: AppTextStyles.textS.copyWith(
                    color: AppColors.textPrimaryDisabled,
                  ),
                  isDense: true,
                  contentPadding: const EdgeInsets.symmetric(
                    vertical: AppSpacing.s8,
                  ),
                  border: InputBorder.none,
                ),
              )
            else
              TextButton(
                onPressed: onPromoOpen,
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.textPrimary,
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.s8),
                  minimumSize: const Size(0, 40),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: Text(
                  AppText.enterPromo.toUpperCase(),
                  style: AppTextStyles.buttonM,
                ),
              ),
            if (data.promoError != null)
              Text(
                data.promoError!,
                style: AppTextStyles.textS.copyWith(color: AppColors.error),
              ),
            const Divider(
              height: 1,
              thickness: 1,
              color: AppColors.controlBorder,
            ),
            const SizedBox(height: AppSpacing.s8),
            _Money(
              AppText.total.toUpperCase(),
              formatRubles(data.totalPrice),
              strong: true,
            ),
            const SizedBox(height: AppSpacing.s16),
            AppButton(
              key: const Key('pay'),
              label: payLabel(data, draft),
              small: true,
              expand: true,
              loading: refreshing,
              onPressed: onPay,
            ),
            if (bonus.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.s16),
              Text(
                bonus,
                style: AppTextStyles.textS,
                textAlign: TextAlign.center,
              ),
            ],
            const SizedBox(height: AppSpacing.s16),
            const _Consent(),
          ],
        ),
      ),
    );
  }
}

class _Money extends StatelessWidget {
  const _Money(this.label, this.value, {this.strong = false});

  final String label;
  final String value;
  final bool strong;

  @override
  Widget build(BuildContext context) {
    final style = strong ? AppTextStyles.textMSemibold : AppTextStyles.textM;
    return Row(
      children: [
        Expanded(child: Text(label, style: style)),
        Text(value, style: style),
      ],
    );
  }
}

class _Consent extends StatefulWidget {
  const _Consent();

  @override
  State<_Consent> createState() => _ConsentState();
}

class _ConsentState extends State<_Consent> {
  late final _offer = TapGestureRecognizer()
    ..onTap = () => _open(context, AppText.offer, '/offer/');
  late final _privacy = TapGestureRecognizer()
    ..onTap = () => _open(context, AppText.privacy, '/privacy-policy/');

  @override
  void dispose() {
    _offer.dispose();
    _privacy.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final style = AppTextStyles.textS.copyWith(color: AppColors.textSecondary);
    final link = style.copyWith(decoration: TextDecoration.underline);
    return Text.rich(
      TextSpan(
        style: style,
        children: [
          const TextSpan(text: AppText.consentLead),
          TextSpan(text: AppText.offerTerms, style: link, recognizer: _offer),
          const TextSpan(text: AppText.consentMid),
          TextSpan(
            text: AppText.privacyTerms,
            style: link,
            recognizer: _privacy,
          ),
        ],
      ),
      textAlign: TextAlign.center,
    );
  }
}

class _Cards extends StatelessWidget {
  const _Cards({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var i = 0; i < children.length; i++) ...[
              if (i > 0) const SizedBox(width: AppSpacing.s4),
              SizedBox(width: AppSpacing.checkoutCard, child: children[i]),
            ],
          ],
        ),
      ),
    );
  }
}

class _RadioCard extends StatelessWidget {
  const _RadioCard({
    super.key,
    required this.title,
    required this.caption,
    required this.onTap,
    this.badge,
    this.selected = false,
    this.enabled = true,
  });

  final String title;
  final String caption;
  final String? badge;
  final bool selected;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final titleColor = enabled
        ? AppColors.textPrimary
        : AppColors.textSecondary;
    final captionColor = selected && enabled
        ? AppColors.textPrimary
        : AppColors.textSecondary;
    return GestureDetector(
      onTap: onTap,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: enabled
              ? AppColors.backgroundBase
              : AppColors.backgroundDisabled,
          border: Border.all(
            color: selected && enabled
                ? AppColors.controlPrimary
                : AppColors.controlBorder,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.s12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: AppSpacing.s4,
                runSpacing: AppSpacing.s4,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    title.toUpperCase(),
                    style: AppTextStyles.textS.copyWith(
                      color: titleColor,
                      fontVariations: const [FontVariation.weight(500)],
                    ),
                  ),
                  if (badge != null)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.s4,
                        vertical: AppSpacing.s2,
                      ),
                      decoration: BoxDecoration(
                        color: selected && enabled
                            ? AppColors.controlPrimary
                            : AppColors.controlPrimaryDisabled,
                        borderRadius: BorderRadius.circular(AppRadius.tabBar),
                      ),
                      child: Text(
                        badge!.toUpperCase(),
                        style: AppTextStyles.caption.copyWith(
                          color: AppColors.textInversion,
                          fontVariations: const [FontVariation.weight(500)],
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.s4),
              Text(
                caption,
                style: AppTextStyles.textS.copyWith(color: captionColor),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Line extends StatelessWidget {
  const _Line({required this.icon, required this.text, required this.onTap});

  final String icon;
  final String text;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: DecoratedBox(
        decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: AppColors.controlSecondary)),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.s8,
            vertical: AppSpacing.s12,
          ),
          child: Row(
            children: [
              SvgPicture.asset(
                icon,
                width: AppSpacing.s16,
                height: AppSpacing.s16,
              ),
              const SizedBox(width: AppSpacing.s8),
              Expanded(child: Text(text, style: AppTextStyles.textS)),
            ],
          ),
        ),
      ),
    );
  }
}

class _Field extends StatelessWidget {
  const _Field({required this.icon, required this.controller, this.type});

  final String icon;
  final TextEditingController controller;
  final TextInputType? type;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.controlSecondary)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s8),
        child: Row(
          children: [
            SvgPicture.asset(
              icon,
              width: AppSpacing.s16,
              height: AppSpacing.s16,
            ),
            const SizedBox(width: AppSpacing.s8),
            Expanded(
              child: TextField(
                controller: controller,
                keyboardType: type,
                style: AppTextStyles.textS,
                cursorColor: AppColors.textPrimary,
                decoration: const InputDecoration(
                  isDense: true,
                  contentPadding: EdgeInsets.symmetric(
                    vertical: AppSpacing.s12,
                  ),
                  border: InputBorder.none,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

Set<String>? _dimIds(CheckoutDelivery delivery, SavedPoint? point) {
  if (delivery.code != 'omni') return null;
  final ids = point?.availableIds ?? const <String>[];
  if (ids.isEmpty) return null;
  return ids.toSet();
}

Color _metroPaint(String? raw) {
  if (raw == null) return AppColors.textSecondary;
  var hex = raw.replaceFirst('#', '');
  if (hex.length == 6) hex = 'FF$hex';
  final value = int.tryParse(hex, radix: 16);
  if (value == null) return AppColors.textSecondary;
  return Color(value);
}

void _open(BuildContext context, String title, String path) {
  context.push(
    Uri(
      path: '/webview',
      queryParameters: {'title': title, 'path': path},
    ).toString(),
  );
}

final _mediumS = AppTextStyles.textS.copyWith(
  fontVariations: const [FontVariation.weight(500)],
);

final _pointDetail = AppTextStyles.textM.copyWith(
  color: AppColors.textSecondary,
);
