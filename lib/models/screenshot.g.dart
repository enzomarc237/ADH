// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'screenshot.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Screenshot _$ScreenshotFromJson(Map<String, dynamic> json) => Screenshot(
      id: json['id'] as String,
      title: json['title'] as String?,
      description: json['description'] as String?,
      imagePath: json['imagePath'] as String,
      creationDate: DateTime.parse(json['creationDate'] as String),
      sourceUrl: json['sourceUrl'] as String?,
      uploadTimestamp: DateTime.parse(json['uploadTimestamp'] as String),
      tags:
          (json['tags'] as List<dynamic>?)?.map((e) => e as String).toList() ??
              const [],
      categories: (json['categories'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const [],
      isFavorite: json['isFavorite'] as bool? ?? false,
    );

Map<String, dynamic> _$ScreenshotToJson(Screenshot instance) =>
    <String, dynamic>{
      'id': instance.id,
      'title': instance.title,
      'description': instance.description,
      'imagePath': instance.imagePath,
      'creationDate': instance.creationDate.toIso8601String(),
      'sourceUrl': instance.sourceUrl,
      'uploadTimestamp': instance.uploadTimestamp.toIso8601String(),
      'tags': instance.tags,
      'categories': instance.categories,
      'isFavorite': instance.isFavorite,
    };
