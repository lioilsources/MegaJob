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


/// tests for AuthApi
void main() {
  // final instance = AuthApi();

  group('tests for AuthApi', () {
    // The signed-in user, global roles and workspace roles
    //
    //Future<Me> getMe() async
    test('test getMe', () async {
      // TODO
    });

    // Send a one-time sign-in code by SMS
    //
    // Does not reveal whether the phone number has an account; the account is created on the first successful verification. A repeated request with the same Idempotency-Key returns the first answer and sends no second SMS. 
    //
    //Future<OtpRequested> requestOtp(String idempotencyKey, OtpRequest otpRequest) async
    test('test requestOtp', () async {
      // TODO
    });

    // Exchange the code for a session
    //
    // A repeated request with the same Idempotency-Key (the first answer was lost) returns a fresh token for the same session; the earlier token stops working. 
    //
    //Future<Session> verifyOtp(String idempotencyKey, OtpVerify otpVerify) async
    test('test verifyOtp', () async {
      // TODO
    });

  });
}
