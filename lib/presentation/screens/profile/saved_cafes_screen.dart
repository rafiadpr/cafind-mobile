/// Cafind — Saved Cafes Screen (TC-12)
/// =====================================
/// Displays the list of cafes the user has bookmarked.
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_colors.dart';
import '../../providers/dummy_cafe_provider.dart';
import '../../providers/language_provider.dart';
import '../../providers/saved_cafes_provider.dart';

class SavedCafesScreen extends ConsumerWidget {
  const SavedCafesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(stringsProvider);
    final savedIds = ref.watch(savedCafesProvider);
    final allCafes = ref.watch(dummyCafesProvider);

    // Filter dummy cafes to only show saved ones
    final savedCafes = allCafes.where((c) => savedIds.contains(c.id)).toList();

    return Scaffold(
      backgroundColor: context.backgroundColor,
      appBar: AppBar(
        title: Text(strings.savedCafes),
        backgroundColor: context.backgroundColor,
        foregroundColor: context.textPrimaryColor,
