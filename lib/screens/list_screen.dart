import 'package:flutter/material.dart';
import '../models/capital.dart';
import '../models/judge.dart';

class ListScreen extends StatefulWidget {
  final List<Capital> capitalList; // ResultScreen から受け取るリスト

  const ListScreen({super.key, required this.capitalList});

  @override
  State<ListScreen> createState() => _ListScreenState();
}

class _ListScreenState extends State<ListScreen> {
  List<Capital> _filteredList = [];
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    // 初期状態は全件表示
    _filteredList = List.from(widget.capitalList);
  }

  // Java版のひらがな→カタカナ変換処理を完全再現
  String _toKatakana(String s) {
    return s.runes.map((int rune) {
      // ひらがなの範囲（あ〜ん: 0x3041〜0x3096）
      if (rune >= 0x3041 && rune <= 0x3096) {
        return String.fromCharCode(rune + 0x0060); // カタカナへシフト
      }
      return String.fromCharCode(rune);
    }).join();
  }

  // 検索フィルタリング処理
  void _filterList(String newText) {
    String query = _toKatakana(newText).toLowerCase();
    List<Capital> filtered = widget.capitalList.where((item) {
      String target = _toKatakana(item.question).toLowerCase();
      return target.contains(query);
    }).toList();

    setState(() {
      _filteredList = filtered;
    });
  }

  // 正誤アイコンの生成 (Java版の switch文 相当)
  Widget _buildJudgeIcon(Judge judge) {
    // もし assets に correct_small.png などを用意している場合は、
    // Image.asset('assets/images/correct_small.png', width: 24) のように書き換えてください。
    // 今回は標準アイコンで代用しています。
    switch (judge) {
      case Judge.correct:
        return const Icon(Icons.circle_outlined, color: Colors.green, size: 28);
      case Judge.wrong:
        return const Icon(Icons.close, color: Colors.red, size: 28);
      case Judge.yet:
      default:
        return const SizedBox(width: 28, height: 28); // 空白
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("単語帳"),
      ),
      body: SafeArea(
        child: Column(
          children: [
            // 1. 検索バー (SearchView 相当)
            Padding(
              padding: const EdgeInsets.all(12.0),
              child: TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  labelText: "国名で検索",
                  prefixIcon: const Icon(Icons.search),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  suffixIcon: _searchController.text.isNotEmpty
                      ? IconButton(
                    icon: const Icon(Icons.clear),
                    onPressed: () {
                      _searchController.clear();
                      _filterList("");
                    },
                  )
                      : null,
                ),
                onChanged: _filterList,
              ),
            ),

            // 2. リスト表示エリア (RecyclerView 相当)
            Expanded(
              child: _filteredList.isEmpty
                  ? const Center(
                child: Text(
                  "検索結果が見つかりませんでした",
                  style: TextStyle(fontSize: 16, color: Colors.grey),
                ),
              )
                  : ListView.builder(
                itemCount: _filteredList.length,
                itemBuilder: (context, index) {
                  final item = _filteredList[index];
                  // list_item.xml の CardView 相当
                  return Card(
                    margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    elevation: 2,
                    child: InkWell(
                      onTap: () {
                        // Java版の onItemClick + MyDialogFragment のロジックを再現
                        showDialog(
                          context: context,
                          builder: (BuildContext context) {
                            return AlertDialog(
                              title: Text(item.question), // args.putString("title", capital.getQuestion()) 相当
                              content: Text(item.detail),   // args.putString("message", capital.getDetail()) 相当
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.pop(context),
                                  child: const Text("OK"), // .setPositiveButton("OK", ...) 相当
                                ),
                              ],
                            );
                          },
                        );
                      },
                      child: Padding(
                        padding: const EdgeInsets.all(12.0),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // 左側：問題文と答え
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    item.question,
                                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    item.answer,
                                    style: const TextStyle(fontSize: 15),
                                  ),
                                ],
                              ),
                            ),
                            // 右側：エリア（タグ）と正誤アイコン
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  item.area,
                                  style: const TextStyle(fontSize: 14, color: Colors.grey),
                                ),
                                const SizedBox(height: 8),
                                _buildJudgeIcon(item.judge),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),

            // 3. 戻るボタン (bun_return 相当)
            // 戻るボタンは消去済み
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }
}