// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import '../data/transaction_api.dart';

class TransactionsPage extends StatefulWidget {
  const TransactionsPage({super.key});
  @override
  State<TransactionsPage> createState() => _TransactionsPageState();
}

class _TransactionsPageState extends State<TransactionsPage> {
  final _api = TransactionApi();
  List<Map<String, dynamic>> _items = [], _categories = [];
  bool _loading = true;
  String? _error, _category;
  DateTime? _from, _to;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final results = await Future.wait([
        _api.list(from: _from, to: _to, categoryId: _category),
        _api.categories('income'),
        _api.categories('expense')
      ]);
      if (!mounted) return;
      setState(() {
        _items = results[0];
        _categories = [...results[1], ...results[2]];
        _loading = false;
      });
    } catch (e) {
      if (mounted)
        setState(() {
          _error = e.toString().replaceFirst('Exception: ', '');
          _loading = false;
        });
    }
  }

  Future<void> _edit([Map<String, dynamic>? item]) async {
    final changed = await Navigator.push<bool>(
        context,
        MaterialPageRoute(
            builder: (_) => TransactionForm(
                api: _api, categories: _categories, item: item)));
    if (changed == true) _load();
  }

  Future<void> _delete(Map<String, dynamic> item) async {
    final ok = await showDialog<bool>(
        context: context,
        builder: (c) => AlertDialog(
                title: const Text('Xóa giao dịch?'),
                content: const Text('Giao dịch này sẽ bị xóa khỏi lịch sử.'),
                actions: [
                  TextButton(
                      onPressed: () => Navigator.pop(c, false),
                      child: const Text('Hủy')),
                  FilledButton(
                      onPressed: () => Navigator.pop(c, true),
                      child: const Text('Xóa'))
                ]));
    if (ok != true) return;
    try {
      await _api.delete(item['id'].toString());
      _load();
    } catch (e) {
      if (mounted)
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(e.toString())));
    }
  }

  Future<void> _pickDate(bool start) async {
    final value = await showDatePicker(
        context: context,
        initialDate:
            start ? (_from ?? DateTime.now()) : (_to ?? DateTime.now()),
        firstDate: DateTime(2000),
        lastDate: DateTime(2100));
    if (value != null) {
      setState(() {
        if (start) {
          _from = value;
        } else {
          _to = value;
        }
      });
      _load();
    }
  }

  String _fmtDate(String s) {
    final d = DateTime.tryParse(s);
    return d == null
        ? s
        : '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Lịch sử giao dịch'), actions: [
          IconButton(onPressed: _load, icon: const Icon(Icons.refresh))
        ]),
        floatingActionButton: FloatingActionButton.extended(
            onPressed: () => _edit(),
            icon: const Icon(Icons.add),
            label: const Text('Thêm giao dịch')),
        body: Column(children: [
          Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
              child: Wrap(spacing: 8, children: [
                OutlinedButton.icon(
                    onPressed: () => _pickDate(true),
                    icon: const Icon(Icons.calendar_today),
                    label: Text(_from == null
                        ? 'Từ ngày'
                        : _fmtDate(TransactionApiDate.date(_from!)))),
                OutlinedButton.icon(
                    onPressed: () => _pickDate(false),
                    icon: const Icon(Icons.event),
                    label: Text(_to == null
                        ? 'Đến ngày'
                        : _fmtDate(TransactionApiDate.date(_to!)))),
                DropdownButton<String?>(
                    value: _category,
                    hint: const Text('Danh mục'),
                    items: [
                      const DropdownMenuItem(
                          value: null, child: Text('Tất cả danh mục')),
                      ..._categories.map((c) => DropdownMenuItem(
                          value: c['id'] as String,
                          child: Text(c['name'] as String)))
                    ],
                    onChanged: (v) {
                      setState(() => _category = v);
                      _load();
                    }),
                if (_from != null || _to != null || _category != null)
                  TextButton(
                      onPressed: () {
                        setState(() {
                          _from = null;
                          _to = null;
                          _category = null;
                        });
                        _load();
                      },
                      child: const Text('Xóa lọc')),
              ])),
          Expanded(
              child: _loading
                  ? const Center(child: CircularProgressIndicator())
                  : _error != null
                      ? Center(
                          child:
                              Column(mainAxisSize: MainAxisSize.min, children: [
                          Text(_error!, textAlign: TextAlign.center),
                          TextButton(
                              onPressed: _load, child: const Text('Thử lại'))
                        ]))
                      : _items.isEmpty
                          ? const Center(
                              child: Text('Chưa có giao dịch phù hợp.'))
                          : RefreshIndicator(
                              onRefresh: _load,
                              child: ListView.builder(
                                  padding: const EdgeInsets.only(bottom: 90),
                                  itemCount: _items.length,
                                  itemBuilder: (context, i) {
                                    final t = _items[i],
                                        income = t['type'] == 'income';
                                    return ListTile(
                                        leading: CircleAvatar(
                                            child: Icon(
                                                income
                                                    ? Icons.arrow_downward
                                                    : Icons.arrow_upward,
                                                color: income
                                                    ? Colors.green
                                                    : Colors.deepOrange)),
                                        title: Text(t['merchant']
                                                    ?.toString()
                                                    .isNotEmpty ==
                                                true
                                            ? t['merchant']
                                            : t['category_name']),
                                        subtitle: Text(
                                            '${t['category_name']} • ${_fmtDate(t['transaction_date'])}${t['note']?.toString().isNotEmpty == true ? ' • ${t['note']}' : ''}'),
                                        trailing: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Text(
                                                  '${income ? '+' : '-'}${_money(t['amount'])} đ',
                                                  style: TextStyle(
                                                      color: income
                                                          ? Colors.green
                                                          : Colors.deepOrange,
                                                      fontWeight:
                                                          FontWeight.bold)),
                                              PopupMenuButton<String>(
                                                  onSelected: (v) => v == 'edit'
                                                      ? _edit(t)
                                                      : _delete(t),
                                                  itemBuilder: (_) => const [
                                                        PopupMenuItem(
                                                            value: 'edit',
                                                            child: Text('Sửa')),
                                                        PopupMenuItem(
                                                            value: 'delete',
                                                            child: Text('Xóa'))
                                                      ])
                                            ]),
                                        onTap: () => _edit(t));
                                  }))),
        ]),
      );
  String _money(dynamic v) {
    final n = (num.tryParse('$v') ?? 0).round().toString();
    return n.replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (_) => '.');
  }
}

class TransactionForm extends StatefulWidget {
  const TransactionForm(
      {super.key, required this.api, required this.categories, this.item});
  final TransactionApi api;
  final List<Map<String, dynamic>> categories;
  final Map<String, dynamic>? item;
  @override
  State<TransactionForm> createState() => _TransactionFormState();
}

class _TransactionFormState extends State<TransactionForm> {
  final _form = GlobalKey<FormState>();
  late String _type, _category;
  late DateTime _date;
  late TextEditingController _amount, _merchant, _note;
  bool _saving = false;
  List<Map<String, dynamic>> get _choices =>
      widget.categories.where((c) => c['type'] == _type).toList();
  @override
  void initState() {
    super.initState();
    final i = widget.item;
    _type = i?['type'] as String? ?? 'expense';
    _date = DateTime.tryParse(i?['transaction_date']?.toString() ?? '') ??
        DateTime.now();
    _amount = TextEditingController(text: i?['amount']?.toString() ?? '');
    _merchant = TextEditingController(text: i?['merchant']?.toString() ?? '');
    _note = TextEditingController(text: i?['note']?.toString() ?? '');
    _category =
        i?['category_id']?.toString() ?? _choices.first['id'].toString();
  }

  @override
  void dispose() {
    _amount.dispose();
    _merchant.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      await widget.api.save({
        'type': _type,
        'amount': _amount.text.trim(),
        'currency': 'VND',
        'category_id': _category,
        'transaction_date': TransactionApiDate.date(_date),
        'merchant': _merchant.text.trim(),
        'note': _note.text.trim()
      }, id: widget.item?['id']?.toString());
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (mounted)
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text(e.toString().replaceFirst('Exception: ', ''))));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
      appBar: AppBar(
          title:
              Text(widget.item == null ? 'Thêm giao dịch' : 'Sửa giao dịch')),
      body: _choices.isEmpty
          ? const Center(child: Text('Không tải được danh mục.'))
          : Form(
              key: _form,
              child: ListView(padding: const EdgeInsets.all(20), children: [
                SegmentedButton<String>(
                    segments: const [
                      ButtonSegment(
                          value: 'expense',
                          label: Text('Chi tiêu'),
                          icon: Icon(Icons.arrow_upward)),
                      ButtonSegment(
                          value: 'income',
                          label: Text('Thu nhập'),
                          icon: Icon(Icons.arrow_downward))
                    ],
                    selected: {
                      _type
                    },
                    onSelectionChanged: _saving
                        ? null
                        : (s) => setState(() {
                              _type = s.first;
                              _category = _choices.first['id'].toString();
                            })),
                const SizedBox(height: 16),
                TextFormField(
                    controller: _amount,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(
                        labelText: 'Số tiền (VND)',
                        border: OutlineInputBorder()),
                    validator: (v) {
                      final n = num.tryParse(
                          (v ?? '').replaceAll('.', '').replaceAll(',', '.'));
                      return n == null || n <= 0
                          ? 'Nhập số tiền lớn hơn 0.'
                          : null;
                    }),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: _choices.any((c) => c['id'] == _category)
                      ? _category
                      : _choices.first['id'].toString(),
                  decoration: const InputDecoration(
                      labelText: 'Danh mục', border: OutlineInputBorder()),
                  items: _choices
                      .map((c) => DropdownMenuItem(
                          value: c['id'].toString(),
                          child: Text(c['name'].toString())))
                      .toList(),
                  onChanged: (v) => setState(() => _category = v!),
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                    onPressed: _saving
                        ? null
                        : () async {
                            final v = await showDatePicker(
                                context: context,
                                initialDate: _date,
                                firstDate: DateTime(2000),
                                lastDate: DateTime(2100));
                            if (v != null) setState(() => _date = v);
                          },
                    icon: const Icon(Icons.calendar_month),
                    label: Text(
                        'Ngày: ${_date.day}/${_date.month}/${_date.year}')),
                const SizedBox(height: 12),
                TextFormField(
                    controller: _merchant,
                    maxLength: 120,
                    decoration: const InputDecoration(
                        labelText: 'Tên khoản thu / nơi giao dịch',
                        border: OutlineInputBorder())),
                const SizedBox(height: 12),
                TextFormField(
                    controller: _note,
                    maxLength: 500,
                    decoration: const InputDecoration(
                        labelText: 'Ghi chú (không bắt buộc)',
                        border: OutlineInputBorder())),
                const SizedBox(height: 16),
                FilledButton(
                    onPressed: _saving ? null : _submit,
                    child: _saving
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator())
                        : const Text('Lưu giao dịch')),
              ])));
}

abstract final class TransactionApiDate {
  static String date(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
}
