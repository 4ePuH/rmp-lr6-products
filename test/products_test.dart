import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:products_app/data/product_api_client.dart';
import 'package:products_app/data/product_repository.dart';
import 'package:products_app/main.dart';
import 'package:products_app/state/product_state.dart';

Map<String, dynamic> item(int id, String title, double price, double rating) =>
    {
      'id': id,
      'title': title,
      'price': price,
      'rating': rating,
      'stock': 10,
      'description': 'Описание товара',
    };

final sample = [
  item(16, 'Apple', 2, 4.5),
  item(32, 'Milk', 4, 4.9),
  item(31, 'Lemon', 1, 4),
];

http.Response response(List products) =>
    http.Response.bytes(utf8.encode(jsonEncode({'products': products})), 200);

ProductState catalog(MockClient client) =>
    ProductState(ProductRepository(ProductApiClient(client)));

ProductState normal() => catalog(MockClient((_) async => response(sample)));

void main() {
  test('Поиск без учёта регистра, категории и пустой результат', () async {
    final state = normal();
    await state.load();
    state.setCategory('Фрукты');
    expect(state.visibleProducts.length, 2);
    state.search('  ЯБЛ  ');
    expect(state.visibleProducts.single.title, 'Яблоко');
    state.search('Молоко');
    expect(state.visibleProducts, isEmpty);
    state.reset();
    expect(state.visibleProducts.length, 3);
  });

  test('Сортировка по цене и рейтингу, границы цены', () async {
    final state = normal();
    await state.load();
    state.setSort(SortType.cheap);
    expect(state.visibleProducts.first.title, 'Лимон');
    state.setSort(SortType.expensive);
    expect(state.visibleProducts.first.title, 'Молоко');
    state.setSort(SortType.rating);
    expect(state.visibleProducts.first.rating, 4.9);
    state.setPrices(100, 200);
    expect(state.visibleProducts.single.title, 'Яблоко');
    state.setPrices(null, null);
    expect(state.visibleProducts.length, 3);
  });

  test('Ошибки HTTP и неверный JSON', () async {
    for (final bad in [
      http.Response('', 503),
      http.Response('oops', 200),
      http.Response('{"products":[{}]}', 200),
    ]) {
      final state = catalog(MockClient((_) async => bad));
      await state.load();
      expect(state.error, isNotEmpty);
      expect(state.loading, isFalse);
    }
  });

  testWidgets('Ошибка сети и повторная загрузка', (tester) async {
    int calls = 0;
    final state = catalog(
      MockClient((_) async {
        if (++calls == 1) throw http.ClientException('offline');
        return response(sample);
      }),
    );
    await tester.pumpWidget(ProductsApp(state: state..load()));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Повторить'));
    await tester.pumpAndSettle();
    expect(find.text('Яблоко'), findsOneWidget);
  });

  testWidgets('Поиск, сброс и избранное с экрана товара на узком экране', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(ProductsApp(state: normal()..load()));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'хлеб');
    await tester.pumpAndSettle();
    expect(find.text('Ничего не найдено'), findsOneWidget);
    await tester.tap(find.text('Сбросить фильтры'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Яблоко'));
    await tester.pumpAndSettle();
    expect(find.text('В наличии: 10 шт.'), findsOneWidget);
    await tester.tap(find.byTooltip('В избранное'));
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Избранное'));
    await tester.pumpAndSettle();
    expect(find.text('Яблоко'), findsOneWidget);
    expect(find.text('Молоко'), findsNothing);
    await tester.tap(find.byTooltip('Убрать из избранного'));
    await tester.pumpAndSettle();
    expect(find.text('В избранном пока пусто'), findsOneWidget);
  });

  testWidgets('Длинный список строится по мере прокрутки', (tester) async {
    final items = List.generate(1000, (i) => item(100 + i, 'Товар $i', 5, 3));
    final state = catalog(MockClient((_) async => response(items)));
    await tester.pumpWidget(ProductsApp(state: state..load()));
    await tester.pumpAndSettle();
    expect(state.visibleProducts.length, 1000);
    expect(find.text('Товар 999'), findsNothing);
    await tester.drag(find.byType(ListView), const Offset(0, -500));
    await tester.pumpAndSettle();
    expect(find.text('Товар 0'), findsNothing);
    await tester.enterText(find.byType(TextField), 'Товар 999');
    await tester.pumpAndSettle();
    expect(find.text('Товар 999'), findsNWidgets(2));
    expect(state.visibleProducts.single.id, 1099);
  });

  testWidgets('Чипы категорий, меню сортировки и ввод цены', (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final state = normal();
    await tester.pumpWidget(ProductsApp(state: state..load()));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Фрукты').first);
    await tester.tap(find.text('Фрукты').first);
    await tester.pumpAndSettle();
    expect(find.text('Молоко'), findsNothing);
    await tester.tap(find.byTooltip('Сортировка'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Сначала дешевле'));
    await tester.pumpAndSettle();
    expect(
      tester.getTopLeft(find.text('Лимон')).dy,
      lessThan(tester.getTopLeft(find.text('Яблоко')).dy),
    );
    await tester.tap(find.byTooltip('Цена'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).first, '100');
    await tester.enterText(find.byType(TextFormField).last, '50');
    await tester.tap(find.text('Применить'));
    await tester.pumpAndSettle();
    expect(find.text('Максимум меньше минимума'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField).last, '200');
    await tester.tap(find.text('Применить'));
    await tester.pumpAndSettle();
    expect(find.text('Лимон'), findsNothing);
    expect(find.text('Яблоко'), findsOneWidget);
  });
}
