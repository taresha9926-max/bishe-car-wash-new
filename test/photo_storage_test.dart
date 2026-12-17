import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:bishe_car_wash/core/utils/photo_store.dart';
import 'package:bishe_car_wash/core/utils/receipt_image_helper.dart';
import 'package:bishe_car_wash/features/auth_roles/data/pending_write_queue.dart';
import 'package:bishe_car_wash/features/auth_roles/data/staff_session_store.dart';
import 'package:bishe_car_wash/features/booking_service/data/repositories/supabase_wash_repository_impl.dart';
import 'package:bishe_car_wash/features/inventory/domain/models/storekeeper_closing.dart';

void main() {
  // A real 1x1 PNG, padded so it counts as a photo (more than 200 characters).
  final png = base64Decode('iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mP8z8BQDwAEhQGAhKmMIQAAAABJRU5ErkJggg==');
  final photoBytes = Uint8List.fromList([...png, ...List<int>.filled(300, 0)]);
  final dataUrl = 'data:image/png;base64,${base64Encode(photoBytes)}';

  StorekeeperClosing closing() => StorekeeperClosing(
        id: 'SKC-1',
        day: '2026-12-17',
        closedAt: DateTime(2026, 12, 17, 18),
        closedBy: 'Almaz',
        headWasher: 'Dawit',
        summary: const {},
      );

  setUp(() {
    StaffSessionStore.memoryStorageForTests = {};
    PendingWriteQueue.memoryStorageForTests = {};
  });
  tearDown(() {
    StaffSessionStore.memoryStorageForTests = null;
    PendingWriteQueue.memoryStorageForTests = null;
    PhotoStore.loader = null;
  });

  test('a staff save uploads the photo to Storage and keeps only the reference', () async {
    http.Request? upload;
    Map<String, dynamic>? savedRow;
    final client = MockClient((r) async {
      if (r.url.path.contains('/storage/v1/object/photos/')) {
        upload = r;
        return http.Response('{"Key":"photos/x"}', 200);
      }
      if (r.url.path.endsWith('/rest/v1/storekeeper_closings') && r.method == 'POST') {
        savedRow = Map<String, dynamic>.from(jsonDecode(r.body) as Map);
        return http.Response('', 201);
      }
      return http.Response('[]', 200);
    });
    final repo = SupabaseWashRepositoryImpl(supabaseUrl: 'https://t.local', anonKey: 'anon', httpClient: client);
    repo.setAuthToken('tok');

    await repo.insertStorekeeperClosing(closing(), sheetPhoto: dataUrl);

    expect(upload, isNotNull);
    expect(upload!.url.path, startsWith('/storage/v1/object/photos/storekeeper_closings/'));
    expect(upload!.headers['Authorization'], 'Bearer tok');
    expect(upload!.headers['Content-Type'], 'image/png');
    expect(upload!.bodyBytes, photoBytes);
    final ref = savedRow!['sheet_photo'] as String;
    expect(ref, startsWith('${PhotoStore.prefix}storekeeper_closings/'));
    expect(jsonEncode(savedRow), isNot(contains('base64')));
  });

  test('when the upload fails the photo stays in the record (nothing is lost)', () async {
    Map<String, dynamic>? savedRow;
    final client = MockClient((r) async {
      if (r.url.path.contains('/storage/v1/object/photos/')) return http.Response('{"error":"bucket not found"}', 400);
      if (r.url.path.endsWith('/rest/v1/storekeeper_closings') && r.method == 'POST') {
        savedRow = Map<String, dynamic>.from(jsonDecode(r.body) as Map);
        return http.Response('', 201);
      }
      return http.Response('[]', 200);
    });
    final repo = SupabaseWashRepositoryImpl(supabaseUrl: 'https://t.local', anonKey: 'anon', httpClient: client);
    repo.setAuthToken('tok');
    await repo.insertStorekeeperClosing(closing(), sheetPhoto: dataUrl);
    expect(savedRow!['sheet_photo'], dataUrl);
  });

  test('a stored photo is downloaded with the staff token when it is opened', () async {
    String? auth;
    String? path;
    final client = MockClient((r) async {
      if (r.url.path.contains('/storage/v1/object/authenticated/photos/')) {
        auth = r.headers['Authorization'];
        path = r.url.path;
        return http.Response.bytes(photoBytes, 200);
      }
      return http.Response('[]', 200);
    });
    final repo = SupabaseWashRepositoryImpl(supabaseUrl: 'https://t.local', anonKey: 'anon', httpClient: client);
    repo.setAuthToken('tok');
    final bytes = await PhotoStore.load('${PhotoStore.prefix}petty_cash_expenses/2026-12/a.png');
    expect(bytes, photoBytes);
    expect(auth, 'Bearer tok');
    expect(path, '/storage/v1/object/authenticated/photos/petty_cash_expenses/2026-12/a.png');
  });

  testWidgets('the shared photo helper shows a stored photo', (tester) async {
    PhotoStore.loader = (p) async => photoBytes;
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(body: ReceiptImageHelper.buildImage('${PhotoStore.prefix}held_cash/2026-12/b.png', width: 80, height: 80)),
    ));
    await tester.pumpAndSettle();
    expect(find.byType(Image), findsOneWidget);
  });
}
