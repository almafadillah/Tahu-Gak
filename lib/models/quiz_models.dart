class Quiz {
  final int id;
  final String title;
  final String category;

  Quiz({required this.id, required this.title, required this.category});

  factory Quiz.fromMap(Map<String, dynamic> map) {
    return Quiz(id: map['id'], title: map['title'], category: map['category']);
  }
}

class Option {
  final int id;
  final String text;
  final bool isCorrect;

  Option({required this.id, required this.text, required this.isCorrect});
}

class Question {
  final int id;
  final String text;
  final int timeLimit;
  final List<Option> options;

  Question({required this.id, required this.text, required this.timeLimit, required this.options});

  static List<Question> fromRawJoin(List<Map<String, dynamic>> rawData) {
    Map<int, Question> questionMap = {};

    for (var row in rawData) {
      int qId = row['q_id'];
      if (!questionMap.containsKey(qId)) {
        questionMap[qId] = Question(
          id: qId,
          text: row['question_text'],
          timeLimit: row['time_limit'],
          options: [],
        );
      }
      questionMap[qId]!.options.add(Option(
        id: row['o_id'],
        text: row['option_text'],
        isCorrect: row['is_correct'] == 1,
      ));
    }
    return questionMap.values.toList();
  }
}