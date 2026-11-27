import 'package:flutter/material.dart';

void main() {
  runApp(const SplitBillApp());
}

class SplitBillApp extends StatelessWidget {
  const SplitBillApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Сплит-счёт',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF0F1318),
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFF34D399),
          secondary: Color(0xFF60A5FA),
        ),
      ),
      home: const SplitBillScreen(),
    );
  }
}

class ExpenseItem {
  final String title;
  final double amount;
  final String? owner; // null = разделить поровну между всеми

  const ExpenseItem({required this.title, required this.amount, this.owner});
}

class SplitBillScreen extends StatefulWidget {
  const SplitBillScreen({super.key});

  @override
  State<SplitBillScreen> createState() => _SplitBillScreenState();
}

class _SplitBillScreenState extends State<SplitBillScreen> {
  final List<String> _people = ['Алиса', 'Максим', 'Дана'];
  final List<ExpenseItem> _items = [
    const ExpenseItem(title: 'Пицца на всех', amount: 4500, owner: null),
    const ExpenseItem(title: 'Латте', amount: 1200, owner: 'Алиса'),
    const ExpenseItem(title: 'Паста', amount: 2800, owner: 'Максим'),
  ];

  final TextEditingController _personController = TextEditingController();
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _amountController = TextEditingController();

  String? _selectedOwner; // null = на всех
  double _tipPercent = 10;

  @override
  void dispose() {
    _personController.dispose();
    _titleController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  void _addPerson() {
    final name = _personController.text.trim();
    if (name.isEmpty || _people.contains(name)) return;
    setState(() {
      _people.add(name);
      _personController.clear();
    });
  }

  void _addExpense() {
    final title = _titleController.text.trim();
    final raw = _amountController.text.replaceAll(',', '.').trim();
    final amount = double.tryParse(raw);
    if (title.isEmpty || amount == null || amount <= 0) return;

    setState(() {
      _items.add(
        ExpenseItem(title: title, amount: amount, owner: _selectedOwner),
      );
      _titleController.clear();
      _amountController.clear();
    });
  }

  double get _subtotal => _items.fold(0.0, (sum, item) => sum + item.amount);

  double get _totalWithTip => _subtotal * (1 + _tipPercent / 100.0);

  Map<String, double> _calculateShares() {
    final shares = <String, double>{for (final p in _people) p: 0.0};
    if (_people.isEmpty) return shares;

    for (final item in _items) {
      if (item.owner != null && shares.containsKey(item.owner)) {
        shares[item.owner!] = shares[item.owner!]! + item.amount;
      } else {
        final perPerson = item.amount / _people.length;
        for (final p in _people) {
          shares[p] = shares[p]! + perPerson;
        }
      }
    }

    final factor = 1 + _tipPercent / 100.0;
    shares.updateAll((_, value) => value * factor);
    return shares;
  }

  String _fmt(double v) => v.toStringAsFixed(0);

  @override
  Widget build(BuildContext context) {
    final shares = _calculateShares();

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text('Сплит-счёт'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Участники
          const Text(
            'Участники',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _personController,
                  onSubmitted: (_) => _addPerson(),
                  decoration: InputDecoration(
                    hintText: 'Имя участника',
                    filled: true,
                    fillColor: const Color(0xFF171C24),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              IconButton.filled(
                onPressed: _addPerson,
                icon: const Icon(Icons.person_add),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: _people
                .map(
                  (p) => Chip(
                    backgroundColor: const Color(0xFF171C24),
                    label: Text(p),
                    onDeleted: _people.length > 1
                        ? () {
                            setState(() {
                              _people.remove(p);
                              if (_selectedOwner == p) _selectedOwner = null;
                              _items.removeWhere((e) => e.owner == p);
                            });
                          }
                        : null,
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 18),

          // Добавление позиции
          const Text(
            'Добавить позицию',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                flex: 2,
                child: TextField(
                  controller: _titleController,
                  decoration: InputDecoration(
                    hintText: 'Название (кофе, такси...)',
                    filled: true,
                    fillColor: const Color(0xFF171C24),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: TextField(
                  controller: _amountController,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: InputDecoration(
                    hintText: 'Сумма',
                    filled: true,
                    fillColor: const Color(0xFF171C24),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<String?>(
                  value: _selectedOwner,
                  dropdownColor: const Color(0xFF171C24),
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: const Color(0xFF171C24),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                  ),
                  items: [
                    const DropdownMenuItem<String?>(
                      value: null,
                      child: Text('Общее (на всех)'),
                    ),
                    for (final p in _people)
                      DropdownMenuItem<String?>(
                        value: p,
                        child: Text('Только: $p'),
                      ),
                  ],
                  onChanged: (val) => setState(() => _selectedOwner = val),
                ),
              ),
              const SizedBox(width: 8),
              ElevatedButton.icon(
                onPressed: _addExpense,
                icon: const Icon(Icons.add),
                label: const Text('Добавить'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF34D399),
                  foregroundColor: Colors.black,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Чаевые
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Чаевые: ${_tipPercent.round()}%'),
              Text('Итого с чаевыми: ${_fmt(_totalWithTip)}'),
            ],
          ),
          Slider(
            value: _tipPercent,
            min: 0,
            max: 25,
            divisions: 5,
            label: '${_tipPercent.round()}%',
            onChanged: (v) => setState(() => _tipPercent = v),
          ),
          const SizedBox(height: 10),

          // Итоги по людям
          const Text(
            'К оплате каждому',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          ..._people.map(
            (p) => Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: const Color(0xFF171C24),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: Colors.white12),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    p,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    _fmt(shares[p] ?? 0),
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF34D399),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Список позиций
          const Text(
            'Позиции в чеке',
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 6),
          ...List.generate(_items.length, (i) {
            final item = _items[i];
            return ListTile(
              dense: true,
              contentPadding: EdgeInsets.zero,
              title: Text(item.title),
              subtitle: Text(
                item.owner == null ? 'На всех' : 'Для: ${item.owner}',
                style: const TextStyle(color: Colors.white54, fontSize: 12),
              ),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    _fmt(item.amount),
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete_outline, size: 20),
                    onPressed: () => setState(() => _items.removeAt(i)),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}
