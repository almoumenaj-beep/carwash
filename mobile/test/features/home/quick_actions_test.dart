import 'package:carwash_app/features/home/presentation/home_sections.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  HomeSection section(String path) => (path: path, icon: Icons.circle, title: path, subtitle: '');
  List<String> paths(List<HomeSection> sections) => [for (final section in sections) section.path];

  test('those who issue materials get it in place of customers', () {
    final daily = [
      for (final path in ['/queue', '/appointments', '/shift', '/customers', '/stock-issue']) section(path),
    ];

    expect(paths(quickActionsFor(daily)), ['/queue', '/appointments', '/shift', '/stock-issue']);
  });

  test('reception and cashiers, who cannot issue materials, keep customers', () {
    final daily = [
      for (final path in ['/queue', '/appointments', '/customers']) section(path),
    ];

    expect(paths(quickActionsFor(daily)), ['/queue', '/appointments', '/customers']);
  });
}
