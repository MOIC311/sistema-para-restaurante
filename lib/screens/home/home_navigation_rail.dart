import 'package:flutter/material.dart';

import 'home_section.dart';

/// Muestra la navegación lateral en pantallas amplias.
class HomeNavigationRail extends StatelessWidget {
  const HomeNavigationRail({
    super.key,
    required this.sections,
    required this.selectedSection,
    required this.onSelected,
  });

  final List<HomeSection> sections;
  final HomeSection selectedSection;
  final ValueChanged<HomeSection> onSelected;

  @override
  Widget build(BuildContext context) => NavigationRail(
    selectedIndex: sections.indexOf(selectedSection),
    onDestinationSelected: (index) => onSelected(sections[index]),
    labelType: NavigationRailLabelType.all,
    destinations: sections
        .map(
          (section) => NavigationRailDestination(
            icon: Icon(section.icon),
            label: Text(section.label),
          ),
        )
        .toList(),
  );
}
