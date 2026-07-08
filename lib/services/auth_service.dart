import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:intl/intl.dart';

import '../db/database_helper.dart';
import '../models/citizen.dart';

class AuthService {
  final DatabaseHelper _db = DatabaseHelper.instance;

  String _hashPassword(String password) {
    return sha256.convert(utf8.encode(password)).toString();
  }

  /// Registers a new citizen. Returns the created [Citizen], or throws a
  /// [StateError] if the username is already taken.
  Future<Citizen> register({
    required String name,
    required String contact,
    required String address,
    required String username,
    required String password,
  }) async {
    final existing = await _db.getCitizenByUsername(username);
    if (existing != null) {
      throw StateError('Username already exists');
    }

    final citizen = Citizen(
      name: name,
      contact: contact,
      address: address,
      username: username,
      passwordHash: _hashPassword(password),
      createdAt: DateFormat('yyyy-MM-dd HH:mm').format(DateTime.now()),
    );

    final id = await _db.insertCitizen(citizen);
    return Citizen(
      id: id,
      name: citizen.name,
      contact: citizen.contact,
      address: citizen.address,
      username: citizen.username,
      passwordHash: citizen.passwordHash,
      createdAt: citizen.createdAt,
    );
  }

  /// Logs a citizen in. Returns the [Citizen] on success, or null if the
  /// credentials are invalid.
  Future<Citizen?> login({required String username, required String password}) async {
    final citizen = await _db.getCitizenByUsername(username);
    if (citizen == null) return null;
    if (citizen.passwordHash != _hashPassword(password)) return null;
    return citizen;
  }
}
