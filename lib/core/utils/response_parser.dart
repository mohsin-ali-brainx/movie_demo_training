import 'dart:convert';
import '../errors/exceptions.dart';

/// Generic response parser for any type with fromJson factory
class ResponseParser {
  /// Parses a single object from JSON
  /// 
  /// [json] - The JSON data (Map or String)
  /// [fromJson] - Factory function to create object from JSON
  /// 
  /// Returns parsed object of type T
  /// Throws ParseException on parsing error
  static T parse<T>({
    required dynamic json,
    required T Function(Map<String, dynamic>) fromJson,
  }) {
    try {
      // Handle string JSON
      if (json is String) {
        json = jsonDecode(json) as Map<String, dynamic>;
      }

      // Ensure it's a Map
      if (json is! Map<String, dynamic>) {
        throw ParseException(
          'Expected Map<String, dynamic>, got ${json.runtimeType}',
          code: 'INVALID_JSON_TYPE',
        );
      }

      return fromJson(json);
    } catch (e) {
      if (e is ParseException) {
        rethrow;
      }
      if (e is FormatException) {
        throw ParseException(
          'Invalid JSON format: ${e.message}',
          code: 'JSON_FORMAT_ERROR',
          originalError: e,
        );
      }
      throw ParseException(
        'Failed to parse response: ${e.toString()}',
        code: 'PARSE_ERROR',
        originalError: e,
      );
    }
  }

  /// Parses a list of objects from JSON
  /// 
  /// [json] - The JSON data (List, Map with list, or String)
  /// [fromJson] - Factory function to create object from JSON
  /// [listKey] - Optional key to extract list from Map (e.g., 'data', 'results')
  /// 
  /// Returns list of parsed objects
  /// Throws ParseException on parsing error
  static List<T> parseList<T>({
    required dynamic json,
    required T Function(Map<String, dynamic>) fromJson,
    String? listKey,
  }) {
    try {
      // Handle string JSON
      if (json is String) {
        json = jsonDecode(json);
      }

      // Extract list from Map if listKey is provided
      if (json is Map<String, dynamic> && listKey != null) {
        final listData = json[listKey];
        if (listData == null) {
          throw ParseException(
            'Key "$listKey" not found in response',
            code: 'MISSING_LIST_KEY',
          );
        }
        json = listData;
      }

      // Ensure it's a List
      if (json is! List) {
        throw ParseException(
          'Expected List, got ${json.runtimeType}',
          code: 'INVALID_LIST_TYPE',
        );
      }

      return json
          .map((item) {
            if (item is! Map<String, dynamic>) {
              throw ParseException(
                'List item is not Map<String, dynamic>',
                code: 'INVALID_LIST_ITEM_TYPE',
              );
            }
            return fromJson(item);
          })
          .toList();
    } catch (e) {
      if (e is ParseException) {
        rethrow;
      }
      if (e is FormatException) {
        throw ParseException(
          'Invalid JSON format: ${e.message}',
          code: 'JSON_FORMAT_ERROR',
          originalError: e,
        );
      }
      throw ParseException(
        'Failed to parse list: ${e.toString()}',
        code: 'PARSE_LIST_ERROR',
        originalError: e,
      );
    }
  }

  /// Parses a nested object from JSON path
  /// 
  /// [json] - The JSON data
  /// [fromJson] - Factory function
  /// [path] - Dot-separated path to nested object (e.g., 'data.user')
  /// 
  /// Returns parsed nested object
  static T parseNested<T>({
    required dynamic json,
    required T Function(Map<String, dynamic>) fromJson,
    required String path,
  }) {
    try {
      if (json is String) {
        json = jsonDecode(json);
      }

      if (json is! Map<String, dynamic>) {
        throw ParseException(
          'Expected Map<String, dynamic> for nested parsing',
          code: 'INVALID_JSON_TYPE',
        );
      }

      // Navigate through path
      final keys = path.split('.');
      dynamic current = json;

      for (final key in keys) {
        if (current is Map<String, dynamic>) {
          current = current[key];
          if (current == null) {
            throw ParseException(
              'Path "$path" not found in JSON',
              code: 'MISSING_PATH',
            );
          }
        } else {
          throw ParseException(
            'Invalid path "$path" - "$key" is not a Map',
            code: 'INVALID_PATH',
          );
        }
      }

      if (current is! Map<String, dynamic>) {
        throw ParseException(
          'Value at path "$path" is not a Map',
          code: 'INVALID_PATH_TYPE',
        );
      }

      return fromJson(current);
    } catch (e) {
      if (e is ParseException) {
        rethrow;
      }
      throw ParseException(
        'Failed to parse nested object at "$path": ${e.toString()}',
        code: 'PARSE_NESTED_ERROR',
        originalError: e,
      );
    }
  }

  /// Safely parses JSON with fallback
  /// 
  /// Returns null on parse error instead of throwing
  static T? parseSafe<T>({
    required dynamic json,
    required T Function(Map<String, dynamic>) fromJson,
  }) {
    try {
      return parse(json: json, fromJson: fromJson);
    } catch (e) {
      return null;
    }
  }

  /// Safely parses list with fallback
  /// 
  /// Returns empty list on parse error instead of throwing
  static List<T> parseListSafe<T>({
    required dynamic json,
    required T Function(Map<String, dynamic>) fromJson,
    String? listKey,
  }) {
    try {
      return parseList(json: json, fromJson: fromJson, listKey: listKey);
    } catch (e) {
      return [];
    }
  }
}

