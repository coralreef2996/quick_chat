import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'login_screen.dart';
import 'main.dart';

// ==========================================
// 管理者用画面 (簡易連絡)
// ==========================================

class AdminHomeScreen extends StatefulWidget {
  const AdminHomeScreen({super.key});

  static const Color iconColor = Color(0xFF52000A);
  static const Color gradientBaseColor = Color(0xFFFFBFDF);

  @override
  State<AdminHomeScreen> createState() => _AdminHomeScreenState();
}

class _AdminHomeScreenState extends State<AdminHomeScreen> {
  final GlobalKey<_AnalysisTabState> _analysisTabKey = GlobalKey<_AnalysisTabState>();

  void _handleBack() {
    if (_analysisTabKey.currentState?.handleBack() == true) {
      return;
    }
    Navigator.maybePop(context);
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) {
          if (_analysisTabKey.currentState?.handleBack() == true) {
            return;
          }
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
      child: DefaultTabController(
        length: 4,
        child: Container(
          width: double.infinity,
          height: double.infinity,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Colors.white, AdminHomeScreen.gradientBaseColor],
            ),
          ),
          child: Scaffold(
            backgroundColor: Colors.transparent,
            appBar: AppBar(
              backgroundColor: Colors.white.withOpacity(0.9),
              elevation: 0,
              centerTitle: true,
              leading: IconButton(
                icon: Icon(Icons.arrow_back, color: AdminHomeScreen.iconColor),
                tooltip: '戻る',
                onPressed: _handleBack,
              ),
              title: Text(
                '簡易連絡',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AdminHomeScreen.iconColor,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  height: 1.2,
                ),
              ),
              bottom: TabBar(
                labelColor: AdminHomeScreen.iconColor,
                unselectedLabelColor: Colors.black54,
                indicatorColor: AdminHomeScreen.iconColor,
              labelStyle: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                height: 1.1,
              ),
              unselectedLabelStyle: TextStyle(
                fontSize: 11,
                height: 1.1,
              ),
              tabs: [
                Tab(
                  icon: Icon(Icons.people_alt_outlined),
                  child: Text(
                    '個人データ\n一覧',
                    textAlign: TextAlign.center,
                  ),
                ),
                Tab(
                  icon: Icon(Icons.analytics_outlined),
                  child: Text(
                    '分析\n職員用メモ',
                    textAlign: TextAlign.center,
                  ),
                ),
                Tab(
                  icon: Icon(Icons.app_settings_alt_outlined),
                  child: Text(
                    '機能編集\n管理',
                    textAlign: TextAlign.center,
                  ),
                ),
                Tab(
                  icon: Icon(Icons.import_export_outlined),
                  child: Text(
                    '外部出力\n連携',
                    textAlign: TextAlign.center,
                  ),
                ),
              ],
            ),
          ),
          body: TabBarView(
            children: [
              const _PersonalDataTab(iconColor: AdminHomeScreen.iconColor),
              _AnalysisTab(key: _analysisTabKey, iconColor: AdminHomeScreen.iconColor),
              const _AppEditTab(iconColor: AdminHomeScreen.iconColor),
              const _ExportTab(iconColor: AdminHomeScreen.iconColor),
            ],
          ),
        ),
      ),
    ),
  );
}
}

class _AdminSubHeader extends StatelessWidget {
  final Color iconColor;
  const _AdminSubHeader({required this.iconColor});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // 左上：「設定」ボタン
          OutlinedButton.icon(
            onPressed: () {},
            style: OutlinedButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: iconColor,
              side: BorderSide(color: iconColor.withOpacity(0.5)),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.0)),
              padding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 8,
              ),
            ),
            icon: const Icon(Icons.settings, size: 18),
            label: const Text('設定'),
          ),

          // 右上：「使い方」プルダウンメニューボタン
          PopupMenuButton<String>(
            color: Colors.white,
            surfaceTintColor: Colors.white,
            onSelected: (String value) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  backgroundColor: iconColor,
                  content: Text(
                    '$value が選択されました',
                    style: const TextStyle(color: Colors.white),
                  ),
                  duration: const Duration(seconds: 2),
                ),
              );
            },
            itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
              PopupMenuItem<String>(
                value: '使い方１',
                child: Text('使い方１', style: TextStyle(color: iconColor)),
              ),
              PopupMenuItem<String>(
                value: '使い方２',
                child: Text('使い方２', style: TextStyle(color: iconColor)),
              ),
              PopupMenuItem<String>(
                value: '使い方３',
                child: Text('使い方３', style: TextStyle(color: iconColor)),
              ),
            ],
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 8,
              ),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16.0),
                border: Border.all(color: iconColor.withOpacity(0.5)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.help_outline,
                    size: 18,
                    color: iconColor,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    '使い方',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: iconColor,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Icon(
                    Icons.arrow_drop_down,
                    size: 18,
                    color: iconColor,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ユーザーが投稿した部屋のモデル
class UserChatRoom {
  final String roomName;
  final IconData icon;
  final Color color;
  final String lastMessage;
  final DateTime lastMessageTime;
  final int unreadCount;

  UserChatRoom({
    required this.roomName,
    required this.icon,
    required this.color,
    required this.lastMessage,
    required this.lastMessageTime,
    this.unreadCount = 0,
  });
}

// Mock Chat User Data
class ChatUser {
  final String name;
  final String lastMessage;
  final DateTime lastMessageTime;
  final String status;
  final List<UserChatRoom> rooms;
  final List<Map<String, dynamic>> stampHistory; // stamp, count
  final List<Map<String, dynamic>> emotionalTimeline; // time, status
  final String conditionSummary;

  ChatUser({
    required this.name,
    required this.lastMessage,
    DateTime? lastMessageTime,
    this.status = '良好',
    this.rooms = const [],
    required this.stampHistory,
    required this.emotionalTimeline,
    required this.conditionSummary,
  }) : lastMessageTime = lastMessageTime ?? DateTime.now();
}

// ==========================================
// 1. 個人データ一覧 タブ (新着順)
// ==========================================
class _PersonalDataTab extends StatefulWidget {
  final Color iconColor;
  const _PersonalDataTab({required this.iconColor});

  @override
  State<_PersonalDataTab> createState() => _PersonalDataTabState();
}

class _PersonalDataTabState extends State<_PersonalDataTab> {
  // スタンプ対応ステータスデータ
  final List<Map<String, dynamic>> _alerts = [
    {'name': '田中 太郎', 'event': '☕ 休憩したいです (14:10)', 'status': '対応中'},
    {'name': '鈴木 一郎', 'event': '😞 体がしんどいです (13:30)', 'status': '未対応'},
    {'name': '佐藤 花子', 'event': '👍 朝食後の服薬確認 (10:05)', 'status': '対応済み'},
  ];

  final List<ChatUser> _users = [
    ChatUser(
      name: '田中 太郎',
      lastMessage: '☕ 休憩したいです',
      lastMessageTime: DateTime.now().subtract(const Duration(minutes: 5)),
      status: '要対応',
      rooms: [
        UserChatRoom(
          roomName: 'イラストの疑問',
          icon: Icons.palette,
          color: Colors.purple,
          lastMessage: '線の引き方が分かりません',
          lastMessageTime: DateTime.now().subtract(const Duration(minutes: 25)),
        ),
        UserChatRoom(
          roomName: '休憩・体調連絡',
          icon: Icons.coffee,
          color: Colors.orange,
          lastMessage: '☕ 休憩したいです',
          lastMessageTime: DateTime.now().subtract(const Duration(minutes: 5)),
          unreadCount: 1,
        ),
      ],
      stampHistory: [
        {'stamp': '😃', 'name': '元気', 'count': 5},
        {'stamp': '☕', 'name': '休憩', 'count': 4},
        {'stamp': '😞', 'name': 'しんどい', 'count': 2},
      ],
      emotionalTimeline: [
        {'time': '14:10', 'status': '☕ 休憩したい'},
        {'time': '12:00', 'status': '😃 元気'},
        {'time': '10:00', 'status': '😃 穏やか'},
      ],
      conditionSummary: 'しんどいスタンプ送信時、HP/MPが平均25%低下。午後14:00付近の発生頻度高。',
    ),
    ChatUser(
      name: '鈴木 一郎',
      lastMessage: '😞 体が少ししんどいです',
      lastMessageTime: DateTime.now().subtract(const Duration(minutes: 15)),
      status: '注意',
      rooms: [
        UserChatRoom(
          roomName: '体調悪化時',
          icon: Icons.sick,
          color: Colors.orange,
          lastMessage: '😞 体が少ししんどいです',
          lastMessageTime: DateTime.now().subtract(const Duration(minutes: 15)),
          unreadCount: 2,
        ),
        UserChatRoom(
          roomName: '相談窓口',
          icon: Icons.support_agent,
          color: Colors.blue,
          lastMessage: '午後からの予定を聞きたいです',
          lastMessageTime: DateTime.now().subtract(const Duration(hours: 2)),
        ),
      ],
      stampHistory: [
        {'stamp': '😞', 'name': 'しんどい', 'count': 6},
        {'stamp': '☕', 'name': '休憩', 'count': 3},
      ],
      emotionalTimeline: [
        {'time': '13:30', 'status': '😞 しんどい'},
        {'time': '10:30', 'status': '☕ 休憩したい'},
      ],
      conditionSummary: 'しんどいスタンプ送信頻度が高め。LP（肉体疲労度）低下の先行指標となっている可能性。',
    ),
    ChatUser(
      name: '佐藤 花子',
      lastMessage: '👍 了解しました！',
      lastMessageTime: DateTime.now().subtract(const Duration(hours: 1)),
      status: '良好',
      rooms: [
        UserChatRoom(
          roomName: '帰宅前',
          icon: Icons.home,
          color: Colors.green,
          lastMessage: '👍 了解しました！',
          lastMessageTime: DateTime.now().subtract(const Duration(hours: 1)),
        ),
      ],
      stampHistory: [
        {'stamp': '😃', 'name': '元気', 'count': 8},
        {'stamp': '👍', 'name': '了解', 'count': 6},
      ],
      emotionalTimeline: [
        {'time': '13:00', 'status': '👍 了解'},
        {'time': '10:00', 'status': '😃 元気'},
      ],
      conditionSummary: 'スタンプ・会話の返答率良好。服薬アラート受信後の返答速度：平均3分以内。',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    // 新着順（最新メッセージ送信日時の降順）でソート
    final sortedUsers = List<ChatUser>.from(_users)
      ..sort((a, b) => b.lastMessageTime.compareTo(a.lastMessageTime));

    final timeFormat = DateFormat('HH:mm');

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _AdminSubHeader(iconColor: widget.iconColor),

        // 1. 緊急連絡・スタンプ対応ステータス (Bodyの一番上に配置)
        Card(
          color: Colors.white.withOpacity(0.9),
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.assignment_turned_in_outlined,
                      color: widget.iconColor,
                    ),
                    const SizedBox(width: 8),
                    const Text(
                      '緊急連絡・スタンプ対応ステータス',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                ..._alerts.map((al) {
                  return ListTile(
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      '${al['name']}: ${al['event']}',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                    trailing: DropdownButton<String>(
                      value: al['status'],
                      dropdownColor: Colors.white,
                      style: TextStyle(
                        color: widget.iconColor,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                      items: <String>['未対応', '対応中', '対応済み'].map((
                        String value,
                      ) {
                        return DropdownMenuItem<String>(
                          value: value,
                          child: Text(value),
                        );
                      }).toList(),
                      onChanged: (newVal) {
                        if (newVal != null) {
                          setState(() {
                            al['status'] = newVal;
                          });
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                '${al['name']} の対応状況を「$newVal」に更新しました。',
                              ),
                            ),
                          );
                        }
                      },
                    ),
                  );
                }),
              ],
            ),
          ),
        ),

        const SizedBox(height: 16),

        // 2. 登録利用者一覧 (新着順)
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Icon(Icons.people, color: widget.iconColor, size: 20),
                const SizedBox(width: 8),
                Text(
                  '登録利用者一覧 (新着順)',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: widget.iconColor,
                  ),
                ),
              ],
            ),
            const Text(
              '※タップで部屋選択へ',
              style: TextStyle(fontSize: 11, color: Colors.grey),
            ),
          ],
        ),
        const SizedBox(height: 8),

        ...sortedUsers.map((u) {
          return Card(
            color: Colors.white.withOpacity(0.9),
            margin: const EdgeInsets.symmetric(vertical: 4),
            elevation: 1,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: widget.iconColor.withOpacity(0.1),
                child: Text(
                  u.name.substring(0, 1),
                  style: TextStyle(
                    color: widget.iconColor,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              title: Row(
                children: [
                  Text(
                    u.name,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    timeFormat.format(u.lastMessageTime),
                    style: const TextStyle(fontSize: 11, color: Colors.grey),
                  ),
                ],
              ),
              subtitle: Text(
                '最新: ${u.lastMessage}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Chip(
                    label: Text(
                      u.status,
                      style: const TextStyle(fontSize: 11, color: Colors.white),
                    ),
                    backgroundColor: u.status == '要対応'
                        ? Colors.red
                        : (u.status == '注意' ? Colors.orange : Colors.green),
                    visualDensity: VisualDensity.compact,
                  ),
                  const SizedBox(width: 4),
                  const Icon(Icons.chevron_right, color: Colors.grey),
                ],
              ),
              onTap: () {
                // 利用者名を選択すると、その人が投稿した部屋を選べるページに遷移
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => UserRoomsScreen(user: u),
                  ),
                );
              },
            ),
          );
        }),
      ],
    );
  }
}

// ==========================================
// 部屋選択画面 (名前を選択した後に遷移するページ)
// ==========================================
class UserRoomsScreen extends StatelessWidget {
  final ChatUser user;
  const UserRoomsScreen({super.key, required this.user});

  static const Color iconColor = Color(0xFF52000A);

  @override
  Widget build(BuildContext context) {
    final timeFormat = DateFormat('HH:mm');

    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Colors.white, Color(0xFFFFBFDF)],
        ),
      ),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: Text('${user.name} さんの投稿部屋'),
          backgroundColor: Colors.white.withOpacity(0.9),
          foregroundColor: iconColor,
          elevation: 0,
        ),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // ユーザー情報ヘッダー
            Card(
              color: Colors.white,
              elevation: 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 24,
                      backgroundColor: iconColor.withOpacity(0.1),
                      child: Text(
                        user.name.substring(0, 1),
                        style: const TextStyle(
                          fontSize: 20,
                          color: iconColor,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            user.name,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '投稿部屋数: ${user.rooms.length}件',
                            style: const TextStyle(
                              fontSize: 12,
                              color: Colors.grey,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 4, vertical: 4),
              child: Text(
                '入室する部屋を選択してください',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                  color: iconColor,
                ),
              ),
            ),
            const SizedBox(height: 8),

            // 部屋一覧
            ...user.rooms.map((room) {
              return Card(
                color: Colors.white,
                margin: const EdgeInsets.only(bottom: 12),
                elevation: 2,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: ListTile(
                  contentPadding: const EdgeInsets.all(16),
                  leading: CircleAvatar(
                    backgroundColor: room.color.withOpacity(0.15),
                    child: Icon(room.icon, color: room.color),
                  ),
                  title: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        room.roomName,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      Text(
                        timeFormat.format(room.lastMessageTime),
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                  subtitle: Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(
                      '最新投稿: ${room.lastMessage}',
                      style: const TextStyle(color: Colors.black87),
                    ),
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (room.unreadCount > 0)
                        Container(
                          padding: const EdgeInsets.all(6),
                          decoration: const BoxDecoration(
                            color: Colors.red,
                            shape: BoxShape.circle,
                          ),
                          child: Text(
                            '${room.unreadCount}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      const SizedBox(width: 8),
                      const Icon(Icons.chat_bubble_outline, color: iconColor),
                    ],
                  ),
                  onTap: () {
                    // 選択して部屋に入りチャット画面を開く
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const ChatScreen(),
                      ),
                    );
                  },
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}

// ==========================================
// 2. 分析・職員用メモ タブ
// ==========================================
class _AnalysisTab extends StatefulWidget {
  final Color iconColor;
  const _AnalysisTab({super.key, required this.iconColor});

  @override
  State<_AnalysisTab> createState() => _AnalysisTabState();
}

class _AnalysisTabState extends State<_AnalysisTab> {
  bool _showAdminMemos = false;

  bool handleBack() {
    if (_showAdminMemos) {
      setState(() => _showAdminMemos = false);
      return true;
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    if (_showAdminMemos) {
      return AdminChatMemosScreen(
        iconColor: widget.iconColor,
        onBack: () => setState(() => _showAdminMemos = false),
      );
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _AdminSubHeader(iconColor: widget.iconColor),

        // 管理者用メモ（最優先・データ分析の要）
        Card(
          color: Colors.white,
          elevation: 3,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: BorderSide(color: widget.iconColor.withValues(alpha: 0.35), width: 1.5),
          ),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  widget.iconColor.withValues(alpha: 0.08),
                  Colors.white,
                ],
              ),
            ),
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: widget.iconColor.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(Icons.analytics_outlined, color: widget.iconColor, size: 22),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(
                                '管理者用メモ',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                  color: widget.iconColor,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(
                                  color: Colors.amber.shade700,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: const Text(
                                  '分析の要',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'AI分析・個別支援データ蓄積と記録',
                            style: TextStyle(fontSize: 11, color: Colors.grey.shade700),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: widget.iconColor,
                    foregroundColor: Colors.white,
                    minimumSize: const Size(double.infinity, 46),
                    elevation: 2,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  onPressed: () => setState(() => _showAdminMemos = true),
                  icon: const Icon(Icons.note_alt_outlined, size: 20),
                  label: const Text(
                    '連絡メモ表示',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),

        // 「案内ひろば」AI統合分析のヒント
        _buildSupportHubPromptCard(
          context: context,
          iconColor: widget.iconColor,
          crossAppPrompts: [
            'チャットで不安や体調相談があった日の体調HP・作業自立度の変化を追跡して',
            '遅刻・早退連絡の理由と、勤怠メモの配慮事項の結びつきをまとめて',
            '支援会議用に、直近で職員が対応した重要メッセージと解決状況を要約して',
          ],
          singleAppPrompts: [
            'よく相談される内容（体調、業務、人間関係、緊急）の割合とピーク時間帯を教えて',
            '利用者がよく使うスタンプ履歴や感情ステータス推移の傾向と、SOSサインの兆候を分析して',
            '職員の初期対応（傾聴、助言、業務調整等）の中で、最も早く安心・解決に至った対応パターンを教えて',
          ],
        ),
        const SizedBox(height: 16),
      ],
    );
  }

  Widget _buildSupportHubPromptCard({
    required BuildContext context,
    required Color iconColor,
    required List<String> crossAppPrompts,
    required List<String> singleAppPrompts,
  }) {
    return Card(
      color: Colors.white,
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: iconColor.withValues(alpha: 0.25), width: 1.2),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: Colors.amber.shade100,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(Icons.lightbulb_outline, color: Colors.amber.shade900, size: 22),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        '「案内ひろば」AI分析のヒント',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: Colors.blue.shade50,
                          borderRadius: BorderRadius.circular(4),
                          border: Border.all(color: Colors.blue.shade300),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.auto_awesome, size: 11, color: Colors.blue.shade800),
                            const SizedBox(width: 3),
                            Text(
                              'Gemini連携',
                              style: TextStyle(
                                color: Colors.blue.shade800,
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'マスターアプリ「案内ひろば」のAIにこう聞いてみよう！（タップでコピー）',
                        style: TextStyle(fontSize: 11, color: Colors.grey.shade700),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Icon(Icons.link, size: 15, color: iconColor),
                const SizedBox(width: 4),
                Text(
                  '他のデータと掛け合わせて分析',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: iconColor,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            ...crossAppPrompts.map((prompt) => _buildPromptItem(context, prompt, iconColor)),
            const SizedBox(height: 10),
            Row(
              children: [
                Icon(Icons.search, size: 15, color: iconColor),
                const SizedBox(width: 4),
                Text(
                  'このアプリのデータを深掘り分析',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: iconColor,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            ...singleAppPrompts.map((prompt) => _buildPromptItem(context, prompt, iconColor)),
          ],
        ),
      ),
    );
  }

  Widget _buildPromptItem(BuildContext context, String prompt, Color iconColor) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6.0),
      child: Material(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(8),
        child: InkWell(
          borderRadius: BorderRadius.circular(8),
          onTap: () {
            Clipboard.setData(ClipboardData(text: prompt));
            ScaffoldMessenger.of(context).hideCurrentSnackBar();
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: const Row(
                  children: [
                    Icon(Icons.check_circle_outline, color: Colors.white, size: 18),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        '質問文をコピーしました！「案内ひろば」で貼り付けて使えます',
                        style: TextStyle(fontSize: 12),
                      ),
                    ),
                  ],
                ),
                backgroundColor: const Color(0xFF1E293B),
                duration: const Duration(seconds: 2),
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
            );
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.grey.shade300),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 1.0),
                  child: Icon(Icons.chat_bubble_outline, size: 14, color: iconColor),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    prompt,
                    style: const TextStyle(
                      fontSize: 12,
                      color: Colors.black87,
                      height: 1.35,
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                const Icon(Icons.copy_rounded, size: 14, color: Colors.grey),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ==========================================
// 3. 機能編集・管理 タブ
// ==========================================
class _AppEditTab extends StatefulWidget {
  final Color iconColor;
  const _AppEditTab({required this.iconColor});

  @override
  State<_AppEditTab> createState() => _AppEditTabState();
}

class _AppEditTabState extends State<_AppEditTab> {
  // チャット部屋 (作業内容・目的別) のリスト
  final List<Map<String, dynamic>> _chatRooms = [
    {
      'name': 'イラストの疑問',
      'category': '作業内容',
      'icon': Icons.palette,
      'color': Colors.purple,
    },
    {
      'name': '相談窓口',
      'category': '目的別・相談',
      'icon': Icons.support_agent,
      'color': Colors.blue,
    },
    {
      'name': '緊急連絡',
      'category': '緊急・安全',
      'icon': Icons.emergency,
      'color': Colors.red,
    },
    {
      'name': '帰宅前',
      'category': '目的別・連絡',
      'icon': Icons.home,
      'color': Colors.green,
    },
    {
      'name': '体調悪化時',
      'category': '目的別・健康',
      'icon': Icons.sick,
      'color': Colors.orange,
    },
  ];

  final List<String> _cannedQuestions = [
    'お仕事の進み具合はどうですか？ [順調] / [少し難しい]',
    '休憩を取りますか？ [休憩する] / [まだ続ける]',
    '体調に変化はありませんか？ [大丈夫] / [すこししんどい]',
  ];

  final List<String> _situations = ['作業中', '体調確認', '服薬連絡', '帰宅前確認'];

  void _showAddRoomDialog() {
    final nameController = TextEditingController();
    final categoryController = TextEditingController(text: '作業内容');

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('新しいチャット部屋の追加'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: const InputDecoration(
                  labelText: '部屋名・目的',
                  hintText: '例: パソコンの不具合',
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: categoryController,
                decoration: const InputDecoration(
                  labelText: '分類・カテゴリ',
                  hintText: '例: 作業内容 / 目的別',
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              child: const Text('キャンセル'),
              onPressed: () => Navigator.pop(context),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: widget.iconColor,
                foregroundColor: Colors.white,
              ),
              child: const Text('追加'),
              onPressed: () {
                if (nameController.text.trim().isNotEmpty) {
                  setState(() {
                    _chatRooms.add({
                      'name': nameController.text.trim(),
                      'category': categoryController.text.trim().isEmpty
                          ? '目的別'
                          : categoryController.text.trim(),
                      'icon': Icons.chat_bubble_outline,
                      'color': Colors.indigo,
                    });
                  });
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        '新しい部屋「${nameController.text.trim()}」を追加しました。',
                      ),
                    ),
                  );
                }
              },
            ),
          ],
        );
      },
    );
  }

  void _showEditRoomDialog(Map<String, dynamic> room) {
    final nameController = TextEditingController(text: room['name'] as String);
    final categoryController =
        TextEditingController(text: room['category'] as String);

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('部屋「${room['name']}」の編集'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: const InputDecoration(
                  labelText: '部屋名・目的',
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: categoryController,
                decoration: const InputDecoration(
                  labelText: '分類・カテゴリ',
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              child: const Text('キャンセル'),
              onPressed: () => Navigator.pop(context),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: widget.iconColor,
                foregroundColor: Colors.white,
              ),
              child: const Text('保存'),
              onPressed: () {
                if (nameController.text.trim().isNotEmpty) {
                  setState(() {
                    room['name'] = nameController.text.trim();
                    room['category'] = categoryController.text.trim();
                  });
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('部屋「${room['name']}」の情報を更新しました。'),
                    ),
                  );
                }
              },
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _AdminSubHeader(iconColor: widget.iconColor),

        // 1. チャット部屋 (作業内容・目的別) 編集・管理 (最上部に配置)
        Card(
          color: Colors.white.withOpacity(0.9),
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.forum_outlined, color: widget.iconColor),
                    const SizedBox(width: 8),
                    const Text(
                      'チャット部屋編集',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                const Text(
                  '利用者画面の「連絡先一覧」に表示されるチャット部屋（カテゴリ）の登録・編集・削除が行えます。',
                  style: TextStyle(fontSize: 11, color: Colors.black54),
                ),
                const SizedBox(height: 12),
                ..._chatRooms.map((room) {
                  final roomColor = room['color'] as Color;
                  return Card(
                    color: Colors.white,
                    margin: const EdgeInsets.symmetric(vertical: 4),
                    elevation: 1,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                      side: BorderSide(color: roomColor.withOpacity(0.3)),
                    ),
                    child: ListTile(
                      dense: true,
                      leading: CircleAvatar(
                        radius: 16,
                        backgroundColor: roomColor.withOpacity(0.15),
                        child: Icon(
                          room['icon'] as IconData,
                          color: roomColor,
                          size: 18,
                        ),
                      ),
                      title: Text(
                        room['name'] as String,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                        ),
                      ),
                      subtitle: Text(
                        '分類: ${room['category']}',
                        style:
                            const TextStyle(fontSize: 11, color: Colors.grey),
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: const Icon(
                              Icons.edit_outlined,
                              size: 18,
                              color: Colors.blue,
                            ),
                            onPressed: () => _showEditRoomDialog(room),
                          ),
                          IconButton(
                            icon: const Icon(
                              Icons.delete_outline,
                              size: 18,
                              color: Colors.red,
                            ),
                            onPressed: () {
                              setState(() {
                                _chatRooms.remove(room);
                              });
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content:
                                      Text('部屋「${room['name']}」を削除しました。'),
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  );
                }),
                const Divider(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: widget.iconColor,
                      side: BorderSide(color: widget.iconColor),
                      padding: const EdgeInsets.symmetric(vertical: 10),
                    ),
                    icon: const Icon(Icons.add_circle_outline, size: 18),
                    label: const Text('新しいチャット部屋を追加'),
                    onPressed: () => _showAddRoomDialog(),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),

        // 施設内「グループ一斉連絡配信機能」
        Card(
          color: Colors.white.withOpacity(0.9),
          elevation: 2,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.campaign_outlined, color: widget.iconColor),
                    const SizedBox(width: 8),
                    const Text(
                      'グループ一斉連絡配信 (全体連絡)',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                const TextField(
                  maxLines: 2,
                  decoration: InputDecoration(
                    hintText: '例: 「15:00から全体朝礼を行います。」',
                    border: OutlineInputBorder(),
                    filled: true,
                    fillColor: Colors.white,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: widget.iconColor,
                        foregroundColor: Colors.white,
                      ),
                      icon: const Icon(Icons.send_outlined, size: 16),
                      label: const Text('全体一斉送信'),
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('全利用者に一斉連絡を送信しました。')),
                        );
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),

        // 「質問モード」の対話テンプレート設計
        Card(
          color: Colors.white.withOpacity(0.9),
          elevation: 2,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.forum_outlined, color: widget.iconColor),
                    const SizedBox(width: 8),
                    const Text(
                      '質問対話テンプレート設計',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                ..._cannedQuestions.map((q) => ListTile(
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      title: Text(q, style: const TextStyle(fontSize: 12)),
                      trailing: IconButton(
                        icon: const Icon(Icons.delete_outline, color: Colors.red),
                        onPressed: () {
                          setState(() {
                            _cannedQuestions.remove(q);
                          });
                        },
                      ),
                    )),
                const Divider(),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: widget.iconColor,
                          side: BorderSide(color: widget.iconColor),
                        ),
                        icon: const Icon(Icons.add),
                        label: const Text('対話テンプレートを追加'),
                        onPressed: () {
                          showDialog(
                            context: context,
                            builder: (context) {
                              final controller = TextEditingController();
                              return AlertDialog(
                                title: const Text('テンプレート追加'),
                                content: TextField(
                                  controller: controller,
                                  decoration: const InputDecoration(hintText: '例: 順調ですか？ [はい] / [いいえ]'),
                                ),
                                actions: [
                                  TextButton(
                                    child: const Text('キャンセル'),
                                    onPressed: () => Navigator.pop(context),
                                  ),
                                  TextButton(
                                    child: const Text('追加'),
                                    onPressed: () {
                                      if (controller.text.isNotEmpty) {
                                        setState(() {
                                          _cannedQuestions.add(controller.text);
                                        });
                                      }
                                      Navigator.pop(context);
                                    },
                                  ),
                                ],
                              );
                            },
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),

        // シチュエーション作成
        Card(
          color: Colors.white.withOpacity(0.9),
          elevation: 2,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.category_outlined, color: widget.iconColor),
                    const SizedBox(width: 8),
                    const Text(
                      'シチュエーション（カテゴリ）作成・管理',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _situations.map((sit) {
                    return Chip(
                      backgroundColor: Colors.white,
                      side: BorderSide(color: widget.iconColor.withOpacity(0.3)),
                      label: Text(sit, style: const TextStyle(fontSize: 12)),
                      onDeleted: () {
                        setState(() {
                          _situations.remove(sit);
                        });
                      },
                    );
                  }).toList(),
                ),
                const Divider(),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: widget.iconColor,
                          side: BorderSide(color: widget.iconColor),
                        ),
                        icon: const Icon(Icons.add),
                        label: const Text('シチュエーションを追加'),
                        onPressed: () {
                          showDialog(
                            context: context,
                            builder: (context) {
                              final controller = TextEditingController();
                              return AlertDialog(
                                title: const Text('シチュエーションの追加'),
                                content: TextField(
                                  controller: controller,
                                  decoration: const InputDecoration(hintText: '例: 移動時・食事時'),
                                ),
                                actions: [
                                  TextButton(
                                    child: const Text('キャンセル'),
                                    onPressed: () => Navigator.pop(context),
                                  ),
                                  TextButton(
                                    child: const Text('追加'),
                                    onPressed: () {
                                      if (controller.text.isNotEmpty) {
                                        setState(() {
                                          _situations.add(controller.text);
                                        });
                                      }
                                      Navigator.pop(context);
                                    },
                                  ),
                                ],
                              );
                            },
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

// ==========================================
// 4. 外部出力・連携 タブ
// ==========================================
class _ExportTab extends StatefulWidget {
  final Color iconColor;
  const _ExportTab({required this.iconColor});

  @override
  State<_ExportTab> createState() => _ExportTabState();
}

class _ExportTabState extends State<_ExportTab> {
  bool _isConditionSyncActive = true;
  bool _isMedicationSyncActive = true;
  String _selectedUser = '田中 太郎';

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _AdminSubHeader(iconColor: widget.iconColor),

        // 他アプリとの連携 (体調記録・服薬管理)
        Card(
          color: Colors.white.withOpacity(0.9),
          elevation: 2,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.sync_alt, color: widget.iconColor),
                    const SizedBox(width: 8),
                    const Text(
                      '他アプリとのバックエンド自動連携',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                SwitchListTile(
                  title: const Text('しんどいスタンプ送信時に体調記録HPを減算する', style: TextStyle(fontSize: 13)),
                  activeColor: widget.iconColor,
                  value: _isConditionSyncActive,
                  onChanged: (val) => setState(() => _isConditionSyncActive = val),
                ),
                SwitchListTile(
                  title: const Text('服薬アプリの飲み忘れアラートを連絡トークへ流す', style: TextStyle(fontSize: 13)),
                  activeColor: widget.iconColor,
                  value: _isMedicationSyncActive,
                  onChanged: (val) => setState(() => _isMedicationSyncActive = val),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),

        // 連絡履歴csv、pdfエクスポート
        Card(
          color: Colors.white.withOpacity(0.9),
          elevation: 2,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.download_for_offline_outlined, color: widget.iconColor),
                    const SizedBox(width: 8),
                    const Text(
                      '連絡履歴データ エクスポート',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    const Text('出力対象者: ', style: TextStyle(fontSize: 13)),
                    const SizedBox(width: 12),
                    DropdownButton<String>(
                      value: _selectedUser,
                      dropdownColor: Colors.white,
                      style: TextStyle(color: widget.iconColor, fontWeight: FontWeight.bold),
                      items: <String>['田中 太郎', '佐藤 花子', '鈴木 一郎'].map((String value) {
                        return DropdownMenuItem<String>(
                          value: value,
                          child: Text(value),
                        );
                      }).toList(),
                      onChanged: (val) {
                        if (val != null) {
                          setState(() {
                            _selectedUser = val;
                          });
                        }
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: widget.iconColor,
                          side: BorderSide(color: widget.iconColor),
                        ),
                        icon: const Icon(Icons.file_present),
                        label: const Text('CSV履歴データ出力'),
                        onPressed: () => _showExportSuccess('CSV'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: widget.iconColor,
                          side: BorderSide(color: widget.iconColor),
                        ),
                        icon: const Icon(Icons.picture_as_pdf_outlined),
                        label: const Text('PDF報告書出力'),
                        onPressed: () => _showExportSuccess('PDF報告書'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  void _showExportSuccess(String type) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: widget.iconColor,
        content: Text('$_selectedUser の簡易連絡履歴を $type 形式で出力しました。'),
      ),
    );
  }
}

// ==========================================
// 簡易連絡：管理者用メモ画面
// ==========================================

class ChatMemo {
  final String id;
  final String userName;
  final String situation;
  final String staffResponse;
  final String resolution;
  final String notes;
  final DateTime recordedAt;

  ChatMemo({
    required this.id,
    required this.userName,
    required this.situation,
    required this.staffResponse,
    required this.resolution,
    required this.notes,
    required this.recordedAt,
  });
}

class AdminChatMemosScreen extends StatefulWidget {
  final Color iconColor;
  final VoidCallback onBack;

  const AdminChatMemosScreen({
    super.key,
    required this.iconColor,
    required this.onBack,
  });

  @override
  State<AdminChatMemosScreen> createState() => _AdminChatMemosScreenState();
}

class _AdminChatMemosScreenState extends State<AdminChatMemosScreen> {
  final List<String> _users = ['田中 太郎', '佐藤 花子', '鈴木 一郎'];
  late String _selectedUser;
  String _filterUser = '全員';

  final List<String> _situationOptions = [
    '業務連絡',
    '体調相談',
    '遅刻・早退連絡',
    'パニック・緊急',
    '雑談・質問',
    'その他',
  ];
  late String _selectedSituation;

  final List<String> _staffResponseOptions = [
    '傾聴・共感',
    '指導・助言',
    '業務調整',
    '経過観察',
    '即時対応',
  ];
  late String _selectedStaffResponse;

  final List<String> _resolutionOptions = [
    '解決済',
    '継続対応中',
    '様子見',
    '要申し送り',
  ];
  late String _selectedResolution;

  final TextEditingController _notesController = TextEditingController();
  DateTime _selectedDate = DateTime.now();
  TimeOfDay _selectedTime = TimeOfDay.now();

  late List<ChatMemo> _memos;

  @override
  void initState() {
    super.initState();
    _selectedUser = _users.first;
    _selectedSituation = _situationOptions.first;
    _selectedStaffResponse = _staffResponseOptions.first;
    _selectedResolution = _resolutionOptions.first;

    _memos = [
      ChatMemo(
        id: '1',
        userName: '田中 太郎',
        situation: '体調相談',
        staffResponse: '傾聴・共感',
        resolution: '解決済',
        notes: '午後からの作業で少し疲れが出たため、15分間の小休憩を提案。休憩後は表情も明るくなり作業復帰できた。',
        recordedAt: DateTime.now().subtract(const Duration(hours: 3)),
      ),
      ChatMemo(
        id: '2',
        userName: '佐藤 花子',
        situation: '業務連絡',
        staffResponse: '指導・助言',
        resolution: '解決済',
        notes: '明日の出勤時間の確認スタンプあり。通常通り9:30出勤予定であることを返信し、了解のリアクションを受信。',
        recordedAt: DateTime.now().subtract(const Duration(days: 1, hours: 2)),
      ),
      ChatMemo(
        id: '3',
        userName: '鈴木 一郎',
        situation: '遅刻・早退連絡',
        staffResponse: '業務調整',
        resolution: '要申し送り',
        notes: '通院のため30分遅刻の事前連絡あり。午前の作業スケジュールを前倒しで調整し、受け入れ準備完了。',
        recordedAt: DateTime.now().subtract(const Duration(days: 2, hours: 5)),
      ),
    ];
  }

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  void _saveMemo() {
    final newDateTime = DateTime(
      _selectedDate.year,
      _selectedDate.month,
      _selectedDate.day,
      _selectedTime.hour,
      _selectedTime.minute,
    );

    final newMemo = ChatMemo(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      userName: _selectedUser,
      situation: _selectedSituation,
      staffResponse: _selectedStaffResponse,
      resolution: _selectedResolution,
      notes: _notesController.text.trim(),
      recordedAt: newDateTime,
    );

    setState(() {
      _memos.insert(0, newMemo);
      _notesController.clear();
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: widget.iconColor,
        content: Text('$_selectedUser さんの連絡メモを保存しました'),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _deleteMemo(String id) {
    setState(() {
      _memos.removeWhere((m) => m.id == id);
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: widget.iconColor,
        content: const Text('メモを削除しました'),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final filteredMemos = _filterUser == '全員'
        ? _memos
        : _memos.where((m) => m.userName == _filterUser).toList();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // 戻るヘッダー
        Row(
          children: [
            IconButton(
              icon: Icon(Icons.arrow_back_ios, color: widget.iconColor, size: 20),
              onPressed: widget.onBack,
              tooltip: '戻る',
            ),
            Text(
              '【管理】連絡メモ (閲覧/代理記録)',
              style: TextStyle(
                color: widget.iconColor,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),

        // 新規メモ作成カード
        Card(
          color: Colors.white.withOpacity(0.95),
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.edit_note, color: widget.iconColor),
                    const SizedBox(width: 8),
                    const Text(
                      '新規連絡メモ作成',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                  ],
                ),
                const Divider(height: 20),

                // 1. メモ対象者
                const Text(
                  'メモ対象者',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.black87),
                ),
                const SizedBox(height: 6),
                DropdownButtonFormField<String>(
                  value: _selectedUser,
                  decoration: InputDecoration(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                    filled: true,
                    fillColor: Colors.white,
                  ),
                  items: _users.map((user) => DropdownMenuItem(value: user, child: Text(user))).toList(),
                  onChanged: (val) {
                    if (val != null) setState(() => _selectedUser = val);
                  },
                ),
                const SizedBox(height: 14),

                // 2. シチュエーション
                const Text(
                  'シチュエーション・要約',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.black87),
                ),
                const SizedBox(height: 6),
                DropdownButtonFormField<String>(
                  value: _selectedSituation,
                  decoration: InputDecoration(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                    filled: true,
                    fillColor: Colors.white,
                  ),
                  items: _situationOptions.map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
                  onChanged: (val) {
                    if (val != null) setState(() => _selectedSituation = val);
                  },
                ),
                const SizedBox(height: 14),

                // 3. 職員の対応
                const Text(
                  '職員の対応',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.black87),
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: _staffResponseOptions.map((resp) {
                    final isSelected = _selectedStaffResponse == resp;
                    return ChoiceChip(
                      label: Text(resp),
                      selected: isSelected,
                      selectedColor: widget.iconColor.withOpacity(0.2),
                      labelStyle: TextStyle(
                        color: isSelected ? widget.iconColor : Colors.black87,
                        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                        fontSize: 12,
                      ),
                      onSelected: (selected) {
                        if (selected) setState(() => _selectedStaffResponse = resp);
                      },
                    );
                  }).toList(),
                ),
                const SizedBox(height: 14),

                // 4. 解決状況
                const Text(
                  '解決状況',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.black87),
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: _resolutionOptions.map((res) {
                    final isSelected = _selectedResolution == res;
                    return ChoiceChip(
                      label: Text(res),
                      selected: isSelected,
                      selectedColor: widget.iconColor.withOpacity(0.2),
                      labelStyle: TextStyle(
                        color: isSelected ? widget.iconColor : Colors.black87,
                        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                        fontSize: 12,
                      ),
                      onSelected: (selected) {
                        if (selected) setState(() => _selectedResolution = res);
                      },
                    );
                  }).toList(),
                ),
                const SizedBox(height: 14),

                // 5. 詳細メモ
                const Text(
                  'メモ・特記事項',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.black87),
                ),
                const SizedBox(height: 6),
                TextField(
                  controller: _notesController,
                  maxLines: 3,
                  decoration: InputDecoration(
                    hintText: '対応の詳細や申し送り事項を入力...',
                    hintStyle: const TextStyle(fontSize: 12, color: Colors.grey),
                    contentPadding: const EdgeInsets.all(12),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                    filled: true,
                    fillColor: Colors.white,
                  ),
                ),
                const SizedBox(height: 14),

                // 6. 記録日時
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        icon: const Icon(Icons.calendar_today, size: 16),
                        label: Text(
                          DateFormat('yyyy/MM/dd').format(_selectedDate),
                          style: const TextStyle(fontSize: 12),
                        ),
                        onPressed: () async {
                          final picked = await showDatePicker(
                            context: context,
                            initialDate: _selectedDate,
                            firstDate: DateTime(2020),
                            lastDate: DateTime(2030),
                          );
                          if (picked != null) setState(() => _selectedDate = picked);
                        },
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton.icon(
                        icon: const Icon(Icons.access_time, size: 16),
                        label: Text(
                          _selectedTime.format(context),
                          style: const TextStyle(fontSize: 12),
                        ),
                        onPressed: () async {
                          final picked = await showTimePicker(
                            context: context,
                            initialTime: _selectedTime,
                          );
                          if (picked != null) setState(() => _selectedTime = picked);
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // 保存ボタン
                SizedBox(
                  width: double.infinity,
                  height: 44,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: widget.iconColor,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                    onPressed: _saveMemo,
                    icon: const Icon(Icons.save, size: 18),
                    label: const Text('メモを保存', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 20),

        // 過去のメモ一覧ヘッダー & フィルター
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Icon(Icons.history, color: widget.iconColor),
                const SizedBox(width: 6),
                const Text(
                  '過去の連絡メモ一覧',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                ),
              ],
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.grey.shade400),
              ),
              child: DropdownButton<String>(
                value: _filterUser,
                underline: const SizedBox(),
                isDense: true,
                items: ['全員', ..._users].map((u) => DropdownMenuItem(value: u, child: Text(u, style: const TextStyle(fontSize: 12)))).toList(),
                onChanged: (val) {
                  if (val != null) setState(() => _filterUser = val);
                },
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),

        // メモ一覧
        if (filteredMemos.isEmpty)
          Container(
            padding: const EdgeInsets.all(24),
            alignment: Alignment.center,
            child: const Text('記録されたメモはありません', style: TextStyle(color: Colors.grey)),
          )
        else
          ...filteredMemos.map((memo) {
            return Card(
              margin: const EdgeInsets.only(bottom: 10),
              color: Colors.white.withOpacity(0.95),
              elevation: 1.5,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: widget.iconColor.withOpacity(0.12),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                memo.userName,
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13,
                                  color: widget.iconColor,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: Colors.pink.shade50,
                                borderRadius: BorderRadius.circular(4),
                                border: Border.all(color: Colors.pink.shade200),
                              ),
                              child: Text(
                                memo.situation,
                                style: TextStyle(
                                  fontSize: 11,
                                  color: Colors.pink.shade800,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete_outline, size: 18, color: Colors.grey),
                          onPressed: () => _deleteMemo(memo.id),
                          tooltip: '削除',
                          visualDensity: VisualDensity.compact,
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: Colors.blue.shade50,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            '対応: ${memo.staffResponse}',
                            style: TextStyle(fontSize: 11, color: Colors.blue.shade900),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: memo.resolution == '解決済' ? Colors.green.shade50 : Colors.amber.shade50,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            '状況: ${memo.resolution}',
                            style: TextStyle(
                              fontSize: 11,
                              color: memo.resolution == '解決済' ? Colors.green.shade900 : Colors.amber.shade900,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (memo.notes.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Text(
                        memo.notes,
                        style: const TextStyle(fontSize: 12, color: Colors.black87, height: 1.3),
                      ),
                    ],
                    const SizedBox(height: 6),
                    Text(
                      DateFormat('yyyy/MM/dd HH:mm').format(memo.recordedAt),
                      style: const TextStyle(fontSize: 10, color: Colors.grey),
                    ),
                  ],
                ),
              ),
            );
          }),
        const SizedBox(height: 20),
      ],
    );
  }
}

