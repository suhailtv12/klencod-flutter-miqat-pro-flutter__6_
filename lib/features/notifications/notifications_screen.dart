import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import '../../core/models/notification_model.dart';
import '../../core/services/supabase_service.dart';
import '../../core/theme/app_theme.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  List<NotificationModel> _items = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final data = await SupabaseService.fetchNotifications();
    if (!mounted) return;
    setState(() {
      _items = data;
      _loading = false;
    });
  }

  String _categoryLabel(String cat) {
    switch (cat) {
      case 'prayer':
        return 'صلاة';
      case 'reminder':
        return 'تذكير';
      case 'update':
        return 'تحديث';
      default:
        return 'عام';
    }
  }

  void _openNotification(NotificationModel n) {
    SupabaseService.logEvent('notification_open', targetId: n.id);
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(n.title),
        content: SingleChildScrollView(
          child: Text(n.body, style: const TextStyle(height: 1.8)),
        ),
        actions: [
          TextButton.icon(
            icon: const Icon(Icons.share_outlined),
            label: const Text('مشاركة'),
            onPressed: () => Share.share('${n.title}\n\n${n.body}'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('إغلاق'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('الإشعارات الحية'),
        actions: [
          IconButton(
            tooltip: 'تحديث',
            icon: const Icon(Icons.refresh),
            onPressed: _load,
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _load,
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : _items.isEmpty
                ? ListView(
                    children: const [
                      SizedBox(height: 120),
                      Icon(Icons.notifications_none,
                          size: 56, color: AppTheme.gold),
                      SizedBox(height: 12),
                      Center(
                        child: Text(
                          'لا توجد إشعارات جديدة حالياً.',
                          style: TextStyle(fontSize: 16),
                        ),
                      ),
                    ],
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _items.length,
                    itemBuilder: (_, i) {
                      final n = _items[i];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(20),
                          onTap: () => _openNotification(n),
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Chip(
                                      label: Text(_categoryLabel(n.category)),
                                      visualDensity: VisualDensity.compact,
                                    ),
                                    if (n.createdAt != null)
                                      Text(
                                        '${n.createdAt!.year}/${n.createdAt!.month}/${n.createdAt!.day}',
                                        style: const TextStyle(fontSize: 12),
                                      ),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  n.title,
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  n.body,
                                  maxLines: 3,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(height: 1.7),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
      ),
    );
  }
}
