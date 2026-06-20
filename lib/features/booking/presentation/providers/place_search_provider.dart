import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/di/repository_providers.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/utils/result.dart';
import '../../../../shared/models/location_model.dart';

/// Debounced-ish place search results for a given query.
///
/// Use the `.family` modifier so callers can ask for results for a specific
/// query string. The provider returns an empty list for empty queries and
/// includes a small debounce to avoid flooding the repository.
final placeSearchProvider = FutureProvider.family<List<PlaceModel>, String>(
  (ref, query) async {
    final String q = query.trim();

    if (q.isEmpty) return <PlaceModel>[];

    await Future<void>.delayed(const Duration(milliseconds: 300));

    final Result<List<PlaceModel>> result =
        await ref.watch(rideRepositoryProvider).searchPlaces(q);

    return result.when(
      success: (List<PlaceModel> p) => p,
      failure: (Failure f) => throw f,
    );
  },
);
