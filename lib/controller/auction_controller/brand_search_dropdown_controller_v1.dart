import 'package:flutter/material.dart';
import 'package:get/get.dart';

// Singleton controller that manages multiple dropdowns keyed by an id
class BrandSearchDropdownControllerV1 extends GetxController {
  static BrandSearchDropdownControllerV1 ensure() {
    if (!Get.isRegistered<BrandSearchDropdownControllerV1>()) {
      Get.put(BrandSearchDropdownControllerV1(), permanent: true);
    }
    return Get.find<BrandSearchDropdownControllerV1>();
  }

  // Per-id state
  final Map<String, List<String>> _source = {};
  final RxMap<String, List<String>> _filtered = <String, List<String>>{}.obs;
  final RxMap<String, bool> _expanded = <String, bool>{}.obs;
  final RxMap<String, String> _selected = <String, String>{}.obs;
  final Map<String, TextEditingController> _textControllers = {};
  final Map<String, FocusNode> _focusNodes = {};

  void register(String id, List<String> brands, {String? initial}) {
    if (!_source.containsKey(id)) {
      _source[id] = brands;
      _filtered[id] = List<String>.from(brands);
      _expanded[id] = false;
      _selected[id] = initial ?? '';
      _textControllers[id] = TextEditingController(text: initial ?? '');
      _focusNodes[id] = FocusNode()
        ..addListener(() {
          if (_focusNodes[id]!.hasFocus) {
            _expanded[id] = true;
            _expanded.refresh();
          }
        });
    } else {
      // Update brand source if changed
      _source[id] = brands;
      _filtered[id] = List<String>.from(brands);
      if (initial != null) {
        _selected[id] = initial;
        _textControllers[id]?.text = initial;
      }
    }
  }

  void unregister(String id) {
    _source.remove(id);
    _filtered.remove(id);
    _expanded.remove(id);
    _selected.remove(id);
    _textControllers.remove(id)?.dispose();
    _focusNodes.remove(id)?.dispose();
  }

  // Actions
  void filter(String id, String q) {
    final brands = _source[id] ?? <String>[];
    final lower = q.toLowerCase();
    _filtered[id] = brands.where((b) => b.toLowerCase().contains(lower)).toList();
    _expanded[id] = true;
    _filtered.refresh();
    _expanded.refresh();
  }

  void toggle(String id) {
    _expanded[id] = !(_expanded[id] ?? false);
    _expanded.refresh();
  }

  void select(String id, String brand) {
    _selected[id] = brand;
    _textControllers[id]?.text = brand;
    _expanded[id] = false;
    _selected.refresh();
    _expanded.refresh();
  }

  // Getters for widgets
  TextEditingController textControllerOf(String id) => _textControllers[id]!;
  FocusNode focusNodeOf(String id) => _focusNodes[id]!;
  List<String> filteredOf(String id) => _filtered[id] ?? <String>[];
  bool isExpanded(String id) => _expanded[id] ?? false;
  String selectedOf(String id) => _selected[id] ?? '';
}


