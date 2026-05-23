import 'package:flutter/material.dart';
import '../models/capital.dart';
import '../widgets/ad_banner.dart';
import 'list_screen.dart';

class ResultScreen extends StatelessWidget {
  final int score;
  final int total;
  final int consecutiveCorrect;
  final List<Capital> quizList;
  final bool isNextAvailable; // 追加：次のクイズがあるかどうか

  const ResultScreen({
    super.key,
    required this.score,
    required this.total,
    required this.consecutiveCorrect,
    required this.quizList,
    required this.isNextAvailable, // 追加
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text(
                    "結果",
                    style: TextStyle(fontSize: 30, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 64),
                  Text(
                    "$score / $total",
                    style: const TextStyle(fontSize: 30, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 32),
                  Text(
                    "最高連続正解数: $consecutiveCorrect",
                    style: const TextStyle(fontSize: 18),
                  ),
                  const SizedBox(height: 48),

                  _buildMenuButton(
                    context,
                    label: "ホームに戻る",
                    onPressed: () {
                      Navigator.of(context).popUntil((route) => route.isFirst);
                    },
                  ),

                  // 次の単語へ/もう一度ボタン
                  _buildMenuButton(
                    context,
                    label: "次の単語へ",
                    // isNextAvailable が false ならボタンを無効化 (null)
                    onPressed: isNextAvailable
                        ? () => Navigator.of(context).pop(true)
                        : null,
                  ),

                  _buildMenuButton(
                    context,
                    label: "振り返る",
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          // 今回のクイズリストを ListScreen に渡す
                          builder: (context) => ListScreen(capitalList: quizList),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
            const MyAdBanner(),
          ],
        ),
      ),
    );
  }

  Widget _buildMenuButton(BuildContext context, {required String label, VoidCallback? onPressed}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: SizedBox(
        width: 230,
        height: 48,
        child: FilledButton(
          onPressed: onPressed,
          child: Text(
            label,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
        ),
      ),
    );
  }
}