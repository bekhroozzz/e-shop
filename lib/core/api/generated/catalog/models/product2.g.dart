// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'product2.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Product2 _$Product2FromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const [
      'id',
      'name',
      'article',
      'images',
      'url',
      'labels',
      'color',
      'videoFirst',
      'sizes',
      'selected',
    ],
    disallowNullValues: const [
      'id',
      'name',
      'article',
      'images',
      'url',
      'labels',
      'color',
      'videoFirst',
      'sizes',
      'selected',
      'available',
      'saleSoon',
      'etchingsImages',
    ],
  );
  return Product2(
    id: Product2._read_id(json['id']),
    name: json['name'] as String,
    article: json['article'] as String,
    images: CatalogImageSet.fromJson(json['images'] as Map<String, dynamic>),
    video: json['video'] as String?,
    url: json['url'] as String,
    price: Product2._read_price(json['price']),
    oldPrice: Product2._read_oldPrice(json['oldPrice']),
    labels: (json['labels'] as List<dynamic>)
        .map((e) => Label.fromJson(e as Map<String, dynamic>))
        .toList(),
    color: ProductColor.fromJson(json['color'] as Map<String, dynamic>),
    videoFirst: json['videoFirst'] as bool,
    sizes: (json['sizes'] as List<dynamic>)
        .map((e) => ProductSize.fromJson(e as Map<String, dynamic>))
        .toList(),
    selected: json['selected'] as bool,
    available: json['available'] as bool?,
    saleSoon: json['saleSoon'] as bool?,
    dimensionGrid: json['dimensionGrid'] == null
        ? null
        : CatalogDimensionGrid.fromJson(
            json['dimensionGrid'] as Map<String, dynamic>,
          ),
    hierarchySections: Product2._read_hierarchySections(
      json['hierarchySections'],
    ),
    templateLayout: !json.containsKey('templateLayout')
        ? null
        : Product2._read_templateLayout(json['templateLayout']),
    rating: Product2._read_rating(json['rating']),
    active: json['active'] as bool?,
    etchingsImages: json['etchingsImages'] == null
        ? null
        : CatalogImageSet.fromJson(
            json['etchingsImages'] as Map<String, dynamic>,
          ),
    code: json['code'] as String?,
    additionalProperties: Product2._extras(json, 'additionalProperties') == null
        ? const {}
        : Product2._readExtras(Product2._extras(json, 'additionalProperties')),
  );
}

Map<String, dynamic> _$Product2ToJson(Product2 instance) => <String, dynamic>{
  'id': ?Product2._write_id(instance.id),
  'name': instance.name,
  'article': instance.article,
  'images': instance.images.toJson(),
  'video': ?instance.video,
  'url': instance.url,
  'price': ?Product2._write_price(instance.price),
  'oldPrice': ?Product2._write_oldPrice(instance.oldPrice),
  'labels': instance.labels.map((e) => e.toJson()).toList(),
  'color': instance.color.toJson(),
  'videoFirst': instance.videoFirst,
  'sizes': instance.sizes.map((e) => e.toJson()).toList(),
  'selected': instance.selected,
  'available': ?instance.available,
  'saleSoon': ?instance.saleSoon,
  'dimensionGrid': ?instance.dimensionGrid?.toJson(),
  'hierarchySections': ?Product2._write_hierarchySections(
    instance.hierarchySections,
  ),
  if (instance.templateLayout case final $value?)
    'templateLayout': Product2._write_templateLayout($value),
  'rating': ?Product2._write_rating(instance.rating),
  'active': ?instance.active,
  'etchingsImages': ?instance.etchingsImages?.toJson(),
  'code': ?instance.code,
};
