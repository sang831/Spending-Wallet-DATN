// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../../transactions/data/transaction_api.dart';
import '../../transactions/presentation/transactions_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key, required this.user, required this.onLogout});
  final Map<String, dynamic> user;
  final VoidCallback onLogout;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _api = TransactionApi();
  List<Map<String, dynamic>> _transactions = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() { _loading = true; _error = null; });
    try {
      final now = DateTime.now();
      final items = await _api.list(from: DateTime(now.year, now.month), to: DateTime(now.year, now.month + 1, 0));
      items.sort((a, b) => (b['transaction_date'] ?? '').toString().compareTo((a['transaction_date'] ?? '').toString()));
      if (mounted) setState(() { _transactions = items; _loading = false; });
    } catch (e) {
      if (mounted) setState(() { _error = e.toString().replaceFirst('Exception: ', ''); _loading = false; });
    }
  }

  num get _income => _transactions.where((t) => t['type'] == 'income').fold<num>(0, (sum, t) => sum + (num.tryParse('${t['amount']}') ?? 0));
  num get _expense => _transactions.where((t) => t['type'] != 'income').fold<num>(0, (sum, t) => sum + (num.tryParse('${t['amount']}') ?? 0));

  String _money(num value) => '${value.round().toString().replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (_) => '.')} ₫';
  String get _month => 'Tháng ${DateTime.now().month}, ${DateTime.now().year}';

  Future<void> _openTransactions({bool add = false}) async {
    await Navigator.push(context, MaterialPageRoute(builder: (_) => const TransactionsPage()));
    await _load();
    if (add && mounted) {
      // The history page keeps its own add action, so it remains the single entry point for the current CRUD flow.
    }
  }

  @override
  Widget build(BuildContext context) {
    final name = (widget.user['display_name'] ?? widget.user['email'] ?? 'bạn').toString();
    final recent = _transactions.take(4).toList();
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7F6),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF5F7F6),
        titleSpacing: 20,
        title: Row(children: [
          Container(width: 42, height: 42, decoration: BoxDecoration(color: const Color(0xFFDDF3EA), borderRadius: BorderRadius.circular(15)), child: const Icon(Icons.account_balance_wallet_rounded, color: Color(0xFF167451))),
          const SizedBox(width: 11),
          const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('MONEVA', style: TextStyle(fontSize: 12, letterSpacing: 1.6, fontWeight: FontWeight.w800, color: Color(0xFF167451))), Text('Ví của bạn', style: TextStyle(fontSize: 12, color: Color(0xFF77847E)))])
        ]),
        actions: [PopupMenuButton<String>(icon: const CircleAvatar(backgroundColor: Color(0xFFE5ECE8), child: Icon(Icons.person_outline_rounded, color: Color(0xFF33594A))), onSelected: (_) => widget.onLogout(), itemBuilder: (_) => const [PopupMenuItem(value: 'logout', child: Text('Đăng xuất'))])],
      ),
      body: RefreshIndicator(onRefresh: _load, child: ListView(padding: const EdgeInsets.fromLTRB(20, 8, 20, 28), children: [
        Text('Xin chào, $name 👋', maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 23, fontWeight: FontWeight.w750, color: Color(0xFF17251E))),
        const SizedBox(height: 4),
        Row(children: [const Icon(Icons.calendar_month_outlined, size: 16, color: Color(0xFF7B8982)), const SizedBox(width: 6), Text(_month, style: const TextStyle(color: Color(0xFF7B8982), fontSize: 13)), const Spacer(), const Text('● Đang cập nhật', style: TextStyle(fontSize: 11, color: Color(0xFF27815B))) ]),
        const SizedBox(height: 20),
        _balanceCard(),
        const SizedBox(height: 20),
        Row(children: [
          Expanded(child: _summaryCard('Thu nhập', _money(_income), Icons.south_west_rounded, const Color(0xFF168254), const Color(0xFFE5F5EC))),
          const SizedBox(width: 12),
          Expanded(child: _summaryCard('Chi tiêu', _money(_expense), Icons.north_east_rounded, const Color(0xFFE27454), const Color(0xFFFFEEE8))),
        ]),
        const SizedBox(height: 22),
        _sectionHeader('Thao tác nhanh', null),
        const SizedBox(height: 12),
        Row(children: [
          Expanded(child: _quickAction(Icons.add_rounded, 'Thêm giao dịch', const Color(0xFF167451), () => _openTransactions())),
          const SizedBox(width: 12),
          Expanded(child: _quickAction(Icons.document_scanner_outlined, 'Quét hóa đơn', const Color(0xFF5476C8), () => ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Tính năng quét hóa đơn đang được phát triển.'))))),
        ]),
        const SizedBox(height: 24),
        _sectionHeader('Giao dịch gần đây', 'Xem tất cả', () => _openTransactions()),
        const SizedBox(height: 10),
        if (_loading) const Padding(padding: EdgeInsets.all(24), child: Center(child: CircularProgressIndicator()))
        else if (_error != null) _emptyState(Icons.cloud_off_outlined, 'Chưa tải được giao dịch', _error!, action: TextButton(onPressed: _load, child: const Text('Thử lại')))
        else if (recent.isEmpty) _emptyState(Icons.receipt_long_outlined, 'Chưa có giao dịch', 'Thêm khoản thu hoặc chi đầu tiên để bắt đầu theo dõi.', action: TextButton.icon(onPressed: () => _openTransactions(), icon: const Icon(Icons.add), label: const Text('Thêm giao dịch')))
        else ...recent.map(_transactionTile),
        const SizedBox(height: 18),
        _budgetCard(),
      ])),
      bottomNavigationBar: NavigationBar(height: 68, selectedIndex: 0, backgroundColor: Colors.white, indicatorColor: const Color(0xFFDDF3EA), onDestinationSelected: (index) { if (index == 1) _openTransactions(); if (index == 3) widget.onLogout(); if (index == 2) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Báo cáo sẽ có trong phiên bản tiếp theo.'))); }, destinations: const [NavigationDestination(icon: Icon(Icons.grid_view_rounded), label: 'Tổng quan'), NavigationDestination(icon: Icon(Icons.receipt_long_outlined), label: 'Giao dịch'), NavigationDestination(icon: Icon(Icons.insights_outlined), label: 'Báo cáo'), NavigationDestination(icon: Icon(Icons.person_outline_rounded), label: 'Tài khoản')]),
    );
  }

  Widget _balanceCard() => Container(padding: const EdgeInsets.all(21), decoration: BoxDecoration(gradient: const LinearGradient(colors: [Color(0xFF176B4E), Color(0xFF218461)], begin: Alignment.topLeft, end: Alignment.bottomRight), borderRadius: BorderRadius.circular(24), boxShadow: [BoxShadow(color: const Color(0xFF176B4E).withOpacity(.18), blurRadius: 22, offset: const Offset(0, 10))]), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Row(children: [const Text('TỔNG THU - CHI THÁNG NÀY', style: TextStyle(color: Colors.white70, fontSize: 11, letterSpacing: .7, fontWeight: FontWeight.w600)), const Spacer(), const Icon(Icons.more_horiz, color: Colors.white70)]),
    const SizedBox(height: 10),
    Text(_money(_income - _expense), style: const TextStyle(color: Colors.white, fontSize: 30, fontWeight: FontWeight.w800, letterSpacing: -.6)),
    const SizedBox(height: 18),
    Container(height: 1, color: Colors.white.withOpacity(.2)), const SizedBox(height: 14),
    Row(children: [const Icon(Icons.south_west_rounded, color: Color(0xFFA9E5C3), size: 16), const SizedBox(width: 7), Text('Thu ${_money(_income)}', style: const TextStyle(color: Colors.white, fontSize: 12)), const Spacer(), const Icon(Icons.north_east_rounded, color: Color(0xFFFFC3AE), size: 16), const SizedBox(width: 7), Text('Chi ${_money(_expense)}', style: const TextStyle(color: Colors.white, fontSize: 12))]),
  ]));

  Widget _summaryCard(String label, String amount, IconData icon, Color color, Color tint) => Container(padding: const EdgeInsets.all(15), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(19), border: Border.all(color: const Color(0xFFE9EEEB))), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Container(width: 34, height: 34, decoration: BoxDecoration(color: tint, borderRadius: BorderRadius.circular(11)), child: Icon(icon, color: color, size: 18)), const SizedBox(height: 12), Text(label, style: const TextStyle(fontSize: 12, color: Color(0xFF7B8982))), const SizedBox(height: 4), FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: Text(amount, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w750, color: Color(0xFF17251E))))]));

  Widget _quickAction(IconData icon, String label, Color color, VoidCallback onTap) => Material(color: Colors.white, borderRadius: BorderRadius.circular(18), child: InkWell(onTap: onTap, borderRadius: BorderRadius.circular(18), child: Container(padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 12), decoration: BoxDecoration(borderRadius: BorderRadius.circular(18), border: Border.all(color: const Color(0xFFE9EEEB))), child: Row(children: [Container(width: 38, height: 38, decoration: BoxDecoration(color: color.withOpacity(.1), borderRadius: BorderRadius.circular(12)), child: Icon(icon, color: color)), const SizedBox(width: 10), Expanded(child: Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w650, color: Color(0xFF26372F))))]))));

  Widget _sectionHeader(String title, String? action, [VoidCallback? onTap]) => Row(children: [Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w750, color: Color(0xFF17251E))), const Spacer(), if (action != null) TextButton(onPressed: onTap, style: TextButton.styleFrom(padding: EdgeInsets.zero, visualDensity: VisualDensity.compact), child: Text(action, style: const TextStyle(fontSize: 12, color: Color(0xFF167451))))]);

  Widget _transactionTile(Map<String, dynamic> t) {
    final income = t['type'] == 'income';
    final merchant = t['merchant']?.toString();
    final title = merchant == null || merchant.isEmpty ? (t['category_name'] ?? 'Giao dịch').toString() : merchant;
    final date = DateTime.tryParse('${t['transaction_date']}');
    final dateText = date == null ? '' : '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}';
    return Container(margin: const EdgeInsets.only(bottom: 8), padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: const Color(0xFFEEF1EF))), child: Row(children: [CircleAvatar(radius: 20, backgroundColor: income ? const Color(0xFFE5F5EC) : const Color(0xFFFFEEE8), child: Icon(income ? Icons.south_west_rounded : Icons.north_east_rounded, size: 18, color: income ? const Color(0xFF168254) : const Color(0xFFE27454))), const SizedBox(width: 11), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w650, fontSize: 13, color: Color(0xFF26372F))), const SizedBox(height: 3), Text('${t['category_name'] ?? 'Khác'} · $dateText', style: const TextStyle(fontSize: 11, color: Color(0xFF8A9690)))])), Text('${income ? '+' : '−'}${_money(num.tryParse('${t['amount']}') ?? 0)}', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w750, color: income ? const Color(0xFF168254) : const Color(0xFF26372F)))]));
  }

  Widget _emptyState(IconData icon, String title, String description, {Widget? action}) => Container(padding: const EdgeInsets.all(20), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18)), child: Column(children: [Icon(icon, size: 28, color: const Color(0xFF7D9387)), const SizedBox(height: 8), Text(title, style: const TextStyle(fontWeight: FontWeight.w700)), const SizedBox(height: 4), Text(description, textAlign: TextAlign.center, style: const TextStyle(fontSize: 12, color: Color(0xFF7B8982))), if (action != null) action]));

  Widget _budgetCard() => Container(padding: const EdgeInsets.all(16), decoration: BoxDecoration(color: const Color(0xFFEAF3EF), borderRadius: BorderRadius.circular(18)), child: Row(children: [Container(width: 38, height: 38, decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)), child: const Icon(Icons.savings_outlined, color: Color(0xFF167451))), const SizedBox(width: 11), const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('Ngân sách tháng', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13, color: Color(0xFF26372F))), SizedBox(height: 3), Text('Tính năng đang được phát triển', style: TextStyle(fontSize: 11, color: Color(0xFF718078)))])), const Icon(Icons.chevron_right, color: Color(0xFF718078))]));
}
