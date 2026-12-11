import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

import '../state/product_state.dart';
import '../widgets/price_dialog.dart';
import '../widgets/product_card.dart';
import 'product_detail_screen.dart';

class ProductListScreen extends StatefulWidget {
  final ProductState state;
  const ProductListScreen({super.key, required this.state});

  @override
  State<ProductListScreen> createState() => _ProductListScreenState();
}

class _ProductListScreenState extends State<ProductListScreen> {
  final search = TextEditingController();
  bool saved = false;
  ProductState get state => widget.state;

  @override
  void dispose() {
    search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: state,
      builder: (context, _) => Scaffold(
        appBar: AppBar(
          title: Text(saved ? 'Избранные товары' : 'Продукты'),
          bottom:
              saved ||
                  state.loading ||
                  state.error != null ||
                  state.products.isEmpty
              ? null
              : PreferredSize(
                  preferredSize: const Size.fromHeight(62),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(14, 2, 14, 4),
                    child: TextField(
                      controller: search,
                      onChanged: state.search,
                      textInputAction: TextInputAction.search,
                      decoration: InputDecoration(
                        hintText: 'Поиск продуктов',
                        prefixIcon: const Icon(Icons.search),
                        suffixIcon: state.query.isEmpty
                            ? null
                            : IconButton(
                                tooltip: 'Очистить поиск',
                                icon: const Icon(Icons.close),
                                onPressed: () {
                                  search.clear();
                                  state.search('');
                                },
                              ),
                      ),
                    ),
                  ),
                ),
          actions: [
            if (!saved && state.error == null && !state.loading) ...[
              IconButton(
                tooltip: 'Цена',
                onPressed: () => showPriceDialog(context, state),
                icon: const Icon(Icons.tune),
              ),
              PopupMenuButton<SortType>(
                tooltip: 'Сортировка',
                icon: const Icon(Icons.sort),
                initialValue: state.sort,
                onSelected: state.setSort,
                itemBuilder: (_) => [
                  for (final type in SortType.values)
                    PopupMenuItem(value: type, child: Text(type.label)),
                ],
              ),
            ],
          ],
        ),
        body: SafeArea(child: buildCatalog()),
        bottomNavigationBar: NavigationBar(
          selectedIndex: saved ? 1 : 0,
          onDestinationSelected: (index) {
            FocusScope.of(context).unfocus();
            setState(() => saved = index == 1);
          },
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.grid_view_rounded),
              label: 'Каталог',
            ),
            NavigationDestination(
              icon: Icon(Icons.favorite_border),
              selectedIcon: Icon(Icons.favorite),
              label: 'Избранное',
            ),
          ],
        ),
      ),
    );
  }

  Widget buildCatalog() {
    if (state.loading) return const Center(child: CircularProgressIndicator());
    if (state.error != null || state.products.isEmpty) {
      return message(state.error ?? 'Каталог пуст', 'Повторить', state.load);
    }
    final products = saved ? state.savedProducts : state.visibleProducts;
    if (saved && products.isEmpty) {
      return message(
        'В избранном пока пусто',
        'К продуктам',
        () => setState(() => saved = false),
      );
    }

    final header = saved ? 0 : 1;
    return ListView.builder(
      key: ValueKey((
        saved,
        state.query,
        state.sort,
        state.minPrice,
        state.maxPrice,
      )),
      padding: const EdgeInsets.fromLTRB(14, 4, 14, 16),
      itemCount: header + (products.isEmpty ? 1 : products.length),
      itemBuilder: (context, index) {
        if (!saved && index == 0) return filters(products.length);
        if (products.isEmpty) {
          return message('Ничего не найдено', 'Сбросить фильтры', () {
            search.clear();
            state.reset();
          });
        }
        final product = products[index - header];
        return Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: ProductCard(
            product: product,
            state: state,
            onTap: () {
              FocusScope.of(context).unfocus();
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) =>
                      ProductDetailScreen(product: product, state: state),
                ),
              );
            },
          ),
        );
      },
    );
  }

  Widget filters(int count) {
    final min = state.minPrice;
    final max = state.maxPrice;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 8),
        ScrollConfiguration(
          behavior: ScrollConfiguration.of(context).copyWith(
            dragDevices: {
              ...ScrollConfiguration.of(context).dragDevices,
              PointerDeviceKind.mouse,
            },
          ),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (final category in [null, ...state.categories])
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      showCheckmark: false,
                      label: Text(category ?? 'Все'),
                      selected: category == state.category,
                      onSelected: (selected) =>
                          state.setCategory(selected ? category : null),
                    ),
                  ),
              ],
            ),
          ),
        ),
        if (min != null || max != null)
          InputChip(
            label: Text(
              [
                if (min != null) 'от $min',
                if (max != null) 'до $max',
                '₽',
              ].join(' '),
            ),
            onDeleted: () => state.setPrices(null, null),
            onPressed: () => showPriceDialog(context, state),
          ),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  'Товаров: $count',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              if (state.sort != SortType.original)
                Flexible(child: Text(state.sort.label)),
            ],
          ),
        ),
      ],
    );
  }

  Widget message(String title, String action, VoidCallback onPressed) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(title, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            FilledButton(onPressed: onPressed, child: Text(action)),
          ],
        ),
      ),
    );
  }
}
