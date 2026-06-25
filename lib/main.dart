import 'package:flutter/material.dart';
import 'login_screen.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import 'package:intl/intl.dart';

// ==========================================
// メインエントリポイント
// ==========================================
void main() {
  runApp(const MyApp());
}

// ==========================================
// アプリケーションのルートウィジェット
// ==========================================
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        // ChatProviderをアプリ全体で使えるように提供
        ChangeNotifierProvider(create: (_) => ChatProvider()),
      ],
      child: MaterialApp(
        title: '簡易連絡',
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.green),
          useMaterial3: true,
        ),
        // トップページとしてユーザー一覧画面を設定
        home: const LoginScreen(
          appName: '簡易連絡',
          originalHome: UserListScreen(),
        ),
      ),
    );
  }
}

// ==========================================
// モデルクラス定義 (データの型を決める部品)
// ==========================================

/// 送信者のタイプ（メッセージを送ったのが「回答者」か「質問者」かを区別します）
enum SenderType {
  respondent, // 回答者 (例: 患者さん、学生さんなど)
  questioner, // 質問者 (例: 先生、看護師さんなど)
}

/// チャットメッセージ一つ分のデータを保持するクラス
class Message {
  final String id; // メッセージを一意に識別するためのID
  final String text; // メッセージの本文
  final SenderType senderType; // 送信者のタイプ
  final DateTime timestamp; // 送信された時間
  final List<String>? options; // 質問メッセージの場合に表示する回答の選択肢
  final String? selectedOption; // すでに選択された回答がある場合に保持

  Message({
    required this.id,
    required this.text,
    required this.senderType,
    required this.timestamp,
    this.options,
    this.selectedOption,
  });

  // メッセージの一部のデータだけを書き換えた新しいオブジェクトを作るためのメソッド
  // (Flutterではデータを直接書き換えず、新しいデータを作って差し替えるのが一般的です)
  Message copyWith({
    String? id,
    String? text,
    SenderType? senderType,
    DateTime? timestamp,
    List<String>? options,
    String? selectedOption,
  }) {
    return Message(
      id: id ?? this.id,
      text: text ?? this.text,
      senderType: senderType ?? this.senderType,
      timestamp: timestamp ?? this.timestamp,
      options: options ?? this.options,
      selectedOption: selectedOption ?? this.selectedOption,
    );
  }
}

/// 回答者が使う「定型文（絵文字とセット）」のデータ
class CannedResponse {
  final String id;
  final String icon; // 表示する絵文字 (例: "👍")
  final String text; // 実際に送信されるテキスト (例: "はい")
  final String category; // 将来的にジャンル分けする場合に使用

  CannedResponse({
    required this.id,
    required this.icon,
    required this.text,
    this.category = 'General',
  });
}

/// 質問者が使う「よく使う質問」のデータ
class SavedQuestion {
  final String id;
  final String text; // 質問の内容
  final List<String> options; // 相手に選んでもらう選択肢のリスト

  SavedQuestion({required this.id, required this.text, required this.options});
}

// ==========================================
// プロバイダー (アプリの「データ」と「状態」を管理する司令塔)
// ==========================================

/// アプリ全体のデータを一括管理し、変更があったら画面を更新させるクラス
/// `ChangeNotifier` を継承することで、`notifyListeners()` を呼んだ時に画面を再描画できます。
class ChatProvider with ChangeNotifier {
  // メッセージリスト (やり取りした記録)
  final List<Message> _messages = [];

  // 定型文リスト (回答者がボタンで即送れる文言)
  final List<CannedResponse> _cannedResponses = [
    CannedResponse(id: '1', icon: '👍', text: 'はい'),
    CannedResponse(id: '2', icon: '👎', text: 'いいえ'),
    CannedResponse(id: '3', icon: '🤒', text: '少し体調が悪いです'),
    CannedResponse(id: '4', icon: '🚽', text: 'トイレに行きたいです'),
    CannedResponse(id: '5', icon: '💧', text: '水が飲みたいです'),
    CannedResponse(id: '6', icon: '🙏', text: 'お願いします'),
    CannedResponse(id: '7', icon: '🙇', text: 'ありがとう'),
    CannedResponse(id: '8', icon: '👋', text: 'さようなら'),
  ];

  // 保存された質問リスト (質問者がボタンで即聞ける質問)
  final List<SavedQuestion> _savedQuestions = [
    SavedQuestion(
      id: '1',
      text: '体調が悪いですか？',
      options: ['はい', 'いいえ', '少し体調が悪い'],
    ),
  ];

  // 現在どちらのモードで入力しているか (デフォルトは回答者モード)
  SenderType _currentMode = SenderType.respondent;

  // 外部(UI)からデータを読み取るための「ゲッター」
  // リストを直接書き換えられないよう、コピーや変更不可な形で返します。
  List<Message> get messages => List.unmodifiable(_messages);
  List<CannedResponse> get cannedResponses =>
      List.unmodifiable(_cannedResponses);
  List<SavedQuestion> get savedQuestions => List.unmodifiable(_savedQuestions);
  SenderType get currentMode => _currentMode;

  /// 回答者モードと質問者モードを切り替えます
  void toggleMode() {
    _currentMode =
        _currentMode == SenderType.respondent
            ? SenderType.questioner
            : SenderType.respondent;
    notifyListeners(); // 画面に「モードが変わったよ！」と教えて再描画させます
  }

  /// 新しいメッセージを送信(リストに追加)します
  /// [text] 送信する本文, [options] 質問の場合の選択肢
  void sendMessage(String text, {List<String>? options}) {
    final message = Message(
      id: const Uuid().v4(), // 重複しないユニークなIDを自動生成
      text: text,
      senderType: _currentMode,
      timestamp: DateTime.now(),
      options: options,
    );
    _messages.add(message);
    notifyListeners(); // リストが増えたので画面を更新します
  }

  /// 質問の選択肢(はい/いいえ等)がクリックされた時の処理
  /// 質問者のメッセージに「選ばれた答え」を書き込みつつ、回答者のメッセージとして送信します
  void selectOption(String messageId, String option) {
    final index = _messages.indexWhere((m) => m.id == messageId);
    if (index != -1) {
      // 1. 元の質問メッセージを「回答済み」に更新
      _messages[index] = _messages[index].copyWith(selectedOption: option);

      // 2. 回答者の返信として新しいメッセージを追加
      final responseMessage = Message(
        id: const Uuid().v4(),
        text: option,
        senderType: SenderType.respondent,
        timestamp: DateTime.now(),
      );
      _messages.add(responseMessage);

      notifyListeners();
    }
  }

  /// 新しい定型文(絵文字付き)を登録します
  void addCannedResponse(String icon, String text) {
    final newResponse = CannedResponse(
      id: const Uuid().v4(),
      icon: icon,
      text: text,
    );
    _cannedResponses.add(newResponse);
    notifyListeners();
  }

  /// 登録済みの定型文を削除します
  void removeCannedResponse(String id) {
    _cannedResponses.removeWhere((r) => r.id == id);
    notifyListeners();
  }

  /// 質問(テンプレート)を新規保存します
  void addSavedQuestion(String text, List<String> options) {
    final newQuestion = SavedQuestion(
      id: const Uuid().v4(),
      text: text,
      options: options,
    );
    _savedQuestions.add(newQuestion);
    notifyListeners();
  }

  /// 保存されている質問を削除します
  void removeSavedQuestion(String id) {
    _savedQuestions.removeWhere((q) => q.id == id);
    notifyListeners();
  }

  /// 既存の保存されている質問を編集(上書き)します
  void updateSavedQuestion(String id, String text, List<String> options) {
    final index = _savedQuestions.indexWhere((q) => q.id == id);
    if (index != -1) {
      _savedQuestions[index] = SavedQuestion(
        id: id,
        text: text,
        options: options,
      );
      notifyListeners();
    }
  }
}

// ==========================================
// 画面（Screens）
// ==========================================

// ==========================================
// 画面（Screens）(アプリの各ページ)
// ==========================================

/// ユーザー一覧画面（アプリを起動して最初に表示される「表紙」のような画面）
class UserListScreen extends StatelessWidget {
  const UserListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // 表示するためのダミーデータ（本来はサーバーなどから取得します）
    final users = [
      {
        'name': '田中 太郎',
        'message': '今日は天気が良いですね。散歩に行きたいです。',
        'time': DateTime.now().subtract(const Duration(minutes: 5)),
      },
      {
        'name': '佐藤 花子',
        'message': 'ありがとうございます。助かりました。',
        'time': DateTime.now().subtract(const Duration(minutes: 15)),
      },
      {
        'name': '鈴木 一郎',
        'message': '体調が少し悪いです。休憩したいです。',
        'time': DateTime.now().subtract(const Duration(hours: 1)),
      },
      {
        'name': '高橋 美咲',
        'message': 'はい、わかりました。よろしくお願いします。',
        'time': DateTime.now().subtract(const Duration(hours: 2)),
      },
    ];

    final timeFormat = DateFormat('HH:mm');

    return Scaffold(
      appBar: AppBar(
        title: const Text('ユーザー一覧'),
        backgroundColor: Colors.white,
      ),
      body: Container(
        decoration: const BoxDecoration(
          // 背景にピンク系のグラデーションをかけて柔らかい雰囲気にします
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFFFFFFF), Color(0xFFFFBFDF)],
          ),
        ),
        child: ListView.builder(
          itemCount: users.length,
          itemBuilder: (context, index) {
            final user = users[index];
            final message = user['message'] as String;
            // メッセージが長すぎる場合は、28文字で切って「…」を付け足します
            final displayMessage =
                message.length > 28 ? '${message.substring(0, 28)}…' : message;

            return Card(
              color: Colors.white,
              margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              elevation: 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: ListTile(
                contentPadding: const EdgeInsets.all(16),
                leading: CircleAvatar(
                  backgroundColor: Colors.blue[100],
                  child: Text(
                    (user['name'] as String).substring(0, 1),
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.blue,
                    ),
                  ),
                ),
                title: Text(
                  user['name'] as String,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Padding(
                  padding: const EdgeInsets.only(top: 4.0),
                  child: Text(
                    displayMessage,
                    style: const TextStyle(color: Colors.black87),
                  ),
                ),
                trailing: Text(
                  timeFormat.format(user['time'] as DateTime),
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),
                onTap: () {
                  // カードをタップしたら個別チャット画面（ChatScreen）に切り替えます
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const ChatScreen()),
                  );
                },
              ),
            );
          },
        ),
      ),
    );
  }
}

/// メッセージのやり取りを行うメイン画面
class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  // メッセージリストのスクロールを制御するためのコントローラー
  final ScrollController _scrollController = ScrollController();
  // 前回のメッセージ数を記録 (新しいメッセージが来たらスクロールするため)
  int _previousMessageCount = 0;

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  /// 常に最新のメッセージが見えるよう、一番下までスクロールさせます
  void _scrollToBottom() {
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    // 現在のモード(回答者/質問者)とメッセージリストを監視します
    final currentMode = context.select((ChatProvider p) => p.currentMode);
    final messages = context.watch<ChatProvider>().messages;

    // 新しいメッセージが追加されたら、画面描画の直後に一番下までスクロールします
    if (messages.length > _previousMessageCount) {
      _previousMessageCount = messages.length;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _scrollToBottom();
      });
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('簡易連絡'),
        backgroundColor: Colors.white,
        actions: [
          // 画面右上のモード切り替えスイッチ
          Row(
            children: [
              Text(
                currentMode == SenderType.respondent ? '回答者' : '質問者',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                ),
              ),
              Switch(
                value: currentMode == SenderType.questioner,
                onChanged: (_) {
                  context.read<ChatProvider>().toggleMode();
                },
                activeThumbColor: Colors.blue,
                inactiveThumbColor: Colors.green,
                inactiveTrackColor: Colors.green[100],
              ),
            ],
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Container(
        decoration: const BoxDecoration(
          // 背景を綺麗なグラデーションにします
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFFFFFFF), Color(0xFFFFBFDF)],
          ),
        ),
        child: LayoutBuilder(
          builder: (context, constraints) {
            // キーボード表示時に画面が潰れないよう、メッセージエリアの高さを動的に決めます
            // 少なくとも画面の6割程度はメッセージが見えるように計算しています
            final messageListHeight = (constraints.maxHeight * 0.6).clamp(
              300.0,
              600.0,
            );

            return SingleChildScrollView(
              // メッセージと入力欄を一つのスクロールエリアにまとめます
              child: Column(
                children: [
                  // --- 1. メッセージ表示エリア ---
                  SizedBox(
                    height: messageListHeight,
                    child: ListView.builder(
                      controller: _scrollController,
                      padding: const EdgeInsets.all(16),
                      itemCount: messages.length,
                      itemBuilder: (context, index) {
                        return ChatBubble(message: messages[index]);
                      },
                    ),
                  ),
                  const Divider(height: 1),
                  // --- 2. 各モードに応じた入力エリア ---
                  currentMode == SenderType.respondent
                      ? const RespondentInput()
                      : const QuestionerInput(),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

/// 質問者が管理している「保存された質問のひな形」を一覧で見る画面
class QuestionListScreen extends StatelessWidget {
  const QuestionListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Providerを使って保存済みの質問データを取得します
    final savedQuestions = context.watch<ChatProvider>().savedQuestions;

    return Scaffold(
      appBar: AppBar(title: const Text('質問一覧'), backgroundColor: Colors.white),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFFFFFFF), Color(0xFFFFBFDF)],
          ),
        ),
        child: Column(
          children: [
            // --- 新しく質問を作るためのボタン ---
            Container(
              padding: const EdgeInsets.all(16),
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const CreateQuestionScreen(),
                    ),
                  );
                },
                icon: const Icon(Icons.add),
                label: const Text('新規作成'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  elevation: 2,
                ),
              ),
            ),
            const Divider(height: 1),
            // --- 保存されている質問を一枚ずつのカードにして表示します ---
            Expanded(
              child:
                  savedQuestions.isEmpty
                      ? const Center(
                        child: Text(
                          '保存された質問がありません',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Colors.grey),
                        ),
                      )
                      : ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: savedQuestions.length,
                        itemBuilder: (context, index) {
                          final question = savedQuestions[index];
                          return Card(
                            margin: const EdgeInsets.only(bottom: 12),
                            child: Padding(
                              padding: const EdgeInsets.all(16.0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    question.text,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  // 選択肢をタグ(Chip)のように並べます
                                  Wrap(
                                    spacing: 8,
                                    runSpacing: 8,
                                    children:
                                        question.options
                                            .map(
                                              (option) => Chip(
                                                label: Text(option),
                                                visualDensity:
                                                    VisualDensity.compact,
                                              ),
                                            )
                                            .toList(),
                                  ),
                                  const SizedBox(height: 8),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.end,
                                    children: [
                                      TextButton.icon(
                                        onPressed: () {
                                          Navigator.push(
                                            context,
                                            MaterialPageRoute(
                                              builder:
                                                  (context) =>
                                                      EditQuestionScreen(
                                                        question: question,
                                                      ),
                                            ),
                                          );
                                        },
                                        icon: const Icon(Icons.edit, size: 18),
                                        label: const Text('編集'),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
            ),
          ],
        ),
      ),
    );
  }
}

/// 新しく質問のひな形を作成する画面
class CreateQuestionScreen extends StatefulWidget {
  const CreateQuestionScreen({super.key});

  @override
  State<CreateQuestionScreen> createState() => _CreateQuestionScreenState();
}

class _CreateQuestionScreenState extends State<CreateQuestionScreen> {
  // 質問本文と選択肢の内容を管理するコントローラー
  final TextEditingController _questionController = TextEditingController();
  final List<TextEditingController> _optionControllers = [
    TextEditingController(text: 'はい'),
    TextEditingController(text: 'いいえ'),
  ];

  /// 選択肢の入力欄を一つ増やします
  void _addOption() {
    setState(() {
      _optionControllers.add(TextEditingController());
    });
  }

  /// 入力された内容を検証して、問題なければProviderに保存します
  void _saveQuestion() {
    // 質問が空っぽならエラー
    if (_questionController.text.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('質問内容を入力してください')));
      return;
    }

    // 空っぽの選択肢を除外したリストを作成
    final options =
        _optionControllers
            .map((c) => c.text.trim())
            .where((t) => t.isNotEmpty)
            .toList();

    // 選択肢が一つもなければエラー
    if (options.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('少なくとも1つの選択肢を入力してください')));
      return;
    }

    // Providerにデータを送って保存
    context.read<ChatProvider>().addSavedQuestion(
      _questionController.text,
      options,
    );
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('質問を保存しました')));

    Navigator.pop(context); // 前の画面（一覧）に戻る
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('質問を作成'), backgroundColor: Colors.white),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFFFFFFF), Color(0xFFFFBFDF)],
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // 質問本文の入力
              TextField(
                controller: _questionController,
                decoration: const InputDecoration(
                  labelText: '質問内容 (例: 体調が悪いですか？)',
                  border: OutlineInputBorder(),
                  fillColor: Colors.white,
                  filled: true,
                ),
                maxLines: 2,
              ),
              const SizedBox(height: 16),
              const Text(
                '回答の選択肢:',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              const SizedBox(height: 8),
              // 選択肢の入力欄を動的にリスト表示
              Expanded(
                child: ListView.builder(
                  itemCount: _optionControllers.length + 1,
                  itemBuilder: (context, index) {
                    // 最後は「＋追加」ボタン
                    if (index == _optionControllers.length) {
                      return Padding(
                        padding: const EdgeInsets.only(top: 8.0),
                        child: OutlinedButton.icon(
                          onPressed: _addOption,
                          icon: const Icon(Icons.add),
                          label: const Text('選択肢を追加'),
                        ),
                      );
                    }
                    // 各選択肢の入力欄と削除ボタン
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8.0),
                      child: Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _optionControllers[index],
                              decoration: InputDecoration(
                                labelText: '選択肢 ${index + 1}',
                                border: const OutlineInputBorder(),
                                fillColor: Colors.white,
                                filled: true,
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 8,
                                ),
                              ),
                            ),
                          ),
                          IconButton(
                            icon: const Icon(
                              Icons.remove_circle_outline,
                              color: Colors.red,
                            ),
                            onPressed: () {
                              if (_optionControllers.length > 1) {
                                setState(() {
                                  _optionControllers[index].dispose();
                                  _optionControllers.removeAt(index);
                                });
                              }
                            },
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: _saveQuestion,
                icon: const Icon(Icons.save, size: 20),
                label: const Text(
                  '質問を保存',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  elevation: 3,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _questionController.dispose();
    for (var controller in _optionControllers) {
      controller.dispose();
    }
    super.dispose();
  }
}

/// 既存の質問テンプレートを編集する画面
class EditQuestionScreen extends StatefulWidget {
  final SavedQuestion question; // 編集対象の質問データ

  const EditQuestionScreen({super.key, required this.question});

  @override
  State<EditQuestionScreen> createState() => _EditQuestionScreenState();
}

class _EditQuestionScreenState extends State<EditQuestionScreen> {
  late TextEditingController _questionController;
  late List<TextEditingController> _optionControllers;

  @override
  void initState() {
    super.initState();
    // 編集前のデータを初期値としてコントローラーにセットします
    _questionController = TextEditingController(text: widget.question.text);
    _optionControllers =
        widget.question.options
            .map((option) => TextEditingController(text: option))
            .toList();
  }

  void _addOption() {
    setState(() {
      _optionControllers.add(TextEditingController());
    });
  }

  /// 編集内容を保存(更新)します
  void _updateQuestion() {
    if (_questionController.text.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('質問内容を入力してください')));
      return;
    }

    final options =
        _optionControllers
            .map((c) => c.text.trim())
            .where((t) => t.isNotEmpty)
            .toList();

    if (options.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('少なくとも1つの選択肢を入力してください')));
      return;
    }

    // Providerの `updateSavedQuestion` を呼んでデータを書き換えます
    context.read<ChatProvider>().updateSavedQuestion(
      widget.question.id,
      _questionController.text,
      options,
    );
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('質問を更新しました')));

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('質問を編集'), backgroundColor: Colors.white),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFFFFFFF), Color(0xFFFFBFDF)],
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextField(
                controller: _questionController,
                decoration: const InputDecoration(
                  labelText: '質問内容',
                  border: OutlineInputBorder(),
                  fillColor: Colors.white,
                  filled: true,
                ),
                maxLines: 2,
              ),
              const SizedBox(height: 16),
              const Text(
                '回答の選択肢:',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: ListView.builder(
                  itemCount: _optionControllers.length + 1,
                  itemBuilder: (context, index) {
                    if (index == _optionControllers.length) {
                      return Padding(
                        padding: const EdgeInsets.only(top: 8.0),
                        child: OutlinedButton.icon(
                          onPressed: _addOption,
                          icon: const Icon(Icons.add),
                          label: const Text('選択肢を追加'),
                        ),
                      );
                    }
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8.0),
                      child: Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _optionControllers[index],
                              decoration: InputDecoration(
                                labelText: '選択肢 ${index + 1}',
                                border: const OutlineInputBorder(),
                                fillColor: Colors.white,
                                filled: true,
                              ),
                            ),
                          ),
                          IconButton(
                            icon: const Icon(
                              Icons.remove_circle_outline,
                              color: Colors.red,
                            ),
                            onPressed: () {
                              if (_optionControllers.length > 1) {
                                setState(() {
                                  _optionControllers[index].dispose();
                                  _optionControllers.removeAt(index);
                                });
                              }
                            },
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: _updateQuestion,
                icon: const Icon(Icons.save, size: 20),
                label: const Text(
                  '質問を更新',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  elevation: 3,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _questionController.dispose();
    for (var controller in _optionControllers) {
      controller.dispose();
    }
    super.dispose();
  }
}

/// 回答者が使う「定型文（絵文字ボタン）」を追加・削除する画面
class EditCannedResponseScreen extends StatefulWidget {
  const EditCannedResponseScreen({super.key});

  @override
  State<EditCannedResponseScreen> createState() =>
      _EditCannedResponseScreenState();
}

class _EditCannedResponseScreenState extends State<EditCannedResponseScreen> {
  final TextEditingController _iconController = TextEditingController();
  final TextEditingController _textController = TextEditingController();

  /// 新しい定型文を追加します
  void _addCannedResponse() {
    if (_iconController.text.isEmpty || _textController.text.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('絵文字とテキストを入力してください')));
      return;
    }

    context.read<ChatProvider>().addCannedResponse(
      _iconController.text,
      _textController.text,
    );

    _iconController.clear();
    _textController.clear();
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('定型文を追加しました')));
  }

  @override
  Widget build(BuildContext context) {
    // 現在登録されている定型文リストを監視
    final cannedResponses = context.watch<ChatProvider>().cannedResponses;

    return Scaffold(
      appBar: AppBar(
        title: const Text('定型文を編集'),
        backgroundColor: Colors.white,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFFFFFFF), Color(0xFFFFBFDF)],
          ),
        ),
        child: Column(
          children: [
            // --- 1. 新しいボタンを作るための入力エリア ---
            Container(
              color: Colors.blue[50],
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    '新しい定型文を追加',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      SizedBox(
                        width: 80,
                        child: TextField(
                          controller: _iconController,
                          decoration: const InputDecoration(
                            labelText: '絵文字',
                            border: OutlineInputBorder(),
                            fillColor: Colors.white,
                            filled: true,
                          ),
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontSize: 24),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextField(
                          controller: _textController,
                          decoration: const InputDecoration(
                            labelText: 'テキスト',
                            border: OutlineInputBorder(),
                            fillColor: Colors.white,
                            filled: true,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  ElevatedButton.icon(
                    onPressed: _addCannedResponse,
                    icon: const Icon(Icons.add),
                    label: const Text('追加'),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            // --- 2. 既存のボタン一覧。ゴミ箱アイコンで消せます ---
            Expanded(
              child: ListView.builder(
                itemCount: cannedResponses.length,
                itemBuilder: (context, index) {
                  final response = cannedResponses[index];
                  return ListTile(
                    leading: Text(
                      response.icon,
                      style: const TextStyle(fontSize: 32),
                    ),
                    title: Text(response.text),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red),
                      onPressed: () {
                        context.read<ChatProvider>().removeCannedResponse(
                          response.id,
                        );
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('定型文を削除しました')),
                        );
                      },
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _iconController.dispose();
    _textController.dispose();
    super.dispose();
  }
}

// ==========================================
// ウィジェット（Widgets）
// ==========================================

// ==========================================
// 共通で使う部品 (Widgets)
// ==========================================

/// チャットのあの一つ一つの「吹き出し」を作る部品
class ChatBubble extends StatelessWidget {
  final Message message;

  const ChatBubble({super.key, required this.message});

  @override
  Widget build(BuildContext context) {
    // 送信者がどちらかによって、右側に置くか左側に置くか、色をどうするかを決めます
    // 回答者 (自分) -> 右側 / 薄緑色
    // 質問者 (相手) -> 左側 / 白色
    final isRespondent = message.senderType == SenderType.respondent;
    final align =
        isRespondent ? CrossAxisAlignment.end : CrossAxisAlignment.start;
    final color = isRespondent ? Colors.lightGreen[100] : Colors.white;
    final timeFormat = DateFormat('HH:mm');

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
      child: Column(
        crossAxisAlignment: align,
        children: [
          // 吹き出し本体
          Container(
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withValues(alpha: 0.2),
                  spreadRadius: 1,
                  blurRadius: 2,
                  offset: const Offset(0, 1),
                ),
              ],
            ),
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(message.text, style: const TextStyle(fontSize: 16)),
                const SizedBox(height: 4),
                // 送信時刻を小さく表示
                Text(
                  timeFormat.format(message.timestamp),
                  style: TextStyle(fontSize: 10, color: Colors.grey[600]),
                ),
              ],
            ),
          ),
          // もし質問メッセージで回答の選択肢（ボタン）が付いていれば、その下に表示します
          if (message.options != null && message.options!.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 8.0),
              child: Wrap(
                spacing: 8.0,
                children:
                    message.options!.map((option) {
                      final isSelected = message.selectedOption == option;
                      return ElevatedButton(
                        onPressed:
                            message.selectedOption == null
                                ? () {
                                  // まだ回答していない時だけボタンを押せるようにします
                                  context.read<ChatProvider>().selectOption(
                                    message.id,
                                    option,
                                  );
                                }
                                : null, // 回答済みならボタンを押せなくします
                        style: ElevatedButton.styleFrom(
                          backgroundColor:
                              isSelected ? Colors.blueAccent : null,
                          foregroundColor: isSelected ? Colors.white : null,
                        ),
                        child: Text(option),
                      );
                    }).toList(),
              ),
            ),
        ],
      ),
    );
  }
}

/// 回答者が使う「入力欄 ＋ 絵文字ボタン」の一式
class RespondentInput extends StatefulWidget {
  const RespondentInput({super.key});

  @override
  State<RespondentInput> createState() => _RespondentInputState();
}

class _RespondentInputState extends State<RespondentInput> {
  // 入力された文字を管理するコントローラー
  final TextEditingController _textController = TextEditingController();

  /// メッセージを送信し、入力欄を空にします
  void _sendMessage() {
    if (_textController.text.trim().isEmpty) return;
    context.read<ChatProvider>().sendMessage(_textController.text.trim());
    _textController.clear();
  }

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // 登録されている定型文（絵文字ボタン）のリストを取得
    final cannedResponses = context.watch<ChatProvider>().cannedResponses;

    return Container(
      color: Colors.grey[100],
      padding: const EdgeInsets.all(8.0),
      child: Column(
        mainAxisSize: MainAxisSize.min, // 自分の内容に合わせて最低限の高さになります
        children: [
          // --- メッセージの自由入力欄 ---
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _textController,
                  decoration: InputDecoration(
                    hintText: '自由にメッセージを入力...',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(24),
                    ),
                    fillColor: Colors.white,
                    filled: true,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                  ),
                  onSubmitted: (_) => _sendMessage(),
                ),
              ),
              const SizedBox(width: 8),
              IconButton(
                onPressed: _sendMessage,
                icon: const Icon(Icons.send),
                style: IconButton.styleFrom(
                  backgroundColor: Colors.blue,
                  foregroundColor: Colors.white,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          // --- 絵文字ボタン（定型文）のグリッド表示 ---
          GridView.builder(
            // `shrinkWrap: true` にすることで、グリッドが持つ内容の高さまで広がります
            // `NeverScrollableScrollPhysics` で自分ではスクロールせず、親に任せます
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3, // 横に3つ並べる
              childAspectRatio: 1.5, // ボタンの横長具合
              crossAxisSpacing: 8,
              mainAxisSpacing: 8,
            ),
            itemCount: cannedResponses.length + 1, // ボタンの数（＋1は「追加」ボタン分）
            itemBuilder: (context, index) {
              // リストの最後に「＋追加」ボタンを置きます
              if (index == cannedResponses.length) {
                return ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue[50],
                    foregroundColor: Colors.blue,
                    elevation: 2,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const EditCannedResponseScreen(),
                      ),
                    );
                  },
                  child: const Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.add, size: 32),
                      Text('追加', style: TextStyle(fontSize: 12)),
                    ],
                  ),
                );
              }

              // それ以外は保存されている絵文字ボタン
              final response = cannedResponses[index];
              return ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: Colors.black,
                  elevation: 2,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: () {
                  // ボタンが押されたらその定型文を即送信
                  context.read<ChatProvider>().sendMessage(response.text);
                },
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(response.icon, style: const TextStyle(fontSize: 24)),
                    const SizedBox(height: 4),
                    Text(
                      response.text,
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 12),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

/// 質問者が使う「入力欄 ＋ 保存済み質問リスト」の一式
class QuestionerInput extends StatefulWidget {
  const QuestionerInput({super.key});

  @override
  State<QuestionerInput> createState() => _QuestionerInputState();
}

class _QuestionerInputState extends State<QuestionerInput> {
  final TextEditingController _textController = TextEditingController();

  void _sendMessage() {
    if (_textController.text.trim().isEmpty) return;
    context.read<ChatProvider>().sendMessage(_textController.text.trim());
    _textController.clear();
  }

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // 登録されている「よく使う質問（テンプレート）」のリストを取得
    final savedQuestions = context.watch<ChatProvider>().savedQuestions;

    return Container(
      color: Colors.grey[100],
      padding: const EdgeInsets.all(8.0),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // --- メッセージの自由入力欄 ---
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _textController,
                  decoration: InputDecoration(
                    hintText: '自由にメッセージを入力...',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(24),
                    ),
                    fillColor: Colors.white,
                    filled: true,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                  ),
                  onSubmitted: (_) => _sendMessage(),
                ),
              ),
              const SizedBox(width: 8),
              IconButton(
                onPressed: _sendMessage,
                icon: const Icon(Icons.send),
                style: IconButton.styleFrom(
                  backgroundColor: Colors.blue,
                  foregroundColor: Colors.white,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          // --- 補助機能：保存された質問リストへの見出しと追加ボタン ---
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'よく使う質問',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                  color: Colors.black54,
                ),
              ),
              IconButton(
                icon: const Icon(
                  Icons.add_circle,
                  color: Colors.blue,
                  size: 24,
                ),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const QuestionListScreen(),
                    ),
                  );
                },
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
              ),
            ],
          ),
          const Divider(height: 8),
          // --- 保存された質問のカードリスト ---
          savedQuestions.isEmpty
              ? const Center(
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: 20),
                  child: Text(
                    '保存された質問がありません',
                    style: TextStyle(color: Colors.grey, fontSize: 12),
                  ),
                ),
              )
              : ListView.builder(
                shrinkWrap: true, // リストの中身の高さまで広げる
                physics: const NeverScrollableScrollPhysics(), // 自分ではスクロールしない
                itemCount: savedQuestions.length,
                itemBuilder: (context, index) {
                  final question = savedQuestions[index];
                  return Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    elevation: 1,
                    child: Padding(
                      padding: const EdgeInsets.all(12.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            question.text,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                          const SizedBox(height: 8),
                          // 選択肢と「送信」ボタンを並べる
                          Wrap(
                            spacing: 6,
                            runSpacing: 4,
                            children: [
                              ...question.options.map(
                                (option) => Chip(
                                  label: Text(
                                    option,
                                    style: const TextStyle(fontSize: 10),
                                  ),
                                  visualDensity: VisualDensity.compact,
                                ),
                              ),
                              ElevatedButton.icon(
                                onPressed: () {
                                  // この質問テンプレートを使ってチャットを開始する
                                  context.read<ChatProvider>().sendMessage(
                                    question.text,
                                    options: question.options,
                                  );
                                },
                                icon: const Icon(Icons.send, size: 14),
                                label: const Text(
                                  '送信',
                                  style: TextStyle(fontSize: 11),
                                ),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.blue,
                                  foregroundColor: Colors.white,
                                  minimumSize: const Size(0, 28),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
        ],
      ),
    );
  }
}
