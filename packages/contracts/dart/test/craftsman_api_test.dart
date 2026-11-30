//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

import 'package:megajob_api/api.dart';
import 'package:test/test.dart';


/// tests for CraftsmanApi
void main() {
  // final instance = CraftsmanApi();

  group('tests for CraftsmanApi', () {
    // Take an offered shift (Beru)
    //
    // offered becomes held, or firm when the freeze time has passed (C2).
    //
    //Future<CraftShift> acceptShift(String shift, String idempotencyKey) async
    test('test acceptShift', () async {
      // TODO
    });

    // Decline an offered shift (Nemůžu)
    //
    // Declining has no effect on the craftsman beyond the audit record (C1).
    //
    //Future<CraftShift> declineShift(String shift, String idempotencyKey) async
    test('test declineShift', () async {
      // TODO
    });

    // What coordinators see of the caller's other work
    //
    //Future<Privacy> getPrivacy() async
    test('test getPrivacy', () async {
      // TODO
    });

    // The caller's shifts across all workspaces (B2)
    //
    //Future<List<CraftShift>> listMyShifts({ DateTime from, DateTime to }) async
    test('test listMyShifts', () async {
      // TODO
    });

    // Release a held or firm shift
    //
    // Released from held with one tap; from firm a reason is required. Coordinators are notified (C3).
    //
    //Future<CraftShift> releaseShift(String shift, String idempotencyKey, { ShiftRelease shiftRelease }) async
    test('test releaseShift', () async {
      // TODO
    });

    // Change what coordinators see of the caller's other work
    //
    //Future<Privacy> updatePrivacy(String idempotencyKey, PrivacyPatch privacyPatch) async
    test('test updatePrivacy', () async {
      // TODO
    });

  });
}
