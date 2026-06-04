import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/models/app_log_model.dart';
import '../../../data/repositories/admin_repository.dart';
import '../../auth/bloc/auth_bloc.dart';
import '../../auth/bloc/auth_event.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AdminScreen extends StatefulWidget {
  const AdminScreen({super.key});

  @override
  State<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  Map<String, dynamic> _stats = {};
  List<AppLogModel> _logs = [];
  List<AppLogModel> _errorLogs = [];
  bool _loading = true;
  String _logFilter = 'Tümü';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadData();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    // Oturum kontrolü
    final user = Supabase.instance.client.auth.currentUser;
    if (user == null) return;

    setState(() => _loading = true);
    try {
      final repo = context.read<AdminRepository>();
      final stats = await repo.getDashboardStats();
      final logs = await repo.getLogs();
      final errorLogs = await repo.getLogs(level: 'ERROR');
      setState(() {
        _stats = stats;
        _logs = logs;
        _errorLogs = errorLogs;
        _loading = false;
      });
    } catch (e) {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Paneli'),
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: _loadData),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () {
              context.read<AuthBloc>().add(AuthLogoutRequested());
              context.go('/login');
            },
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Dashboard'),
            Tab(text: 'Loglar'),
            Tab(text: 'Hata Logları'),
          ],
        ),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : TabBarView(
              controller: _tabController,
              children: [
                _buildDashboard(),
                _buildLogs(_logs, showFilter: true),
                _buildLogs(_errorLogs),
              ],
            ),
    );
  }

  Widget _buildDashboard() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Genel Bakış',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 16),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 1.4,
            children: [
              _AdminStatCard(
                title: 'Toplam Kullanıcı',
                value: '${_stats['total_users'] ?? 0}',
                icon: Icons.people_outline,
                color: AppTheme.primaryColor,
              ).animate().fadeIn(delay: 100.ms),
              _AdminStatCard(
                title: 'Bugün Oluşturulan Görev',
                value: '${_stats['tasks_today'] ?? 0}',
                icon: Icons.task_outlined,
                color: AppTheme.chainActive,
              ).animate().fadeIn(delay: 200.ms),
              _AdminStatCard(
                title: 'Hata Logu',
                value: '${_stats['error_logs'] ?? 0}',
                icon: Icons.error_outline,
                color: AppTheme.errorColor,
              ).animate().fadeIn(delay: 300.ms),
              _AdminStatCard(
                title: 'Toplam Log',
                value: '${_logs.length}',
                icon: Icons.list_alt_outlined,
                color: AppTheme.warningColor,
              ).animate().fadeIn(delay: 400.ms),
            ],
          ),
          const SizedBox(height: 24),
          const Text(
            'Son Aktiviteler',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 12),
          ..._logs.take(5).map((log) => _LogTile(log: log)),
        ],
      ),
    );
  }

  Widget _buildLogs(List<AppLogModel> logs, {bool showFilter = false}) {
    final filtered = _logFilter == 'Tümü'
        ? logs
        : logs.where((l) => l.level == _logFilter).toList();

    return Column(
      children: [
        if (showFilter)
          Padding(
            padding: const EdgeInsets.all(12),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: ['Tümü', 'INFO', 'WARNING', 'ERROR']
                    .map(
                      (f) => Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: FilterChip(
                          label: Text(f),
                          selected: _logFilter == f,
                          onSelected: (_) => setState(() => _logFilter = f),
                          selectedColor: AppTheme.primaryColor.withOpacity(
                            0.15,
                          ),
                          labelStyle: TextStyle(
                            color: _logFilter == f
                                ? AppTheme.primaryColor
                                : null,
                          ),
                        ),
                      ),
                    )
                    .toList(),
              ),
            ),
          ),
        Expanded(
          child: filtered.isEmpty
              ? const Center(child: Text('Log bulunamadı'))
              : ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: filtered.length,
                  itemBuilder: (context, i) => _LogTile(log: filtered[i]),
                ),
        ),
      ],
    );
  }
}

class _LogTile extends StatelessWidget {
  final AppLogModel log;

  const _LogTile({required this.log});

  Color get _levelColor {
    if (log.isError) return AppTheme.errorColor;
    if (log.isWarning) return AppTheme.warningColor;
    return AppTheme.chainActive;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(10),
        border: Border(left: BorderSide(color: _levelColor, width: 3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: _levelColor.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  log.level,
                  style: TextStyle(
                    fontSize: 11,
                    color: _levelColor,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '[${log.tag}]',
                style: TextStyle(fontSize: 11, color: Colors.grey[500]),
              ),
              const Spacer(),
              Text(
                '${log.createdAt.hour.toString().padLeft(2, '0')}:${log.createdAt.minute.toString().padLeft(2, '0')}',
                style: TextStyle(fontSize: 11, color: Colors.grey[500]),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(log.message, style: const TextStyle(fontSize: 13)),
          if (log.errorDetail != null) ...[
            const SizedBox(height: 4),
            Text(
              log.errorDetail!,
              style: TextStyle(fontSize: 11, color: Colors.grey[500]),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ],
      ),
    );
  }
}

class _AdminStatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const _AdminStatCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Icon(icon, color: color, size: 24),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value,
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                  color: color,
                ),
              ),
              Text(
                title,
                style: TextStyle(fontSize: 11, color: Colors.grey[600]),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
