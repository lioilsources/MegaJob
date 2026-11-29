import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:megajob/src/app.dart';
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
  Future<api.Privacy> privacy() async =>
      api.Privacy(busyVisibleToMyCoordinators: busyVisible, shareAvailabilityNetwork: false);

  @override
  Future<api.Privacy> setBusyVisible(bool visible) async {
    busyVisible = visible;
    calls.add('busy $visible');
    return privacy();
  }
}

Future<FakeRepo> pumpApp(WidgetTester tester, {String? token, List<api.CraftShift>? shifts}) async {
  final repo = FakeRepo(shifts ?? []);
  await tester.pumpWidget(ProviderScope(
    overrides: [
      tokenStoreProvider.overrideWithValue(MemoryTokenStore(token)),
      initialSessionProvider.overrideWithValue(token),
      repositoryProvider.overrideWithValue(repo),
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
    final repo = await pumpApp(tester, token: 't', shifts: [shift('b', 'Studio B', api.ShiftStatus.offered)]);
    await tester.tap(find.textContaining('Obklady b'));
    await tester.pumpAndSettle();
    expect(find.text('Přesnou adresu uvidíte po přijetí.'), findsOneWidget);
    expect(find.text('Odmítnutí nemá žádný dopad.'), findsOneWidget);
    await tester.tap(find.byKey(const Key('accept')));
    await tester.pumpAndSettle();
    expect(find.text('Předběžně'), findsOneWidget);
    expect(find.text('Dejvická 1, Praha'), findsOneWidget);
    await tester.tap(find.byKey(const Key('release')));
    await tester.pumpAndSettle();
    expect(repo.calls.last, 'release b -');
    expect(find.text('Uvolněno'), findsOneWidget);
  });

  testWidgets('C3: releasing a firm shift asks for a reason', (tester) async {
    final repo = await pumpApp(tester, token: 't', shifts: [shift('a', 'Studio A', api.ShiftStatus.firm)]);
    await tester.tap(find.textContaining('Obklady a'));
    await tester.pumpAndSettle();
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
}
