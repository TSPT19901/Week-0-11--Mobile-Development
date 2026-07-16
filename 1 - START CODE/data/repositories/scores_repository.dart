import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:http/http.dart';
import '../../model/auth_session.dart';
import '../../model/score.dart';
import '../services/auth_service.dart';

class ScoresRepository {
  static ScoresRepository instance = ScoresRepository();

  Future<List<Score>> getSCores(String accessToken) async {
    final Uri baseUri = Uri.parse("http://localhost:3000");
    final Uri scoresUri = baseUri.replace(path: "/scores");

    AuthSession? session = AuthenticationService.instance.session;
    if (session == null) {
      throw Exception("Cannot fetch without authentication");
    }

    // Fetch the GET /scores with the token included in the headers
    final Response response = await http.get(
      scoresUri,
      headers: {'Authorization': 'Bearer $accessToken'},
    );
    //  If statusCode 200, decode the json body

    if (response.statusCode != 200) {
      throw Exception('Cannot load score');
    }

    // Convert the json to the lost of scores

    final List<dynamic> responData = jsonDecode(response.body);

    // Ifd success Return the scores

    final List<Score> scores = responData.map((scoreData) {
      return Score.fromJSon(scoreData as Map<String , dynamic>);
    }).toList();

    // If no success throw exception

    return scores;
  }
}
