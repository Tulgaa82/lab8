import 'dart:io';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'User.dart';

class HttpHelper {
  final String authority = 'https://23z9w.wiremockapi.cloud/';

  final String listPath = 'userlist';
  final String userPath = 'user';

  ///(GET)
  Future<List<User>> getUserList() async {
    final Uri url = Uri.https(authority, listPath);
    try {
      final http.Response result = await http.get(url);
      if (result.statusCode == HttpStatus.ok) {
        final jsonResponse = json.decode(result.body);
        List<User> users =
            (jsonResponse as List).map<User>((i) => User.fromJson(i)).toList();
        return users;
      } else {
        return [];
      }
    } catch (e) {
      throw Exception('Хэрэглэгчийн жагсаалт авахад алдаа гарлаа: $e');
    }
  }

  ///(POST)
  Future<String> postUser(User user) async {
    String body = json.encode(user.toJson());
    Uri url = Uri.https(authority, userPath);
    try {
      http.Response r = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: body,
      );
      return r.body;
    } catch (e) {
      throw Exception('Хэрэглэгч нэмэхэд алдаа гарлаа: $e');
    }
  }

  /// (PUT)
  Future<String> putUser(User user) async {
    String body = json.encode(user.toJson());
    Uri url = Uri.https(authority, '$userPath/${user.id}');
    try {
      http.Response r = await http.put(
        url,
        headers: {'Content-Type': 'application/json'},
        body: body,
      );
      return r.body;
    } catch (e) {
      throw Exception('Хэрэглэгч засварлахад алдаа гарлаа: $e');
    }
  }

  /// (DELETE)
  Future<String> deleteUser(int id) async {
    Uri url = Uri.https(authority, '$userPath/$id');
    try {
      http.Response r = await http.delete(url);
      return r.body;
    } catch (e) {
      throw Exception('Хэрэглэгч устгахад алдаа гарлаа: $e');
    }
  }
}