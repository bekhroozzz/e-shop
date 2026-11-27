// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'page_blocks_item.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

BigMediaBlock _$BigMediaBlockFromJson(Map<String, dynamic> json) {
  $checkKeys(json, disallowNullValues: const ['type']);
  return BigMediaBlock(
    media: !json.containsKey('media')
        ? null
        : BigMediaBlock._read_media(json['media']),
    id: json['id'] as String?,
    link: json['link'] as String?,
    type: BigMediaBlock._read_type(json['type']),
    additionalProperties:
        BigMediaBlock._extras(json, 'additionalProperties') == null
        ? const {}
        : BigMediaBlock._readExtras(
            BigMediaBlock._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$BigMediaBlockToJson(BigMediaBlock instance) =>
    <String, dynamic>{
      if (instance.media case final $value?)
        'media': BigMediaBlock._write_media($value),
      'id': ?instance.id,
      'link': ?instance.link,
      'type': ?BigMediaBlock._write_type(instance.type),
    };

TwoPhotosBlock _$TwoPhotosBlockFromJson(Map<String, dynamic> json) {
  $checkKeys(json, disallowNullValues: const ['photos', 'orientation']);
  return TwoPhotosBlock(
    photos: (json['photos'] as List<dynamic>?)
        ?.map((e) => LinkedMediaPair.fromJson(e as Map<String, dynamic>))
        .toList(),
    orientation: TwoPhotosBlock._read_orientation(json['orientation']),
    id: json['id'] as String?,
    link: json['link'] as String?,
    additionalProperties:
        TwoPhotosBlock._extras(json, 'additionalProperties') == null
        ? const {}
        : TwoPhotosBlock._readExtras(
            TwoPhotosBlock._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$TwoPhotosBlockToJson(TwoPhotosBlock instance) =>
    <String, dynamic>{
      'photos': ?instance.photos?.map((e) => e.toJson()).toList(),
      'orientation': ?TwoPhotosBlock._write_orientation(instance.orientation),
      'id': ?instance.id,
      'link': ?instance.link,
    };

FourPhotosBlock _$FourPhotosBlockFromJson(Map<String, dynamic> json) {
  $checkKeys(json, disallowNullValues: const ['photos']);
  return FourPhotosBlock(
    photos: (json['photos'] as List<dynamic>?)
        ?.map((e) => MediaPair.fromJson(e as Map<String, dynamic>))
        .toList(),
    id: json['id'] as String?,
    link: json['link'] as String?,
    additionalProperties:
        FourPhotosBlock._extras(json, 'additionalProperties') == null
        ? const {}
        : FourPhotosBlock._readExtras(
            FourPhotosBlock._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$FourPhotosBlockToJson(FourPhotosBlock instance) =>
    <String, dynamic>{
      'photos': ?instance.photos?.map((e) => e.toJson()).toList(),
      'id': ?instance.id,
      'link': ?instance.link,
    };

MediaWithPaddingBlock _$MediaWithPaddingBlockFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(json, disallowNullValues: const ['padding']);
  return MediaWithPaddingBlock(
    media: !json.containsKey('media')
        ? null
        : MediaWithPaddingBlock._read_media(json['media']),
    padding: MediaWithPaddingBlock._read_padding(json['padding']),
    id: json['id'] as String?,
    link: json['link'] as String?,
    additionalProperties:
        MediaWithPaddingBlock._extras(json, 'additionalProperties') == null
        ? const {}
        : MediaWithPaddingBlock._readExtras(
            MediaWithPaddingBlock._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$MediaWithPaddingBlockToJson(
  MediaWithPaddingBlock instance,
) => <String, dynamic>{
  if (instance.media case final $value?)
    'media': MediaWithPaddingBlock._write_media($value),
  'padding': ?MediaWithPaddingBlock._write_padding(instance.padding),
  'id': ?instance.id,
  'link': ?instance.link,
};

TwoPhotosWithPaddingBlock _$TwoPhotosWithPaddingBlockFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    disallowNullValues: const ['photos', 'orientation', 'padding'],
  );
  return TwoPhotosWithPaddingBlock(
    photos: (json['photos'] as List<dynamic>?)
        ?.map((e) => LinkedMediaPair.fromJson(e as Map<String, dynamic>))
        .toList(),
    orientation: TwoPhotosWithPaddingBlock._read_orientation(
      json['orientation'],
    ),
    padding: TwoPhotosWithPaddingBlock._read_padding(json['padding']),
    id: json['id'] as String?,
    link: json['link'] as String?,
    additionalProperties:
        TwoPhotosWithPaddingBlock._extras(json, 'additionalProperties') == null
        ? const {}
        : TwoPhotosWithPaddingBlock._readExtras(
            TwoPhotosWithPaddingBlock._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$TwoPhotosWithPaddingBlockToJson(
  TwoPhotosWithPaddingBlock instance,
) => <String, dynamic>{
  'photos': ?instance.photos?.map((e) => e.toJson()).toList(),
  'orientation': ?TwoPhotosWithPaddingBlock._write_orientation(
    instance.orientation,
  ),
  'padding': ?TwoPhotosWithPaddingBlock._write_padding(instance.padding),
  'id': ?instance.id,
  'link': ?instance.link,
};

ProductCollectionBlock _$ProductCollectionBlockFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(json, disallowNullValues: const ['title', 'products']);
  return ProductCollectionBlock(
    buttonText: json['buttonText'] as String?,
    title: json['title'] as String?,
    products: ProductCollectionBlock._read_products(json['products']),
    id: json['id'] as String?,
    link: json['link'] as String?,
    additionalProperties:
        ProductCollectionBlock._extras(json, 'additionalProperties') == null
        ? const {}
        : ProductCollectionBlock._readExtras(
            ProductCollectionBlock._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$ProductCollectionBlockToJson(
  ProductCollectionBlock instance,
) => <String, dynamic>{
  'buttonText': ?instance.buttonText,
  'title': ?instance.title,
  'products': ?ProductCollectionBlock._write_products(instance.products),
  'id': ?instance.id,
  'link': ?instance.link,
};

LookCollectionBlock _$LookCollectionBlockFromJson(Map<String, dynamic> json) {
  $checkKeys(json, disallowNullValues: const ['products', 'animationType']);
  return LookCollectionBlock(
    buttonText: json['buttonText'] as String?,
    products: (json['products'] as List<dynamic>?)
        ?.map((e) => LookCollectionItem.fromJson(e as Map<String, dynamic>))
        .toList(),
    animationType: LookCollectionBlock._read_animationType(
      json['animationType'],
    ),
    id: json['id'] as String?,
    link: json['link'] as String?,
    additionalProperties:
        LookCollectionBlock._extras(json, 'additionalProperties') == null
        ? const {}
        : LookCollectionBlock._readExtras(
            LookCollectionBlock._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$LookCollectionBlockToJson(
  LookCollectionBlock instance,
) => <String, dynamic>{
  'buttonText': ?instance.buttonText,
  'products': ?instance.products?.map((e) => e.toJson()).toList(),
  'animationType': ?LookCollectionBlock._write_animationType(
    instance.animationType,
  ),
  'id': ?instance.id,
  'link': ?instance.link,
};

CategoriesBlock _$CategoriesBlockFromJson(Map<String, dynamic> json) {
  $checkKeys(json, disallowNullValues: const ['sections']);
  return CategoriesBlock(
    sections: CategoriesBlock._read_sections(json['sections']),
    id: json['id'] as String?,
    link: json['link'] as String?,
    additionalProperties:
        CategoriesBlock._extras(json, 'additionalProperties') == null
        ? const {}
        : CategoriesBlock._readExtras(
            CategoriesBlock._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$CategoriesBlockToJson(CategoriesBlock instance) =>
    <String, dynamic>{
      'sections': ?CategoriesBlock._write_sections(instance.sections),
      'id': ?instance.id,
      'link': ?instance.link,
    };

TwoPhotosBlockView _$TwoPhotosBlockViewFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['type', 'id', 'photos', 'orientation'],
    disallowNullValues: const ['type', 'id', 'photos', 'orientation'],
  );
  return TwoPhotosBlockView(
    type: json['type'] as String,
    id: json['id'] as String,
    photos: (json['photos'] as List<dynamic>)
        .map((e) => LinkedMediaPair.fromJson(e as Map<String, dynamic>))
        .toList(),
    orientation: TwoPhotosBlockView._read_orientation(json['orientation']),
    additionalProperties:
        TwoPhotosBlockView._extras(json, 'additionalProperties') == null
        ? const {}
        : TwoPhotosBlockView._readExtras(
            TwoPhotosBlockView._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$TwoPhotosBlockViewToJson(
  TwoPhotosBlockView instance,
) => <String, dynamic>{
  'type': instance.type,
  'id': instance.id,
  'photos': instance.photos.map((e) => e.toJson()).toList(),
  'orientation': ?TwoPhotosBlockView._write_orientation(instance.orientation),
};

MediaWithPaddingBlockView _$MediaWithPaddingBlockViewFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    requiredKeys: const ['type', 'id'],
    disallowNullValues: const ['type', 'id'],
  );
  return MediaWithPaddingBlockView(
    type: json['type'] as String,
    id: json['id'] as String,
    link: json['link'] as String?,
    media: !json.containsKey('media')
        ? null
        : MediaWithPaddingBlockView._read_media(json['media']),
    padding: !json.containsKey('padding')
        ? null
        : MediaWithPaddingBlockView._read_padding(json['padding']),
    additionalProperties:
        MediaWithPaddingBlockView._extras(json, 'additionalProperties') == null
        ? const {}
        : MediaWithPaddingBlockView._readExtras(
            MediaWithPaddingBlockView._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$MediaWithPaddingBlockViewToJson(
  MediaWithPaddingBlockView instance,
) => <String, dynamic>{
  'type': instance.type,
  'id': instance.id,
  'link': ?instance.link,
  if (instance.media case final $value?)
    'media': MediaWithPaddingBlockView._write_media($value),
  if (instance.padding case final $value?)
    'padding': MediaWithPaddingBlockView._write_padding($value),
};

TwoPhotosWithPaddingBlockView _$TwoPhotosWithPaddingBlockViewFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    requiredKeys: const ['type', 'id', 'photos', 'orientation'],
    disallowNullValues: const ['type', 'id', 'photos', 'orientation'],
  );
  return TwoPhotosWithPaddingBlockView(
    type: json['type'] as String,
    id: json['id'] as String,
    photos: (json['photos'] as List<dynamic>)
        .map((e) => LinkedMediaPair.fromJson(e as Map<String, dynamic>))
        .toList(),
    orientation: TwoPhotosWithPaddingBlockView._read_orientation(
      json['orientation'],
    ),
    padding: !json.containsKey('padding')
        ? null
        : TwoPhotosWithPaddingBlockView._read_padding(json['padding']),
    additionalProperties:
        TwoPhotosWithPaddingBlockView._extras(json, 'additionalProperties') ==
            null
        ? const {}
        : TwoPhotosWithPaddingBlockView._readExtras(
            TwoPhotosWithPaddingBlockView._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$TwoPhotosWithPaddingBlockViewToJson(
  TwoPhotosWithPaddingBlockView instance,
) => <String, dynamic>{
  'type': instance.type,
  'id': instance.id,
  'photos': instance.photos.map((e) => e.toJson()).toList(),
  'orientation': ?TwoPhotosWithPaddingBlockView._write_orientation(
    instance.orientation,
  ),
  if (instance.padding case final $value?)
    'padding': TwoPhotosWithPaddingBlockView._write_padding($value),
};

ProductCollectionBlockView _$ProductCollectionBlockViewFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    requiredKeys: const ['type', 'id', 'title', 'products'],
    disallowNullValues: const ['type', 'id', 'title', 'products'],
  );
  return ProductCollectionBlockView(
    type: json['type'] as String,
    id: json['id'] as String,
    link: json['link'] as String?,
    title: json['title'] as String,
    buttonText: json['buttonText'] as String?,
    products: (json['products'] as List<dynamic>)
        .map((e) => LinkedProducts.fromJson(e as Map<String, dynamic>))
        .toList(),
    additionalProperties:
        ProductCollectionBlockView._extras(json, 'additionalProperties') == null
        ? const {}
        : ProductCollectionBlockView._readExtras(
            ProductCollectionBlockView._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$ProductCollectionBlockViewToJson(
  ProductCollectionBlockView instance,
) => <String, dynamic>{
  'type': instance.type,
  'id': instance.id,
  'link': ?instance.link,
  'title': instance.title,
  'buttonText': ?instance.buttonText,
  'products': instance.products.map((e) => e.toJson()).toList(),
};

LookCollectionBlockView _$LookCollectionBlockViewFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    requiredKeys: const ['type', 'id'],
    disallowNullValues: const ['type', 'id', 'animationType', 'products'],
  );
  return LookCollectionBlockView(
    type: json['type'] as String,
    id: json['id'] as String,
    link: json['link'] as String?,
    buttonText: json['buttonText'] as String?,
    animationType: LookCollectionBlockView._read_animationType(
      json['animationType'],
    ),
    products: (json['products'] as List<dynamic>?)
        ?.map((e) => LookCollectionItemView.fromJson(e as Map<String, dynamic>))
        .toList(),
    additionalProperties:
        LookCollectionBlockView._extras(json, 'additionalProperties') == null
        ? const {}
        : LookCollectionBlockView._readExtras(
            LookCollectionBlockView._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$LookCollectionBlockViewToJson(
  LookCollectionBlockView instance,
) => <String, dynamic>{
  'type': instance.type,
  'id': instance.id,
  'link': ?instance.link,
  'buttonText': ?instance.buttonText,
  'animationType': ?LookCollectionBlockView._write_animationType(
    instance.animationType,
  ),
  'products': ?instance.products?.map((e) => e.toJson()).toList(),
};

CategoriesBlockView _$CategoriesBlockViewFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['type', 'id', 'sections'],
    disallowNullValues: const ['type', 'id', 'sections'],
  );
  return CategoriesBlockView(
    type: json['type'] as String,
    id: json['id'] as String,
    link: json['link'] as String?,
    sections: (json['sections'] as List<dynamic>)
        .map((e) => CollectionItem.fromJson(e as Map<String, dynamic>))
        .toList(),
    additionalProperties:
        CategoriesBlockView._extras(json, 'additionalProperties') == null
        ? const {}
        : CategoriesBlockView._readExtras(
            CategoriesBlockView._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$CategoriesBlockViewToJson(
  CategoriesBlockView instance,
) => <String, dynamic>{
  'type': instance.type,
  'id': instance.id,
  'link': ?instance.link,
  'sections': instance.sections.map((e) => e.toJson()).toList(),
};
