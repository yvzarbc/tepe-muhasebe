import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/theme/app_theme.dart';
import '../core/utils/formatters.dart';
import '../viewmodels/accounting_viewmodel.dart';

/// Port of tepe-pancur.vercel.app layout:
/// - 5-tab Mobile Bottom Navigation (Ana Sayfa, Cariler, Teklifler, Giderler, Projeler)
/// - 11-module Dark Slate Drawer Sidebar + Dark Mode toggle + Tek Tıkla Yedek Al
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});
  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  String _activeView = 'dashboard';

  static const _bottomViews = ['dashboard', 'cariler', 'teklifler', 'giderler', 'projeler'];
  static const _viewTitles = {
    'dashboard': 'Ana Sayfa',
    'cariler': 'Cariler',
    'projeler': 'Projeler',
    'teklifler': 'Teklifler',
    'anakasa': 'Ana Kasa & Bankalar',
    'cekler': 'Çekler',
    'giderler': 'Şirket Giderleri',
    'vergiler': 'Vergiler',
    'araclar': 'Araç Giderleri',
    'raporlar': 'Özet Rapor',
    'ayarlar': 'Yedekleme & Ayarlar',
  };

  @override
  void initState() {
    super.initState();
    Future.microtask(() => context.read<AccountingViewModel>().loadAll());
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<AccountingViewModel>();
    final bottomIndex = _bottomViews.contains(_activeView) ? _bottomViews.indexOf(_activeView) : 0;

    return Scaffold(
      appBar: AppBar(
        title: Text(_viewTitles[_activeView] ?? 'Tepe Pancur'),
        actions: [
          IconButton(
            tooltip: 'Bulut Senkronizasyonu',
            onPressed: vm.isSyncing
                ? null
                : () async {
                    final msg = await vm.syncWithCloud();
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
                    }
                  },
            icon: vm.isSyncing
                ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                : const Icon(Icons.sync),
          ),
        ],
      ),
      drawer: Drawer(
        backgroundColor: AppTheme.slateDark,
        child: SafeArea(
          child: Column(
            children: [
              const ListTile(
                leading: CircleAvatar(backgroundColor: AppTheme.primaryBlue, child: Icon(Icons.window, color: Colors.white)),
                title: Text('Tepe Pancur', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 18)),
                subtitle: Text('Ön Muhasebe (Flutter)', style: TextStyle(color: Color(0xFF94A3B8), fontSize: 12)),
              ),
              const Divider(color: Color(0xFF1E293B)),
              Expanded(
                child: ListView(
                  children: _viewTitles.entries.map((entry) {
                    final selected = _activeView == entry.key;
                    return ListTile(
                      selected: selected,
                      selectedTileColor: AppTheme.primaryBlue,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                      title: Text(
                        entry.value,
                        style: TextStyle(color: selected ? Colors.white : const Color(0xFFCBD5E1), fontWeight: selected ? FontWeight.w700 : FontWeight.w500),
                      ),
                      onTap: () {
                        setState(() => _activeView = entry.key);
                        Navigator.pop(context);
                      },
                    );
                  }).toList(),
                ),
              ),
              const Divider(color: Color(0xFF1E293B)),
              ListTile(
                leading: Icon(vm.isDarkMode ? Icons.light_mode : Icons.dark_mode, color: const Color(0xFF93C5FD)),
                title: Text(vm.isDarkMode ? 'Aydınlık Mod' : 'Karanlık Mod', style: const TextStyle(color: Colors.white)),
                onTap: () => vm.toggleDarkMode(),
              ),
              ListTile(
                leading: const Icon(Icons.backup_outlined, color: Color(0xFF6EE7B7)),
                title: const Text('Tek Tıkla Yedek Al', style: TextStyle(color: Colors.white)),
                onTap: () async {
                  final jsonStr = await vm.createBackup();
                  if (context.mounted) {
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('JSON yedek oluşturuldu (${jsonStr.length} bayt).')),
                    );
                  }
                },
              ),
            ],
          ),
        ),
      ),
      body: vm.isLoading
          ? const Center(child: CircularProgressIndicator())
          : _buildActiveView(vm),
      bottomNavigationBar: NavigationBar(
        selectedIndex: bottomIndex,
        onDestinationSelected: (i) => setState(() => _activeView = _bottomViews[i]),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.dashboard_outlined), selectedIcon: Icon(Icons.dashboard), label: 'Ana Sayfa'),
          NavigationDestination(icon: Icon(Icons.people_outline), selectedIcon: Icon(Icons.people), label: 'Cariler'),
          NavigationDestination(icon: Icon(Icons.description_outlined), selectedIcon: Icon(Icons.description), label: 'Teklifler'),
          NavigationDestination(icon: Icon(Icons.receipt_long_outlined), selectedIcon: Icon(Icons.receipt_long), label: 'Giderler'),
          NavigationDestination(icon: Icon(Icons.architecture_outlined), selectedIcon: Icon(Icons.architecture), label: 'Projeler'),
        ],
      ),
    );
  }

  Widget _buildActiveView(AccountingViewModel vm) {
    switch (_activeView) {
      case 'dashboard':
        return _DashboardBody(vm: vm, onOpenView: (v) => setState(() => _activeView = v));
      case 'cariler':
        return _AccountsBody(vm: vm, filterTypes: const ['Musteri', 'Tedarikci']);
      case 'anakasa':
        return _AccountsBody(vm: vm, filterTypes: const ['Banka', 'KrediKarti']);
      case 'projeler':
        return _ProjectsBody(vm: vm);
      case 'teklifler':
        return _QuotesBody(vm: vm);
      case 'cekler':
        return _ExpensesBody(vm: vm, categoryFilter: 'Cek');
      case 'vergiler':
        return _ExpensesBody(vm: vm, categoryFilter: 'Vergi');
      case 'araclar':
        return _ExpensesBody(vm: vm, categoryFilter: 'AracGideri');
      case 'giderler':
        return _ExpensesBody(vm: vm, categoryFilter: null);
      case 'raporlar':
        return _SummaryReportBody(vm: vm);
      case 'ayarlar':
        return _SettingsBody(vm: vm);
      default:
        return _DashboardBody(vm: vm, onOpenView: (v) => setState(() => _activeView = v));
    }
  }
}

class _DashboardBody extends StatelessWidget {
  final AccountingViewModel vm;
  final ValueChanged<String> onOpenView;
  const _DashboardBody({required this.vm, required this.onOpenView});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(color: AppTheme.slateDark, borderRadius: BorderRadius.circular(14)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Tepe Pancur — Ön Muhasebe', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 16)),
              const SizedBox(height: 4),
              Text(vm.syncStatus, style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 12)),
            ],
          ),
        ),
        const SizedBox(height: 14),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 10,
          crossAxisSpacing: 10,
          childAspectRatio: 1.55,
          children: [
            _KpiTile('Ana Kasa & Banka', AppFormatters.currency(vm.totalKasaBanka), AppTheme.primaryBlue, () => onOpenView('anakasa')),
            _KpiTile('Toplam Alacak', AppFormatters.currency(vm.totalAlacak), AppTheme.emerald, () => onOpenView('cariler')),
            _KpiTile('Toplam Borç', AppFormatters.currency(vm.totalBorc), AppTheme.rose, () => onOpenView('cariler')),
            _KpiTile('Bekleyen Gider/Vergi', AppFormatters.currency(vm.totalGiderBekleyen), AppTheme.amber, () => onOpenView('vergiler')),
          ],
        ),
        const SizedBox(height: 16),
        const Text('Yaklaşan Vergi & Çek Ödemeleri', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
        const SizedBox(height: 8),
        ...vm.expenses.where((e) => !e.isPaid).map((e) => Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                title: Text(e.title, style: const TextStyle(fontWeight: FontWeight.w600)),
                subtitle: Text('${e.category} • Vade: ${AppFormatters.date(e.dueDate)}'),
                trailing: Text(AppFormatters.currency(e.amount), style: const TextStyle(color: AppTheme.rose, fontWeight: FontWeight.w700)),
              ),
            )),
      ],
    );
  }
}

class _KpiTile extends StatelessWidget {
  final String title;
  final String value;
  final Color color;
  final VoidCallback onTap;
  const _KpiTile(this.title, this.value, this.color, this.onTap);

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(title, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
              Text(value, style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: color)),
            ],
          ),
        ),
      ),
    );
  }
}

class _AccountsBody extends StatelessWidget {
  final AccountingViewModel vm;
  final List<String> filterTypes;
  const _AccountsBody({required this.vm, required this.filterTypes});

  @override
  Widget build(BuildContext context) {
    final items = vm.accounts.where((a) => filterTypes.contains(a.accountType)).toList();
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: items.length,
      itemBuilder: (_, i) {
        final a = items[i];
        return Card(
          margin: const EdgeInsets.only(bottom: 10),
          child: ListTile(
            title: Text(a.name, style: const TextStyle(fontWeight: FontWeight.w700)),
            subtitle: Text('${a.accountType} • ${a.notes}'),
            trailing: Text(
              AppFormatters.currency(a.balance),
              style: TextStyle(fontWeight: FontWeight.w800, color: a.balance >= 0 ? AppTheme.emerald : AppTheme.rose),
            ),
          ),
        );
      },
    );
  }
}

class _ProjectsBody extends StatelessWidget {
  final AccountingViewModel vm;
  const _ProjectsBody({required this.vm});

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: vm.projects.length,
      itemBuilder: (_, i) {
        final p = vm.projects[i];
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(p.title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                const SizedBox(height: 4),
                Text('${p.clientName} • ${p.widthCm.toStringAsFixed(0)}×${p.heightCm.toStringAsFixed(0)} cm (${AppFormatters.area(p.areaSqm)})'),
                const SizedBox(height: 10),
                LinearProgressIndicator(value: p.paymentProgress, minHeight: 7, borderRadius: BorderRadius.circular(6)),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Tahsilat: ${AppFormatters.currency(p.paidAmount)}', style: const TextStyle(color: AppTheme.emerald, fontWeight: FontWeight.w600)),
                    Text('Bütçe: ${AppFormatters.currency(p.budget)}', style: const TextStyle(fontWeight: FontWeight.w700)),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _QuotesBody extends StatelessWidget {
  final AccountingViewModel vm;
  const _QuotesBody({required this.vm});

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: vm.quotes.length,
      itemBuilder: (_, i) {
        final q = vm.quotes[i];
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('${q.quoteNumber} • ${q.clientName}', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                const SizedBox(height: 4),
                Text(q.itemSummary),
                const SizedBox(height: 8),
                Text('${AppFormatters.area(q.totalAreaSqm)} × ${AppFormatters.currency(q.unitPricePerSqm)} + %20 KDV = ${AppFormatters.currency(q.grandTotal)}',
                    style: const TextStyle(color: AppTheme.primaryBlue, fontWeight: FontWeight.w700)),
                if (q.status != 'Onaylandi')
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: () => vm.convertQuoteToProject(q),
                      child: const Text('Onayla & Projeye Dönüştür'),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _ExpensesBody extends StatelessWidget {
  final AccountingViewModel vm;
  final String? categoryFilter;
  const _ExpensesBody({required this.vm, required this.categoryFilter});

  @override
  Widget build(BuildContext context) {
    final items = categoryFilter == null
        ? vm.expenses
        : vm.expenses.where((e) => e.category.startsWith(categoryFilter!)).toList();
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: items.length,
      itemBuilder: (_, i) {
        final e = items[i];
        return Card(
          margin: const EdgeInsets.only(bottom: 10),
          child: CheckboxListTile(
            value: e.isPaid,
            onChanged: (_) => vm.toggleExpensePaid(e),
            title: Text(e.title, style: const TextStyle(fontWeight: FontWeight.w600)),
            subtitle: Text('${e.category} • ${e.paymentMethod} • ${AppFormatters.date(e.dueDate)}'),
            secondary: Text(AppFormatters.currency(e.amount), style: TextStyle(fontWeight: FontWeight.w700, color: e.isPaid ? AppTheme.emerald : AppTheme.rose)),
          ),
        );
      },
    );
  }
}

class _SummaryReportBody extends StatelessWidget {
  final AccountingViewModel vm;
  const _SummaryReportBody({required this.vm});

  @override
  Widget build(BuildContext context) {
    final netPosition = vm.totalKasaBanka + vm.totalAlacak - vm.totalBorc - vm.totalGiderBekleyen;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Aylık Özet Rapor', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
                const SizedBox(height: 12),
                Text('Ana Kasa & Bankalar: ${AppFormatters.currency(vm.totalKasaBanka)}'),
                Text('Müşteri Alacakları: ${AppFormatters.currency(vm.totalAlacak)}'),
                Text('Tedarikçi & Kart Borçları: ${AppFormatters.currency(vm.totalBorc)}'),
                Text('Bekleyen Vergi & Çekler: ${AppFormatters.currency(vm.totalGiderBekleyen)}'),
                const Divider(height: 24),
                Text('Net Finansal Pozisyon: ${AppFormatters.currency(netPosition)}',
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppTheme.primaryBlue)),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _SettingsBody extends StatelessWidget {
  final AccountingViewModel vm;
  const _SettingsBody({required this.vm});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        SwitchListTile(
          title: const Text('Karanlık Mod (Dark Theme)'),
          subtitle: const Text('Tepe Pancur #0F172A koyu tema'),
          value: vm.isDarkMode,
          onChanged: (_) => vm.toggleDarkMode(),
        ),
        ListTile(
          leading: const Icon(Icons.backup),
          title: const Text('Tek Tıkla JSON Yedek Al'),
          subtitle: const Text('Tüm SQLite tablolarını dışa aktar'),
          onTap: () async {
            final data = await vm.createBackup();
            if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Yedek hazır (${data.length} bayt).')));
            }
          },
        ),
      ],
    );
  }
}
