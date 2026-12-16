import 'package:flutter/material.dart';
import 'package:vuna_grain/home_beacon/home_beacon_service.dart';

class HomeBeaconScreen extends StatefulWidget {
  const HomeBeaconScreen({super.key});

  @override
  State<HomeBeaconScreen> createState() => _HomeBeaconScreenState();
}

class _HomeBeaconScreenState extends State<HomeBeaconScreen> {
  final _service = HomeBeaconService();
  final _nameController = TextEditingController();
  final _messageController = TextEditingController();
  List<Map<String, dynamic>> _announcements = [];
  Map<String, dynamic> _config = const {};
  String _category = 'idea';
  bool _loading = true;
  bool _sending = false;
  String? _error;

  bool get _feedbackEnabled => _config['feedback_enabled'] == true;
  bool get _maintenance => _config['maintenance_mode'] == true;

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _messageController.dispose();
    _service.close();
    super.dispose();
  }

  Future<void> _refresh() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final results = await Future.wait([
        _service.fetchAnnouncements(),
        _service.fetchConfig(),
      ]);
      if (!mounted) return;
      setState(() {
        _announcements = results[0] as List<Map<String, dynamic>>;
        _config = results[1] as Map<String, dynamic>;
        _loading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = error.toString();
      });
    }
  }

  Future<void> _submitFeedback() async {
    final name = _nameController.text.trim();
    final message = _messageController.text.trim();
    if (name.isEmpty || message.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter your name and feedback message.')),
      );
      return;
    }
    if (name.length > 80 || message.length > 1200) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Name limit is 80 characters; message limit is 1,200.')),
      );
      return;
    }
    setState(() => _sending = true);
    try {
      final accepted = await _service.submitFeedback(
        category: _category,
        message: message,
        senderName: name,
      );
      if (!mounted) return;
      if (accepted) {
        _nameController.clear();
        _messageController.clear();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Feedback submitted. Thank you.')),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Feedback was not accepted. Please try again later.')),
        );
      }
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not submit feedback: $error')),
      );
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  String _dateText(dynamic value) {
    if (value == null) return '';
    final date = DateTime.tryParse(value.toString());
    if (date == null) return '';
    final local = date.toLocal();
    return '${local.day.toString().padLeft(2, '0')}/${local.month.toString().padLeft(2, '0')}/${local.year}';
  }

  IconData _kindIcon(String kind) => switch (kind.toLowerCase()) {
    'warning' || 'alert' => Icons.warning_amber_rounded,
    'maintenance' => Icons.build_circle_outlined,
    'success' => Icons.check_circle_outline,
    _ => Icons.campaign_outlined,
  };

  @override
  Widget build(BuildContext context) => RefreshIndicator(
    onRefresh: _refresh,
    child: ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(20),
      children: [
        Row(
          children: [
            const Expanded(
              child: Text('Home Beacon', style: TextStyle(fontSize: 25, fontWeight: FontWeight.bold)),
            ),
            IconButton(
              tooltip: 'Refresh announcements',
              onPressed: _loading ? null : _refresh,
              icon: const Icon(Icons.refresh),
            ),
          ],
        ),
        const Text('House announcements, service status and feedback'),
        const SizedBox(height: 16),
        if (_loading) const LinearProgressIndicator(),
        if (_error != null) Card(
          child: ListTile(
            leading: const Icon(Icons.cloud_off, color: Colors.orange),
            title: const Text('Home Beacon unavailable'),
            subtitle: Text(_error!),
            trailing: TextButton(onPressed: _refresh, child: const Text('Retry')),
          ),
        ),
        if (_maintenance) Card(
          color: Theme.of(context).colorScheme.errorContainer,
          child: ListTile(
            leading: const Icon(Icons.construction),
            title: const Text('Maintenance notice'),
            subtitle: Text((_config['maintenance_message'] ?? 'This house is currently in maintenance mode.').toString()),
          ),
        ),
        const SizedBox(height: 8),
        const Text('ANNOUNCEMENTS', style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1.1)),
        const SizedBox(height: 8),
        if (!_loading && _announcements.isEmpty && _error == null)
          const Card(child: Padding(
            padding: EdgeInsets.all(18),
            child: Text('No current announcements. Pull down to refresh.'),
          )),
        for (final item in _announcements)
          Card(
            child: ListTile(
              leading: Icon(_kindIcon((item['kind'] ?? '').toString())),
              title: Text((item['title'] ?? 'Announcement').toString()),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 5),
                  Text((item['message'] ?? '').toString()),
                  if (_dateText(item['starts_at']).isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Text('From ${_dateText(item['starts_at'])}', style: Theme.of(context).textTheme.bodySmall),
                  ],
                ],
              ),
              isThreeLine: true,
            ),
          ),
        const SizedBox(height: 20),
        const Text('FEEDBACK', style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1.1)),
        const SizedBox(height: 8),
        if (!_feedbackEnabled)
          const Card(child: ListTile(
            leading: Icon(Icons.lock_outline),
            title: Text('Feedback is currently closed'),
            subtitle: Text('The house owner can enable the feedback inbox from the Home Beacon Manage panel.'),
          ))
        else
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text('Send feedback to the VunaGrain team'),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _nameController,
                    maxLength: 80,
                    decoration: const InputDecoration(labelText: 'Your name or project', border: OutlineInputBorder()),
                  ),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<String>(
                    initialValue: _category,
                    decoration: const InputDecoration(labelText: 'Category', border: OutlineInputBorder()),
                    items: const [
                      DropdownMenuItem(value: 'idea', child: Text('Idea')),
                      DropdownMenuItem(value: 'issue', child: Text('Issue')),
                      DropdownMenuItem(value: 'other', child: Text('Other')),
                    ],
                    onChanged: (value) { if (value != null) setState(() => _category = value); },
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _messageController,
                    maxLength: 1200,
                    maxLines: 4,
                    decoration: const InputDecoration(labelText: 'Your feedback', alignLabelWithHint: true, border: OutlineInputBorder()),
                  ),
                  const SizedBox(height: 8),
                  FilledButton.icon(
                    onPressed: _sending ? null : _submitFeedback,
                    icon: _sending
                        ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                        : const Icon(Icons.send),
                    label: Text(_sending ? 'Sending…' : 'Submit feedback'),
                  ),
                ],
              ),
            ),
          ),
      ],
    ),
  );
}
