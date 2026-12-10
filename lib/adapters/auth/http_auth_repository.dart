import '../../application/dtos/auth_dtos.dart';
import '../../application/ports/i_api_client.dart';
import '../../application/ports/i_auth_repository.dart';
import '../../application/ports/i_token_storage.dart';
import '../../domain/core/either.dart';
import 'auth_mapper.dart';

/// [IAuthRepository] adapter communicating with `/auth/*` endpoints via [IApiClient]
/// and persisting the active JWT and username in [ITokenStorage] / [ISessionMetadataStorage].
final class HttpAuthRepository implements IAuthRepository {
  HttpAuthRepository({
    required this._apiClient,
    required this._tokenStorage,
    ISessionMetadataStorage? sessionMetadataStorage,
    this._mapper = const AuthMapper(),
    this._clock,
  }) : _metadataStorage =
           sessionMetadataStorage ??
           (_tokenStorage is ISessionMetadataStorage
               ? _tokenStorage as ISessionMetadataStorage
               : null);

  static const String registerPath = '/auth/register';
  static const String loginPath = '/auth/login';

  final IApiClient _apiClient;
  final ITokenStorage _tokenStorage;
  final ISessionMetadataStorage? _metadataStorage;
  final AuthMapper _mapper;
  final DateTime Function()? _clock;

  AuthSessionDto? _cachedSession;

  @override
  Future<Either<AuthFailure, AuthSessionDto>> register(
    AuthCredentialsDto credentials,
  ) => _authenticate(registerPath, credentials);

  @override
  Future<Either<AuthFailure, AuthSessionDto>> login(
    AuthCredentialsDto credentials,
  ) => _authenticate(loginPath, credentials);

  @override
  Future<void> logout() async {
    _cachedSession = null;
    await _tokenStorage.deleteToken();
    await _metadataStorage?.deleteUsername();
  }

  @override
  Future<AuthSessionDto?> restoreSession() async {
    final token = await _tokenStorage.readToken();
    if (token == null || token.trim().isEmpty) {
      _cachedSession = null;
      await _metadataStorage?.deleteUsername();
      return null;
    }

    final persistedUsername = await _metadataStorage?.readUsername();
    final decoded = _mapper.sessionFromToken(
      token,
      now: _clock?.call(),
      persistedUsername: persistedUsername,
    );
    if (decoded == null) {
      _cachedSession = null;
      await _tokenStorage.deleteToken();
      await _metadataStorage?.deleteUsername();
      return null;
    }

    final cached = _cachedSession;
    if (cached != null && cached.token == token) {
      return cached;
    }

    _cachedSession = decoded;
    return decoded;
  }

  Future<Either<AuthFailure, AuthSessionDto>> _authenticate(
    String path,
    AuthCredentialsDto credentials,
  ) async {
    try {
      final response = await _apiClient.post(
        path,
        body: <String, Object?>{
          'username': credentials.username,
          'password': credentials.password,
        },
        requiresAuth: false,
      );
      final session = _mapper.fromResponseBody(response.body);
      await _tokenStorage.writeToken(session.token);
      await _metadataStorage?.writeUsername(session.username);
      _cachedSession = session;
      return Right(session);
    } on ApiException catch (exception) {
      return Left(_mapper.fromApiException(exception));
    } on FormatException catch (error) {
      return Left(AuthFailure.unexpected(error.message));
    }
  }
}
