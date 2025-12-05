import 'package:flutter/material.dart';
import 'package:globilive/core/constants/app_colors.dart';
import 'package:globilive/core/constants/constants.dart';
import 'package:globilive/features/wallet/model/transaction_model.dart';

class TransactionScreen extends StatefulWidget {
  final bool showPayout;
  const TransactionScreen({super.key, this.showPayout = false});

  @override
  State<TransactionScreen> createState() => _TransactionScreenState();
}

class _TransactionScreenState extends State<TransactionScreen> {
  bool _selectionMode = false;
  final Set<TransactionModel> _selectedOrders = {};
  @override
  Widget build(BuildContext context) {
    // prepare filtered list used by the UI and selection actions
    final filteredTransactions = widget.showPayout
        ? transactions
              .where((t) => t.type.toLowerCase().contains('withdraw'))
              .toList()
        : transactions;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.deepBlue,
        surfaceTintColor: AppColors.deepBlue,
        elevation: 0,
        leading: InkWell(
          onTap: () {
            if (_selectionMode) {
              setState(() {
                _selectionMode = false;
                _selectedOrders.clear();
              });
              return;
            }
            Navigator.pop(context);
          },

          child: Icon(
            Icons.arrow_back,
            size: 24,
            color: colorScheme(context).surface,
          ),
        ),
        title: Text(
          widget.showPayout ? "Payout History" : "Withdrawal History",
          style: textTheme(context).bodySmall?.copyWith(
            fontSize: 22,
            fontWeight: FontWeight.w600,
            color: colorScheme(context).surface,
          ),
        ),
        actions: _selectionMode
            ? [
                IconButton(
                  icon: const Icon(Icons.select_all),
                  color: colorScheme(context).surface,
                  onPressed: () {
                    setState(() {
                      // toggle: if all filtered transactions are already selected, deselect all
                      if (filteredTransactions.isNotEmpty &&
                          _selectedOrders.length ==
                              filteredTransactions.length) {
                        _selectedOrders.clear();
                      } else {
                        _selectedOrders.clear();
                        _selectedOrders.addAll(filteredTransactions);
                      }
                    });
                  },
                ),
                IconButton(
                  icon: const Icon(Icons.delete_forever),
                  color: colorScheme(context).surface,
                  onPressed: () async {
                    final confirmed =
                        await showDialog<bool>(
                          context: context,
                          builder: (dialogContext) => AlertDialog(
                            title: const Text('Confirm delete'),
                            content: const Text(
                              'Delete selected items? This action cannot be undone.',
                            ),
                            actions: [
                              TextButton(
                                onPressed: () =>
                                    Navigator.pop(dialogContext, false),
                                child: const Text('Cancel'),
                              ),
                              TextButton(
                                onPressed: () =>
                                    Navigator.pop(dialogContext, true),
                                child: const Text(
                                  'Delete',
                                  style: TextStyle(color: Colors.red),
                                ),
                              ),
                            ],
                          ),
                        ) ??
                        false;

                    if (confirmed) {
                      setState(() {
                        // remove selected from the global transactions list
                        transactions.removeWhere(
                          (o) => _selectedOrders.contains(o),
                        );
                        _selectedOrders.clear();
                        _selectionMode = false;
                      });
                    }
                  },
                ),
              ]
            : [
                IconButton(
                  icon: Icon(
                    Icons.cleaning_services_rounded,
                    color: colorScheme(context).surface,
                  ),
                  onPressed: () {
                    setState(() {
                      _selectionMode = true;
                      _selectedOrders.clear();
                    });
                  },
                ),
              ],
      ),
      body: Container(
        height: double.infinity,
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF150A44),
              Color(0xFFF17557),
              Color(0xFF9C4BD4),
              Color(0xFF5701FF),
            ],
            stops: [0.0, 0.45, 0.75, 1.0],
          ),
        ),
        child: () {
          final filtered = widget.showPayout
              ? transactions
                    .where((t) => t.type.toLowerCase().contains('withdraw'))
                    .toList()
              : transactions;

          return ListView.separated(
            itemBuilder: (context, index) {
              final user = filtered[index];
              final isSelected = _selectedOrders.contains(user);
              return GestureDetector(
                onLongPress: () {
                  setState(() {
                    _selectionMode = true;
                    _selectedOrders.add(user);
                  });
                },
                onTap: () {
                  if (_selectionMode) {
                    setState(() {
                      if (isSelected) {
                        _selectedOrders.remove(user);
                        if (_selectedOrders.isEmpty) _selectionMode = false;
                      } else {
                        _selectedOrders.add(user);
                      }
                    });
                    return;
                  }
                },
                child: Container(
                  height: 74,
                  width: double.infinity,
                  padding: EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: user.type == "Withdrawn"
                          ? AppColors.appOrange
                          : AppColors.borderGreen,
                      width: 1.5,
                    ),
                    borderRadius: BorderRadius.circular(12),
                    color: AppColors.lightgrey.withOpacity(.4),
                  ),
                  child: Row(
                    children: [
                      if (_selectionMode)
                        Checkbox(
                          value: isSelected,
                          onChanged: (v) {
                            setState(() {
                              if (v == true) {
                                _selectedOrders.add(user);
                              } else {
                                _selectedOrders.remove(user);
                                if (_selectedOrders.isEmpty) {
                                  _selectionMode = false;
                                }
                              }
                            });
                          },
                        )
                      else
                        const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              user.type,
                              style: textTheme(context).bodyLarge?.copyWith(
                                fontSize: 18,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Text(
                              user.time,
                              style: textTheme(context).bodyLarge?.copyWith(
                                fontSize: 15,
                                fontWeight: FontWeight.w300,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Column(
                        children: [
                          Text(
                            "\$${user.amount.toString()}",
                            style: textTheme(context).bodyLarge?.copyWith(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Text(
                            user.status,
                            style: textTheme(context).bodyLarge?.copyWith(
                              fontSize: 15,
                              fontWeight: FontWeight.w500,
                              color: user.status == "pending"
                                  ? AppColors.appOrange
                                  : AppColors.borderGreen,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
            separatorBuilder: (context, index) {
              return SizedBox(height: 10);
            },
            itemCount: filtered.length,
          );
        }(),
      ),
    );
  }
}
