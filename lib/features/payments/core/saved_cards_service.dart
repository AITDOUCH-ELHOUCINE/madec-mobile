import 'package:flutter/foundation.dart';
import 'package:my_madec/features/payments/data/datasources/cards_remote_datasource.dart';
import 'package:my_madec/features/payments/domain/entities/saved_card_entity.dart';

class SavedCardsService {
  SavedCardsService._();

  static SavedCardsService? _instance;
  static SavedCardsService get instance =>
      _instance ??= SavedCardsService._();

  CardsRemoteDataSource? _remote;
  bool _loaded = false;

  void bind(CardsRemoteDataSource remote) {
    _remote = remote;
  }

  final ValueNotifier<List<SavedCardEntity>> cards = ValueNotifier([]);
  final ValueNotifier<bool> isLoading = ValueNotifier(false);
  final ValueNotifier<String?> errorMessage = ValueNotifier(null);

  /// Forgets the cached cards, so the next account never sees them.
  void reset() {
    cards.value = [];
    errorMessage.value = null;
    _loaded = false;
  }

  Future<void> ensureLoaded({bool force = false}) async {
    if (_remote == null) return;
    if (_loaded && !force) return;

    isLoading.value = true;
    errorMessage.value = null;
    try {
      final list = await _remote!.listCards();
      cards.value = _withSingleSelection(list);
      _loaded = true;
    } catch (e) {
      errorMessage.value = e.toString();
      if (cards.value.isEmpty) {
        cards.value = [];
      }
    } finally {
      isLoading.value = false;
    }
  }

  List<SavedCardEntity> _withSingleSelection(List<SavedCardEntity> list) {
    if (list.isEmpty) return list;
    final selectedIndex = list.indexWhere((c) => c.isSelected);
    if (selectedIndex >= 0) return list;
    return [
      list.first.copyWith(isSelected: true),
      ...list.skip(1).map((c) => c.copyWith(isSelected: false)),
    ];
  }

  /// Returns `true` when the card was saved successfully.
  Future<bool> add(SavedCardEntity card) async {
    if (_remote != null) {
      try {
        final created = await _remote!.createCard(
          label: card.label,
          last4: card.last4,
          brand: card.brand,
          isDefault: true,
        );
        cards.value = [
          created.copyWith(isSelected: true),
          ...cards.value.map((c) => c.copyWith(isSelected: false)),
        ];
        return true;
      } catch (_) {
        return false;
      }
    }

    final next = [
      for (final existing in cards.value) existing.copyWith(isSelected: false),
      card.copyWith(isSelected: true),
    ];
    cards.value = next;
    return true;
  }

  Future<void> remove(String id) async {
    if (_remote != null) {
      try {
        await _remote!.deleteCard(id);
        final next = cards.value.where((c) => c.id != id).toList();
        cards.value = _withSingleSelection(next);
        return;
      } catch (e) {
        // Still stored on the server: keep showing it.
        errorMessage.value = e.toString();
        return;
      }
    }

    final next = cards.value.where((c) => c.id != id).toList();
    cards.value = _withSingleSelection(next);
  }

  Future<void> select(String id) async {
    if (_remote != null) {
      try {
        await _remote!.setDefaultCard(id);
      } catch (_) {
        // Keep local selection even if API fails.
      }
    }

    cards.value = [
      for (final card in cards.value)
        card.copyWith(isSelected: card.id == id),
    ];
  }
}
