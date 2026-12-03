import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../domain/task.dart';
import '../../../core/task_failure.dart';

class TaskApiService {
  static const int userId = 1;

  TaskApiService()
    : _dio = Dio(
        BaseOptions(
          baseUrl: 'https://jsonplaceholder.typicode.com',
          connectTimeout: const Duration(seconds: 10),
          receiveTimeout: const Duration(seconds: 10),
        ),
      );

  final Dio _dio;

  Future<List<Task>> getTasks() async {
    try {
      final response = await _dio.get<List<dynamic>>(
        '/todos',
        queryParameters: {'userId': userId},
      );

      debugPrint('GET /todos?userId=$userId → HTTP ${response.statusCode}');
      final rows = response.data;
      if (rows == null) {
        throw const FormatException('La respuesta no contiene una lista.');
      }

      return rows.map((row) {
        final json = Map<String, dynamic>.from(row as Map);
        return Task.fromJson(json);
      }).toList();
    } on DioException catch (e) {
      throw _handleDioException(e);
    } catch (e) {
      throw UnknownFailure('Error inesperado: $e');
    }
  }

  Future<Task> createTask(Task task) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '/todos',
        data: task.toJson(),
      );
      debugPrint('POST /todos → HTTP ${response.statusCode}');
      final json = response.data;
      if (json == null) {
        throw const FormatException('La respuesta no contiene un objeto.');
      }
      return Task.fromJson(json);
    } on DioException catch (e) {
      throw _handleDioException(e);
    } catch (e) {
      throw UnknownFailure('Error inesperado: $e');
    }
  }

  Future<Task> updateTask(Task task) async {
    try {
      final response = await _dio.patch<Map<String, dynamic>>(
        '/todos/${task.id}',
        data: task.toJson(),
      );
      debugPrint('PATCH /todos/${task.id} → HTTP ${response.statusCode}');
      final json = response.data;
      if (json == null) {
        throw const FormatException('La respuesta no contiene un objeto.');
      }
      return Task.fromJson(json);
    } on DioException catch (e) {
      throw _handleDioException(e);
    } catch (e) {
      throw UnknownFailure('Error inesperado: $e');
    }
  }

  Future<void> deleteTask(int id) async {
    try {
      final response = await _dio.delete('/todos/$id');
      debugPrint('DELETE /todos/$id → HTTP ${response.statusCode}');
      if (response.statusCode != 200 && response.statusCode != 204) {
        throw Exception('Error al eliminar la tarea');
      }
    } on DioException catch (e) {
      throw _handleDioException(e);
    } catch (e) {
      throw UnknownFailure('Error inesperado: $e');
    }
  }

  TaskFailure _handleDioException(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return const NetworkFailure(
          'Tiempo de espera agotado. Verifica tu conexión.',
        );
      case DioExceptionType.badResponse:
        final statusCode = e.response?.statusCode;
        if (statusCode != null && statusCode >= 500) {
          return ServerFailure(
            'Error del servidor ($statusCode). Intenta más tarde.',
            code: statusCode.toString(),
          );
        } else if (statusCode != null && statusCode >= 400) {
          return NetworkFailure(
            'Error en la solicitud ($statusCode).',
            code: statusCode.toString(),
          );
        }
        return NetworkFailure('Error de red: ${e.message}');
      case DioExceptionType.cancel:
        return const NetworkFailure('Solicitud cancelada.');
      case DioExceptionType.connectionError:
        return const NetworkFailure(
          'Sin conexión a internet. Verifica tu red.',
        );
      case DioExceptionType.unknown:
      default:
        return NetworkFailure('Error de red desconocido: ${e.message}');
    }
  }
}
