// ignore_for_file: file_names

// Package imports:
import 'package:equatable/equatable.dart';

// ─── GenericInfoModel ────────────────────────────────────────────────────────

class GenericInfoModel extends Equatable {
  final int id;
  final String name;
  final int companyId;
  final int siteId;
  final String infoType;
  final String createdAt;
  final String updatedAt;
  final String time;
  final String url;
  final List<GenericSubInfo> genericSubInfos;

  const GenericInfoModel({
    required this.id,
    required this.name,
    required this.companyId,
    required this.siteId,
    required this.infoType,
    required this.createdAt,
    required this.updatedAt,
    required this.time,
    required this.url,
    required this.genericSubInfos,
  });

  factory GenericInfoModel.fromJson(Map<String, dynamic>? json) {
    if (json == null) {
      return const GenericInfoModel(
        id: 0,
        name: '',
        companyId: 0,
        siteId: 0,
        infoType: '',
        createdAt: '',
        updatedAt: '',
        time: '',
        url: '',
        genericSubInfos: [],
      );
    }
    return GenericInfoModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: json['name']?.toString() ?? '',
      companyId: (json['company_id'] as num?)?.toInt() ?? 0,
      siteId: (json['site_id'] as num?)?.toInt() ?? 0,
      infoType: json['info_type']?.toString() ?? '',
      createdAt: json['created_at']?.toString() ?? '',
      updatedAt: json['updated_at']?.toString() ?? '',
      time: json['time']?.toString() ?? '',
      url: json['url']?.toString() ?? '',
      genericSubInfos: (json['generic_sub_infos'] as List? ?? [])
          .map((e) => GenericSubInfo.fromJson(e as Map<String, dynamic>?))
          .toList(),
    );
  }

  static List<GenericInfoModel> fromJsonList(dynamic jsonList) {
    if (jsonList is! List) return const [];
    return jsonList
        .map((e) => GenericInfoModel.fromJson(e as Map<String, dynamic>?))
        .toList();
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'company_id': companyId,
      'site_id': siteId,
      'info_type': infoType,
      'created_at': createdAt,
      'updated_at': updatedAt,
      'time': time,
      'url': url,
      'generic_sub_infos': genericSubInfos.map((e) => e.toJson()).toList(),
    };
  }

  GenericInfoModel copyWith({
    int? id,
    String? name,
    int? companyId,
    int? siteId,
    String? infoType,
    String? createdAt,
    String? updatedAt,
    String? time,
    String? url,
    List<GenericSubInfo>? genericSubInfos,
  }) {
    return GenericInfoModel(
      id: id ?? this.id,
      name: name ?? this.name,
      companyId: companyId ?? this.companyId,
      siteId: siteId ?? this.siteId,
      infoType: infoType ?? this.infoType,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      time: time ?? this.time,
      url: url ?? this.url,
      genericSubInfos: genericSubInfos ?? this.genericSubInfos,
    );
  }

  @override
  List<Object?> get props => [
        id,
        name,
        companyId,
        siteId,
        infoType,
        createdAt,
        updatedAt,
        time,
        url,
        genericSubInfos,
      ];
}

// ─── GenericSubInfo ──────────────────────────────────────────────────────────

class GenericSubInfo extends Equatable {
  final int id;
  final String name;
  final int genericInfoId;
  final int companyId;
  final int siteId;
  final String infoType;
  final String createdAt;
  final String updatedAt;
  final String time;
  final String url;

  const GenericSubInfo({
    required this.id,
    required this.name,
    required this.genericInfoId,
    required this.companyId,
    required this.siteId,
    required this.infoType,
    required this.createdAt,
    required this.updatedAt,
    required this.time,
    required this.url,
  });

  factory GenericSubInfo.fromJson(Map<String, dynamic>? json) {
    if (json == null) {
      return const GenericSubInfo(
        id: 0,
        name: '',
        genericInfoId: 0,
        companyId: 0,
        siteId: 0,
        infoType: '',
        createdAt: '',
        updatedAt: '',
        time: '',
        url: '',
      );
    }
    return GenericSubInfo(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: json['name']?.toString() ?? '',
      genericInfoId: (json['generic_info_id'] as num?)?.toInt() ?? 0,
      companyId: (json['company_id'] as num?)?.toInt() ?? 0,
      siteId: (json['site_id'] as num?)?.toInt() ?? 0,
      infoType: json['info_type']?.toString() ?? '',
      createdAt: json['created_at']?.toString() ?? '',
      updatedAt: json['updated_at']?.toString() ?? '',
      time: json['time']?.toString() ?? '',
      url: json['url']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'generic_info_id': genericInfoId,
      'company_id': companyId,
      'site_id': siteId,
      'info_type': infoType,
      'created_at': createdAt,
      'updated_at': updatedAt,
      'time': time,
      'url': url,
    };
  }

  GenericSubInfo copyWith({
    int? id,
    String? name,
    int? genericInfoId,
    int? companyId,
    int? siteId,
    String? infoType,
    String? createdAt,
    String? updatedAt,
    String? time,
    String? url,
  }) {
    return GenericSubInfo(
      id: id ?? this.id,
      name: name ?? this.name,
      genericInfoId: genericInfoId ?? this.genericInfoId,
      companyId: companyId ?? this.companyId,
      siteId: siteId ?? this.siteId,
      infoType: infoType ?? this.infoType,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      time: time ?? this.time,
      url: url ?? this.url,
    );
  }

  @override
  List<Object?> get props => [
        id,
        name,
        genericInfoId,
        companyId,
        siteId,
        infoType,
        createdAt,
        updatedAt,
        time,
        url,
      ];
}

typedef HotoGenericInfoModel = GenericInfoModel;
typedef HotoGenericSubInfo = GenericSubInfo;
