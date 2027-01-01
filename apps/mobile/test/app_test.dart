import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:megajob/src/app.dart';
import 'package:megajob/src/camera.dart';
import 'package:megajob/src/coordinator.dart';
import 'package:megajob/src/customer.dart';
import 'package:megajob/src/locator.dart';
import 'package:megajob/src/outbox.dart';
import 'package:megajob/src/rating.dart';
import 'package:megajob/src/recorder.dart';
import 'package:megajob/src/repository.dart';
import 'package:megajob/src/session.dart';
import 'package:megajob_api/api.dart' as api;

api.CraftShift shift(String id, String workspace, api.ShiftStatus status, {int day = 3}) => api.CraftShift(
      id: id,
      workspaceId: 'ws-$workspace',
      workspaceName: workspace,
      projectTitle: 'Koupelna $id',
      nodeTitle: 'Obklady $id',
      plannedDate: DateTime.utc(2026, 12, day),
      windowStart: '07:30',
      windowEnd: '15:30',
      kind: api.ShiftKind.day,
      taskSummary: 'Obklad stěn',
      tasks: ['Penetrace', 'Lepení'],
      status: status,
      freezeAt: DateTime.utc(2026, 12, day - 2, 6, 30),
      addressText: status == api.ShiftStatus.offered ? null : 'Dejvická 1, Praha',
    );

/// The api as the craftsman app sees it, in memory.
class FakeRepo implements CraftRepository {
  FakeRepo(this.list);

  final List<api.CraftShift> list;
  final calls = <String>[];
  bool busyVisible = true;

  /// No signal: presence calls fail like a dropped connection.
  bool offline = false;

  /// The server stores the event, but the answer never reaches the phone.
  bool dropAnswer = false;

  /// Events the server stored, by Idempotency-Key.
  final stored = <String, api.PresenceCapture>{};
  final sent = <String>[];

  api.CraftShift _set(String id, api.ShiftStatus s) {
    final i = list.indexWhere((x) => x.id == id);
    final cur = list[i];
    list[i] = api.CraftShift(
        id: cur.id,
        workspaceId: cur.workspaceId,
        workspaceName: cur.workspaceName,
        projectTitle: cur.projectTitle,
        nodeTitle: cur.nodeTitle,
        plannedDate: cur.plannedDate,
        windowStart: cur.windowStart,
        windowEnd: cur.windowEnd,
        kind: cur.kind,
        taskSummary: cur.taskSummary,
        tasks: cur.tasks,
        status: s,
        freezeAt: cur.freezeAt,
        addressText: 'Dejvická 1, Praha');
    return list[i];
  }

  @override
  Future<void> requestCode(String phone, String locale) async => calls.add('code $phone $locale');

  @override
  Future<String> verify(String phone, String code, String locale) async {
    if (code != '123456') throw AppError(400, 'invalid_code');
    calls.add('verify $phone');
    return 'token';
  }

  @override
  Future<void> signOut() async {
    calls.add('sign out');
    if (offline) throw AppError(0, 'offline');
  }

  @override
  Future<List<api.CraftShift>> shifts({DateTime? from, DateTime? to}) async => List.of(list);

  @override
  Future<api.CraftShift> accept(String id) async => _set(id, api.ShiftStatus.held);

  @override
  Future<api.CraftShift> decline(String id) async => _set(id, api.ShiftStatus.declined);

  @override
  Future<api.CraftShift> release(String id, {String? reason}) async {
    calls.add('release $id ${reason ?? '-'}');
    return _set(id, api.ShiftStatus.released);
  }

  @override
  Future<api.PresenceEvent> presence(String shiftId, String key, api.PresenceCapture c) async {
    if (offline) throw AppError(0, 'offline');
    sent.add('${c.kind.value} $key');
    stored.putIfAbsent(key, () => c);
    if (dropAnswer) {
      dropAnswer = false;
      throw AppError(0, 'offline');
    }
    return api.PresenceEvent(
        id: 'ev-$key',
        shiftId: shiftId,
        kind: c.kind,
        capturedAt: c.capturedAt,
        receivedAt: c.capturedAt,
        withinGeofence: c.lat == null ? null : c.lat! < 50.11,
        lateSync: false,
        mockLocation: c.mockLocation ?? false,
        shiftStatus: c.kind == api.PresenceKind.checkOut ? api.ShiftStatus.checkedOut : api.ShiftStatus.checkedIn);
  }

  /// Photos the server stored, by Idempotency-Key; a code refuses them.
  final photos = <String, int>{};
  String? refuse;

  @override
  Future<api.Media> media(String shiftId, String key, api.MediaKind kind, DateTime capturedAt, List<int> jpeg) async {
    if (offline) throw AppError(0, 'offline');
    sent.add('${kind.value} $key');
    if (refuse != null) throw AppError(409, refuse!);
    photos.putIfAbsent(key, () => jpeg.length);
    return api.Media(
        id: 'm-$key',
        shiftId: shiftId,
        kind: kind,
        capturedAt: capturedAt,
        receivedAt: capturedAt,
        sha256: 'x' * 64,
        phash: '0' * 16,
        width: 1,
        height: 1,
        bytes: jpeg.length,
        lateSync: false);
  }

  /// Voice notes and diary writes the server stored, by Idempotency-Key.
  final voices = <String, int>{};
  final writes = <String, api.DiaryWrite>{};

  @override
  Future<api.VoiceNote> voice(String shiftId, String key, DateTime capturedAt, List<int> m4a, {int? durationMs}) async {
    if (offline) throw AppError(0, 'offline');
    sent.add('voice $key');
    voices.putIfAbsent(key, () => m4a.length);
    return api.VoiceNote(
        id: 'v-$key',
        shiftId: shiftId,
        capturedAt: capturedAt,
        receivedAt: capturedAt,
        durationMs: durationMs,
        bytes: m4a.length,
        lateSync: false,
        transcriptStatus: api.TranscriptStatus.pending);
  }

  @override
  Future<api.DiaryEntry> diary(String shiftId, String key, api.DiaryWrite w) async {
    if (offline) throw AppError(0, 'offline');
    sent.add('diary $key');
    writes.putIfAbsent(key, () => w);
    return api.DiaryEntry(
        shiftId: shiftId,
        plannedDate: DateTime.utc(2026, 12, 3),
        memberName: 'Petr',
        percentDone: w.percentDone,
        note: w.note ?? '',
        material: w.material ?? '',
        tasksDone: w.tasksDone,
        capturedAt: w.capturedAt,
        closedAt: w.close == true ? w.capturedAt : null,
        photosBefore: 2,
        photosAfter: 2,
        voiceNotes: []);
  }

  @override
  Future<api.Privacy> privacy() async =>
      api.Privacy(busyVisibleToMyCoordinators: busyVisible, shareAvailabilityNetwork: false);

  @override
  Future<api.Privacy> setBusyVisible(bool visible) async {
    busyVisible = visible;
    calls.add('busy $visible');
    return privacy();
  }

  /// The person's name as the server has it; empty until somebody gives one.
  String name = '';

  @override
  Future<api.Me> me() async =>
      api.Me(id: 'u1', phone: '+420777123456', name: name, locale: api.Locale.cs, roles: [], workspaces: []);

  @override
  Future<api.Me> setName(String name) async {
    if (name.isEmpty) throw AppError(400, 'invalid_name');
    this.name = name;
    calls.add('name $name');
    return me();
  }
}

class FakeLocator implements Locator {
  Fix next = const Fix(lat: 50.1003, lon: 14.4002, accuracyM: 12);

  @override
  Future<Fix> fix() async => next;
}

class FakeCamera implements Camera {
  int shots = 0;

  @override
  Future<Uint8List?> take() async => Uint8List.fromList([0xff, 0xd8, ++shots, 0xff, 0xd9]);
}

/// The customer's side of the api, in memory.
class FakeCustomerRepo implements CustomerRepository {
  final jobs = [
    api.CustomerProject(
        id: 'p1', title: 'Byt Dejvická', status: api.ProjectStatus.active, addressText: 'Dejvická 1, Praha',
        myRole: api.ContactRole.manager),
  ];
  final days = [
    api.CustomerShift(
        id: 's1',
        plannedDate: DateTime.utc(2026, 12, 2),
        windowStart: '07:30',
        windowEnd: '15:30',
        memberName: 'Petr',
        nodeTitle: 'Obklady',
        status: api.ShiftStatus.checkedOut,
        checkInAt: DateTime(2026, 12, 2, 7, 42),
        checkInVerified: true,
        checkOutAt: DateTime(2026, 12, 2, 15, 10),
        percentDone: 60,
        note: 'Penetrace hotová',
        tasksDone: ['Penetrace'],
        photos: [api.CustomerPhoto(id: 'm1', kind: api.MediaKind.before, capturedAt: DateTime(2026, 12, 2, 7, 50))],
        transcripts: ['Zítra lepení']),
    api.CustomerShift(
        id: 's2',
        plannedDate: DateTime.utc(2026, 12, 3),
        windowStart: '07:30',
        windowEnd: '15:30',
        memberName: 'Petr',
        status: api.ShiftStatus.checkedIn,
        checkInAt: DateTime(2026, 12, 3, 7, 35),
        checkInVerified: true,
        photos: [],
        transcripts: []),
  ];
  final inbox = [
    api.Notification(id: 'n1', type: 'day_summary', createdAt: DateTime(2026, 12, 2, 15, 10), payload: {
      'member': 'Petr',
      'check_in_at': DateTime(2026, 12, 2, 7, 42).toUtc().toIso8601String(),
      'check_out_at': DateTime(2026, 12, 2, 15, 10).toUtc().toIso8601String(),
      'percent_done': 60,
      'photos_before': 2,
      'photos_after': 2,
    }),
  ];
  DateTime? readUpTo;

  @override
  Future<List<api.CustomerProject>> projects() async => jobs;

  @override
  Future<List<api.CustomerShift>> shifts(String projectId) async => days;

  @override
  Future<List<api.OutlineNode>> outline(String projectId) async => [
        api.OutlineNode(id: 'l1', kind: api.NodeKind.layer, title: 'Koupelna', position: 0, status: api.NodeStatus.inProgress),
        api.OutlineNode(
            id: 'n1', parentId: 'l1', kind: api.NodeKind.package, title: 'Obklady', position: 0, status: api.NodeStatus.done),
      ];

  @override
  Future<Uint8List> photo(String projectId, String mediaId) async => Uint8List(0);

  @override
  Future<List<api.Notification>> notifications() async => [
        for (final n in inbox)
          api.Notification(
              id: n.id,
              type: n.type,
              payload: n.payload,
              createdAt: n.createdAt,
              readAt: readUpTo != null && !n.createdAt.isAfter(readUpTo!) ? readUpTo : null),
      ];

  @override
  Future<void> markRead(DateTime upTo) async => readUpTo = upTo;
}

/// The coordinator's side of the api, in memory; no workspaces by default.
class FakeCoordinatorRepo implements CoordinatorRepository {
  FakeCoordinatorRepo([this.spaces = const []]);

  final List<api.WorkspaceRole> spaces;
  DateTime? readUpTo;
  int boards = 0;

  @override
  Future<List<api.WorkspaceRole>> workspaces() async => spaces;

  @override
  Future<api.Board> board(String workspaceId) async {
    boards++;
    return api.Board(day: DateTime.utc(2026, 12, 3), shifts: [
      api.BoardShift(
          id: 'b1',
          projectId: 'p1',
          projectTitle: 'Byt Dejvická',
          windowStart: '07:30',
          windowEnd: '15:30',
          memberName: 'Petr',
          status: api.ShiftStatus.firm,
          late_: true,
          diaryClosed: false,
          photosBefore: 0,
          photosAfter: 0),
      api.BoardShift(
          id: 'b2',
          projectId: 'p2',
          projectTitle: 'Kuchyně Vinohrady',
          windowStart: '08:00',
          windowEnd: '16:00',
          memberName: 'Jana',
          status: api.ShiftStatus.checkedIn,
          checkInAt: DateTime(2026, 12, 3, 7, 55),
          checkInVerified: true,
          late_: false,
          diaryClosed: false,
          photosBefore: 2,
          photosAfter: 0),
    ], alerts: [
      if (readUpTo == null)
        api.Notification(
            id: 'n1',
            type: 'shift_late',
            createdAt: DateTime(2026, 12, 3, 7, 50),
            payload: {'member': 'Petr', 'window_start': '07:30'}),
    ]);
  }

  @override
  Future<void> markRead(DateTime upTo) async => readUpTo = upTo;
}

class FakeRecorder implements Recorder {
  @override
  Future<void> start() async {}

  @override
  Future<Recording?> stop() async => Recording(Uint8List.fromList([0, 0, 0, 24, 0x66, 0x74, 0x79, 0x70]), 4200);
}

/// The phone's clock in tests: the morning of the shift day (3 Dec 2026).
DateTime clock = DateTime(2026, 12, 3, 8);

/// Records what the app reports to ol1n_liveops.
class FakeRating implements Rating {
  final calls = <String>[];

  @override
  void success(String action) => calls.add('success $action');

  @override
  Future<void> openStorePage() async => calls.add('store');
}

Future<FakeRepo> pumpApp(WidgetTester tester,
    {String? token,
    List<api.CraftShift>? shifts,
    MemoryOutboxStore? store,
    FakeLocator? locator,
    Camera? camera,
    FakeCustomerRepo? customer,
    FakeCoordinatorRepo? coordinator,
    FakeRating? rating}) async {
  final repo = FakeRepo(shifts ?? []);
  await tester.pumpWidget(ProviderScope(
    overrides: [
      tokenStoreProvider.overrideWithValue(MemoryTokenStore(token)),
      initialSessionProvider.overrideWithValue(token),
      repositoryProvider.overrideWithValue(repo),
      outboxStoreProvider.overrideWithValue(store ?? MemoryOutboxStore()),
      outboxRetryProvider.overrideWithValue(null),
      locatorProvider.overrideWithValue(locator ?? FakeLocator()),
      cameraProvider.overrideWithValue(camera ?? FakeCamera()),
      recorderProvider.overrideWithValue(FakeRecorder()),
      customerRepositoryProvider.overrideWithValue(customer ?? FakeCustomerRepo()),
      coordinatorRepositoryProvider.overrideWithValue(coordinator ?? FakeCoordinatorRepo()),
      boardRefreshProvider.overrideWithValue(null),
      clockProvider.overrideWithValue(() => clock),
      ratingProvider.overrideWithValue(rating ?? FakeRating()),
    ],
    child: const MegaJobApp(locale: Locale('cs')),
  ));
  await tester.pumpAndSettle();
  return repo;
}

void main() {
  testWidgets('R01: sign in with phone and SMS code', (tester) async {
    final repo = await pumpApp(tester);
    await tester.enterText(find.byKey(const Key('phone')), '777 123 456');
    await tester.tap(find.byKey(const Key('submit')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('code')), findsOneWidget);
    await tester.enterText(find.byKey(const Key('code')), '000000');
    await tester.tap(find.byKey(const Key('submit')));
    await tester.pumpAndSettle();
    expect(find.text('Kód nesouhlasí.'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('code')), '123456');
    await tester.tap(find.byKey(const Key('submit')));
    await tester.pumpAndSettle();
    expect(repo.calls, ['code 777 123 456 cs', 'verify 777 123 456']);
    expect(find.byType(NavigationBar), findsOneWidget);
  });

  testWidgets('R01: sign in with an e-mail address and the code from the message', (tester) async {
    final repo = await pumpApp(tester);
    expect(find.text('E-mail'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('phone')), 'jana@example.test');
    await tester.tap(find.byKey(const Key('submit')));
    await tester.pumpAndSettle();
    expect(find.text('Kód jsme poslali na jana@example.test.'), findsOneWidget);
    expect(find.text('Kód z e-mailu'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('code')), '123456');
    await tester.tap(find.byKey(const Key('submit')));
    await tester.pumpAndSettle();
    expect(repo.calls, ['code jana@example.test cs', 'verify jana@example.test']);
    expect(find.byType(NavigationBar), findsOneWidget);
  });

  testWidgets('B2: shifts of two coordinators in one list, offers first', (tester) async {
    await pumpApp(tester, token: 't', shifts: [
      shift('a', 'Studio A', api.ShiftStatus.firm),
      shift('b', 'Studio B', api.ShiftStatus.offered, day: 4),
    ]);
    expect(find.textContaining('Studio A'), findsOneWidget);
    expect(find.textContaining('Studio B'), findsOneWidget);
    expect(find.text('1 nabídka'), findsOneWidget);
    expect(find.text('Potvrzeno'), findsOneWidget);
  });

  testWidgets('C1, C2: take an offer, the address shows; release a held one with one tap', (tester) async {
    clock = DateTime(2026, 12, 1, 8); // not the shift's day
    final repo = await pumpApp(tester, token: 't', shifts: [shift('b', 'Studio B', api.ShiftStatus.offered)]);
    await tester.tap(find.textContaining('Obklady b'));
    await tester.pumpAndSettle();
    expect(find.text('Přesnou adresu uvidíte po přijetí.'), findsOneWidget);
    expect(find.text('Odmítnutí nemá žádný dopad.'), findsOneWidget);
    await tester.tap(find.byKey(const Key('accept')));
    await tester.pumpAndSettle();
    expect(find.text('Předběžně'), findsOneWidget);
    expect(find.text('Dejvická 1, Praha'), findsOneWidget);
    await tester.ensureVisible(find.byKey(const Key('release')));
    await tester.tap(find.byKey(const Key('release')));
    await tester.pumpAndSettle();
    expect(repo.calls.last, 'release b -');
    expect(find.text('Uvolněno'), findsOneWidget);
  });

  testWidgets('C3: releasing a firm shift asks for a reason', (tester) async {
    clock = DateTime(2026, 12, 1, 8); // not the shift's day
    final repo = await pumpApp(tester, token: 't', shifts: [shift('a', 'Studio A', api.ShiftStatus.firm)]);
    await tester.tap(find.textContaining('Obklady a'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const Key('release')));
    await tester.tap(find.byKey(const Key('release')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('confirm-release')));
    await tester.pumpAndSettle();
    expect(repo.calls, isEmpty, reason: 'no release without a reason');
    await tester.enterText(find.byKey(const Key('reason')), 'Nemoc');
    await tester.tap(find.byKey(const Key('confirm-release')));
    await tester.pumpAndSettle();
    expect(repo.calls, ['release a Nemoc']);
  });

  testWidgets('R10: hide busy time from coordinators', (tester) async {
    final repo = await pumpApp(tester, token: 't');
    await tester.tap(find.text('Já'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('busy-visible')));
    await tester.pumpAndSettle();
    expect(repo.calls, ['busy false']);
  });

  testWidgets('Signing out ends the session on the server and shows the sign-in', (tester) async {
    final repo = await pumpApp(tester, token: 't');
    await tester.tap(find.text('Já'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Odhlásit'));
    await tester.tap(find.text('Odhlásit'));
    await tester.pumpAndSettle();
    expect(repo.calls, ['sign out']);
    expect(find.byKey(const Key('phone')), findsOneWidget);
    expect(find.text('Odhlásit'), findsNothing);
  });

  testWidgets('Signing out without signal still signs the phone out', (tester) async {
    final repo = await pumpApp(tester, token: 't');
    await tester.tap(find.text('Já'));
    await tester.pumpAndSettle();
    repo.offline = true;
    await tester.ensureVisible(find.text('Odhlásit'));
    await tester.tap(find.text('Odhlásit'));
    await tester.pumpAndSettle();
    expect(repo.calls, ['sign out']);
    expect(find.byKey(const Key('phone')), findsOneWidget);
  });

  testWidgets('A person enters their name; an empty one is refused and said why', (tester) async {
    final repo = await pumpApp(tester, token: 't');
    await tester.tap(find.text('Já'));
    await tester.pumpAndSettle();
    expect(find.text('Vaše jméno'), findsOneWidget);
    await tester.tap(find.byKey(const Key('name-save')));
    await tester.pumpAndSettle();
    expect(find.text('Jméno je prázdné nebo moc dlouhé.'), findsOneWidget);
    expect(repo.calls, isEmpty);
    await tester.enterText(find.byKey(const Key('my-name')), ' Petr Novák ');
    await tester.tap(find.byKey(const Key('name-save')));
    await tester.pumpAndSettle();
    expect(repo.calls, ['name Petr Novák']);
    expect(find.text('Jméno je uložené.'), findsOneWidget);
    expect(tester.widget<TextField>(find.byKey(const Key('my-name'))).controller!.text, 'Petr Novák');
  });

  testWidgets('A3: arrival and departure without signal are sent later, in order, once each', (tester) async {
    clock = DateTime(2026, 12, 3, 8);
    final store = MemoryOutboxStore();
    final repo = await pumpApp(tester, token: 't', shifts: [shift('a', 'Studio A', api.ShiftStatus.firm)], store: store);
    repo.offline = true;
    await tester.tap(find.textContaining('Obklady a'));
    await tester.pumpAndSettle();
    expect(find.text('Poloha se zjistí jen teď. Server ověří, že jste na místě, a polohu zahodí.'), findsOneWidget);
    await tester.tap(find.byKey(const Key('check-in')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('waiting')), findsOneWidget);
    expect(find.text('Na místě'), findsOneWidget, reason: 'the app moves on without signal');
    clock = DateTime(2026, 12, 3, 15, 10);
    await tester.tap(find.byKey(const Key('check-out')));
    await tester.pumpAndSettle();
    expect(store.items.map((e) => e.kind!.value), ['check_in', 'check_out'], reason: 'the queue survives a restart');
    tester.state<NavigatorState>(find.byType(Navigator)).pop();
    await tester.pumpAndSettle();
    expect(find.text('2 záznamy čekají na signál'), findsOneWidget);

    // Signal is back, but the first answer is lost on the way: the retry
    // carries the same key, so the server keeps one event.
    repo.offline = false;
    repo.dropAnswer = true;
    await tester.tap(find.byKey(const Key('send-now')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('send-now')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('outbox')), findsNothing);
    expect(repo.sent.map((e) => e.split(' ').first), ['check_in', 'check_in', 'check_out']);
    expect(repo.sent[0], repo.sent[1], reason: 'a retry is the same write');
    expect(repo.stored.values.map((c) => c.kind.value), ['check_in', 'check_out']);
    expect(repo.stored.values.map((c) => c.capturedAt), [DateTime(2026, 12, 3, 8).toUtc(), DateTime(2026, 12, 3, 15, 10).toUtc()],
        reason: 'captured_at is the time of the tap, not of sending');
    expect(store.items, isEmpty);
  });

  testWidgets('R04: an arrival away from the site says so', (tester) async {
    clock = DateTime(2026, 12, 3, 8);
    final locator = FakeLocator()..next = const Fix(lat: 50.118, lon: 14.4, accuracyM: 20);
    await pumpApp(tester, token: 't', shifts: [shift('a', 'Studio A', api.ShiftStatus.firm)], locator: locator);
    await tester.tap(find.textContaining('Obklady a'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('en-route')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('check-in')));
    await tester.pumpAndSettle();
    expect(find.text('Jste mimo místo stavby. Koordinátor uvidí, že příchod není ověřený.'), findsOneWidget);
  });

  testWidgets('No presence buttons on another day', (tester) async {
    clock = DateTime(2026, 12, 2, 8);
    await pumpApp(tester, token: 't', shifts: [shift('a', 'Studio A', api.ShiftStatus.firm)]);
    await tester.tap(find.textContaining('Obklady a'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('check-in')), findsNothing);
  });

  test('A refused capture keeps what and when, never where', () {
    final item = OutboxItem(
        key: 'k', shiftId: 's', kind: api.PresenceKind.checkIn, capturedAt: DateTime.utc(2026, 12, 3, 7), lat: 50.1, lon: 14.4);
    final j = item.refused('shift_not_today').toJson();
    expect(j.containsKey('lat') || j.containsKey('lon'), isFalse);
    expect(j['error'], 'shift_not_today');
  });

  test('A3: after a restart the queue sends what waited', () async {
    final store = MemoryOutboxStore()
      ..items = [
        OutboxItem(key: 'k1', shiftId: 'a', kind: api.PresenceKind.checkIn, capturedAt: DateTime.utc(2026, 12, 3, 7), lat: 50.1, lon: 14.4),
      ];
    final repo = FakeRepo([]);
    final c = ProviderContainer(overrides: [
      repositoryProvider.overrideWithValue(repo),
      outboxStoreProvider.overrideWithValue(store),
      outboxRetryProvider.overrideWithValue(null),
    ]);
    addTearDown(c.dispose);
    c.read(outboxProvider);
    await c.read(outboxProvider.notifier).flush();
    expect(repo.sent, ['check_in k1']);
    expect(store.items, isEmpty);
    expect(c.read(outboxProvider).results['a']?.withinGeofence, isTrue);
  });

  test('A5: photos come only from the camera, never from the gallery', () {
    final banned = RegExp(r'ImageSource\.gallery|pickMultiImage|pickMultipleMedia|pickMedia\b|pickVideo|FilePicker');
    final files = Directory('lib').listSync(recursive: true).whereType<File>().where((f) => f.path.endsWith('.dart'));
    for (final f in files) {
      expect(banned.hasMatch(f.readAsStringSync()), isFalse, reason: '${f.path} reaches the gallery');
    }
    expect(File('lib/src/camera.dart').readAsStringSync(), contains('source: ImageSource.camera'));
  });

  testWidgets('A5: photos before wait for signal with the arrival and go once each', (tester) async {
    clock = DateTime(2026, 12, 3, 8);
    final store = MemoryOutboxStore();
    final repo = await pumpApp(tester, token: 't', shifts: [shift('a', 'Studio A', api.ShiftStatus.firm)], store: store);
    repo.offline = true;
    await tester.tap(find.textContaining('Obklady a'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('check-in')));
    await tester.pumpAndSettle();
    for (var i = 0; i < 2; i++) {
      await tester.ensureVisible(find.byKey(const Key('photo-before')));
      await tester.tap(find.byKey(const Key('photo-before')));
      await tester.pumpAndSettle();
    }
    expect(find.text('Fotky před: 2 · po: 0'), findsOneWidget);
    expect(store.items.map((e) => e.mediaKind?.value ?? e.kind!.value), ['check_in', 'before', 'before']);
    expect(store.files, hasLength(2), reason: 'the photos survive a restart');

    repo.offline = false;
    await ref(tester).read(outboxProvider.notifier).flush();
    await tester.pumpAndSettle();
    expect(repo.sent.map((e) => e.split(' ').first), ['check_in', 'before', 'before'], reason: 'in capture order');
    expect(repo.photos, hasLength(2));
    expect(store.items, isEmpty);
    expect(store.files, isEmpty, reason: 'a sent photo leaves the phone');
    expect(find.text('Fotky před: 2 · po: 0'), findsOneWidget);
  });

  testWidgets('A refused photo is dropped and said why', (tester) async {
    clock = DateTime(2026, 12, 3, 8);
    final store = MemoryOutboxStore();
    final repo = await pumpApp(tester, token: 't', shifts: [shift('a', 'Studio A', api.ShiftStatus.firm)], store: store);
    repo.refuse = 'shift_not_today';
    await tester.tap(find.textContaining('Obklady a'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const Key('photo-after')));
    await tester.tap(find.byKey(const Key('photo-after')));
    await tester.pumpAndSettle();
    expect(store.files, isEmpty);
    expect(store.items.single.error, 'shift_not_today');
    expect(store.items.single.file, isNull);
    tester.state<NavigatorState>(find.byType(Navigator)).pop();
    await tester.pumpAndSettle();
    expect(find.textContaining('Fotka po'), findsOneWidget);
    expect(find.textContaining('Šichta není dnes.'), findsOneWidget);
  });

  testWidgets('A7: the entry closes only with two photos before, two after and the percent', (tester) async {
    clock = DateTime(2026, 12, 3, 8);
    final repo = await pumpApp(tester, token: 't', shifts: [shift('a', 'Studio A', api.ShiftStatus.firm)]);
    repo.offline = true;
    await tester.tap(find.textContaining('Obklady a'));
    await tester.pumpAndSettle();
    Future<void> tap(String key) async {
      await tester.ensureVisible(find.byKey(Key(key)));
      await tester.tap(find.byKey(Key(key)));
      await tester.pumpAndSettle();
    }

    for (final k in ['photo-before', 'photo-before', 'photo-after']) {
      await tap(k);
    }
    await tap('diary');
    // A voice note right away, kept as sound.
    await tap('record');
    await tap('record');
    expect(find.text('1 hlasová poznámka'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('diary-note')), 'Penetrace hotová');
    await tester.ensureVisible(find.text('Penetrace'));
    await tester.tap(find.text('Penetrace'));
    await tester.pumpAndSettle();
    Finder list() => find.descendant(of: find.byType(ListView).last, matching: find.byType(Scrollable)).first;
    Future<FilledButton> close() async {
      await tester.scrollUntilVisible(find.byKey(const Key('diary-close')), 200, scrollable: list());
      return tester.widget<FilledButton>(find.byKey(const Key('diary-close')));
    }

    expect((await close()).onPressed, isNull, reason: 'one photo after and no percent');
    await tester.scrollUntilVisible(find.byKey(const Key('percent')), -200, scrollable: list());
    await tester.drag(find.byKey(const Key('percent')), const Offset(200, 0));
    await tester.pumpAndSettle();
    expect((await close()).onPressed, isNull, reason: 'still one photo after');
    await tap('diary-save');
    await tap('photo-after');
    await tap('diary');
    expect(find.text('Penetrace hotová'), findsOneWidget, reason: 'the draft comes back');
    expect((await close()).onPressed, isNotNull);
    await tap('diary-close');

    // All of it waited for signal and goes in the order it was made, once.
    repo.offline = false;
    await ref(tester).read(outboxProvider.notifier).flush();
    await tester.pumpAndSettle();
    expect(repo.sent.map((e) => e.split(' ').first),
        ['before', 'before', 'after', 'voice', 'diary', 'after', 'diary']);
    final last = repo.writes.values.last;
    expect(last.close, isTrue);
    expect(last.note, 'Penetrace hotová');
    expect(last.tasksDone, ['Penetrace']);
    expect(last.percentDone, greaterThan(0));
    expect(repo.voices, hasLength(1));
    await tap('diary');
    expect(find.byKey(const Key('diary-closed')), findsOneWidget);
    expect(find.byKey(const Key('diary-close')), findsNothing);
  });

  testWidgets('A8, A9: the customer sees who is on site since when, the diary and the summary of the day', (tester) async {
    clock = DateTime(2026, 12, 3, 9);
    final customer = FakeCustomerRepo();
    await pumpApp(tester, token: 't', customer: customer);
    await tester.tap(find.text('Zakázky'));
    await tester.pumpAndSettle();
    expect(find.text('Byt Dejvická'), findsOneWidget);
    expect(find.text('1'), findsOneWidget, reason: 'one unread notification');
    await tester.tap(find.text('Byt Dejvická'));
    await tester.pumpAndSettle();
    expect(find.text('Petr je na místě od 07:35'), findsOneWidget);
    await tester.tap(find.text('Deník'));
    await tester.pumpAndSettle();
    expect(find.text('Na místě 07:42–15:10'), findsOneWidget);
    expect(find.text('Hotovo 60 %'), findsOneWidget);
    expect(find.text('„Zítra lepení“'), findsOneWidget);
    expect(find.text('Fotka před'), findsOneWidget);
    await tester.tap(find.text('Osnova'));
    await tester.pumpAndSettle();
    expect(find.text('Obklady'), findsOneWidget);
    expect(find.text('Hotovo'), findsOneWidget);
    tester.state<NavigatorState>(find.byType(Navigator)).pop();
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('inbox')));
    await tester.pumpAndSettle();
    expect(find.text('Souhrn dne: Petr 07:42–15:10 · Hotovo 60 % · Fotky před: 2 · po: 2'), findsOneWidget);
    expect(customer.readUpTo, DateTime(2026, 12, 2, 15, 10), reason: 'opening the inbox reads it');
  });

  test('A8: the customer side never asks for or shows a place', () {
    for (final f in ['lib/src/customer.dart', 'lib/src/customer_screens.dart']) {
      expect(RegExp(r'\blat\b|\blon\b|latitude|longitude|geolocator|locatorProvider').hasMatch(File(f).readAsStringSync()),
          isFalse,
          reason: f);
    }
  });

  testWidgets('A10: the coordinator sees who is late and the alert on the board in the app', (tester) async {
    final coordinator = FakeCoordinatorRepo([
      api.WorkspaceRole(id: 'ws1', name: 'Studio A', role: api.WorkspaceRoleRoleEnum.owner),
    ]);
    await pumpApp(tester, token: 't', coordinator: coordinator);
    await tester.tap(find.text('Nástěnka'));
    await tester.pumpAndSettle();
    expect(find.text('Petr: bez příchodu 20 minut po 07:30'), findsOneWidget);
    expect(find.textContaining('Byt Dejvická · Nepřišel ani 20 minut po začátku'), findsOneWidget);
    expect(find.textContaining('Kuchyně Vinohrady · Na místě od 07:55'), findsOneWidget);
    await tester.tap(find.byKey(const Key('mark-read')));
    await tester.pumpAndSettle();
    expect(coordinator.readUpTo, DateTime(2026, 12, 3, 7, 50));
    expect(find.byKey(const Key('alerts')), findsNothing);
  });

  testWidgets('No board for someone who coordinates nothing', (tester) async {
    await pumpApp(tester, token: 't');
    expect(find.text('Nástěnka'), findsNothing);
  });
  testWidgets('Rating: a saved departure is the success checkpoint, arrival is not', (tester) async {
    clock = DateTime(2026, 12, 3, 8);
    final rating = FakeRating();
    await pumpApp(tester, token: 't', shifts: [shift('a', 'Studio A', api.ShiftStatus.firm)], rating: rating);
    await tester.tap(find.textContaining('Obklady a'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('check-in')));
    await tester.pumpAndSettle();
    expect(rating.calls, isEmpty);
    clock = DateTime(2026, 12, 3, 15, 10);
    await tester.tap(find.byKey(const Key('check-out')));
    await tester.pumpAndSettle();
    expect(rating.calls, ['success shift_checked_out']);
  });

  testWidgets('Rating: the row in Já opens the store page, never the dialog', (tester) async {
    final rating = FakeRating();
    await pumpApp(tester, token: 't', rating: rating);
    await tester.tap(find.text('Já'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Ohodnotit appku'));
    await tester.tap(find.text('Ohodnotit appku'));
    await tester.pumpAndSettle();
    expect(rating.calls, ['store']);
  });

  test('kAppVersion matches pubspec.yaml', () {
    final line = File('pubspec.yaml').readAsLinesSync().firstWhere((l) => l.startsWith('version:'));
    expect(line.split(':').last.trim().split('+').first, kAppVersion);
  });
}

ProviderContainer ref(WidgetTester tester) => ProviderScope.containerOf(tester.element(find.byType(MaterialApp)));
