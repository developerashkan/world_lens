import '../entities/country.dart';

abstract class CountryRepository {
  Future<Country> getCountryById(String id);
}
