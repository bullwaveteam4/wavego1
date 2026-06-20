import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/skeletons.dart';
import '../../../../shared/models/location_model.dart';
import '../providers/place_search_provider.dart';

/// A modal bottom sheet for searching and picking a place.
class PlaceSearchSheet extends ConsumerStatefulWidget {
  const PlaceSearchSheet({super.key, required this.title});

  final String title;

  static Future<PlaceModel?> show(BuildContext context, String title) {
    return showModalBottomSheet<PlaceModel>(
      context: context,
      isScrollControlled: true,
      builder: (_) => PlaceSearchSheet(title: title),
    );
  }

  @override
  ConsumerState<PlaceSearchSheet> createState() => _PlaceSearchSheetState();
}

class _PlaceSearchSheetState extends ConsumerState<PlaceSearchSheet> {
  final TextEditingController _controller = TextEditingController();
  String _query = '';

  @override
  void initState() {
    super.initState();
    _controller.text = '';
    _query = '';
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final results = ref.watch(placeSearchProvider(_query));
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.8,
        maxChildSize: 0.95,
        builder: (_, ScrollController scrollController) => Column(
          children: <Widget>[
            const SizedBox(height: 12),
            Container(
              height: 4,
              width: 40,
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.outline,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(widget.title,
                      style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _controller,
                    autofocus: true,
                    onChanged: (String v) => setState(() => _query = v),
                    decoration: const InputDecoration(
                      hintText: 'Search for a place',
                      prefixIcon: Icon(Icons.search_rounded),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: results.when(
                loading: () => const SkeletonList(itemCount: 5),
                error: (error, stack) =>
                    const Center(child: Text('Could not load places')),
                data: (List<PlaceModel> places) => ListView.builder(
                  controller: scrollController,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  itemCount: places.length,
                  itemBuilder: (_, int i) {
                    final PlaceModel p = places[i];
                    return ListTile(
                      leading: CircleAvatar(
                        backgroundColor:
                          AppColors.primary.withAlpha((0.12 * 255).round()),
                        child: Icon(
                          p.isSaved
                              ? Icons.star_rounded
                              : Icons.location_on_outlined,
                          color: AppColors.primary,
                        ),
                      ),
                      title: Text(p.title),
                      subtitle: Text(p.subtitle),
                      onTap: () => Navigator.of(context).pop(p),
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
