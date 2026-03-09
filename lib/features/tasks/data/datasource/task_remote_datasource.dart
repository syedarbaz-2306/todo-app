import 'package:http/http.dart' as http;
import 'dart:convert';
import '../models/task_model.dart';
import '../../../../core/error/exceptions.dart'; // Create a ServerException class here if you haven't!

abstract class TaskRemoteDataSource {
  Future<List<TaskModel>> getTasks(String userId, String token);
  Future<TaskModel> addTask(String userId, String token, String title);
  Future<TaskModel> updateTask(String userId, String token, TaskModel task);
  Future<void> deleteTask(String userId, String token, String taskId);
}

class TaskRemoteDataSourceImpl implements TaskRemoteDataSource {
  final http.Client client;
  // Replace this with your actual Realtime Database URL
  final String baseUrl = 'https://todoapp-42ef8-default-rtdb.firebaseio.com/';

  TaskRemoteDataSourceImpl({required this.client});

  @override
  Future<List<TaskModel>> getTasks(String userId, String token) async {
    final response = await client.get(
      Uri.parse('$baseUrl/tasks/$userId.json?auth=$token'),
    );

    if (response.statusCode == 200) {
      if (response.body == 'null') return [];

      final Map<String, dynamic> data = json.decode(response.body);
      return data.entries
          .map((entry) => TaskModel.fromJson(entry.key, entry.value))
          .toList();
    } else {
      throw ServerException();
    }
  }

  @override
  Future<TaskModel> addTask(String userId, String token, String title) async {
    final taskData = {'title': title, 'isCompleted': false};

    // Firebase REST API uses POST to push a new item and generate a unique ID
    final response = await client.post(
      Uri.parse('$baseUrl/tasks/$userId.json?auth=$token'),
      body: json.encode(taskData),
    );

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      // Firebase returns the generated ID in a "name" field
      return TaskModel(id: data['name'], title: title, isCompleted: false);
    } else {
      throw ServerException();
    }
  }

  @override
  Future<TaskModel> updateTask(
    String userId,
    String token,
    TaskModel task,
  ) async {
    // Firebase REST API uses PATCH to update specific fields
    final response = await client.patch(
      Uri.parse('$baseUrl/tasks/$userId/${task.id}.json?auth=$token'),
      body: json.encode(task.toJson()),
    );

    if (response.statusCode == 200) {
      return task;
    } else {
      throw ServerException();
    }
  }

  @override
  Future<void> deleteTask(String userId, String token, String taskId) async {
    final response = await client.delete(
      Uri.parse('$baseUrl/tasks/$userId/$taskId.json?auth=$token'),
    );

    if (response.statusCode != 200) {
      throw ServerException();
    }
  }
}
