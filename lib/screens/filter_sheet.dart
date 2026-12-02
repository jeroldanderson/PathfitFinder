import 'package:flutter/material.dart';

import '../controllers/marketplace_controller.dart';
import '../models/listing.dart';
import '../theme.dart';
import '../widgets/shared.dart';

class FilterSheet extends StatefulWidget {
  const FilterSheet({super.key, required this.controller});
  final MarketplaceController controller;
  @override
  State<FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends State<FilterSheet> {
  late String sport, wornBy, number, condition, included, sort;
  late Set<String> sizes;
  @override
  void initState() {
    super.initState();
    _set(widget.controller.filter);
  }

  void _set(ListingFilter f) {
    sport = f.sport;
    wornBy = f.wornBy;
    sizes = {...f.sizes};
    number = f.number;
    condition = f.condition;
    included = f.included;
    sort = f.sort;
  }

  ListingFilter get _filter => ListingFilter(
    sport: sport,
    wornBy: wornBy,
    sizes: Set.unmodifiable(sizes),
    number: number,
    condition: condition,
    included: included,
    sort: sort,
  );

  Widget _sizeChoiceGroup() => Padding(
    padding: const EdgeInsets.only(bottom: 18),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Size',
          style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            _sizeChip(
              'Any',
              selected: sizes.isEmpty,
              onSelected: () {
                setState(sizes.clear);
              },
            ),
            for (final size in const ['XS', 'S', 'M', 'L', 'XL', '2XL', '3XL'])
              _sizeChip(
                size,
                selected: sizes.contains(size),
                onSelected: () {
                  setState(() {
                    if (!sizes.add(size)) sizes.remove(size);
                  });
                },
              ),
          ],
        ),
      ],
    ),
  );

  Widget _sizeChip(
    String label, {
    required bool selected,
    required VoidCallback onSelected,
  }) => ChoiceChip(
    label: Text(label),
    selected: selected,
    showCheckmark: false,
    selectedColor: cream,
    backgroundColor: Colors.white,
    labelStyle: TextStyle(
      fontSize: 12,
      color: ink,
      fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
    ),
    side: BorderSide(color: selected ? yellow : line),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
    onSelected: (_) => onSelected(),
  );

  Widget _sportDropdown() {
    const sectionLabels = {
      'Fitness': 'PATHFIT 1',
      'Arnis': 'PATHFIT 2',
      'Folk Dance': 'PATHFIT 3',
      'Basketball': 'PATHFIT 4',
    };

    return DropdownButtonFormField<String>(
      initialValue: sport,
      isExpanded: true,
      icon: const DesignIcon('88006.svg', size: 18),
      style: const TextStyle(fontFamily: 'Inter', fontSize: 13, color: ink),
      items: [
        const DropdownMenuItem(
          value: 'All sports',
          child: Row(
            children: [
              Icon(Icons.grid_view_rounded, size: 16, color: muted),
              SizedBox(width: 10),
              Text('All sports'),
            ],
          ),
        ),
        for (final option in kPathFitSports) ...[
          if (sectionLabels.containsKey(option))
            DropdownMenuItem<String>(
              value: '__section_${sectionLabels[option]}',
              enabled: false,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: SizedBox(
                  width: double.infinity,
                  child: Row(
                    children: [
                      const Expanded(
                        child: Divider(
                          color: Color(0xFFD8D8D8),
                          thickness: 1,
                          height: 1,
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        child: Text(
                          sectionLabels[option]!,
                          style: const TextStyle(
                            color: ink,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ),
                      const Expanded(
                        child: Divider(
                          color: Color(0xFFD8D8D8),
                          thickness: 1,
                          height: 1,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          DropdownMenuItem(
            value: option,
            child: Text(option, overflow: TextOverflow.ellipsis),
          ),
        ],
      ],
      onChanged: (value) {
        if (value != null) setState(() => sport = value);
      },
    );
  }

  @override
  Widget build(BuildContext context) => SafeArea(
    child: Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 10),
          Container(
            width: 50,
            height: 4,
            decoration: BoxDecoration(
              color: line,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Expanded(
                        child: Text(
                          'Find your fit',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      IconButton(
                        tooltip: 'Close filters',
                        onPressed: () => Navigator.pop(context),
                        icon: const DesignIcon('d0c64.svg', size: 20),
                      ),
                    ],
                  ),
                  const Text(
                    'Only the uniforms that work for you.',
                    style: TextStyle(fontSize: 12, color: muted),
                  ),
                  const SizedBox(height: 24),
                  Field('Sport type', child: _sportDropdown()),
                  ChoiceGroup(
                    'Previously worn by',
                    const ['Any', 'Male', 'Female'],
                    wornBy,
                    (v) => setState(() => wornBy = v),
                  ),
                  _sizeChoiceGroup(),
                  ChoiceGroup(
                    'Jersey number',
                    const ['Any', 'With number', 'Without number'],
                    number,
                    (v) => setState(() => number = v),
                  ),
                  ChoiceGroup(
                    'Condition',
                    const ['Any', 'Like new', 'Good', 'Well-used'],
                    condition,
                    (v) => setState(() => condition = v),
                  ),
                  ChoiceGroup(
                    'What’s included',
                    const ['Any', 'Complete set', 'Separates'],
                    included,
                    (v) => setState(() => included = v),
                  ),
                  ChoiceGroup(
                    'Sort by price',
                    const ['Newest', 'Low to high', 'High to low'],
                    sort,
                    (v) => setState(() => sort = v),
                  ),
                ],
              ),
            ),
          ),
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.all(24),
            child: Row(
              children: [
                TextButton(
                  onPressed: () => setState(() => _set(const ListingFilter())),
                  child: const Text('Reset'),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: PrimaryButton(
                    'Show uniforms',
                    onPressed: () {
                      widget.controller.applyFilter(_filter);
                      Navigator.pop(context);
                    },
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}
