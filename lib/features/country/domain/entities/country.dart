import 'package:freezed_annotation/freezed_annotation.dart';

part 'country.freezed.dart';
part 'country.g.dart';

@freezed
abstract class Country with _$Country {
  const factory Country({
    required String id,
    required String name,
    required String region,
    required double riskScore,
    required String riskLevel,
    required String population,
    required String gdp,
    required String governmentType,
    required List<String> primaryRisks,
  }) = _Country;

  factory Country.fromJson(Map<String, dynamic> json) => _$CountryFromJson(json);
}
