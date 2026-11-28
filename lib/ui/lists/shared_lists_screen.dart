import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../config/theme_tokens.dart';
import '../../core/widgets/animated_mesh_gradient.dart';
import '../../core/widgets/glass_card.dart';
import '../../data/models/expense_model.dart';
import '../../data/repositories/app_repository.dart';

class SharedListsScreen extends StatefulWidget {
  final AppRepository appRepo;

  const SharedListsScreen({super.key, required this.appRepo});

  @override
  State<SharedListsScreen> createState() => _SharedListsScreenState();
}

class _SharedListsScreenState extends State<SharedListsScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  final List<SharedListItemModel> _items = [
    SharedListItemModel(id: '1', pairId: 'p1', title: 'Oat Milk & Berries', listType: 'groceries', isDone: false, createdAt: DateTime.now()),
    SharedListItemModel(id: '2', pairId: 'p1', title: 'Interstellar Rewatch', listType: 'movies', isDone: true, createdAt: DateTime.now()),
    SharedListItemModel(id: '3', pairId: 'p1', title: 'Ooty Tea Garden Trail', listType: 'places', isDone: false, createdAt: DateTime.now()),
    SharedListItemModel(id: '4', pairId: 'p1', title: 'Custom Engraved Keychain', listType: 'gifts', isDone: false, createdAt: DateTime.now()),
  ];

  final List<ExpenseModel> _expenses = [
    ExpenseModel(id: 'e1', pairId: 'p1', title: 'Cafe Brunch', amount: 840, paidByUserId: 'me', paidByName: 'Me', category: 'Food', createdAt: DateTime.now().subtract(const Duration(days: 1))),
    ExpenseModel(id: 'e2', pairId: 'p1', title: 'Movie Tickets', amount: 560, paidByUserId: 'partner', paidByName: 'Partner', category: 'Entertainment', createdAt: DateTime.now()),
  ];

  final _itemController = TextEditingController();
  String _selectedCategory = 'groceries';

  // Expense controllers
  final _expTitleController = TextEditingController();
  final _expAmountController = TextEditingController();
  bool _iPaid = true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _itemController.dispose();
    _expTitleController.dispose();
    _expAmountController.dispose();
    super.dispose();
  }

  void _addItem() {
    final t = _itemController.text.trim();
    if (t.isEmpty) return;
    HapticFeedback.lightImpact();
    setState(() {
      _items.insert(
        0,
        SharedListItemModel(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          pairId: 'p1',
          title: t,
          listType: _selectedCategory,
          createdAt: DateTime.now(),
        ),
      );
      _itemController.clear();
    });
    Navigator.of(context).pop();
  }

  void _addExpense() {
    final title = _expTitleController.text.trim();
    final amt = double.tryParse(_expAmountController.text.trim());
    if (title.isEmpty || amt == null || amt <= 0) return;

    HapticFeedback.lightImpact();
    setState(() {
      _expenses.insert(
        0,
        ExpenseModel(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          pairId: 'p1',
          title: title,
          amount: amt,
          paidByUserId: _iPaid ? 'me' : 'partner',
          paidByName: _iPaid ? 'Me' : 'Partner',
          createdAt: DateTime.now(),
        ),
      );
      _expTitleController.clear();
      _expAmountController.clear();
    });
    Navigator.of(context).pop();
  }

  double get _myNetBalance {
    double myPaid = 0;
    double partnerPaid = 0;
    for (final e in _expenses) {
      if (e.paidByUserId == 'me') {
        myPaid += e.amount;
      } else {
        partnerPaid += e.amount;
      }
    }
    // Net: if myPaid > partnerPaid, partner owes me half of the difference
    return (myPaid - partnerPaid) / 2.0;
  }

  @override
  Widget build(BuildContext context) {
    final tokens = AppThemeTokens.of(widget.appRepo.activePairType);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Shared Lists & Expenses'),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: tokens.primary,
          tabs: const [
            Tab(text: 'Shared Lists 📝'),
            Tab(text: 'Expense Splitter 💳'),
          ],
        ),
      ),
      extendBodyBehindAppBar: true,
      body: AnimatedMeshGradientBackground(
        pairType: widget.appRepo.activePairType,
        child: SafeArea(
          child: TabBarView(
            controller: _tabController,
            children: [
              _buildListsTab(tokens),
              _buildExpensesTab(tokens),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildListsTab(AppThemeTokens tokens) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _itemController,
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    hintText: 'Add an item to our shared list...',
                    hintStyle: TextStyle(color: Colors.white.withOpacity(0.3), fontSize: 13),
                    filled: true,
                    fillColor: Colors.black.withOpacity(0.3),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              IconButton.filled(
                onPressed: () {
                  final text = _itemController.text.trim();
                  if (text.isEmpty) return;
                  HapticFeedback.lightImpact();
                  setState(() {
                    _items.insert(
                      0,
                      SharedListItemModel(
                        id: DateTime.now().millisecondsSinceEpoch.toString(),
                        pairId: 'p1',
                        title: text,
                        listType: 'groceries',
                        createdAt: DateTime.now(),
                      ),
                    );
                    _itemController.clear();
                  });
                },
                icon: const Icon(Icons.add),
                style: IconButton.styleFrom(backgroundColor: tokens.primary),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            itemCount: _items.length,
            itemBuilder: (ctx, i) {
              final item = _items[i];
              return Container(
                margin: const EdgeInsets.only(bottom: 10),
                child: GlassCard(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  child: Row(
                    children: [
                      Checkbox(
                        value: item.isDone,
                        activeColor: tokens.primary,
                        onChanged: (val) {
                          HapticFeedback.lightImpact();
                          setState(() {
                            _items[i] = item.copyWith(isDone: val ?? false);
                          });
                        },
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          item.title,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 15,
                            decoration: item.isDone ? TextDecoration.lineThrough : null,
                          ),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete_outline, size: 18, color: Colors.white38),
                        onPressed: () {
                          setState(() => _items.removeAt(i));
                        },
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildExpensesTab(AppThemeTokens tokens) {
    final balance = _myNetBalance;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Balance Summary Card
          GlassCard(
            padding: const EdgeInsets.all(22),
            child: Column(
              children: [
                const Text('NET SPLIT BALANCE', style: TextStyle(letterSpacing: 1.5, fontSize: 11, fontWeight: FontWeight.bold, color: Colors.white60)),
                const SizedBox(height: 10),
                Text(
                  balance == 0
                      ? 'All Settled Up! 🎉'
                      : (balance > 0 ? '+₹${balance.toStringAsFixed(0)}' : '-₹${(-balance).toStringAsFixed(0)}'),
                  style: TextStyle(
                    fontSize: 36,
                    fontWeight: FontWeight.w900,
                    color: balance >= 0 ? Colors.greenAccent : Colors.orangeAccent,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  balance == 0
                      ? 'Neither owes anything'
                      : (balance > 0 ? 'Partner owes you' : 'You owe your partner'),
                  style: const TextStyle(fontSize: 13, color: Colors.white70),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),

          ElevatedButton.icon(
            onPressed: _showAddExpenseModal,
            icon: const Icon(Icons.add),
            label: const Text('Add Shared Expense', style: TextStyle(fontWeight: FontWeight.bold)),
            style: ElevatedButton.styleFrom(backgroundColor: tokens.primary, padding: const EdgeInsets.symmetric(vertical: 14)),
          ),
          const SizedBox(height: 20),

          const Text('Recent Expenses', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.white)),
          const SizedBox(height: 10),

          ..._expenses.map((e) {
            return Container(
              margin: const EdgeInsets.only(bottom: 10),
              child: GlassCard(
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(shape: BoxShape.circle, color: tokens.primary.withOpacity(0.2)),
                      child: const Icon(Icons.receipt_long_rounded, color: Colors.white, size: 20),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(e.title, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
                          Text('Paid by ${e.paidByName}', style: const TextStyle(fontSize: 12, color: Colors.white60)),
                        ],
                      ),
                    ),
                    Text('₹${e.amount.toStringAsFixed(0)}', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16, color: Colors.white)),
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  void _showAddExpenseModal() {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1B0B1D),
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(left: 20, right: 20, top: 20, bottom: MediaQuery.of(ctx).viewInsets.bottom + 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text('New Expense', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Colors.white)),
            const SizedBox(height: 12),
            TextField(
              controller: _expTitleController,
              style: const TextStyle(color: Colors.white),
              decoration: const InputDecoration(labelText: 'Description (e.g. Dinner)', filled: true),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _expAmountController,
              keyboardType: TextInputType.number,
              style: const TextStyle(color: Colors.white),
              decoration: const InputDecoration(labelText: 'Amount (₹)', filled: true),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _addExpense,
              style: ElevatedButton.styleFrom(backgroundColor: AppThemeTokens.of(widget.appRepo.activePairType).primary),
              child: const Text('Split 50/50'),
            ),
          ],
        ),
      ),
    );
  }
}
