import 'package:flutter/widgets.dart';

/// Tells screens when a route above them is popped, so they can refresh.
final RouteObserver<ModalRoute<void>> appRouteObserver = RouteObserver();
