// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import '../../transactions/presentation/transactions_page.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key, required this.user, required this.onLogout});
  final Map<String, dynamic> user;
  final VoidCallback onLogout;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tài chính cá nhân'),
        actions: [
          IconButton(
              onPressed: onLogout,
              tooltip: 'Đăng xuất',
              icon: const Icon(Icons.logout))
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text('Tổng quan', style: Theme.of(context).textTheme.headlineSmall),
          Text('Xin chào, ${user['display_name'] ?? user['email'] ?? ''}'),
          const SizedBox(height: 12),
          Card(child: ListTile(leading: const Icon(Icons.receipt_long), title: const Text('Giao dịch thu chi'), subtitle: const Text('Thêm khoản thu chi, xem và lọc lịch sử'), trailing: const Icon(Icons.chevron_right), onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const TransactionsPage())))),
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const TransactionsPage())),
            icon: const Icon(Icons.add),
            label: const Text('Quản lý giao dịch'),
          ),
        ],
      ),
    );
  }
}
