import 'package:flutter/material.dart';

import 'home_section.dart';

/// Muestra los destinos de navegación en pantallas estrechas.
class HomeBottomNavigation extends StatelessWidget {
  const HomeBottomNavigation({
    super.key,
    required this.sections,
    required this.selectedSection,
    required this.onSelected,
  });

  final List<HomeSection> sections;
  final HomeSection selectedSection;
  final ValueChanged<HomeSection> onSelected;

  @override
  Widget build(BuildContext context) => NavigationBar(
    selectedIndex: sections.indexOf(selectedSection),
    onDestinationSelected: (index) => onSelected(sections[index]),
    destinations: sections
        .map(
          (section) => NavigationDestination(
            icon: Icon(section.icon),
            label: section.label,
          ),
        )
        .toList(),
  );
}
