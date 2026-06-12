import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:buscador_universidades/main.dart';

void main() {
  testWidgets('University search screen smoke test', (WidgetTester tester) async {
    // Construimos la aplicación y disparamos un frame.
    await tester.pumpWidget(const MyApp());

    // Verificamos que se renderice el título principal "UniFinder"
    expect(find.text('UniFinder'), findsOneWidget);

    // Verificamos que se renderice la descripción
    expect(find.text('Buscador de Universidades Global'), findsOneWidget);

    // Verificamos que exista el TextField de búsqueda por su placeholder
    expect(find.byType(TextField), findsOneWidget);

    // Verificamos que exista el botón "Buscar Universidades"
    expect(find.byType(ElevatedButton), findsOneWidget);
    expect(find.text('Buscar Universidades'), findsOneWidget);

    // Verificamos que la pantalla inicie en el estado inicial
    expect(find.text('¿Listo para explorar?'), findsOneWidget);
  });
}
