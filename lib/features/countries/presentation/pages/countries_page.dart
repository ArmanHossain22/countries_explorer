import 'package:countries_explorer/core/constants/app_keys.dart';
import 'package:countries_explorer/core/di/injection_container.dart';
import 'package:countries_explorer/features/countries/presentation/bloc/countries_bloc.dart';
import 'package:countries_explorer/features/countries/presentation/pages/country_details_page.dart';
import 'package:countries_explorer/features/countries/presentation/widgets/country_list_tile.dart';
import 'package:countries_explorer/features/countries/presentation/widgets/error_view.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Page = PROVIDES the BLoC. View = SHOWS the state.
///
/// Why split them? In widget tests we pump [CountriesView] with a mocked
/// BLoC, so the test controls every state without touching the network.
class CountriesPage extends StatelessWidget {
  const CountriesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      // BlocProvider creates the BLoC once and closes it when the page is
      // removed, so there are no memory leaks.
      create: (_) => sl<CountriesBloc>()..add(const CountriesFetched()),
      child: const CountriesView(),
    );
  }
}

class CountriesView extends StatelessWidget {
  const CountriesView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Countries Explorer')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: TextField(
              key: AppKeys.searchField,
              decoration: const InputDecoration(
                hintText: 'Search by name or code',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
              onChanged: (text) => context
                  .read<CountriesBloc>()
                  .add(CountriesSearchChanged(text)),
            ),
          ),
          const Expanded(child: _CountriesBody()),
        ],
      ),
    );
  }
}

class _CountriesBody extends StatelessWidget {
  const _CountriesBody();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CountriesBloc, CountriesState>(
      builder: (context, state) {
        final hasData = state.countries.isNotEmpty;

        // First load: nothing to show yet.
        if (!hasData &&
            (state.status == CountriesStatus.initial ||
                state.status == CountriesStatus.loading)) {
          return const Center(child: CircularProgressIndicator());
        }

        if (!hasData && state.status == CountriesStatus.failure) {
          return ErrorView(
            message: state.errorMessage ?? 'Something went wrong.',
            onRetry: () => context
                .read<CountriesBloc>()
                .add(const CountriesFetched(forceRefresh: true)),
          );
        }

        final countries = state.visibleCountries;
        if (countries.isEmpty) {
          return const Center(
            child: Text(
              'No countries match your search.',
              key: AppKeys.emptyMessage,
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: () async {
            final bloc = context.read<CountriesBloc>()
              ..add(const CountriesFetched(forceRefresh: true));
            // Keep the spinner until loading has finished.
            await bloc.stream.firstWhere(
              (s) => s.status != CountriesStatus.loading,
            );
          },
          child: ListView.builder(
            key: AppKeys.countriesList,
            itemCount: countries.length,
            itemBuilder: (context, index) {
              final country = countries[index];
              return CountryListTile(
                country: country,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => CountryDetailsPage(code: country.code),
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }
}
