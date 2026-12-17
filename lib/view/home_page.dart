import 'package:flutter/material.dart';

import '../model/google_office.dart';
import 'detail_page.dart';
import 'office_card.dart';
import 'office_display.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

enum _SortOrder { original, ascending, descending }

class _HomePageState extends State<HomePage> {
  final _search = TextEditingController();
  String _region = '';
  _SortOrder _order = _SortOrder.original;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  List<GoogleOffice> get _results {
    final query = _search.text.trim().toLowerCase();
    final matches = listOfGoogleOffice.where((office) {
      return (_region.isEmpty || office.regionLabel == _region) &&
          (office.name.toLowerCase().contains(query) ||
              office.address.toLowerCase().contains(query));
    });
    final offices = matches.toList();
    if (_order != _SortOrder.original) {
      offices.sort((a, b) => a.name.compareTo(b.name));
    }
    return _order == _SortOrder.descending
        ? offices.reversed.toList()
        : offices;
  }

  void navigateToDetailPage(String id) {
    FocusScope.of(context).unfocus();
    Navigator.push<void>(
      context,
      PageRouteBuilder<void>(
        pageBuilder:
            (context, animation, secondaryAnimation) =>
                DetailPage(googleOfficeId: id),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          final slide = Tween(
            begin: const Offset(0, 1),
            end: Offset.zero,
          ).chain(CurveTween(curve: Curves.easeOutCubic));
          return SlideTransition(
            position: animation.drive(slide),
            child: child,
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1280),
            child: LayoutBuilder(builder: _buildDirectory),
          ),
        ),
      ),
    );
  }

  Widget _buildDirectory(BuildContext context, BoxConstraints constraints) {
    final colors = Theme.of(context).colorScheme;
    final scale = MediaQuery.textScalerOf(context);
    final width = constraints.maxWidth;
    final compact = constraints.maxHeight < 220 + scale.scale(60);
    final offices = _results;
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: width > 700 ? 32 : 18),
      child: Column(
        children: [
          if (!compact) const _Heading(),
          _searchBar(colors),
          if (!compact) _resultHeading(offices.length, colors),
          Expanded(child: _officeList(offices, width, scale)),
        ],
      ),
    );
  }

  Widget _officeList(
    List<GoogleOffice> offices,
    double width,
    TextScaler scale,
  ) {
    if (offices.isEmpty) return _emptyState();

    final key = ValueKey((_search.text, _region, _order));
    Widget item(BuildContext context, int index) {
      final office = offices[index];
      return OfficeCard(
        office: office,
        onTap: () => navigateToDetailPage(office.id),
      );
    }

    if (width > 700) {
      // Sisakan ruang untuk satu baris nama dan dua baris alamat.
      final textHeight = scale.scale(21) * 1.3 + scale.scale(14) * 3;
      return GridView.builder(
        key: key,
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: const EdgeInsets.only(bottom: 24),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: width >= 1020 ? 3 : 2,
          crossAxisSpacing: 20,
          mainAxisSpacing: 20,
          mainAxisExtent: 218 + textHeight,
        ),
        itemCount: offices.length,
        itemBuilder: item,
      );
    }

    return ListView.separated(
      key: key,
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: const EdgeInsets.only(bottom: 24),
      itemCount: offices.length,
      itemBuilder: item,
      separatorBuilder: (_, __) => const SizedBox(height: 16),
    );
  }

  Widget _searchBar(ColorScheme colors) {
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: BorderSide(color: colors.outlineVariant),
    );
    return Row(
      children: [
        Expanded(
          child: TextField(
            controller: _search,
            onChanged: (_) => setState(() {}),
            textInputAction: TextInputAction.search,
            style: const TextStyle(fontSize: 15),
            decoration: InputDecoration(
              filled: true,
              fillColor: colors.surface,
              hintText: 'Cari nama atau alamat',
              hintMaxLines: 1,
              prefixIcon: const Icon(Icons.search_rounded),
              suffixIcon:
                  _search.text.isEmpty
                      ? null
                      : IconButton(
                        tooltip: 'Hapus pencarian',
                        onPressed: () => setState(_search.clear),
                        icon: const Icon(Icons.close_rounded),
                      ),
              enabledBorder: border,
              focusedBorder: border.copyWith(
                borderSide: BorderSide(color: colors.primary, width: 2),
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        PopupMenuButton<String>(
          tooltip: 'Filter wilayah',
          initialValue: _region,
          position: PopupMenuPosition.under,
          onSelected: (value) => setState(() => _region = value),
          itemBuilder:
              (context) => [
                for (final region in {
                  '',
                  ...listOfGoogleOffice.map((o) => o.regionLabel),
                })
                  CheckedPopupMenuItem(
                    value: region,
                    checked: region == _region,
                    child: Text(region.isEmpty ? 'Semua wilayah' : region),
                  ),
              ],
          child: Ink(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: colors.primary,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Center(
              child: Badge(
                isLabelVisible: _region.isNotEmpty,
                backgroundColor: const Color(0xFFFFC341),
                child: const Icon(Icons.tune_rounded, color: Colors.white),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _resultHeading(int count, ColorScheme colors) {
    final heading =
        _region.isNotEmpty
            ? _region
            : _search.text.trim().isEmpty
            ? 'Semua kantor'
            : 'Hasil pencarian';
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Expanded(
            child: Row(
              children: [
                Flexible(
                  child: Text(
                    heading,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: const Color(0xFFE1ECFF),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 3,
                    ),
                    child: Text(
                      '$count',
                      style: TextStyle(
                        color: colors.primary,
                        fontWeight: FontWeight.w700,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          TextButton.icon(
            onPressed:
                () => setState(() {
                  _order = switch (_order) {
                    _SortOrder.original => _SortOrder.ascending,
                    _SortOrder.ascending => _SortOrder.descending,
                    _SortOrder.descending => _SortOrder.original,
                  };
                }),
            icon: const Icon(Icons.swap_vert_rounded, size: 19),
            label: Text(switch (_order) {
              _SortOrder.original => 'Urutkan',
              _SortOrder.ascending => 'A–Z',
              _SortOrder.descending => 'Z–A',
            }),
          ),
        ],
      ),
    );
  }

  Widget _emptyState() {
    return Center(
      child: SingleChildScrollView(
        child: Column(
          children: [
            Icon(
              Icons.search_off_rounded,
              color: Theme.of(context).colorScheme.primary,
              size: 44,
            ),
            const SizedBox(height: 12),
            const Text(
              'Kantor tidak ditemukan',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            TextButton(
              onPressed:
                  () => setState(() {
                    _search.clear();
                    _region = '';
                  }),
              child: const Text('Tampilkan semua kantor'),
            ),
          ],
        ),
      ),
    );
  }
}

class _Heading extends StatelessWidget {
  const _Heading();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 22),
      child: Row(
        children: [
          for (final (color, height) in const [
            (Color(0xFF4285F4), 25.0),
            (Color(0xFFEA4335), 34.0),
            (Color(0xFFFBBC04), 21.0),
            (Color(0xFF34A853), 28.0),
          ])
            Container(
              margin: EdgeInsets.only(right: 2, top: 34 - height),
              width: 7,
              height: height,
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(3),
              ),
            ),
          const SizedBox(width: 10),
          const Expanded(
            child: FittedBox(
              alignment: Alignment.centerLeft,
              fit: BoxFit.scaleDown,
              child: Text(
                'Kantor Google',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -1,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
