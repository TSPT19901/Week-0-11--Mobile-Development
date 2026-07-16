import '../model/auth_session.dart';
import '../data/services/auth_service.dart';
import 'package:flutter/material.dart';
import '../data/repositories/scores_repository.dart';
import '../model/score.dart';

class ScoresScreen extends StatefulWidget {
  const ScoresScreen({super.key});

  @override
  State<ScoresScreen> createState() => _ScoresScreenState();
}

class _ScoresScreenState extends State<ScoresScreen> {
  List<Score>? scores;
  String? error;

  @override
  void initState() {
    super.initState();

    fetchSCores();
  }

  Future<void> fetchSCores() async {
    // Ask the ScoresRepository instance to fetch the scores

    // if succes, update the scores list and refresh
    // If failure, update the error and refresh
    try {
      final AuthSession? session = AuthenticationService.instance.session;

      if (session == null) {
        throw Exception('Cannot fetch data without authentication');
      }

      final List<Score> fetchScore =
          await ScoresRepository.instance.getSCores(session.token);

      setState(() {
        scores = fetchScore;
        error = null;
      });
    } catch (e) {
      setState(() {
        error = e.toString();
        scores = null;
      });
    }
  }

  String? get userName {
    // Ask the AuthenticationService instance the current user nale (if any)

    return AuthenticationService.instance.session?.user.name;
  }

  Widget get content {
    // If scores list => dispaly the list using the ScoreTile
    if (scores != null) {
      if (scores!.isEmpty) {
        return const Text('No score found');
      }
      return ListView.builder(
          itemCount: scores!.length,
          itemBuilder: (context, index) {
            return ScoreTile(score: scores![index]);
          });
    }

    // if error, dispaly the erro in red, centered

    if (error != null) {
      return Center(
        child: Text(
          error!,
          style: const TextStyle(color: Colors.red),
        ),
      );
    }

    // otherwise, we disaply the  CircularProgressIndicator

    return const CircularProgressIndicator();
  }

  String get welcomeLabel => "Welcome ${userName != null ? userName! : ""} !";

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(welcomeLabel)),
      body: Center(
        child: Padding(padding: const EdgeInsets.all(20.0), child: content),
      ),
    );
  }
}

class ScoreTile extends StatelessWidget {
  const ScoreTile({super.key, required this.score});

  final Score score;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.all(8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: ListTile(title: Text(score.title),
      trailing: Text('${score.value.toString()}/100'),),
    );
  }
}
