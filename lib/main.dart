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
          colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF52000A)),
          useMaterial3: true,
          appBarTheme: const AppBarTheme(
            backgroundColor: Colors.white,
            surfaceTintColor: Colors.white,
            foregroundColor: Color(0xFF1A1A1A),
            elevation: 0,
            toolbarHeight: 56.0,
            centerTitle: true,
            titleTextStyle: TextStyle(
              color: Color(0xFF1A1A1A),
              fontSize: 20.0,
              fontWeight: FontWeight.bold,
            ),
          ),
          elevatedButtonTheme: ElevatedButtonThemeData(
            style: ElevatedButton.styleFrom(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16.0),
              ),
              elevation: 2,
            ),
          ),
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
  final int? intensityPercent; // 感情強調バー使用時の強度（%）。null=強調バー未使用

  Message({
    required this.id,
    required this.text,
    required this.senderType,
    required this.timestamp,
    this.options,
    this.selectedOption,
    this.intensityPercent,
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
    int? intensityPercent,
  }) {
    return Message(
      id: id ?? this.id,
      text: text ?? this.text,
      senderType: senderType ?? this.senderType,
      timestamp: timestamp ?? this.timestamp,
      options: options ?? this.options,
      selectedOption: selectedOption ?? this.selectedOption,
      intensityPercent: intensityPercent ?? this.intensityPercent,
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
  void sendMessage(String text, {List<String>? options, int? intensityPercent}) {
    final message = Message(
      id: const Uuid().v4(), // 重複しないユニークなIDを自動生成
      text: text,
      senderType: _currentMode,
      timestamp: DateTime.now(),
      options: options,
      intensityPercent: intensityPercent,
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
// 画面共通ヘッダー（設定・使い方）
// ==========================================
Widget buildQuickChatUserHeader(BuildContext context) {
  return Padding(
    padding: const EdgeInsets.only(top: 12.0, left: 16.0, right: 16.0, bottom: 12.0),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        OutlinedButton.icon(
          onPressed: () {},
          style: OutlinedButton.styleFrom(
            backgroundColor: Colors.white,
            foregroundColor: const Color(0xFF52000A),
            side: BorderSide(color: const Color(0xFF52000A).withValues(alpha: 0.5)),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.0)),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          ),
          icon: const Icon(Icons.settings, size: 18),
          label: const Text('設定'),
        ),
        PopupMenuButton<String>(
          color: Colors.white,
          surfaceTintColor: Colors.white,
          onSelected: (String value) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                backgroundColor: const Color(0xFF52000A),
                content: Text('$value が選択されました', style: const TextStyle(color: Colors.white)),
                duration: const Duration(seconds: 2),
              ),
            );
          },
          itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
            const PopupMenuItem<String>(
              value: '使い方１',
              child: Text('使い方１', style: TextStyle(color: Color(0xFF52000A))),
            ),
            const PopupMenuItem<String>(
              value: '使い方２',
              child: Text('使い方２', style: TextStyle(color: Color(0xFF52000A))),
            ),
            const PopupMenuItem<String>(
              value: '使い方３',
              child: Text('使い方３', style: TextStyle(color: Color(0xFF52000A))),
            ),
          ],
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16.0),
              border: Border.all(color: const Color(0xFF52000A).withValues(alpha: 0.5)),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.help_outline, size: 18, color: Color(0xFF52000A)),
                SizedBox(width: 6),
                Text('使い方', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Color(0xFF52000A))),
                SizedBox(width: 4),
                Icon(Icons.arrow_drop_down, size: 18, color: Color(0xFF52000A)),
              ],
            ),
          ),
        ),
      ],
    ),
  );
}

// ==========================================
// 画面（Screens）(アプリの各ページ)
// ==========================================

/// 連絡先一覧画面（事業所単位で連絡先を表示する「表紙」のような画面）
class UserListScreen extends StatelessWidget {
  const UserListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // 連絡相手を作業・目的単位に設定したダミーデータ
    final facilities = [
      {
        'name': 'イラストの疑問',
        'message': '作業やイラストについての質問・疑問はこちら',
        'time': DateTime.now().subtract(const Duration(minutes: 5)),
        'icon': Icons.palette,
        'color': Colors.purple,
      },
      {
        'name': '相談窓口',
        'message': '悩みや相談ごとがあればこちらへどうぞ。',
        'time': DateTime.now().subtract(const Duration(hours: 1)),
        'icon': Icons.support_agent,
        'color': Colors.blue,
      },
      {
        'name': '緊急連絡',
        'message': '緊急時はこちらにご連絡ください。',
        'time': DateTime.now().subtract(const Duration(hours: 2)),
        'icon': Icons.emergency,
        'color': Colors.red,
      },
      {
        'name': '帰宅前',
        'message': '帰宅前の確認や連絡はこちらから行えます。',
        'time': DateTime.now().subtract(const Duration(minutes: 30)),
        'icon': Icons.home,
        'color': Colors.green,
      },
      {
        'name': '体調悪化時',
        'message': '気分が悪い、体調がすぐれないときはこちら。',
        'time': DateTime.now().subtract(const Duration(minutes: 15)),
        'icon': Icons.sick,
        'color': Colors.orange,
      },
    ];

    final timeFormat = DateFormat('HH:mm');

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => const LoginScreen(
                appName: '簡易連絡',
                originalHome: UserListScreen(),
              ),
            ),
          );
        }
      },
      child: Scaffold(
      appBar: AppBar(
        title: const Text(
          '簡易連絡',
          style: TextStyle(
            color: Color(0xFF1A1A1A),
            fontSize: 20.0,
            fontWeight: FontWeight.bold,
          ),
        ),
        toolbarHeight: 56.0,
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        foregroundColor: const Color(0xFF1A1A1A),
        elevation: 0,
        centerTitle: true,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFFFFFFF), Color(0xFFFFBFDF)],
          ),
        ),
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            // 「設定」「使い方」トップヘッダー (管理者カラー: #52000A) - スクロールで上に隠れる
            SliverToBoxAdapter(
              child: buildQuickChatUserHeader(context),
            ),
            SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  final facility = facilities[index];
                  final message = facility['message'] as String;
                  // メッセージが長すぎる場合は、28文字で切って「…」を付け足します
                  final displayMessage =
                      message.length > 28 ? '${message.substring(0, 28)}…' : message;
                  final iconData = facility['icon'] as IconData;
                  final iconColor = facility['color'] as MaterialColor;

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
                        backgroundColor: iconColor.withValues(alpha: 0.15),
                        child: Icon(
                          iconData,
                          color: iconColor,
                        ),
                      ),
                      title: Text(
                        facility['name'] as String,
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
                        timeFormat.format(facility['time'] as DateTime),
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
                childCount: facilities.length,
              ),
            ),
            const SliverToBoxAdapter(
              child: SizedBox(height: 24),
            ),
          ],
        ),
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
        title: const Text(
          '簡易連絡',
          style: TextStyle(
            color: Color(0xFF1A1A1A),
            fontSize: 20.0,
            fontWeight: FontWeight.bold,
          ),
        ),
        toolbarHeight: 56.0,
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        foregroundColor: const Color(0xFF1A1A1A),
        elevation: 0,
        centerTitle: true,
        actions: [
          // 画面右上のモード切り替えスイッチ
          Row(
            children: [
              Text(
                currentMode == SenderType.respondent ? '回答者' : '質問者',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                  color: Color(0xFF1A1A1A),
                ),
              ),
              Switch(
                value: currentMode == SenderType.questioner,
                onChanged: (_) {
                  context.read<ChatProvider>().toggleMode();
                },
                activeThumbColor: const Color(0xFF52000A),
                inactiveThumbColor: Colors.grey,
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
        child: Column(
          children: [
            // --- 1. メッセージ表示エリア (入力エリアの伸縮に合わせて上部領域が動的に伸び縮み) ---
            Expanded(
              child: ListView.builder(
                controller: _scrollController,
                padding: const EdgeInsets.only(top: 0.0, left: 16.0, right: 16.0, bottom: 16.0),
                itemCount: messages.length + 1,
                itemBuilder: (context, index) {
                  if (index == 0) {
                    return buildQuickChatUserHeader(context);
                  }
                  return ChatBubble(message: messages[index - 1]);
                },
              ),
            ),
            const Divider(height: 1),
            // --- 2. 各モードに応じた入力エリア (上方向へ伸びるアニメーション) ---
            currentMode == SenderType.respondent
                ? const RespondentInput()
                : const QuestionerInput(),
          ],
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
      appBar: AppBar(
        title: const Text(
          '質問一覧',
          style: TextStyle(
            color: Color(0xFF1A1A1A),
            fontSize: 20.0,
            fontWeight: FontWeight.bold,
          ),
        ),
        toolbarHeight: 56.0,
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        foregroundColor: const Color(0xFF1A1A1A),
        elevation: 0,
        centerTitle: true,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFFFFFFF), Color(0xFFFFBFDF)],
          ),
        ),
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Column(
            children: [
              buildQuickChatUserHeader(context),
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
              savedQuestions.isEmpty
                  ? const Padding(
                    padding: EdgeInsets.all(32.0),
                    child: Center(
                      child: Text(
                        '保存された質問がありません',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.grey),
                      ),
                    ),
                  )
                  : ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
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
            ],
          ),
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
      appBar: AppBar(
        title: const Text(
          '質問を作成',
          style: TextStyle(
            color: Color(0xFF1A1A1A),
            fontSize: 20.0,
            fontWeight: FontWeight.bold,
          ),
        ),
        toolbarHeight: 56.0,
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        foregroundColor: const Color(0xFF1A1A1A),
        elevation: 0,
        centerTitle: true,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFFFFFFF), Color(0xFFFFBFDF)],
          ),
        ),
        child: SingleChildScrollView(
          child: Column(
            children: [
              buildQuickChatUserHeader(context),
              Padding(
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
                    ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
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
      appBar: AppBar(
        title: const Text(
          '質問を編集',
          style: TextStyle(
            color: Color(0xFF1A1A1A),
            fontSize: 20.0,
            fontWeight: FontWeight.bold,
          ),
        ),
        toolbarHeight: 56.0,
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        foregroundColor: const Color(0xFF1A1A1A),
        elevation: 0,
        centerTitle: true,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFFFFFFF), Color(0xFFFFBFDF)],
          ),
        ),
        child: SingleChildScrollView(
          child: Column(
            children: [
              buildQuickChatUserHeader(context),
              Padding(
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
                    ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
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
        title: const Text(
          '定型文を編集',
          style: TextStyle(
            color: Color(0xFF1A1A1A),
            fontSize: 20.0,
            fontWeight: FontWeight.bold,
          ),
        ),
        toolbarHeight: 56.0,
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        foregroundColor: const Color(0xFF1A1A1A),
        elevation: 0,
        centerTitle: true,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFFFFFFF), Color(0xFFFFBFDF)],
          ),
        ),
        child: SingleChildScrollView(
          child: Column(
            children: [
              buildQuickChatUserHeader(context),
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
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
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
            ],
          ),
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
                // 強調バー使用時のみ、強度(%)を小さく表示
                if (message.intensityPercent != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(
                      '${message.intensityPercent}%',
                      style: TextStyle(
                        fontSize: 10,
                        color: Colors.green[700],
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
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

/// 回答者が使う「入力欄 ＋ 絵文字ボタン ＋ 感情強調バー」の一式
class RespondentInput extends StatefulWidget {
  const RespondentInput({super.key});

  @override
  State<RespondentInput> createState() => _RespondentInputState();
}

class _RespondentInputState extends State<RespondentInput> {
  // 入力された文字を管理するコントローラー
  final TextEditingController _textController = TextEditingController();

  // --- 感情強調バー用のState ---
  // 普段は畳んでおき、トグルで上に向かって表示切替
  bool _isExpanded = false;
  // スライダーの値（0.0〜1.0）。デフォルトは中間の0.5
  double _emotionIntensity = 0.5;
  // 直前にタップ・追加された定型文ターゲット
  String? _lastAppendedTarget;

  // --- 絵文字エリア全体の折りたたみ用State ---
  bool _isEmojiCollapsed = false;

  /// メッセージを送信し、入力欄を空にします（青い送信ボタンで一括送信）
  void _sendMessage() {
    final baseText = _textController.text.trim();

    if (baseText.isEmpty) return;

    // 個別の（%）が含まれておらず、強調バーが開いている場合のみ全体強度パーセントを付与
    final int? intensityPercent =
        (_isExpanded && !_isEmojiCollapsed && !baseText.contains('%'))
            ? (_emotionIntensity * 100).round()
            : null;

    context
        .read<ChatProvider>()
        .sendMessage(baseText, intensityPercent: intensityPercent);

    // リセット
    setState(() {
      _textController.clear();
      _lastAppendedTarget = null;
      _emotionIntensity = 0.5;
    });
  }

  /// スライダーの値から現在の強度ラベルを取得します
  String _getIntensityLabel(double intensity) {
    if (intensity <= 0.33) {
      return '少し';
    } else if (intensity >= 0.67) {
      return 'すごく';
    } else {
      return 'ふつう';
    }
  }

  /// 絵文字（定型文）を入力欄に追加するメソッド
  void _appendCannedResponse(String responseText) {
    final currentText = _textController.text;
    String newText;
    if (currentText.trim().isEmpty) {
      newText = responseText;
    } else {
      newText = '$currentText $responseText';
    }

    setState(() {
      _lastAppendedTarget = responseText;
      _textController.text = newText;
      // カーソルを入力位置の末尾に移動
      _textController.selection = TextSelection.fromPosition(
        TextPosition(offset: _textController.text.length),
      );
    });
  }

  /// 現在のスライダー値（%）を対象の定型文/入力テキストに適用します
  void _applyIntensity() {
    final target = _lastAppendedTarget;
    final percent = (_emotionIntensity * 100).round();
    final tag = '（$percent%）';
    String currentText = _textController.text;

    if (currentText.trim().isEmpty) return;

    if (target != null && target.isNotEmpty && currentText.contains(target)) {
      final regExp = RegExp(RegExp.escape(target) + r'(?:（\d+%）|\(\d+%\))?');
      if (regExp.hasMatch(currentText)) {
        currentText = currentText.replaceFirst(regExp, '$target$tag');
      }
    } else {
      final regExp = RegExp(r'(?:（\d+%）|\(\d+%\))+$');
      if (regExp.hasMatch(currentText.trimRight())) {
        currentText = currentText.trimRight().replaceAll(regExp, tag);
      } else {
        currentText = '$currentText$tag';
      }
    }

    setState(() {
      _textController.text = currentText;
      _textController.selection = TextSelection.fromPosition(
        TextPosition(offset: _textController.text.length),
      );
    });
  }

  /// 対象の定型文/入力テキストから強度パーセント（%）設定を解除します
  void _clearIntensity() {
    final target = _lastAppendedTarget;
    String currentText = _textController.text;

    if (currentText.trim().isEmpty) return;

    if (target != null && target.isNotEmpty && currentText.contains(target)) {
      final regExp = RegExp(RegExp.escape(target) + r'(?:（\d+%）|\(\d+%\))');
      currentText = currentText.replaceAll(regExp, target);
    } else {
      currentText = currentText.replaceAll(RegExp(r'(?:（\d+%）|\(\d+%\))'), '');
    }

    setState(() {
      _textController.text = currentText;
      _textController.selection = TextSelection.fromPosition(
        TextPosition(offset: _textController.text.length),
      );
    });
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
      child: AnimatedSize(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeInOut,
        alignment: Alignment.bottomCenter,
        child: Column(
          mainAxisSize: MainAxisSize.min, // 自分の内容に合わせて最低限の高さになります
          children: [
            // --- 0. 「絵文字を畳む」 / 「絵文字を展開」トグルボタン (一番上) ---
            InkWell(
              onTap: () {
                setState(() {
                  _isEmojiCollapsed = !_isEmojiCollapsed;
                });
              },
              borderRadius: BorderRadius.circular(12),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  vertical: 6,
                  horizontal: 12,
                ),
                decoration: BoxDecoration(
                  color: Colors.blue[50],
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.blue[200]!),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      _isEmojiCollapsed
                          ? Icons.keyboard_arrow_up
                          : Icons.keyboard_arrow_down,
                      color: Colors.blue[800],
                      size: 18,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      _isEmojiCollapsed ? '↑ 絵文字を展開' : '↓ 絵文字を畳む',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.blue[800],
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 6),

            // --- 1. 強調バーセクション (絵文字エリア展開時のみ表示) ---
            if (!_isEmojiCollapsed) ...[
              if (_isExpanded) ...[
                // 1-a. 「↓ 強調バーを閉じる」ボタン
                InkWell(
                  onTap: () {
                    setState(() {
                      _isExpanded = false;
                    });
                  },
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      vertical: 6,
                      horizontal: 12,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.green[50],
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.green[300]!),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.keyboard_arrow_down,
                          color: Colors.green[800],
                          size: 20,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          '↓ 強調バーを閉じる',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.green[800],
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                // 1-b. 感情強調スライダー ＆ 「適用」「解除」ボタン
                Container(
                  margin: const EdgeInsets.only(bottom: 6),
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.green[200]!),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.grey.withOpacity(0.15),
                        blurRadius: 4,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          const Text(
                            '少し',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Expanded(
                            child: Slider(
                              value: _emotionIntensity,
                              onChanged: (value) {
                                setState(() {
                                  _emotionIntensity = value;
                                });
                              },
                              min: 0.0,
                              max: 1.0,
                              divisions: 10,
                              activeColor: Colors.green,
                              inactiveColor: Colors.green[100],
                              label: '${(_emotionIntensity * 100).round()}%',
                            ),
                          ),
                          const Text(
                            'すごく',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      // 「適用」「解除」ボタン行
                      Row(
                        children: [
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: _applyIntensity,
                              icon: const Icon(
                                Icons.check_circle_outline,
                                size: 16,
                              ),
                              label: Text(
                                '適用 (${(_emotionIntensity * 100).round()}%)',
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.green,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(
                                  vertical: 8,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          ElevatedButton.icon(
                            onPressed: _clearIntensity,
                            icon: const Icon(Icons.highlight_off, size: 16),
                            label: const Text('解除'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.grey[200],
                              foregroundColor: Colors.black87,
                              padding: const EdgeInsets.symmetric(
                                vertical: 8,
                                horizontal: 16,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ] else ...[
                // --- 折りたたみ時: 「↑ 強調バーはこちら」トグルボタン ---
                InkWell(
                  onTap: () {
                    setState(() {
                      _isExpanded = true;
                    });
                  },
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      vertical: 8,
                      horizontal: 12,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.green[50],
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.green[300]!),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.keyboard_arrow_up,
                          color: Colors.green[800],
                          size: 20,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          '↑ 強調バーはこちら',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.green[800],
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 8),
            ],

          // --- 3. 自由にメッセージ入力欄（右側の青いボタンで一括送信） ---
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _textController,
                  minLines: 1,
                  maxLines: 3,
                  keyboardType: TextInputType.multiline,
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
                tooltip: '送信',
                style: IconButton.styleFrom(
                  backgroundColor: Colors.blue,
                  foregroundColor: Colors.white,
                ),
              ),
            ],
          ),

          // --- 4. 絵文字選択 (グリッド表示、展開時のみ、80%上限を超えないようエリア内のみスクロール) ---
          if (!_isEmojiCollapsed) ...[
            const SizedBox(height: 8),
            ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(context).size.height * 0.32,
              ),
              child: GridView.builder(
                shrinkWrap: true,
                physics: const BouncingScrollPhysics(),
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
                            builder: (context) =>
                                const EditCannedResponseScreen(),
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
                      // 絵文字ボタンを押すとメッセージ入力欄に内容を追加入力
                      _appendCannedResponse(response.text);
                    },
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          response.icon,
                          style: const TextStyle(fontSize: 24),
                        ),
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
            ),
          ],
        ],
      ),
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
                  minLines: 1,
                  maxLines: 3,
                  keyboardType: TextInputType.multiline,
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
          // --- 保存された質問のカードリスト (入力エリアが80%を超えないようリスト内のみスクロール可能) ---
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
              : ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.of(context).size.height * 0.35,
                ),
                child: ListView.builder(
                  shrinkWrap: true,
                  physics: const BouncingScrollPhysics(),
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
            ),
        ],
      ),
    );
  }
}
