import '../../../../core/api/api_client.dart';
import '../../domain/entities/country.dart';
import '../../domain/repositories/country_repository.dart';

class CountryRepositoryImpl implements CountryRepository {
  final ApiClient apiClient;

  CountryRepositoryImpl({required this.apiClient});

  @override
  Future<Country> getCountryById(String id) async {
    try {
      final response = await apiClient.dio.get('/api/resilience/v1/get-resilience-ranking');
      
      if (response.statusCode == 200) {
        final List<dynamic> countries = response.data['rankings'] ?? [];
        final countryData = countries.firstWhere(
          (c) => c['country_name'] == id || c['iso_code'] == id,
          orElse: () => null,
        );

        if (countryData != null) {
          return Country(
            id: countryData['iso_code'] ?? id,
            name: countryData['country_name'] ?? id,
            region: countryData['region'] ?? 'Unknown',
            riskScore: (countryData['risk_score'] as num?)?.toDouble() ?? 5.0,
            riskLevel: countryData['risk_level'] ?? 'Moderate',
            population: countryData['population']?.toString() ?? 'Unknown',
            gdp: countryData['gdp']?.toString() ?? 'Unknown',
            governmentType: countryData['government'] ?? 'Unknown',
            primaryRisks: List<String>.from(countryData['risks'] ?? []),
          );
        }
      }
      
      // Fallback
      return _getFallbackCountry(id);
    } catch (e) {
      return _getFallbackCountry(id);
    }
  }

  Country _getFallbackCountry(String id) {
    return Country(
      id: id,
      name: id,
      region: 'Global',
      riskScore: 4.0,
      riskLevel: 'Moderate',
      population: 'Unknown',
      gdp: 'Unknown',
      governmentType: 'Unknown',
      primaryRisks: ['Regional Stability'],
    );
  }
}
