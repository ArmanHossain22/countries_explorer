import 'package:countries_explorer/core/constants/app_keys.dart';
import 'package:countries_explorer/core/di/injection_container.dart';
import 'package:countries_explorer/features/countries/domain/entities/country_details.dart';
import 'package:countries_explorer/features/countries/presentation/cubit/country_details_cubit.dart';
import 'package:countries_explorer/features/countries/presentation/widgets/error_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class CountryDetailsPage extends StatelessWidget {
  const CountryDetailsPage({required this.code, super.key});

  /// The ISO code of the country to show, for example `BD`.
  final String code;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<CountryDetailsCubit>()..load(code),
      child: CountryDetailsView(code: code),
    );
  }
}

class CountryDetailsView extends StatelessWidget {
  const CountryDetailsView({required this.code, super.key});

  final String code;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Country details')),
      body: BlocBuilder<CountryDetailsCubit, CountryDetailsState>(
        builder: (context, state) {
          // A switch over a sealed class: if you add a new state and
          // forget it here, the code won't compile.
          return switch (state) {
            CountryDetailsInitial() ||
            CountryDetailsLoading() =>
              const Center(child: CircularProgressIndicator()),
            CountryDetailsError(:final message) => ErrorView(
                message: message,
                onRetry: () => context.read<CountryDetailsCubit>().load(code),
              ),
            CountryDetailsLoaded(:final details) =>
              _DetailsContent(details: details),
          };
        },
      ),
    );
  }
}

class _DetailsContent extends StatelessWidget {
  const _DetailsContent({required this.details});

  final CountryDetails details;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return ListView(
      key: AppKeys.detailsView,
      padding: const EdgeInsets.all(24),
      children: [
        Center(
          child: Text(details.emoji, style: const TextStyle(fontSize: 72)),
        ),
        const SizedBox(height: 8),
        Center(child: Text(details.name, style: textTheme.headlineMedium)),
        if (details.nativeName.isNotEmpty &&
            details.nativeName != details.name)
          Center(child: Text(details.nativeName, style: textTheme.titleMedium)),
        const SizedBox(height: 24),
        _InfoRow(label: 'Code', value: details.code),
        _InfoRow(label: 'Capital', value: details.capital ?? '-'),
        _InfoRow(label: 'Continent', value: details.continent),
        _InfoRow(label: 'Currency', value: details.currency ?? '-'),
        _InfoRow(
          label: 'Phone code',
          value: details.phoneCode.isEmpty ? '-' : details.phoneCode,
        ),
        _InfoRow(
          label: 'Languages',
          value: details.languages.isEmpty ? '-' : details.languages.join(', '),
        ),
      ],
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(label),
      trailing: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 200),
        child: Text(value, textAlign: TextAlign.end),
      ),
    );
  }
}
