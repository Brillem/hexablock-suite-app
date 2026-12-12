/// Failure information consumed by the level and progress synchronization use cases.
abstract interface class RemoteGatewayException implements Exception {
  String get message;
  bool get isConnectivityError;
}
