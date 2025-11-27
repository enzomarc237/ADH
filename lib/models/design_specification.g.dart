// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'design_specification.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

DesignSpecification _$DesignSpecificationFromJson(Map<String, dynamic> json) =>
    DesignSpecification(
      id: json['id'] as String,
      screenshotId: json['screenshotId'] as String,
      layoutStructure: json['layoutStructure'] == null
          ? null
          : LayoutStructure.fromJson(
              json['layoutStructure'] as Map<String, dynamic>),
      uiComponents: (json['uiComponents'] as List<dynamic>?)
              ?.map((e) => UiComponent.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
      colorPalette: (json['colorPalette'] as List<dynamic>?)
              ?.map((e) => ColorInfo.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
      typography: (json['typography'] as List<dynamic>?)
              ?.map((e) => TypographyStyle.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
      generalDesignInfo: json['generalDesignInfo'] as Map<String, dynamic>?,
      analysisTimestamp: DateTime.parse(json['analysisTimestamp'] as String),
      analysisEngineVersion: json['analysisEngineVersion'] as String?,
    );

Map<String, dynamic> _$DesignSpecificationToJson(
        DesignSpecification instance) =>
    <String, dynamic>{
      'id': instance.id,
      'screenshotId': instance.screenshotId,
      'layoutStructure': instance.layoutStructure,
      'uiComponents': instance.uiComponents,
      'colorPalette': instance.colorPalette,
      'typography': instance.typography,
      'generalDesignInfo': instance.generalDesignInfo,
      'analysisTimestamp': instance.analysisTimestamp.toIso8601String(),
      'analysisEngineVersion': instance.analysisEngineVersion,
    };

LayoutStructure _$LayoutStructureFromJson(Map<String, dynamic> json) =>
    LayoutStructure(
      type: json['type'] as String,
      description: json['description'] as String?,
      properties: json['properties'] as Map<String, dynamic>?,
    );

Map<String, dynamic> _$LayoutStructureToJson(LayoutStructure instance) =>
    <String, dynamic>{
      'type': instance.type,
      'description': instance.description,
      'properties': instance.properties,
    };

UiComponent _$UiComponentFromJson(Map<String, dynamic> json) => UiComponent(
      type: json['type'] as String,
      label: json['label'] as String?,
      boundingBox: json['boundingBox'] == null
          ? null
          : BoundingBox.fromJson(json['boundingBox'] as Map<String, dynamic>),
      properties: json['properties'] as Map<String, dynamic>?,
    );

Map<String, dynamic> _$UiComponentToJson(UiComponent instance) =>
    <String, dynamic>{
      'type': instance.type,
      'label': instance.label,
      'boundingBox': instance.boundingBox,
      'properties': instance.properties,
    };

BoundingBox _$BoundingBoxFromJson(Map<String, dynamic> json) => BoundingBox(
      x: (json['x'] as num).toDouble(),
      y: (json['y'] as num).toDouble(),
      width: (json['width'] as num).toDouble(),
      height: (json['height'] as num).toDouble(),
    );

Map<String, dynamic> _$BoundingBoxToJson(BoundingBox instance) =>
    <String, dynamic>{
      'x': instance.x,
      'y': instance.y,
      'width': instance.width,
      'height': instance.height,
    };

ColorInfo _$ColorInfoFromJson(Map<String, dynamic> json) => ColorInfo(
      hex: json['hex'] as String,
      role: json['role'] as String?,
      usageContext: json['usageContext'] as String?,
      proportion: (json['proportion'] as num?)?.toDouble(),
    );

Map<String, dynamic> _$ColorInfoToJson(ColorInfo instance) => <String, dynamic>{
      'hex': instance.hex,
      'role': instance.role,
      'usageContext': instance.usageContext,
      'proportion': instance.proportion,
    };

TypographyStyle _$TypographyStyleFromJson(Map<String, dynamic> json) =>
    TypographyStyle(
      fontFamily: json['fontFamily'] as String?,
      fontSizePx: (json['fontSizePx'] as num?)?.toDouble(),
      fontWeight: json['fontWeight'],
      fontStyle: json['fontStyle'] as String?,
      lineHeightRatio: (json['lineHeightRatio'] as num?)?.toDouble(),
      colorHex: json['colorHex'] as String?,
      sampleText: json['sampleText'] as String?,
      context: json['context'] as String?,
    );

Map<String, dynamic> _$TypographyStyleToJson(TypographyStyle instance) =>
    <String, dynamic>{
      'fontFamily': instance.fontFamily,
      'fontSizePx': instance.fontSizePx,
      'fontWeight': instance.fontWeight,
      'fontStyle': instance.fontStyle,
      'lineHeightRatio': instance.lineHeightRatio,
      'colorHex': instance.colorHex,
      'sampleText': instance.sampleText,
      'context': instance.context,
    };
