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


/// tests for ShiftsApi
void main() {
  // final instance = ShiftsApi();

  group('tests for ShiftsApi', () {
    // Offer a shift to a craftsman of the network (owner, coordinator)
    //
    // A new shift is offered (C1). The craftsman accepts or declines; declining has no effect.
    //
    //Future<Shift> createShift(String ws, String project, String idempotencyKey, ShiftCreate shiftCreate) async
    test('test createShift', () async {
      // TODO
    });

    // Shifts of a job by day and time
    //
    //Future<List<Shift>> listShifts(String ws, String project) async
    test('test listShifts', () async {
      // TODO
    });

    // Change, offer again or cancel a shift (owner, coordinator)
    //
    // Date, time and craftsman change only while nobody holds the shift (offered, declined, released). Another craftsman for a declined or released shift offers it again. Cancelling needs a reason. 
    //
    //Future<Shift> updateShift(String ws, String project, String shift, String idempotencyKey, ShiftPatch shiftPatch) async
    test('test updateShift', () async {
      // TODO
    });

  });
}
