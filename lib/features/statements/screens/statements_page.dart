import 'package:flutter/material.dart';
import 'package:mobi_pay/dto/transaction_list_response.dart';
import 'package:mobi_pay/features/home/repository/home_repository.dart';
import 'package:mobi_pay/helpers/bottom_nav_helper.dart';
import 'package:mobi_pay/local_storage/jwt_storage.dart';
import 'package:mobi_pay/network/home_api_client.dart';
import 'package:mobi_pay/shared/widgets/app_bottom_nav.dart';
import 'package:mobi_pay/shared/widgets/transaction_tile.dart';

class StatementPage extends StatefulWidget {
  const StatementPage({super.key});

  @override
  State<StatementPage> createState() => _StatementPageState();
}

class _StatementPageState extends State<StatementPage> {
  String? _selectedFilter; // null = no filter, 'weekly', 'monthly'
  List<TransactionListResponse> _transactions = [];
  List<TransactionListResponse> _filteredTransactions = [];
  bool _isLoading = true;
  String? _error;

  final JwtStorage storage = JwtStorage();
  late final HomeRepository repository;

  // Search state
  bool _isSearching = false;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    repository = HomeRepository(apiClient: HomeApiClient());
    _fetchTransactions();
    _searchController.addListener(_applySearch);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _fetchTransactions() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    final token = await storage.getToken();
    if (token == null) return;

    try {
      final data = await repository.getTransactions(token, _selectedFilter);
      setState(() {
        _transactions = data;
        _isLoading = false;
      });
      _applySearch();
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  void _applySearch() {
    final query = _searchController.text.trim().toLowerCase();
    if (query.isEmpty) {
      setState(() {
        _filteredTransactions = List.from(_transactions);
      });
      return;
    }

    setState(() {
      _filteredTransactions = _transactions.where((tx) {
        final name = (tx.user?.userName ?? '').toLowerCase();
        final amount = tx.amount.toStringAsFixed(2);
        return name.contains(query) || amount.contains(query);
      }).toList();
    });
  }

  void _onFilterTap(String? filter) {
    if (_selectedFilter == filter) return;
    setState(() {
      _selectedFilter = filter;
    });
    _fetchTransactions();
  }

  void _toggleSearch() {
    setState(() {
      _isSearching = !_isSearching;
      if (!_isSearching) {
        _searchController.clear();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        automaticallyImplyLeading: false,
        centerTitle: true,

        title: _isSearching
            ? TextField(
                controller: _searchController,
                autofocus: true,
                decoration: const InputDecoration(
                  hintText: 'Search by name or amount...',
                  border: InputBorder.none,
                  hintStyle: TextStyle(color: Colors.grey, fontSize: 14),
                ),
                style: const TextStyle(fontSize: 14),
              )
            : const Text(
                'Statements',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 10),
            child: IconButton(
              icon: Icon(
                _isSearching ? Icons.close : Icons.search,
                color: Colors.black87,
              ),
              onPressed: _toggleSearch,
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // Filter chips row
          Container(
            color: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.tune_rounded,
                      size: 20,
                      color: Colors.black54,
                    ),
                    const SizedBox(width: 12),
                    _FilterChip(
                      label: 'Week',
                      isSelected: _selectedFilter == 'weekly',
                      onTap: () => _onFilterTap(
                        _selectedFilter == 'weekly' ? null : 'weekly',
                      ),
                    ),
                    const SizedBox(width: 8),
                    _FilterChip(
                      label: 'Month',
                      isSelected: _selectedFilter == 'monthly',
                      onTap: () => _onFilterTap(
                        _selectedFilter == 'monthly' ? null : 'monthly',
                      ),
                    ),
                  ],
                ),
                if (_selectedFilter != null) ...[
                  IconButton(
                    onPressed: () => _onFilterTap(null),
                    icon: const Icon(Icons.delete, color: Colors.red,),
                  ),
                ],
              ],
            ),
          ),

          const SizedBox(height: 8),

          // Transactions list
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _error != null
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.error_outline,
                          color: Colors.red,
                          size: 48,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'Failed to load transactions',
                          style: TextStyle(color: Colors.grey.shade600),
                        ),
                        const SizedBox(height: 12),
                        ElevatedButton(
                          onPressed: _fetchTransactions,
                          child: const Text('Retry'),
                        ),
                      ],
                    ),
                  )
                : _filteredTransactions.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.receipt_long_outlined,
                          color: Colors.grey.shade300,
                          size: 64,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'No transactions found',
                          style: TextStyle(
                            color: Colors.grey.shade500,
                            fontSize: 15,
                          ),
                        ),
                      ],
                    ),
                  )
                : ListView(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    children: [
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Recent Transactions',
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 16,
                              color: Colors.black87,
                            ),
                          ),

                          Icon(Icons.receipt_long_rounded,color: Colors.orange,),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.04),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: ListView.separated(
                          physics: const NeverScrollableScrollPhysics(),
                          shrinkWrap: true,
                          itemCount: _filteredTransactions.length,
                          separatorBuilder: (_, __) => Divider(
                            height: 1,
                            indent: 70,
                            color: Colors.grey.shade100,
                          ),
                          itemBuilder: (context, index) {
                            return TransactionTile(
                              transaction: _filteredTransactions[index],
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 24),
                    ],
                  ),
          ),
        ],
      ),
      bottomNavigationBar: AppBottomNav(
        selectedIndex: 1,
        onChanged: (i) {
          BottomNavHelper.handleBottomNavTap(
            context: context,
            currentIndex: 1,
            tappedIndex: i,
          );
        },
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _FilterChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 7),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF6C63FF) : Colors.grey.shade100,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : Colors.black54,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
            fontSize: 13,
          ),
        ),
      ),
    );
  }
}
