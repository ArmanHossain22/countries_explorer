import 'package:flutter/widgets.dart';

/// Stable keys for widgets that tests need to find.
///
/// Why: finding widgets by text breaks when the copy changes or gets
/// translated. Keys stay the same, so widget and integration tests are
/// less flaky.
abstract final class AppKeys {
  static const countriesList = Key('countries_list');
  static const searchField = Key('countries_search_field');
  static const retryButton = Key('retry_button');
  static const emptyMessage = Key('empty_message');
  static const detailsView = Key('country_details_view');

  static Key countryTile(String code) => Key('country_tile_$code');
}
