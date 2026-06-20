import 'package:flutter/material.dart';

import '../models/enums.dart';

/// Maps a [RideCategory] to a representative icon.
IconData iconForCategory(RideCategory category) => switch (category) {
      RideCategory.mini => Icons.directions_car_filled_outlined,
      RideCategory.sedan => Icons.directions_car_rounded,
      RideCategory.suv => Icons.airport_shuttle_rounded,
      RideCategory.auto => Icons.electric_rickshaw_rounded,
      RideCategory.bike => Icons.two_wheeler_rounded,
      RideCategory.premium => Icons.local_taxi_rounded,
    };
