import 'dart:convert';
import 'package:jwt_decoder/jwt_decoder.dart';
import 'package:http/http.dart' as http;
import 'package:http/http.dart';
import '../../model/auth_session.dart';
import '../../model/user.dart';

class AuthenticationService {
  static AuthenticationService instance = AuthenticationService();

  AuthSession? session;

  bool get isLoggedIn => session != null;

  Future<AuthSession> login(
      {required String name, required String password}) async {
    final Uri baseUri = Uri.parse("http://localhost:3000");
    final Uri loginUrl = baseUri.replace(path: "/login");

    // 1- Create the JSON body with the name and password
    Map<String, dynamic> body = {'name': name, 'password': password};
    // 2- Fetch the POST/login
    Response respone = await http.post(loginUrl,
        headers: {'Content-Type': 'application/json'}, body: jsonEncode(body));

  
  print('Status code: ${respone.statusCode}');
  print('Response body: ${respone.body}');

    // 3- Decode the json
    final Map<String, dynamic> responeData = jsonDecode(respone.body);

    // 4 - If failed, throw a AuthException
    if (respone.statusCode != 200) {
      throw AuthException('Cannot fetch data');
    }

    // 5 -  Get the token
    final String token = responeData['token'];

    final Map<String, dynamic> decodeToken = JwtDecoder.decode(token);
    // 5 -  Get the user

    final User user = User.fromJSon(decodeToken);

    // 6 - Update the session

    final AuthSession newsession = AuthSession(token: token, user: user);

    session = newsession;

    return newsession;
  }

  void logout() {
    session = null;
  }
}

class AuthException implements Exception {
  final String message;

  AuthException(this.message);
  @override
  String toString() {
    return message;
  }
}
