import 'package:flutter/material.dart';
import 'package:globilive/core/constants/constants.dart';
import 'package:globilive/features/vip_sub/model/plan_model.dart';
import 'package:globilive/widgets/custom_elevated_button.dart';
import 'package:globilive/widgets/custom_snackbar.dart';

void showOffersBottomSheet(BuildContext context) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    backgroundColor: Colors.transparent,
    builder: (context) {
      return Padding(
        padding: const EdgeInsets.only(top: 12),
        child: Container(
          decoration: BoxDecoration(
            color: colorScheme(context).surface,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: SafeArea(
            top: false,
            child: (() {
              // selectedIndexHolder lives in the IIFE scope so it persists
              // across StatefulBuilder rebuilds.
              final selectedIndexHolder = <int>[-1];

              return StatefulBuilder(
                builder: (context, setModalState) {
                  return _BottomSheetContent(
                    onChangedBuilder: (int newIndex) {
                      setModalState(() {
                        // toggle: deselect if tapping the selected item
                        if (selectedIndexHolder[0] == newIndex) {
                          selectedIndexHolder[0] = -1;
                        } else {
                          selectedIndexHolder[0] = newIndex;
                        }
                      });
                    },
                    selectedIndexGetter: () => selectedIndexHolder[0],
                  );
                },
              );
            })(),
          ),
        ),
      );
    },
  );
}

// Extracted widget that draws the content and accepts callbacks into the StatefulBuilder.
class _BottomSheetContent extends StatefulWidget {
  final void Function(int) onChangedBuilder;
  final int Function() selectedIndexGetter;

  const _BottomSheetContent({
    required this.onChangedBuilder,
    required this.selectedIndexGetter,
  });

  @override
  State<_BottomSheetContent> createState() => _BottomSheetContentState();
}

class _BottomSheetContentState extends State<_BottomSheetContent> {
  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const SizedBox(height: 12),
        Container(
          height: 4,
          width: 60,
          decoration: BoxDecoration(
            color: Colors.grey.shade300,
            borderRadius: BorderRadius.circular(20),
          ),
        ),
        const SizedBox(height: 16),
        const Align(
          alignment: Alignment.centerLeft,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 8.0),
            child: Text(
              'Choose A Plan',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Flexible(
          child: ListView.separated(
            shrinkWrap: true,
            itemCount: Plan.plans.length,
            separatorBuilder: (context, index) => const SizedBox(height: 12),
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
            itemBuilder: (context, index) {
              final plan = Plan.plans[index];
              final selected = widget.selectedIndexGetter() == index;
              return _PlanCard(
                plan: plan,
                index: index,
                selected: selected,
                onTap: () => widget.onChangedBuilder(index),
              );
            },
          ),
        ),
        const SizedBox(height: 12),
        // Apply button
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12.0),
          child: SizedBox(
            width: double.infinity,
            height: 56,
            child: CustomElevatedButton(
              backgroundColor: colorScheme(context).secondary,
              textColor: colorScheme(context).surface,
              borderColor: Colors.transparent,
              borderRadius: 100,
              text: "Apply",
              onPressed: () {
                showSnackbar(message: "Plan applied successfully!");
                Navigator.pop(context);
              },
            ),
          ),
        ),
        const SizedBox(height: 8),
      ],
    );
  }
}

class _PlanCard extends StatelessWidget {
  final Plan plan;
  final int index;
  final bool selected;
  final VoidCallback onTap;

  const _PlanCard({
    required this.plan,
    required this.index,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final borderColor = selected ? Colors.redAccent : Colors.grey.shade300;
    final shadowColor = selected
        ? Colors.redAccent.withOpacity(0.2)
        : Colors.grey.withOpacity(0.05);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: borderColor, width: 2),
          boxShadow: [
            BoxShadow(
              color: shadowColor,
              blurRadius: 6,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    plan.name,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    plan.tagline1,
                    style: TextStyle(fontSize: 14, color: Colors.grey.shade700),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    plan.tagline2,
                    style: TextStyle(fontSize: 14, color: Colors.grey.shade700),
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  plan.priceFor6Month,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                const Text(
                  'For 6 month',
                  style: TextStyle(fontSize: 12, color: Colors.grey),
                ),
                const SizedBox(height: 8),
                Text(
                  plan.priceFor1Month,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                const Text(
                  'For 1 month',
                  style: TextStyle(fontSize: 12, color: Colors.grey),
                ),
              ],
            ),
            const SizedBox(width: 8),
            Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: selected ? Colors.redAccent : Colors.grey.shade300,
                  width: 2,
                ),
              ),
              padding: const EdgeInsets.all(2),
              child: Icon(
                selected ? Icons.check_circle : Icons.radio_button_unchecked,
                color: selected ? Colors.redAccent : Colors.grey,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
