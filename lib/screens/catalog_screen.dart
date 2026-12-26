import 'package:material_ui/material_ui.dart';
import '../models/shop_models.dart';
import '../services/format_helpers.dart';
import '../state/shop_store.dart';
import '../widgets/common_widgets.dart';
import 'customization_screen.dart';

class CatalogScreen extends StatefulWidget {
  final ShopStore store;
  const CatalogScreen({super.key, required this.store});

  @override
  State<CatalogScreen> createState() => _CatalogScreenState();
}

class _CatalogScreenState extends State<CatalogScreen> {
  String _query = '';
  String _catFilter = 'all';

  @override
  Widget build(BuildContext context) {
    final store = widget.store;
    final c = store.settings.currencySymbol;
    final cats = store.fishCategories;
    final filtered = store.fishCatalog.where((f) {
      if (_catFilter != 'all' && f.categoryId != _catFilter) return false;
      if (_query.trim().isEmpty) return true;
      final q = _query.trim().toLowerCase();
      return f.name.toLowerCase().contains(q) ||
          f.description.toLowerCase().contains(q);
    }).toList();
    return Scaffold(
      appBar: AppBar(
        title: const Text('أصناف الأسماك والأسعار'),
        actions: [
          IconButton(
            tooltip: 'تخصيص أنواع الأسماك والوحدات والتجهيز',
            onPressed: () async {
              final ok = await verifyOwnerPinIfEnabled(context, store);
              if (!ok || !context.mounted) return;
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) =>
                      CustomizationScreen(store: store, initialTab: 0),
                ),
              );
            },
            icon: const Icon(Icons.tune_rounded),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
            child: TextField(
              decoration: const InputDecoration(
                hintText: 'ابحث عن صنف سمك...',
                prefixIcon: Icon(Icons.search_rounded),
              ),
              onChanged: (v) => setState(() => _query = v),
            ),
          ),
          SizedBox(
            height: 48,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              children: [
                FilterChip(
                  label: Text('الكل (${store.fishCatalog.length})'),
                  selected: _catFilter == 'all',
                  onSelected: (_) => setState(() => _catFilter = 'all'),
                ),
                const SizedBox(width: 8),
                ...cats.map((cat) => Padding(
                      padding: const EdgeInsets.only(left: 8),
                      child: FilterChip(
                        avatar: Icon(cat.icon, size: 16, color: cat.color),
                        label: Text(cat.name),
                        selected: _catFilter == cat.id,
                        onSelected: (_) => setState(() => _catFilter = cat.id),
                      ),
                    )),
              ],
            ),
          ),
          Expanded(
            child: filtered.isEmpty
                ? EmptyStateCard(
                    icon: Icons.set_meal_rounded,
                    title: 'لا توجد أصناف مطابقة',
                    subtitle:
                        'أضف أنواع الأسماك وأسعارها لتسهيل تسجيل المبيعات والحجوزات',
                    action: ElevatedButton.icon(
                      onPressed: () => _openFishEditor(context, store),
                      icon: const Icon(Icons.add_rounded),
                      label: const Text('إضافة صنف جديد'),
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
                    itemCount: filtered.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (ctx, i) {
                      final f = filtered[i];
                      final cat = store.fishCategoryById(f.categoryId);
                      final color =
                          cat?.color ?? Theme.of(ctx).colorScheme.primary;
                      final margin = f.costPrice != null && f.costPrice! > 0
                          ? f.price - f.costPrice!
                          : null;
                      return Card(
                        child: ListTile(
                          onTap: () =>
                              _openFishEditor(context, store, existing: f),
                          leading: CircleAvatar(
                            backgroundColor: color.withValues(alpha: 0.14),
                            child: Icon(
                              cat?.icon ?? Icons.set_meal_rounded,
                              color: color,
                            ),
                          ),
                          title: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  f.name,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w800),
                                ),
                              ),
                              if (f.featured)
                                const Icon(Icons.star_rounded,
                                    size: 18, color: Color(0xFFD97706)),
                            ],
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${formatMoney(f.price, c)} / ${f.unitLabel} • ${cat?.name ?? "غير مصنف"}',
                                style: const TextStyle(fontSize: 12.5),
                              ),
                              const SizedBox(height: 4),
                              Wrap(
                                spacing: 6,
                                runSpacing: 4,
                                children: [
                                  StatusBadge(
                                    label: f.available ? 'متوفر' : 'غير متوفر',
                                    color: f.available
                                        ? const Color(0xFF15803D)
                                        : const Color(0xFFDC2626),
                                  ),
                                  if (!f.visibleToCustomers)
                                    const StatusBadge(
                                      label: 'مخفي عن العملاء',
                                      color: Color(0xFF475569),
                                    ),
                                  if (margin != null)
                                    StatusBadge(
                                      label: 'ربح ${formatMoney(margin, c)}',
                                      color: const Color(0xFF0E6BA8),
                                    ),
                                ],
                              ),
                            ],
                          ),
                          trailing: Switch(
                            value: f.available,
                            onChanged: (_) =>
                                store.toggleFishAvailability(f.id),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'fab_catalog',
        onPressed: () => _openFishEditor(context, store),
        icon: const Icon(Icons.add_rounded),
        label: const Text('إضافة صنف'),
      ),
    );
  }
}

Future<void> _openFishEditor(
  BuildContext context,
  ShopStore store, {
  FishItem? existing,
}) async {
  final saved = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => _FishEditorSheet(store: store, existing: existing),
  );
  if (saved == true && context.mounted) {
    showSnack(context, 'تم حفظ الصنف بنجاح');
  }
}

class _FishEditorSheet extends StatefulWidget {
  final ShopStore store;
  final FishItem? existing;
  const _FishEditorSheet({required this.store, this.existing});

  @override
  State<_FishEditorSheet> createState() => _FishEditorSheetState();
}

class _FishEditorSheetState extends State<_FishEditorSheet> {
  late final TextEditingController _nameCtrl;
  late final TextEditingController _priceCtrl;
  late final TextEditingController _costCtrl;
  late final TextEditingController _descCtrl;
  late final List<dynamic> _cats;
  late final List<dynamic> _units;
  late String _catId;
  late String _unitId;
  late bool _available;
  late bool _visibleToCustomers;
  late bool _featured;

  @override
  void initState() {
    super.initState();
    final store = widget.store;
    final existing = widget.existing;
    _cats = store.enabledFishCategories.isNotEmpty
        ? store.enabledFishCategories
        : store.fishCategories;
    _units = store.enabledUnitOptions.isNotEmpty
        ? store.enabledUnitOptions
        : store.unitOptions;
    _nameCtrl = TextEditingController(text: existing?.name ?? '');
    _priceCtrl = TextEditingController(
        text: existing != null ? formatQty(existing.price) : '');
    _costCtrl = TextEditingController(
        text:
            existing?.costPrice != null ? formatQty(existing!.costPrice!) : '');
    _descCtrl = TextEditingController(text: existing?.description ?? '');
    _catId =
        existing?.categoryId ?? (_cats.isNotEmpty ? _cats.first.id : 'sea');
    if (_cats.isNotEmpty && !_cats.any((e) => e.id == _catId)) {
      _catId = _cats.first.id;
    }
    _unitId =
        existing?.unitId ?? (_units.isNotEmpty ? _units.first.id : 'kg');
    if (_units.isNotEmpty && !_units.any((e) => e.id == _unitId)) {
      _unitId = _units.first.id;
    }
    _available = existing?.available ?? true;
    _visibleToCustomers = existing?.visibleToCustomers ?? true;
    _featured = existing?.featured ?? false;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _priceCtrl.dispose();
    _costCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final store = widget.store;
    final existing = widget.existing;
    final c = store.settings.currencySymbol;
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          16,
          4,
          16,
          16 + MediaQuery.of(context).viewInsets.bottom,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      existing == null ? 'إضافة صنف جديد' : 'تعديل الصنف',
                      style: Theme.of(context)
                          .textTheme
                          .titleMedium
                          ?.copyWith(fontWeight: FontWeight.w800),
                    ),
                  ),
                  if (existing != null)
                    IconButton(
                      tooltip: 'حذف الصنف',
                      onPressed: () async {
                        final ok = await confirmDelete(
                          context,
                          title: 'حذف الصنف؟',
                          message:
                              'سيتم حذف "${existing.name}" من قائمة الأسماك.',
                        );
                        if (ok) {
                          await store.deleteFishItem(existing.id);
                          if (context.mounted) Navigator.pop(context, false);
                        }
                      },
                      icon: const Icon(Icons.delete_outline_rounded,
                          color: Color(0xFFDC2626)),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _nameCtrl,
                decoration: const InputDecoration(
                  labelText: 'اسم الصنف *',
                  hintText: 'مثال: هامور بلدي، جمبري جامبو...',
                ),
              ),
              const SizedBox(height: 10),
              if (_cats.isNotEmpty)
                DropdownButtonFormField<String>(
                  initialValue: _catId,
                  decoration:
                      const InputDecoration(labelText: 'نوع / فئة السمك'),
                  items: _cats
                      .map((cat) => DropdownMenuItem<String>(
                            value: cat.id,
                            child: Text(cat.name),
                          ))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setState(() => _catId = v);
                  },
                ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _priceCtrl,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      decoration: InputDecoration(
                        labelText: 'سعر البيع ($c) *',
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextField(
                      controller: _costCtrl,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      decoration: InputDecoration(
                        labelText: 'التكلفة ($c) اختياري',
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              if (_units.isNotEmpty)
                DropdownButtonFormField<String>(
                  initialValue: _unitId,
                  decoration: const InputDecoration(labelText: 'الوحدة'),
                  items: _units
                      .map((u) => DropdownMenuItem<String>(
                            value: u.id,
                            child: Text(u.name),
                          ))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setState(() => _unitId = v);
                  },
                ),
              const SizedBox(height: 10),
              TextField(
                controller: _descCtrl,
                decoration: const InputDecoration(
                  labelText: 'وصف قصير للعملاء (اختياري)',
                ),
              ),
              const SizedBox(height: 8),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('متوفر للبيع حالياً'),
                value: _available,
                onChanged: (v) => setState(() => _available = v),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('ظاهر في واجهة حجز العملاء'),
                value: _visibleToCustomers,
                onChanged: (v) => setState(() => _visibleToCustomers = v),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('صنف مميز (يُعرض بأولوية للعملاء)'),
                value: _featured,
                onChanged: (v) => setState(() => _featured = v),
              ),
              const SizedBox(height: 12),
              ElevatedButton.icon(
                onPressed: () async {
                  final price =
                      double.tryParse(_priceCtrl.text.replaceAll(',', '.')) ??
                          0;
                  if (_nameCtrl.text.trim().isEmpty || price <= 0) {
                    showSnack(context, 'أدخل اسم الصنف وسعر صحيح',
                        isError: true);
                    return;
                  }
                  final cost =
                      double.tryParse(_costCtrl.text.replaceAll(',', '.'));
                  final unitOpt = store.unitById(_unitId);
                  await store.saveFishItem(FishItem(
                    id: existing?.id ?? store.newId('fish'),
                    name: _nameCtrl.text.trim(),
                    categoryId: _catId,
                    unitId: _unitId,
                    unitLabel: unitOpt?.name ?? 'كجم',
                    price: price,
                    costPrice: cost,
                    description: _descCtrl.text.trim(),
                    available: _available,
                    visibleToCustomers: _visibleToCustomers,
                    featured: _featured,
                  ));
                  if (context.mounted) {
                    Navigator.pop(context, true);
                  }
                },
                icon: const Icon(Icons.save_rounded),
                label: const Text('حفظ الصنف'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
