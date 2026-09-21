import 'package:flutter/material.dart';
import '../models/alert_comment.dart';
import '../models/scam_hotspot.dart';
import '../services/supabase_service.dart';

class AlertsScreen extends StatefulWidget {
  const AlertsScreen({super.key});

  @override
  State<AlertsScreen> createState() => _AlertsScreenState();
}

class _AlertsScreenState extends State<AlertsScreen> {
  late Future<List<ScamHotspot>> _alertsFuture;

  @override
  void initState() {
    super.initState();
    _alertsFuture = SupabaseService.getAlerts();
  }

  Color _severityColor(String level) {
    switch (level.toLowerCase()) {
      case 'low':
        return const Color(0xFF6B5B00);
      case 'medium':
        return const Color(0xFFFF9800);
      case 'high':
        return const Color(0xFFFF6F00);
      case 'critical':
        return const Color(0xFFba1a1a);
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D110D),
      appBar: AppBar(
        title: const Text('Recent Alerts'),
        backgroundColor: const Color(0xFF0D110D),
        elevation: 0,
      ),
      body: FutureBuilder<List<ScamHotspot>>(
        future: _alertsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          final alerts = snapshot.data ?? [];
          if (alerts.isEmpty) {
            return const Center(child: Text('No alerts found', style: TextStyle(color: Colors.white54)));
          }
          return ListView.separated(
            padding: const EdgeInsets.all(12),
            itemCount: alerts.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final a = alerts[index];
              return ListTile(
                tileColor: const Color(0xFF121312),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                leading: CircleAvatar(
                  backgroundColor: _severityColor(a.severityLevel),
                  child: Icon(
                    a.verified ? Icons.verified : Icons.warning_amber_outlined,
                    color: Colors.white,
                  ),
                ),
                title: Text(a.name, style: const TextStyle(color: Colors.white)),
                subtitle: Text('${a.city} • ${a.severityLevel}', style: const TextStyle(color: Colors.white70)),
                trailing: const Icon(Icons.chevron_right, color: Colors.white38),
                onTap: () => _showDetails(context, a),
              );
            },
          );
        },
      ),
    );
  }

  void _showDetails(BuildContext context, ScamHotspot a) {
    final Future<List<AlertComment>> commentsFuture = SupabaseService.getAlertComments(a.id);

    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF0D110D),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (_) {
        return SizedBox(
          height: MediaQuery.of(context).size.height * 0.75,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(child: Text(a.name, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700))),
                    Chip(
                      backgroundColor: _severityColor(a.severityLevel),
                      label: Text(a.severityLevel.toUpperCase(), style: const TextStyle(color: Colors.white)),
                    )
                  ],
                ),
                const SizedBox(height: 8),
                Text(a.city, style: const TextStyle(color: Colors.white70)),
                const SizedBox(height: 12),
                Text(a.description, style: const TextStyle(color: Colors.white60)),
                const SizedBox(height: 20),
                const Text('Comments', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600)),
                const SizedBox(height: 8),
                Expanded(
                  child: FutureBuilder<List<AlertComment>>(
                    future: commentsFuture,
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Center(child: CircularProgressIndicator());
                      }
                      if (snapshot.hasError) {
                        return Center(child: Text('Error: ${snapshot.error}', style: const TextStyle(color: Colors.white60)));
                      }
                      final comments = snapshot.data ?? [];
                      if (comments.isEmpty) {
                        return const Center(child: Text('No comments yet.', style: TextStyle(color: Colors.white54)));
                      }
                      return ListView.separated(
                        itemCount: comments.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 12),
                        itemBuilder: (context, index) {
                          final comment = comments[index];
                          return Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: const Color(0xFF121312),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(comment.author, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
                                    Text(
                                      comment.createdAt.toLocal().toString().split('.').first,
                                      style: const TextStyle(color: Colors.white38, fontSize: 12),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Text(comment.text, style: const TextStyle(color: Colors.white70)),
                              ],
                            ),
                          );
                        },
                      );
                    },
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: () async {
                        Navigator.pop(context);
                        try {
                          await SupabaseService.acknowledgeAlert(a.id);
                          setState(() {
                            _alertsFuture = SupabaseService.getAlerts();
                          });
                          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Acknowledged')));
                        } catch (e) {
                          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed: $e')));
                        }
                      },
                      child: const Text('Acknowledge'),
                    ),
                    const SizedBox(width: 8),
                    TextButton(
                      onPressed: () async {
                        Navigator.pop(context);
                        try {
                          await SupabaseService.dismissAlert(a.id);
                          setState(() {
                            _alertsFuture = SupabaseService.getAlerts();
                          });
                          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Dismissed')));
                        } catch (e) {
                          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed: $e')));
                        }
                      },
                      child: const Text('Dismiss'),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton(
                      onPressed: () async {
                        Navigator.pop(context);
                        try {
                          await SupabaseService.resolveAlert(a.id);
                          setState(() {
                            _alertsFuture = SupabaseService.getAlerts();
                          });
                          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Marked as resolved')));
                        } catch (e) {
                          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed: $e')));
                        }
                      },
                      child: const Text('Resolve'),
                    ),
                    const SizedBox(width: 8),
                    OutlinedButton(
                      onPressed: () {
                        Navigator.pop(context);
                        _showCommentDialog(context, a.id);
                      },
                      child: const Text('Comment'),
                    ),
                  ],
                )
              ],
            ),
          ),
        );
      },
    );
  }

    void _showCommentDialog(BuildContext context, String alertId) {
      final _controller = TextEditingController();
      showDialog(
        context: context,
        builder: (_) => AlertDialog(
          title: const Text('Add comment'),
          content: TextField(
            controller: _controller,
            maxLines: 4,
            decoration: const InputDecoration(hintText: 'Write a note...'),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                final text = _controller.text.trim();
                if (text.isEmpty) return;
                Navigator.pop(context);
                try {
                  await SupabaseService.addAlertComment(alertId: alertId, author: 'me', text: text);
                  setState(() {
                    _alertsFuture = SupabaseService.getAlerts();
                  });
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Comment added')));
                } catch (e) {
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed: $e')));
                }
              },
              child: const Text('Post'),
            ),
          ],
        ),
      );
    }
}
