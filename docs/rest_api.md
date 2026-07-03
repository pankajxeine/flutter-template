# REST API Utility

Use `RestApi` from `lib/utils/rest_api.dart` for all HTTP calls. It wraps Dio with common headers, JSON handling, typed decoding, logging, and application exceptions.

## Configure once

`main.dart` configures the global client when the environment API is not `mock`:

```dart
RestApi.configureGlobal(baseUrl: ProfileConstants.api.toString());
```

For repositories, prefer creating a scoped client with the module base URL:

```dart
final api = RestApi(
  baseUrl: baseUrl,
  defaultHeaders: {'x-tenant-id': tenantId},
);
```

## GET example

```dart
final health = await RestApi(baseUrl: baseUrl).get<Map<String, dynamic>>(
  '/health',
);
```

## POST example with model mapping

```dart
final response = await RestApi(baseUrl: baseUrl).post<LoginResponse>(
  '/auth/login',
  body: LoginRequest(email, password).toJson(),
  decoder: (json) => LoginResponse.fromJson(json as Map<String, dynamic>),
);
```

The generated repositories can also use the compatibility request method:

```dart
final json = await api.request<Map<String, dynamic>>(
  endpointPath: '/auth/login',
  method: 'POST',
  body: request.toJson(),
);
```

## Auth headers

Set or clear bearer tokens on a client:

```dart
api.setBearerToken(accessToken);
api.setBearerToken(null);
```

Set tenant or custom headers:

```dart
api.setHeader('x-tenant-id', tenantId);
```

## Error handling

`RestApi` maps Dio errors to app exceptions:

- `400` -> `BadRequestException`
- `401` or `403` -> `UnauthorizedException`
- Other `4xx` -> `ApiBusinessException`
- Network and `5xx` errors -> `FetchDataException`

Catch these exceptions in blocs or cubits and emit an error state:

```dart
try {
  final result = await repository.load();
  emit(Loaded(result));
} catch (error) {
  emit(Error(error.toString()));
}
```

## Current examples

- Login flow: `lib/auth/login/bloc/login_bloc.dart` uses mock auth in `Environment.dev` and `AuthService` with `RestApi` when `ProfileConstants.api` points to a real backend.
- Home flow: `lib/app/screens/home/home.dart` shows an API status card that calls `GET /health` through `RestApi` outside mock mode.
