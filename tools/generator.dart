import 'dart:io';
import 'package:yaml/yaml.dart';
import 'package:mustache_template/mustache.dart';
import 'package:logger/logger.dart';

final log = Logger(
  printer: PrettyPrinter(
    methodCount: 0,
    errorMethodCount: 5,
    lineLength: 80,
    colors: true,
    printEmojis: true,
  ),
);

void main() async {
  log.i('🚀 Starting generator...');

  final specsDir = Directory('specs');
  final templatesDir = Directory('templates');
  final outputDir = Directory('../lib/modules');

  if (!outputDir.existsSync()) {
    outputDir.createSync(recursive: true);
    log.i('Created output directory: ${outputDir.path}');
  }

  for (var file in specsDir.listSync().whereType<File>()) {
    log.i('Processing spec file: ${file.path}');
    final yaml = loadYaml(await file.readAsString());
    final moduleName = file.uri.pathSegments.last.split('.').first;
    log.i('Generating module: $moduleName');

    final moduleDir = Directory('${outputDir.path}/$moduleName');
    if (!moduleDir.existsSync()) {
      moduleDir.createSync(recursive: true);
      log.i('Created module directory: ${moduleDir.path}');
    }

    final modelDir = Directory('${moduleDir.path}/model')
      ..createSync(recursive: true);
    final repoDir = Directory('${moduleDir.path}/repository')
      ..createSync(recursive: true);
    final serviceDir = Directory('${moduleDir.path}/service')
      ..createSync(recursive: true);
    final blocDir = Directory('${moduleDir.path}/bloc')
      ..createSync(recursive: true);

    // Generate models
    final schemas = yaml['components']?['schemas'] ?? {};
    String? requestClass;
    String? responseClass;

    for (var entry in schemas.entries) {
      final className = entry.key;
      if (entry.key.toLowerCase().contains('request')) requestClass = className;
      if (entry.key.toLowerCase().contains('response'))
        responseClass = className;

      print("className:" + className);
      final schema = entry.value as Map;
      final requiredRaw = schema['required'];
      final requiredList = (requiredRaw is Iterable)
          ? List<String>.from(requiredRaw.cast<String>())
          : <String>[];

      final vars = (schema['properties'] ?? {}).entries.map((prop) {
        final propName = prop.key as String;
        final propSchema = prop.value as Map;
        final baseType = _mapType(propSchema['type']);
        final isRequired = requiredList.contains(propName);
        final datatype = isRequired ? baseType : '$baseType?';
        final castType = isRequired ? baseType : '$baseType?';
        return {
          'name': _toLowerCamelCase(propName),
          'datatype': datatype,
          'baseName': propName,
          'required': isRequired,
          'castType': castType,
          'nullableSuffix': isRequired ? '' : '?',
        };
      }).toList();

      final modelTemplate = Template(
        await File('${templatesDir.path}/model.mustache').readAsString(),
        name: 'model',
      );

      final modelContent = modelTemplate.renderString({
        'classname': className,
        'vars': vars,
      });

      final fileName = _toSnakeCase(entry.key) + '.dart';
      File('${modelDir.path}/$fileName').writeAsStringSync(modelContent);
      log.i('Generated model: $fileName');
    }

    final models = modelDir
        .listSync()
        .whereType<File>()
        .map((f) => {'file': f.uri.pathSegments.last})
        .toList();

    // Collect endpoints
    final paths = yaml['paths'] ?? {};
    final endpoints = <Map<String, dynamic>>[];

    for (var entry in paths.entries) {
      final path = entry.key as String;
      log.i('Found path: $path');

      final operations = entry.value as Map;
      for (var opEntry in operations.entries) {
        final httpMethod = opEntry.key.toUpperCase();
        final op = opEntry.value as Map;
        final opId = op['operationId'] ?? '${path}_${opEntry.key}';
        final operationIdPascal = _toUpperCamel(opId);

        // Detect path and query parameters
        final parameters = (op['parameters'] ?? []) as List;
        final pathParams = parameters.where((p) => p['in'] == 'path').map((p) {
          final paramName = p['name'] as String;
          final dartName = _toLowerCamelCase(paramName);
          final paramSchema = p['schema'] as Map? ?? {};
          return {
            'name': dartName,
            'original': paramName,
            'datatype': _mapType(paramSchema['type'] as String?),
            'required': p['required'] == true,
          };
        }).toList();

        final queryParams = parameters.where((p) => p['in'] == 'query').map((
          p,
        ) {
          final paramName = p['name'] as String;
          final dartName = _toLowerCamelCase(paramName);
          final paramSchema = p['schema'] as Map? ?? {};
          final isRequired = p['required'] == true;
          return {
            'name': dartName,
            'original': paramName,
            'datatype': isRequired
                ? _mapType(paramSchema['type'] as String?)
                : '${_mapType(paramSchema['type'] as String?)}?',
            'required': isRequired,
          };
        }).toList();

        if (pathParams.isNotEmpty) {
          log.i(
            'Path parameters detected: ${pathParams.map((p) => p['original']).join(', ')}',
          );
        }
        if (queryParams.isNotEmpty) {
          log.i(
            'Query parameters detected: ${queryParams.map((p) => p['original']).join(', ')}',
          );
        }

        print("path : $path , httpMethod $httpMethod");

        final requestBody = op['requestBody'] as Map?;
        final requestBodySchema =
            requestBody?['content']?['application/json']?['schema'] as Map?;
        final requestBodyClass =
            _extractRefClass(requestBodySchema) ??
            requestClass ??
            'Map<String, dynamic>';
        final hasRequestBody = requestBody != null;
        final requestBodyName = hasRequestBody ? 'request' : null;

        final isCreateOrDelete = httpMethod == 'POST' || httpMethod == 'DELETE';

        // Determine response shape for decoder
        Map? successResponse;
        String? successStatusCode;
        if (op['responses'] is Map) {
          for (var r in (op['responses'] as Map).entries) {
            if ((r.key as String).startsWith('2')) {
              successStatusCode = r.key as String;
              successResponse = r.value as Map?;
              break;
            }
          }
        }

        final responseSchema =
            successResponse?['content']?['application/json']?['schema'];
        final isArrayResponse =
            responseSchema is Map &&
            (responseSchema['type'] == 'array' ||
                responseSchema['items'] != null);

        final responseClassForEndpoint =
            _extractRefClass(responseSchema) ?? responseClass ?? 'Response';
        final hasNoContent =
            successResponse == null ||
            successResponse['content'] == null ||
            (successResponse['content'] is Map &&
                (successResponse['content'] as Map).isEmpty);

        final responseDecoder = isArrayResponse
            ? "return (json as List).map((e) => $responseClassForEndpoint.fromJson(e as Map<String, dynamic>)).toList();"
            : "return $responseClassForEndpoint.fromJson(json as Map<String, dynamic>);";

        final responseType = isCreateOrDelete
            ? 'Map<String, dynamic>'
            : isArrayResponse
            ? 'List<$responseClassForEndpoint>'
            : (hasNoContent
                  ? '$responseClassForEndpoint?'
                  : '$responseClassForEndpoint');

        final methodParams = <String>[];
        for (final param in pathParams) {
          methodParams.add('${param['datatype']} ${param['name']}');
        }
        if (hasRequestBody) {
          methodParams.add('$requestBodyClass $requestBodyName');
        }
        for (final param in queryParams) {
          methodParams.add('${param['datatype']} ${param['name']}');
        }

        final methodCallParams = <String>[];
        for (final param in pathParams) {
          methodCallParams.add(param['name'] as String);
        }
        if (hasRequestBody) {
          methodCallParams.add(requestBodyName!);
        }
        for (final param in queryParams) {
          methodCallParams.add(param['name'] as String);
        }

        final endpointParams = <Map<String, dynamic>>[];
        endpointParams.addAll(pathParams);
        if (hasRequestBody) {
          endpointParams.add({
            'name': requestBodyName,
            'datatype': requestBodyClass,
            'required': true,
            'in': 'body',
          });
        }
        endpointParams.addAll(queryParams);

        final endpoint = {
          'operationId': opId,
          'OperationId': operationIdPascal,
          'methodName': opId,
          'moduleName': moduleName,
          'serviceName': _toUpperCamel(moduleName),
          'RequestClass': requestBodyClass,
          'ResponseClass': responseClassForEndpoint,
          'ResponseType': responseType,
          'path': path,
          'httpMethod': httpMethod,
          'requestFields': pathParams,
          'pathParams': pathParams,
          'queryParams': queryParams,
          'parameters': endpointParams,
          'methodParams': methodParams.join(', '),
          'methodCallEventParams': methodCallParams
              .map((p) => 'event.' + p)
              .join(', '),
          'methodCallParams': methodCallParams.join(', '),
          'endpointPathExpression': _dartPathExpression(path),
          'hasQueryParams': queryParams.isNotEmpty,
          'hasRequestBody': hasRequestBody,
          'requestBodyName': requestBodyName,
          'responseDecoder': responseDecoder,
          'isArrayResponse': isArrayResponse,
          'hasNoContent': hasNoContent,
          'isCreateOrDelete': isCreateOrDelete,
          'isParametersExist': endpointParams.isNotEmpty,
        };
        endpoints.add(endpoint);

        await _generateFile(
          'bloc',
          templatesDir,
          blocDir,
          operationIdPascal,
          models: models,
          requestClass: requestClass,
          responseClass: responseClass,
          endpoint: endpoint,
        );
      }
    }

    // Generate repository and service
    await _generateFile(
      'repository',
      templatesDir,
      repoDir,
      moduleName,
      models: models,
      requestClass: requestClass,
      responseClass: responseClass,
      endpoints: endpoints,
    );

    await _generateFile(
      'service',
      templatesDir,
      serviceDir,
      moduleName,
      models: models,
      requestClass: requestClass,
      responseClass: responseClass,
      endpoints: endpoints,
    );

    // Generate index file
    final indexTemplate = Template(
      await File('${templatesDir.path}/index.mustache').readAsString(),
      name: 'index',
    );

    final repositories = repoDir
        .listSync()
        .whereType<File>()
        .map((f) => {'file': f.uri.pathSegments.last})
        .toList();

    final services = serviceDir
        .listSync()
        .whereType<File>()
        .map((f) => {'file': f.uri.pathSegments.last})
        .toList();

    final blocs = blocDir
        .listSync()
        .whereType<File>()
        .map((f) => {'file': f.uri.pathSegments.last})
        .toList();

    final indexContent = indexTemplate.renderString({
      'models': models,
      'repositories': repositories,
      'services': services,
      'blocs': blocs,
    });

    File('${moduleDir.path}/$moduleName.dart').writeAsStringSync(indexContent);
    log.i('Generated index file for module: $moduleName');
  }

  log.i('✅ Generator finished successfully.');
}

Future<void> _generateFile(
  String type,
  Directory templatesDir,
  Directory targetDir,
  String name, {
  List<Map<String, dynamic>>? models,
  String? requestClass,
  String? responseClass,
  List<Map<String, dynamic>>? endpoints,
  Map<String, dynamic>? endpoint,
}) async {
  log.i('Generating $type for $name');

  final templateFile = File('${templatesDir.path}/$type.mustache');
  if (!templateFile.existsSync()) {
    log.e('Template not found: ${templateFile.path}');
    return;
  }

  final template = Template(await templateFile.readAsString(), name: type);
  final content = template.renderString({
    'module': _toSnakeCase(name),
    'Module': _toUpperCamel(name),
    'models': models ?? [],
    'RequestClass': requestClass ?? 'Request',
    'ResponseClass': responseClass ?? 'Response',
    'endpoints': endpoints ?? [],
    'endpoint': endpoint ?? {},
  });

  final fileName = _toSnakeCase(name) + '_' + type + '.dart';
  final outputFile = File('${targetDir.path}/$fileName');
  outputFile.writeAsStringSync(content);

  log.i('Generated file: ${outputFile.path}');
}

String _mapType(String? openapiType) {
  switch (openapiType) {
    case 'string':
      return 'String';
    case 'integer':
      return 'int';
    case 'boolean':
      return 'bool';
    case 'number':
      return 'double';
    default:
      return 'dynamic';
  }
}

String _toSnakeCase(String input) {
  return input
      .replaceAllMapped(RegExp(r'([a-z0-9])([A-Z])'), (m) => '${m[1]}_${m[2]}')
      .toLowerCase();
}

String _toUpperCamel(String input) {
  // Normalize: replace non-alphanumeric with underscores
  final normalized = input.replaceAll(RegExp(r'[^a-zA-Z0-9]'), '_');
  // Split into parts
  final parts = normalized.split('_').where((p) => p.isNotEmpty).toList();

  // Capitalize only the first letter of each part, keep the rest as-is
  return parts.map((p) {
    return p[0].toUpperCase() + p.substring(1);
  }).join();
}

String? _extractRefClass(dynamic schema) {
  if (schema is Map && schema[r'\$ref'] is String) {
    final ref = schema[r'\$ref'] as String;
    return ref.split('/').last;
  }
  if (schema is Map && schema['items'] is Map) {
    return _extractRefClass(schema['items']);
  }
  return null;
}

String _toLowerCamelCase(String input) {
  final normalized = input.replaceAll(RegExp(r'[^a-zA-Z0-9]'), '_');
  final parts = normalized.split('_').where((p) => p.isNotEmpty).toList();
  if (parts.isEmpty) return '';
  final first = parts.first.toLowerCase();
  final rest = parts.skip(1).map((p) {
    final lower = p.toLowerCase();
    return lower[0].toUpperCase() + lower.substring(1);
  }).join();
  return first + rest;
}

String _dartPathExpression(String path) {
  final escaped = path.replaceAll("'", "\\'");
  final expression = escaped.replaceAllMapped(RegExp(r'(?<!\$)\{([^}]+)\}'), (
    match,
  ) {
    final rawPlaceholder = match.group(1)!.trim();
    final replacement =
        RegExp(r'^[a-zA-Z_\$][a-zA-Z0-9_\$]*$').hasMatch(rawPlaceholder)
        ? _toLowerCamelCase(rawPlaceholder)
        : rawPlaceholder;
    return r'${' + replacement + r'}';
  });
  return "'$expression'";
}
