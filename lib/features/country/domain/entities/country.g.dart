// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'country.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Country _$CountryFromJson(Map<String, dynamic> json) => _Country(
  id: json['id'] as String,
  name: json['name'] as String,
  region: json['region'] as String,
  riskScore: (json['riskScore'] as num).toDouble(),
  riskLevel: json['riskLevel'] as String,
  population: json['population'] as String,
  gdp: json['gdp'] as String,
  governmentType: json['governmentType'] as String,
  primaryRisks: (json['primaryRisks'] as List<dynamic>)
      .map((e) => e as String)
      .toList(),
);

Map<String, dynamic> _$CountryToJson(_Country instance) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'region': instance.region,
  'riskScore': instance.riskScore,
  'riskLevel': instance.riskLevel,
  'population': instance.population,
  'gdp': instance.gdp,
  'governmentType': instance.governmentType,
  'primaryRisks': instance.primaryRisks,
};
