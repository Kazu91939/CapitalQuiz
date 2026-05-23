// capital.dart
import 'judge.dart';

class Capital {
  final int? id; // 追加
  final String question;
  final String answer;
  final String detail;
  final String area;
  Judge judge;

  Capital({
    this.id, // 追加
    required this.question,
    required this.answer,
    required this.detail,
    required this.area,
    this.judge = Judge.yet,
  });

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id, // idがあれば含める
      'question': question,
      'answer': answer,
      'detail': detail,
      'area': area,
      'judge': judge.id,
    };
  }

  factory Capital.fromMap(Map<String, dynamic> map) {
    return Capital(
      id: map['id'], // 追加
      question: map['question'],
      answer: map['answer'],
      detail: map['detail'],
      area: map['area'],
      judge: Judge.fromId(map['judge']),
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
          other is Capital &&
              runtimeType == other.runtimeType &&
              id == other.id; // 比較をidベースに変更

  @override
  int get hashCode => id.hashCode;
}