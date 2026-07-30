import '../models/cat_model.dart';
import 'cat_controller.dart';

class SelectionController {
  SelectionController({
    required CatController catController,
    this.onSelectionChanged,
  }) : _catController = catController;

  final CatController _catController;
  final void Function(CatModel? cat)? onSelectionChanged;
  String? _selectedCatId;

  String? get selectedCatId => _selectedCatId;

  CatModel? get selectedCat {
    final id = _selectedCatId;
    return id == null ? null : _catController.findById(id);
  }

  bool selectCat(CatModel cat) {
    final registeredCat = _catController.findById(cat.id);
    if (!identical(registeredCat, cat) || !cat.canBeSelected) {
      return false;
    }

    final previousCat = selectedCat;
    if (previousCat?.id == cat.id) {
      return true;
    }

    previousCat?.unselect();
    if (!cat.select()) {
      return false;
    }

    _selectedCatId = cat.id;
    onSelectionChanged?.call(cat);
    return true;
  }

  bool selectCatById(String catId) {
    final cat = _catController.findById(catId);
    return cat != null && selectCat(cat);
  }

  bool isSelected(String catId) => _selectedCatId == catId;

  void clearSelection() {
    selectedCat?.unselect();
    _selectedCatId = null;
    onSelectionChanged?.call(null);
  }

  void forgetSelection() {
    _selectedCatId = null;
    onSelectionChanged?.call(null);
  }
}
