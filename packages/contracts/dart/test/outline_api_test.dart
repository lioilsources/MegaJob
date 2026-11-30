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


/// tests for OutlineApi
void main() {
  // final instance = OutlineApi();

  group('tests for OutlineApi', () {
    // Insert a node anywhere in the outline, also into a running job (B3)
    //
    // A crew lead may insert only below a node delegated to its crew (B6).
    //
    //Future<Node> createNode(String ws, String project, String idempotencyKey, NodeCreate nodeCreate) async
    test('test createNode', () async {
      // TODO
    });

    // Delete a node with everything below it
    //
    //Future deleteNode(String ws, String project, String node, String idempotencyKey) async
    test('test deleteNode', () async {
      // TODO
    });

    // Outline of a job as a flat list (members; a crew lead sees its delegated part)
    //
    //Future<List<Node>> listNodes(String ws, String project) async
    test('test listNodes', () async {
      // TODO
    });

    // Move a node under another parent or to another position
    //
    //Future<Node> moveNode(String ws, String project, String node, String idempotencyKey, NodeMove nodeMove) async
    test('test moveNode', () async {
      // TODO
    });

    // Change a node; only owners and coordinators delegate
    //
    //Future<Node> updateNode(String ws, String project, String node, String idempotencyKey, NodePatch nodePatch) async
    test('test updateNode', () async {
      // TODO
    });

  });
}
