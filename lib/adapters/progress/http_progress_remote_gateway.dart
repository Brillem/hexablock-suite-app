import '../../application/dtos/sync_progress_dtos.dart';
import '../../application/ports/i_api_client.dart';
import '../../application/ports/i_progress_remote_gateway.dart';
import '../../domain/progress/progress_entry.dart';
import 'progress_api_mapper.dart';

/// [IProgressRemoteGateway] adapter backed by [IApiClient] with Bearer auth.
final class HttpProgressRemoteGateway implements IProgressRemoteGateway {
  const HttpProgressRemoteGateway({
    required this._apiClient,
    this._mapper = const ProgressApiMapper(),
  });

  static const String basePath = '/progress';

  final IApiClient _apiClient;
  final ProgressApiMapper _mapper;

  @override
  Future<List<RemoteGameProgressDto>> fetchAllProgress() async {
    final response = await _apiClient.get(basePath, requiresAuth: true);
    return _mapper.fromRecordListJson(response.body);
  }

  @override
  Future<RemoteGameProgressDto> fetchGameProgress(String gameId) async {
    final response = await _apiClient.get(
      '$basePath/$gameId',
      requiresAuth: true,
    );
    return _mapper.fromRecordJson(response.body);
  }

  @override
  Future<RemoteGameProgressDto> pushEntries(
    String gameId,
    List<ProgressEntry> entries,
  ) async {
    final response = await _apiClient.post(
      '$basePath/$gameId/entries',
      body: _mapper.toSyncRequestBody(entries),
      requiresAuth: true,
    );
    return _mapper.fromRecordJson(response.body);
  }
}
