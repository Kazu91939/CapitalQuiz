import 'package:capital/screens/quiz_screen.dart';
import 'package:capital/screens/setting_screen.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/judge.dart';
import '../data/database_helper.dart';
import '../widgets/ad_banner.dart';
import 'list_screen.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  // Javaの check() メソッド相当のデータを保持するクラス
  // Javaの check() メソッド相当のデータを保持するクラス
  Future<Map<String, dynamic>> _fetchProgress() async {
    // 1. SharedPreferencesから設定地域を読み込む
    final prefs = await SharedPreferences.getInstance();
    final targetRegion = prefs.getString('region') ?? "すべて";
    var list = await DatabaseHelper.instance.getAllCapitals();

    if (targetRegion != "すべて") {
      list = list.where((e) => e.area == targetRegion).toList();
    }

    int yetCount = list.where((e) => e.judge == Judge.yet).length;
    int wrongCount = list.where((e) => e.judge == Judge.wrong).length;
    int correctCount = list.where((e) => e.judge == Judge.correct).length;

    // Java: param = (yetCount > 0) ? Judge.YET : Judge.CORRECT;
    final startParamId = (yetCount > 0) ? Judge.yet.id.toString() : Judge.correct.id.toString();

    return {
      'region': targetRegion, // 1. region を追加して返す
      'displayYet': (yetCount > 0) ? yetCount : correctCount,
      'wrongCount': wrongCount,
      'correctCount': correctCount,
      'hasYet': yetCount > 0,
      'startParamId': startParamId, // スタートボタンで渡すID
      'canStart': (yetCount + correctCount) > 0,
    };
  }

  // Javaの Intent 遷移に相当する関数
  void _navigateToQuiz(List<String> params) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => QuizScreen(params: params),
      ),
    ).then((_) {
      // クイズから戻ってきたときに画面を更新（Javaの onResume 相当）
      setState(() {});
    });

  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // 1. 上部〜中央のコンテンツエリア
            Expanded(
              child: FutureBuilder<Map<String, dynamic>>(
                future: _fetchProgress(),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  final data = snapshot.data!;
                  // キー名は _fetchProgress で定義したものに合わせます
                  final String region = data['region']; // 地域名を取得
                  final int yet = data['displayYet'];
                  final int wrong = data['wrongCount'];
                  final int correct = data['correctCount'];

                  return SingleChildScrollView( // 画面が小さい端末への配慮
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 40),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center, // 縦方向の中央寄せ
                        children: [
                          const Text(
                            "首都クイズ",
                            style: TextStyle(fontSize: 50, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 20),

                          Text(
                            "対象エリア：$region",
                            style: const TextStyle(fontSize: 16, color: Colors.blueGrey, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 10), // 少し隙間を空ける

                          // 進捗表示
                          Text(
                            "未学習：$yet\n　苦手：$wrong\n正解済：$correct",
                            style: const TextStyle(fontSize: 18, height: 1.5),
                          ),
                          const SizedBox(height: 40),

                          // メニューボタン群
                          _buildMenuButton(
                            data['hasYet'] ? "未学習" : "ランダム",
                            Colors.blue,
                            data['canStart']
                                ? () => _navigateToQuiz([data['startParamId']])
                                : null,
                          ),
                          _buildMenuButton(
                            "苦手",
                            Colors.orange,
                            wrong > 0
                                ? () => _navigateToQuiz([Judge.wrong.id.toString()])
                                : null,
                          ),
                          _buildMenuButton("単語帳", Colors.green, () async {
                            // 1. await の前に NavigatorState を確保しておく
                            final navigator = Navigator.of(context);

                            // 2. データのフェッチ（非同期処理）
                            final allCapitals = await DatabaseHelper.instance.getAllCapitals();

                            // 3. マウントされているか確認（安全策）
                            if (!mounted) return;

                            // 4. 先ほど確保した navigator を使う（context を直接使わない）
                            navigator.push(
                              MaterialPageRoute(
                                builder: (context) => ListScreen(capitalList: allCapitals),
                              ),
                            );
                          }),
                          _buildMenuButton("初期化", Colors.red, _showInitializeDialog),
                          _buildMenuButton("設定", Colors.grey, () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const SettingScreen(),
                              ),
                            ).then((_) {
                              // 設定画面から戻ってきたときに setState を呼んで
                              // FutureBuilder の _fetchProgress() を再実行させる
                              setState(() {});
                            });
                          }),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),

            // 2. 広告エリア（Expandedの外に置くことで、常に画面最下部に固定される）
            const MyAdBanner(),
          ],
        ),
      ),
    );
  }

  Widget _buildMenuButton(String label, Color color, VoidCallback? onPressed) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0, horizontal: 50.0),
      child: SizedBox(
        width: double.infinity,
        height: 54,
        child: FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: color,
            foregroundColor: Colors.white,
            // shape を指定しなければ、Material 3 本来の「スタジアム型」になります
          ),
          onPressed: onPressed,
          child: Text(
            label,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
        ),
      ),
    );
  }

  // 初期化ボタン（initializeBtn）の処理
  Future<void> _showInitializeDialog() async {
    return showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("確認"),
        content: const Text("学習状況をリセットしますか？"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("キャンセル"),
          ),
          TextButton(
            onPressed: () async {
              // 1. 先に NavigatorState を取得しておく（async gap 対策）
              final navigator = Navigator.of(context);

              final db = await DatabaseHelper.instance.database;
              await db.update(DatabaseHelper.tableName, {'judge': Judge.yet.id});

              // 2. context.mounted を使って、ウィジェットがまだ存在するか確認
              if (!context.mounted) return;

              // 3. 事前に取得した navigator を使う
              navigator.pop();

              setState(() {}); // 画面を更新して件数を反映
            },
            child: const Text("実行"),
          ),
        ],
      ),
    );
  }
}