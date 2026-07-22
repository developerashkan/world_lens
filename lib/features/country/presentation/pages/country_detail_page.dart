import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/injection/injection_container.dart';
import '../../../../core/theme/colors.dart';
import '../bloc/country_bloc.dart';
import '../../domain/entities/country.dart';

import '../../../../core/widgets/glass_container.dart';

class CountryDetailPage extends StatelessWidget {
  final String countryId;

  const CountryDetailPage({super.key, required this.countryId});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => sl<CountryBloc>()..add(FetchCountryDetails(countryId)),
      child: const CountryDetailView(),
    );
  }
}

class CountryDetailView extends StatelessWidget {
  const CountryDetailView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: BlocBuilder<CountryBloc, CountryState>(
          builder: (context, state) {
            if (state is CountryLoaded) {
              return Text(state.country.name.toUpperCase());
            }
            return const Text('COUNTRY ANALYSIS');
          },
        ),
      ),
      body: BlocBuilder<CountryBloc, CountryState>(
        builder: (context, state) {
          if (state is CountryLoading) {
            return const Center(child: CircularProgressIndicator());
          } else if (state is CountryLoaded) {
            final country = state.country;
            return SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Risk Score Header
                  _buildRiskHeader(country),
                  const SizedBox(height: 32),

                  // Key Indicators Grid
                  _buildSectionLabel('KEY INDICATORS'),
                  const SizedBox(height: 16),
                  _buildIndicatorGrid(country),
                  const SizedBox(height: 32),

                  // Primary Risks
                  _buildSectionLabel('PRIMARY SECURITY RISKS'),
                  const SizedBox(height: 16),
                  ...country.primaryRisks.map((risk) => _buildRiskItem(risk)),
                  const SizedBox(height: 40),
                ],
              ),
            );
          } else if (state is CountryError) {
            return Center(child: Text('Error: ${state.message}'));
          }
          return const SizedBox.shrink();
        },
      ),
    );
  }

  Widget _buildSectionLabel(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 4),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w800,
          color: AppColors.textSecondary.withValues(alpha: 0.9),
          letterSpacing: 1.5,
        ),
      ),
    );
  }

  Widget _buildRiskHeader(Country country) {
    Color riskColor;
    if (country.riskScore >= 7) {
      riskColor = AppColors.conflict;
    } else if (country.riskScore >= 4) {
      riskColor = AppColors.disaster;
    } else {
      riskColor = AppColors.secondary;
    }

    return GlassContainer(
      padding: const EdgeInsets.all(24),
      borderRadius: 28,
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'AGGREGATE RISK SCORE',
                  style: TextStyle(
                    color: AppColors.textSecondary.withValues(alpha: 0.7), 
                    fontSize: 10, 
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.0,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  country.riskLevel,
                  style: TextStyle(
                    color: riskColor, 
                    fontSize: 32, 
                    fontWeight: FontWeight.w900,
                    letterSpacing: -1.0,
                  ),
                ),
                Text(
                  country.region.toUpperCase(),
                  style: TextStyle(
                    color: AppColors.textSecondary.withValues(alpha: 0.8), 
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.5,
                  ),
                ),
              ],
            ),
          ),
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: riskColor.withValues(alpha: 0.1),
              border: Border.all(color: riskColor.withValues(alpha: 0.4), width: 3),
            ),
            child: Center(
              child: Text(
                country.riskScore.toString(),
                style: TextStyle(color: riskColor, fontSize: 28, fontWeight: FontWeight.w900),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildIndicatorGrid(Country country) {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      childAspectRatio: 1.6,
      children: [
        _buildIndicatorCard('Population', country.population, Icons.people_rounded),
        _buildIndicatorCard('GDP', country.gdp, Icons.account_balance_wallet_rounded),
        _buildIndicatorCard('Government', country.governmentType, Icons.gavel_rounded),
        _buildIndicatorCard('Risk Outlook', 'Stable', Icons.trending_up_rounded),
      ],
    );
  }

  Widget _buildIndicatorCard(String label, String value, IconData icon) {
    return GlassContainer(
      padding: const EdgeInsets.all(16),
      borderRadius: 20,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 16, color: AppColors.textSecondary.withValues(alpha: 0.5)),
          const Spacer(),
          Text(
            label, 
            style: TextStyle(
              color: AppColors.textSecondary.withValues(alpha: 0.7), 
              fontSize: 10,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: const TextStyle(
              color: AppColors.textPrimary, 
              fontSize: 12, 
              fontWeight: FontWeight.w800,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildRiskItem(String risk) {
    return GlassContainer(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      borderRadius: 16,
      child: Row(
        children: [
          Icon(Icons.warning_amber_rounded, color: AppColors.disaster.withValues(alpha: 0.8), size: 18),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              risk, 
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w600,
                fontSize: 14,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
