import 'package:countries_explorer/core/constants/app_keys.dart';
import 'package:countries_explorer/features/countries/domain/entities/country.dart';
import 'package:material_ui/material_ui.dart';

/// One row in the list. A small reusable widget is easier to read, test
/// and restyle than a big `itemBuilder` function.
class CountryListTile extends StatelessWidget {
  const CountryListTile({
    required this.country,
    required this.onTap,
    super.key,
  });

  final Country country;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final subtitle = [country.capital, country.continent]
        .whereType<String>()
        .where((part) => part.isNotEmpty)
        .join(' · ');

    return ListTile(
      key: AppKeys.countryTile(country.code),
      leading: Text(country.emoji, style: const TextStyle(fontSize: 32)),
      title: Text(country.name),
      subtitle: Text(subtitle),
      trailing: Text(
        country.code,
        style: Theme.of(context).textTheme.labelLarge,
      ),
      onTap: onTap,
    );
  }
}
