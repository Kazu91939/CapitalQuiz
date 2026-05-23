import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/capital.dart';
import '../models/judge.dart';
import '../data/database_helper.dart';
import '../widgets/ad_banner.dart';
import 'result_screen.dart'; // 結果画面をインポート

class QuizScreen extends StatefulWidget {
  final List<String> params;

  const QuizScreen({super.key, required this.params});

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  final AudioPlayer _audioPlayer = AudioPlayer();

  List<Capital> _quizList = [];
  List<String> _allAnswersPool = [];
  int _currentQuizIndex = 0;
  int _rightAnswerCount = 0;

  // Java版の連続正解数ロジック用
  int _consecutiveCorrectAnswers = 0;
  int _maxConsecutiveCorrect = 0;

  bool _isLoading = true;

  // 設定値 (Java: preferences)
  int _questionLimit = 10;
  int _delayCorrect = 750;
  int _delayWrong = 2000;
  String _targetRegion = "すべて";

  // 現在の問題用
  late String _question;
  late String _correctAnswer;
  List<String> _choices = [];

  // 演出・アニメーション用ステート
  bool _isAnswered = false;
  String? _selectedAnswer;
  bool _showOverlay = false;
  double _overlayOpacity = 0.0;
  double _overlayScale = 0.0;

  @override
  void initState() {
    super.initState();
    _prepareQuiz();
  }

  Future<void> _prepareQuiz() async {
    final prefs = await SharedPreferences.getInstance();

    // setting_screen で保存したキー名 ('question_items' など) に合わせる
    _questionLimit = int.tryParse(prefs.getString('question_items') ?? '10') ?? 10;
    _delayCorrect = int.tryParse(prefs.getString('delay_correct') ?? '750') ?? 750;
    _delayWrong = int.tryParse(prefs.getString('delay_wrong') ?? '2000') ?? 2000;
    _targetRegion = prefs.getString('region') ?? "すべて"; // 地域設定を読み込む

    final allCapitals = await DatabaseHelper.instance.getAllCapitals();
    _allAnswersPool = allCapitals.map((e) => e.answer).toList();

    // 地域（area）によるフィルタリングを最初に行う
    List<Capital> filtered = allCapitals;
    if (_targetRegion != "すべて") {
      filtered = filtered.where((c) => c.area == _targetRegion).toList();
    }

    // パラメータ（未学習・苦手など）に基づいてさらに抽出
    filtered = filtered
        .where((c) => widget.params.contains(c.judge.id.toString()))
        .toList();

    filtered.shuffle();

    setState(() {
      _quizList = filtered.take(_questionLimit).toList();
      _isLoading = false;
      if (_quizList.isNotEmpty) {
        _showNextQuiz();
      } else {
        // もしリストが空なら、エラーを避けるために画面を閉じる
        Navigator.of(context).pop();
      }
    });
  }

  void _showNextQuiz() {
    if (_currentQuizIndex >= _quizList.length) {
      _navigateToResult();
      return;
    }

    final currentQuiz = _quizList[_currentQuizIndex];
    _question = currentQuiz.question;
    _correctAnswer = currentQuiz.answer;

    // 選択肢作成 (正解1 + 誤答3)
    List<String> choices = [_correctAnswer];
    List<String> wrongPool = _allAnswersPool.where((a) => a != _correctAnswer).toList();
    wrongPool.shuffle();
    choices.addAll(wrongPool.take(3));
    choices.shuffle();

    setState(() {
      _choices = choices;
      _isAnswered = false;
      _selectedAnswer = null;
      _showOverlay = false;
      _overlayOpacity = 0.0;
      _overlayScale = 0.0;
    });
  }

  Future<void> _checkAnswer(String selected) async {
    setState(() {
      _isAnswered = true;
      _selectedAnswer = selected;
    });

    final isCorrect = (selected == _correctAnswer);

    // DB更新用のJudge
    Judge newJudge;

    if (isCorrect) {
      _rightAnswerCount++;
      _consecutiveCorrectAnswers++;
      if (_consecutiveCorrectAnswers > _maxConsecutiveCorrect) {
        _maxConsecutiveCorrect = _consecutiveCorrectAnswers;
      }
      newJudge = Judge.correct;
      await _audioPlayer.play(AssetSource('sounds/correct.mp3'));
    } else {
      _consecutiveCorrectAnswers = 0; // 連続正解リセット
      newJudge = Judge.wrong;
      await _audioPlayer.play(AssetSource('sounds/wrong.mp3'));
    }

    // DB更新 (Java: updateJudge)
    final currentQuiz = _quizList[_currentQuizIndex];
    if (currentQuiz.id != null) {
      // 1. データベースを更新（非同期）
      await DatabaseHelper.instance.updateJudge(currentQuiz.id!, newJudge);

      // 2. メモリ上のオブジェクトも更新
      // これにより、後に ResultScreen や ListScreen へ渡されるリスト内の Judge が最新になります
      setState(() {
        currentQuiz.judge = newJudge;
      });
    }

    // 演出開始
    setState(() {
      _showOverlay = true;
      _overlayOpacity = 0.7;
      _overlayScale = 1.0;
    });

    // 演出表示後に次の問題へ
    // 固定値 (2000など) ではなく、設定から読み込んだ変数を使う
    int delayTime = isCorrect ? _delayCorrect : _delayWrong;

    Future.delayed(Duration(milliseconds: delayTime), () {
      if (mounted) {
        _currentQuizIndex++;
        _showNextQuiz();
      }
    });
  }

  Future<void> _navigateToResult() async {
    // 1. 全データを取得
    final allCapitals = await DatabaseHelper.instance.getAllCapitals();

    // 2. 「現在の設定（地域 ＋ 選択されたパラメータ）」に一致するものが残っているか判定
    final remainingQuizzes = allCapitals.where((c) {
      // 【修正ポイント】地域フィルタを考慮に入れる
      bool matchesRegion = (_targetRegion == "すべて" || c.area == _targetRegion);
      // 未学習・苦手などのパラメータ一致
      bool matchesParam = widget.params.contains(c.judge.id.toString());

      return matchesRegion && matchesParam;
    }).toList();

    // 次の問題セットがあるかどうか
    bool isNextAvailable = remainingQuizzes.isNotEmpty;

    if (!mounted) return;

    // 2. 結果画面へ遷移
    final bool? shouldReset = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (context) => ResultScreen(
          score: _rightAnswerCount,
          total: _quizList.length,
          consecutiveCorrect: _maxConsecutiveCorrect,
          quizList: List.from(_quizList), // 安全のためコピーを渡す
          isNextAvailable: isNextAvailable,
        ),
      ),
    );

    if (shouldReset == true && mounted) {
      _resetQuiz();
    }
  }

  // クイズを最初からやり直すためのヘルパーメソッド
  void _resetQuiz() {
    setState(() {
      _currentQuizIndex = 0;
      _rightAnswerCount = 0;
      _consecutiveCorrectAnswers = 0;
      _maxConsecutiveCorrect = 0;
      _isLoading = true;
    });
    _prepareQuiz(); // データの読み込み直しから実行
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // 1. 進行度
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 24),
              child: Text(
                "${_currentQuizIndex + 1} / ${_quizList.length}",
                style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
            ),

            // 2. 問題文エリア ＋ 〇×画像
            Expanded(
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Text(
                      _question,
                      style: const TextStyle(fontSize: 30, fontWeight: FontWeight.bold),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  if (_showOverlay)
                    IgnorePointer(
                      child: AnimatedOpacity(
                        opacity: _overlayOpacity,
                        duration: const Duration(milliseconds: 400),
                        child: AnimatedScale(
                          scale: _overlayScale,
                          duration: const Duration(milliseconds: 400),
                          curve: Curves.easeOutBack,
                          child: Image.asset(
                            _selectedAnswer == _correctAnswer
                                ? 'assets/images/correct.png'
                                : 'assets/images/wrong.png',
                            width: 280,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),

            // 3. 選択肢ボタン
            ..._choices.map((text) => _buildAnswerButton(text)),

            const SizedBox(height: 32),
            // 4. アダプティブバナー
            const MyAdBanner(),
          ],
        ),
      ),
    );
  }

  Widget _buildAnswerButton(String text) {
    final colorScheme = Theme.of(context).colorScheme;
    Color bgColor;

    if (_isAnswered) {
      if (text == _correctAnswer) {
        bgColor = Colors.green;
      } else if (text == _selectedAnswer) {
        bgColor = colorScheme.secondary;
      } else {
        bgColor = Colors.grey.shade400;
      }
    } else {
      bgColor = colorScheme.primary;
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 30),
      child: SizedBox(
        width: double.infinity,
        height: 56,
        child: FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: bgColor,
            disabledBackgroundColor: bgColor,
            disabledForegroundColor: Colors.white,
            shape: const StadiumBorder(),
          ),
          onPressed: _isAnswered ? null : () => _checkAnswer(text),
          child: Text(
            text,
            style: const TextStyle(fontSize: 18),
            maxLines: 1,
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    super.dispose();
  }
}