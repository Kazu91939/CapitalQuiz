import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart'; // 追加

class SettingScreen extends StatefulWidget {
  const SettingScreen({super.key});

  @override
  State<SettingScreen> createState() => _SettingScreenState();
}

class _SettingScreenState extends State<SettingScreen> {
  // --- 設定値の初期値 ---
  String _questionCount = "10";
  String _delayCorrect = "750";
  String _delayWrong = "2000";
  String _region = "すべて";

  // --- 選択肢の定義 ---
  final Map<String, String> _questionItems = {
    "10": "10問", "20": "20問", "30": "30問", "40": "40問", "50": "50問",
    "60": "60問", "70": "70問", "80": "80問", "90": "90問", "100": "100問",
  };
  final Map<String, String> _delayCorrectItems = {
    "500": "0.5秒",
    "750": "0.75秒（標準）",
    "1000": "1秒",
    "1250": "1.25秒",
    "1500": "1.5秒",
  };
  final Map<String, String> _delayWrongItems = {
    "1000": "1秒",
    "1500": "1.5秒",
    "2000": "2秒（標準）",
    "2500": "2.5秒",
    "3000": "3秒",
    "3500": "3.5秒",
    "4000": "4秒",
    "4500": "4.5秒",
    "5000": "5秒"
  };
  final List<String> _regionItems = [
    "すべて",
    "アジア",
    "ヨーロッパ",
    "アフリカ",
    "北米",
    "南米",
    "オセアニア"
  ];

  @override
  void initState() {
    super.initState();
    _loadSettings(); // 画面起動時に読み込む
  }

  // SharedPreferencesから読み込む
  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _questionCount = prefs.getString('question_items') ?? "10";
      _delayCorrect = prefs.getString('delay_correct') ?? "750";
      _delayWrong = prefs.getString('delay_wrong') ?? "2000";
      _region = prefs.getString('region') ?? "すべて";
    });
  }

  // SharedPreferencesに保存する
  Future<void> _saveSetting(String key, String value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(key, value);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('設定')),
      body: ListView(
        children: [
          const _SectionHeader(title: 'クイズの構成'),
          _buildDropdownTile(
            title: "一回に学習する問題数",
            icon: Icons.format_list_numbered,
            value: _questionCount,
            items: _questionItems,
            onChanged: (val) {
              if (val != null) {
                setState(() => _questionCount = val);
                _saveSetting('question_items', val);
              }
            },
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.public),
            title: const Text('出題地域'),
            subtitle: const Text('特定の大陸に絞って学習します'),
            trailing: DropdownButton<String>(
              value: _region,
              underline: const SizedBox(),
              items: _regionItems.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
              onChanged: (val) {
                if (val != null) {
                  setState(() => _region = val);
                  _saveSetting('region', val);
                }
              },
            ),
          ),
          const Divider(),
          const _SectionHeader(title: '解答時のウェイト'),
          _buildDropdownTile(
            title: "正解時の待ち時間",
            icon: Icons.timer_outlined,
            value: _delayCorrect,
            items: _delayCorrectItems,
            onChanged: (val) {
              if (val != null) {
                setState(() => _delayCorrect = val);
                _saveSetting('delay_correct', val);
              }
            },
          ),
          const Divider(),
          _buildDropdownTile(
            title: "不正解時の待ち時間",
            icon: Icons.history_toggle_off,
            value: _delayWrong,
            items: _delayWrongItems,
            onChanged: (val) {
              if (val != null) {
                setState(() => _delayWrong = val);
                _saveSetting('delay_wrong', val);
              }
            },
          ),
          const Divider(),
        ],
      ),
    );
  }


  Widget _buildDropdownTile({
    required String title,
    required IconData icon,
    required String value,
    required Map<String, String> items,
    required ValueChanged<String?> onChanged,
  }) {
    return ListTile(
      leading: Icon(icon),
      title: Text(title),
      trailing: DropdownButton<String>(
        value: value,
        underline: const SizedBox(),
        items: items.entries.map((e) => DropdownMenuItem(value: e.key, child: Text(e.value))).toList(),
        onChanged: onChanged,
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader({required this.title});
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
      child: Text(title, style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Theme.of(context).colorScheme.primary)),
    );
  }
}