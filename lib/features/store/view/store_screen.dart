import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:globilive/core/constants/app_colors.dart';
import 'package:globilive/core/constants/app_images.dart';
import 'package:globilive/core/constants/constants.dart';
import 'package:globilive/features/store/model/agents_model.dart';
import 'package:globilive/features/store/model/orders_history_model.dart';
import 'package:globilive/routes/app_routes_names.dart';
import 'package:globilive/widgets/custom_glass_container.dart';
import 'package:globilive/widgets/custom_textform_field.dart';
import 'package:shimmer/shimmer.dart';

class StoreScreen extends StatefulWidget {
  const StoreScreen({super.key});

  @override
  State<StoreScreen> createState() => _StoreScreenState();
}

class _StoreScreenState extends State<StoreScreen>
    with SingleTickerProviderStateMixin {
  String searchQuery1 = "";
  bool isSearching = false;
  // selection mode state
  bool _selectionMode = false;
  final Set<OrdersCatalog> _selectedOrders = {};
  final TextEditingController searchController = TextEditingController();
  TabController? _tabController;
  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _tabController?.addListener(() {
      // when tab changes, reset selection mode so AppBar returns to normal
      if (!(_tabController?.indexIsChanging ?? false)) {
        setState(() {
          _selectionMode = false;
          _selectedOrders.clear();
        });
      }
    });
  }

  @override
  void dispose() {
    _tabController?.dispose();
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // apply simple filtering based on the search query
    final filteredAgents = agents
        .where((a) => a.name.toLowerCase().contains(searchQuery1.toLowerCase()))
        .toList();
    final filteredOrders = orders
        .where(
          (o) => o.agentName.toLowerCase().contains(searchQuery1.toLowerCase()),
        )
        .toList();

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.deepBlue,
        surfaceTintColor: AppColors.deepBlue,
        elevation: 0,

        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: colorScheme(context).surface),
          onPressed: () {
            if (_selectionMode) {
              setState(() {
                _selectionMode = false;
                _selectedOrders.clear();
              });
              return;
            }
            Navigator.pop(context);
          },
        ),
        title: Text(
          _selectionMode ? 'Select' : 'TOP Up Store',
          style: textTheme(context).bodyLarge?.copyWith(
            color: colorScheme(context).surface,
            fontWeight: FontWeight.w700,
            fontSize: 20,
          ),
        ),
        actions: _selectionMode
            ? [
                IconButton(
                  icon: const Icon(Icons.select_all),
                  color: colorScheme(context).surface,
                  onPressed: () {
                    setState(() {
                      if (_tabController!.index == 1) {
                        // toggle: if all filtered orders are already selected, deselect all
                        if (filteredOrders.isNotEmpty &&
                            _selectedOrders.length == filteredOrders.length) {
                          _selectedOrders.clear();
                        } else {
                          _selectedOrders.clear();
                          _selectedOrders.addAll(filteredOrders);
                        }
                      }
                    });
                  },
                ),
                IconButton(
                  icon: const Icon(Icons.delete_forever),
                  color: colorScheme(context).surface,
                  onPressed: () async {
                    if (_tabController!.index != 1) return;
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
                        orders.removeWhere((o) => _selectedOrders.contains(o));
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
                    isSearching ? Icons.close : Icons.search,
                    color: colorScheme(context).surface,
                    size: 30,
                  ),
                  onPressed: () {
                    setState(() {
                      isSearching = !isSearching;
                      if (!isSearching) {
                        searchController.clear();
                        searchQuery1 = '';
                      }
                    });
                  },
                ),
                if (_tabController!.index == 1)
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
        bottom: isSearching
            ? PreferredSize(
                preferredSize: const Size.fromHeight(65),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 10,
                  ),
                  child: CustomTextField(
                    textColor: colorScheme(context).surface,
                    backgroundColor: AppColors.deepBlue,
                    borderColor: colorScheme(context).primary,
                    hintText: "Search...",
                    hintTextStyle: TextStyle(
                      fontSize: 18,
                      color: colorScheme(context).surface,
                    ),
                    height: 45,
                    prefixIcon: Icon(
                      Icons.search,
                      color: colorScheme(context).surface,
                      size: 24,
                    ),
                    controller: searchController,
                    onChanged: (value) {
                      setState(() {
                        searchQuery1 = value;
                      });
                    },
                  ),
                ),
              )
            : PreferredSize(
                preferredSize: const Size.fromHeight(65),
                child: Builder(
                  builder: (context) {
                    final TabController tabController = _tabController!;
                    return Container(
                      height: 50,
                      width: 355,
                      padding: const EdgeInsets.only(top: 2, bottom: 10),
                      alignment: Alignment.centerLeft,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(100),
                        color: Colors.transparent,
                      ),
                      child: Center(
                        child: TabBar(
                          controller: tabController,
                          dividerColor: Colors.transparent,
                          dividerHeight: 0,
                          indicator: BoxDecoration(), // no underline
                          labelPadding: EdgeInsets.zero,
                          padding: EdgeInsets.zero,
                          indicatorPadding: EdgeInsets.zero,
                          tabs: List.generate(2, (index) {
                            bool isSelected = tabController.index == index;
                            final tabTitles = ["Buy", "Orders History"];
                            return Container(
                              height: 40,
                              width: 150,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(30),
                                color: isSelected
                                    ? colorScheme(context).surface
                                    : Colors.transparent,
                              ),
                              child: Text(
                                tabTitles[index],
                                style: textTheme(context).bodySmall?.copyWith(
                                  fontSize: 17,
                                  fontWeight: FontWeight.w800,
                                  color: isSelected
                                      ? colorScheme(context).onSurface
                                      : colorScheme(context).surface,
                                ),
                              ),
                            );
                          }),
                          onTap: (index) {
                            setState(() {
                              _selectionMode = false;
                              _selectedOrders.clear();
                            });
                          },
                        ),
                      ),
                    );
                  },
                ),
              ),
      ),
      body: Container(
        height: double.infinity,
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 8),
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
        child: TabBarView(
          physics: NeverScrollableScrollPhysics(),
          controller: _tabController,
          children: [
            // Buy tab
            ListView.separated(
              padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
              itemBuilder: (context, index) {
                final agent = filteredAgents[index];
                return Container(
                  margin: const EdgeInsets.symmetric(vertical: 2),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    gradient: LinearGradient(
                      colors: [
                        Colors.white.withOpacity(0.10),
                        Colors.white.withOpacity(0.03),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.10),
                        blurRadius: 18,
                        offset: const Offset(0, 8),
                      ),
                    ],
                    border: Border.all(
                      color: Colors.white.withOpacity(0.14),
                      width: 1.4,
                    ),
                  ),
                  child: ListTile(
                    onTap: () {
                      Navigator.pushNamed(
                        context,
                        AppRouteNames.agentStoreScreen,
                        arguments: agent,
                      );
                    },
                    isThreeLine: true,
                    minLeadingWidth: 40,
                    leading: Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: LinearGradient(
                          colors: [
                            Colors.white.withOpacity(0.22),
                            Colors.white.withOpacity(0.06),
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.14),
                            blurRadius: 12,
                            offset: const Offset(0, 5),
                          ),
                        ],
                      ),
                      padding: const EdgeInsets.all(4),
                      child: CachedNetworkImage(
                        imageUrl: agent.profileUrl,
                        imageBuilder: (context, imageProvider) => Container(
                          width: 65,
                          height: 65,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            image: DecorationImage(
                              image: imageProvider,
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                        placeholder: (context, url) => Shimmer.fromColors(
                          baseColor: Colors.grey.shade300,
                          highlightColor: Colors.grey.shade100,
                          child: Container(
                            width: 65,
                            height: 65,
                            decoration: BoxDecoration(
                              color: Colors.grey.shade300,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                        errorWidget: (context, url, error) => Container(
                          width: 65,
                          height: 65,
                          decoration: BoxDecoration(
                            color: Colors.grey.shade200,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.error, size: 32),
                        ),
                      ),
                    ),
                    title: Text(
                      agent.name,
                      style: textTheme(context).bodyMedium?.copyWith(
                        color: colorScheme(context).surface,
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.7,
                      ),
                    ),
                    subtitle: Container(
                      margin: const EdgeInsets.only(top: 6),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.09),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        "Available:\nBeans: ${agent.bean}",
                        maxLines: 2,
                        style: textTheme(context).bodyMedium?.copyWith(
                          color: colorScheme(context).surface,
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    trailing: const SizedBox.shrink(),
                  ),
                );
              },
              separatorBuilder: (context, index) => const SizedBox(height: 16),
              itemCount: filteredAgents.length,
            ),
            // Orders tab
            ListView.separated(
              padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
              itemBuilder: (context, index) {
                final l = filteredOrders[index];
                final isSelected = _selectedOrders.contains(l);
                return Container(
                  margin: const EdgeInsets.symmetric(vertical: 2),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    gradient: LinearGradient(
                      colors: [
                        Colors.white.withOpacity(0.10),
                        Colors.white.withOpacity(0.03),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.10),
                        blurRadius: 18,
                        offset: const Offset(0, 8),
                      ),
                    ],
                    border: Border.all(
                      color: Colors.white.withOpacity(0.14),
                      width: 1.4,
                    ),
                  ),
                  child: GestureDetector(
                    onLongPress: () {
                      setState(() {
                        _selectionMode = true;
                        _selectedOrders.add(l);
                      });
                    },
                    onTap: () {
                      if (_selectionMode) {
                        setState(() {
                          if (isSelected) {
                            _selectedOrders.remove(l);
                            if (_selectedOrders.isEmpty) _selectionMode = false;
                          } else {
                            _selectedOrders.add(l);
                          }
                        });
                        return;
                      }
                    },
                    child: GlassContainer(
                      border: Border.all(
                        color: colorScheme(context).surface.withOpacity(.5),
                        width: 1.5,
                      ),
                      borderRadius: 16,
                      width: double.infinity,
                      color: colorScheme(context).background.withOpacity(0.24),
                      blur: 14,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 12,
                      ),
                      child: Row(
                        children: [
                          if (_selectionMode)
                            Checkbox(
                              value: isSelected,
                              onChanged: (v) {
                                setState(() {
                                  if (v == true) {
                                    _selectedOrders.add(l);
                                  } else {
                                    _selectedOrders.remove(l);
                                    if (_selectedOrders.isEmpty) {
                                      _selectionMode = false;
                                    }
                                  }
                                });
                              },
                            )
                          else
                            SvgPicture.asset(
                              AppIcon.daimondBagIcon,
                              width: 50,
                              height: 50,
                            ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const SizedBox(height: 10),
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      l.agentName,
                                      style: textTheme(context).bodyMedium
                                          ?.copyWith(
                                            color: colorScheme(
                                              context,
                                            ).onSurface,
                                            fontSize: 14,
                                            fontWeight: FontWeight.w700,
                                            letterSpacing: 0.4,
                                          ),
                                    ),
                                    Align(
                                      alignment: Alignment.topRight,
                                      child: GlassContainer(
                                        height: 32,
                                        width: 90,
                                        border: Border.all(
                                          color: l.status == "Completed"
                                              ? AppColors.appGreen.withOpacity(
                                                  .3,
                                                )
                                              : AppColors.appRed.withOpacity(
                                                  .3,
                                                ),
                                          width: 1.5,
                                        ),
                                        borderRadius: 20,
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 6,
                                          vertical: 4,
                                        ),
                                        color: colorScheme(
                                          context,
                                        ).background.withOpacity(0.24),
                                        blur: 14,
                                        child: Center(
                                          child: Text(
                                            l.status,
                                            style: textTheme(context).bodyMedium
                                                ?.copyWith(
                                                  color: l.status == "Completed"
                                                      ? AppColors.appGreen
                                                      : AppColors.appRed,
                                                  fontSize: 12,
                                                  fontWeight: FontWeight.w600,
                                                ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                Text(
                                  l.itemPurchased,
                                  style: textTheme(context).bodyMedium
                                      ?.copyWith(
                                        color: colorScheme(context).onSurface,
                                        fontSize: 15,
                                        fontWeight: FontWeight.w600,
                                        letterSpacing: 0.2,
                                      ),
                                ),
                                Text(
                                  "${l.amountPaid} Paid",
                                  style: textTheme(context).bodyMedium
                                      ?.copyWith(
                                        color: colorScheme(context).onSurface,
                                        fontSize: 15,
                                        fontWeight: FontWeight.w600,
                                        letterSpacing: 0.2,
                                      ),
                                ),
                                Text(
                                  l.dateAndTime,
                                  style: textTheme(context).bodyMedium
                                      ?.copyWith(
                                        color: colorScheme(context).surface,
                                        fontSize: 15,
                                        fontWeight: FontWeight.w600,
                                        letterSpacing: 0.2,
                                      ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
              separatorBuilder: (context, index) => const SizedBox(height: 16),
              itemCount: filteredOrders.length,
            ),
          ],
        ),
      ),
    );
  }
}
