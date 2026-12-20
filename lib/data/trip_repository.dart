import 'dart:async';
import 'dart:io';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart' as p;
import 'package:crypto/crypto.dart';
import 'dart:convert';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'firestore_service.dart';
import 'firebase_state.dart';
import '../domain/trip.dart';
import 'api_service.dart';

class TripRepository {
  Database? _db;
  final ApiService api = ApiService();
  FirestoreService? _cloud;
  FirestoreService? get cloud => FirebaseState.ready ? (_cloud ??= FirestoreService()) : null;
  String _hash(String password) => sha256.convert(utf8.encode('travel-companion:$password')).toString();

  Future<void> initialise() async {
    final path=p.join(await getDatabasesPath(),'travel_companion.db');
    _db=await openDatabase(path,version:4,onCreate:(db,v) async {
      await db.execute('''CREATE TABLE users(id INTEGER PRIMARY KEY AUTOINCREMENT, name TEXT NOT NULL, email TEXT NOT NULL UNIQUE, 
      phone TEXT NOT NULL DEFAULT '', bio TEXT NOT NULL DEFAULT '', password_hash TEXT NOT NULL, created_at TEXT NOT NULL)''');
      await db.execute('''CREATE TABLE app_session(id INTEGER PRIMARY KEY CHECK(id=1), user_id INTEGER, api_token TEXT)''');
      await db.insert('app_session',{'id':1,'user_id':null,'api_token':null});
      await db.execute('''CREATE TABLE trips(id INTEGER PRIMARY KEY AUTOINCREMENT, user_id INTEGER NOT NULL, 
      server_id INTEGER, title TEXT NOT NULL, destination TEXT NOT NULL, start_date TEXT NOT NULL, end_date TEXT NOT NULL, 
      notes TEXT NOT NULL DEFAULT '', synced INTEGER NOT NULL DEFAULT 0, deleted INTEGER NOT NULL DEFAULT 0, 
      firestore_id TEXT, FOREIGN KEY(user_id) REFERENCES users(id) ON DELETE CASCADE)''');
    },onUpgrade:(db,oldV,newV) async {
      if(oldV<2){
        await db.execute('CREATE TABLE users(id INTEGER PRIMARY KEY AUTOINCREMENT, name TEXT NOT NULL, '
            'email TEXT NOT NULL UNIQUE, phone TEXT NOT NULL DEFAULT "", bio TEXT NOT NULL DEFAULT "", '
            'password_hash TEXT NOT NULL, created_at TEXT NOT NULL)');
        await db.execute('CREATE TABLE app_session(id INTEGER PRIMARY KEY CHECK(id=1), user_id INTEGER)');
        await db.insert('app_session',{'id':1,'user_id':null});
        await db.execute('ALTER TABLE trips ADD COLUMN user_id INTEGER NOT NULL DEFAULT 0');
      }
      if(oldV<3){
        await db.execute('ALTER TABLE app_session ADD COLUMN api_token TEXT');
        await db.execute('ALTER TABLE trips ADD COLUMN server_id INTEGER');
        await db.execute('ALTER TABLE trips ADD COLUMN deleted INTEGER NOT NULL DEFAULT 0');
      }
      if(oldV<4){ await db.execute('ALTER TABLE trips ADD COLUMN firestore_id TEXT'); }
    });
  }
  Database get db => _db ?? (throw StateError('Database not initialised'));
  Future<int?> get currentUserId async {final rows=await db.query('app_session',where:'id=1');return rows.isEmpty?null:rows.first['user_id'] as int?;}
  Future<Map<String,Object?>?> currentUser() async {final session=await db.query('app_session',where:'id=1');if(session.isNotEmpty)api.token=session.first['api_token'] as String?;final id=await currentUserId;if(id==null)return null;final r=await db.query('users',where:'id=?',whereArgs:[id]);return r.isEmpty?null:r.first;}
  Future<void> _storeSession(int id,String? token) async {api.token=token;await db.update('app_session',{'user_id':id,'api_token':token},where:'id=1');}
  Future<void> register(String name,String email,String password) async {
    String? token;
    var firebaseSignedIn = false;
    if (FirebaseState.ready) {
      try { await FirebaseAuth.instance.createUserWithEmailAndPassword(email: email.trim(), password: password); firebaseSignedIn = true; }
      on FirebaseAuthException catch (e) { if (e.code != 'network-request-failed') rethrow; }
    }
    try {if(!firebaseSignedIn){final result=await api.register(name,email,password);token=result['token'] as String?;}}
    on ApiException {rethrow;} on SocketException {} on TimeoutException {} catch (_) {}
    final emailKey=email.trim().toLowerCase();
    final existing=await db.query('users',where:'email=?',whereArgs:[emailKey]);
    final id=existing.isEmpty
      ? await db.insert('users',{'name':name.trim(),'email':emailKey,'password_hash':_hash(password),'created_at':DateTime.now().toIso8601String()})
      : existing.first['id'] as int;
    if(existing.isNotEmpty) await db.update('users',{'name':name.trim(),'password_hash':_hash(password)},where:'id=?',whereArgs:[id]);
    await _storeSession(id,token);
  }
  Future<bool> login(String email,String password) async {
    String? token;
    var firebaseSignedIn = false;
    if (FirebaseState.ready) {
      try { await FirebaseAuth.instance.signInWithEmailAndPassword(email: email.trim(), password: password); firebaseSignedIn = true; }
      on FirebaseAuthException catch (e) { if (e.code != 'network-request-failed' && e.code != 'too-many-requests') rethrow; }
    }
    try {
      if (firebaseSignedIn) {
        final existing = await db.query('users', where:'email=?', whereArgs:[email.trim().toLowerCase()]);
        final id = existing.isEmpty ? await db.insert('users', {'name':email.split('@').first,'email':email.trim().toLowerCase(),'password_hash':_hash(password),'created_at':DateTime.now().toIso8601String()}) : existing.first['id'] as int;
        await _storeSession(id, null); return true;
      }
      final result=await api.login(email,password); token=result['token'] as String?;
      final remoteUser=result['user'] as Map<String,dynamic>;
      final existing=await db.query('users',where:'email=?',whereArgs:[email.trim().toLowerCase()]);
      int id;
      if(existing.isEmpty){id=await db.insert('users',{'name':remoteUser['name'],'email':email.trim().toLowerCase(),'password_hash':_hash(password),'created_at':DateTime.now().toIso8601String()});}
      else {id=existing.first['id'] as int;await db.update('users',{'name':remoteUser['name'],'password_hash':_hash(password)},where:'id=?',whereArgs:[id]);}
      await _storeSession(id,token);return true;
    } on ApiException {rethrow;} on SocketException {} on TimeoutException {} catch (_) {}
    final rows=await db.query('users',where:'email=? AND password_hash=?',whereArgs:[email.trim().toLowerCase(),_hash(password)]);
    if(rows.isEmpty)return false;final id=rows.first['id'] as int;
    final session=await db.query('app_session',where:'id=1');await _storeSession(id,session.isEmpty?null:session.first['api_token'] as String?);return true;
  }
  Future<void> logout() async { if(FirebaseState.ready){try{await FirebaseAuth.instance.signOut();}catch(_){}} api.token=null;await db.update('app_session',{'user_id':null,'api_token':null},where:'id=1');}
  Future<void> updateProfile(int id,{required String name,required String email,required String phone,required String bio}) async {await db.update('users',{'name':name.trim(),'email':email.trim().toLowerCase(),'phone':phone.trim(),'bio':bio.trim()},where:'id=?',whereArgs:[id]);}
  Future<void> deleteAccount(int id) async {await db.delete('trips',where:'user_id=?',whereArgs:[id]);await db.delete('users',where:'id=?',whereArgs:[id]);await logout();}
  Future<List<Trip>> all() async {final uid=await currentUserId;if(uid==null)return [];return (await db.query('trips',where:'user_id=? AND deleted=0',whereArgs:[uid],orderBy:'start_date')).map(Trip.fromMap).toList();}
  Future<void> save(Trip t) async {
    final uid=await currentUserId;
    if(uid==null)throw StateError('Please sign in first');
    final data=t.toMap()..remove('id')..['user_id']=uid..['synced']=0..['deleted']=0;if(t.id==null)
    {
      await db.insert('trips',data)
      ;
    }
    else
    {
      await db.update('trips',data,where:'id=? AND user_id=?',whereArgs:[t.id,uid]);
    }
  }
  Future<void> remove(int id) async {final uid=await currentUserId;if(uid==null)return;final rows=await db.query('trips',where:'id=? AND user_id=?',whereArgs:[id,uid]);if(rows.isEmpty)return;final row=rows.first;if(row['server_id']==null && row['firestore_id']==null){await db.delete('trips',where:'id=?',whereArgs:[id]);}else{await db.update('trips',{'deleted':1,'synced':0},where:'id=?',whereArgs:[id]);}}

  /// Pushes pending local creates/updates/deletes, then downloads server changes.
  /// A failed request leaves local data intact and pending for the next retry.
  Future<int> syncPending() async {
    final uid=await currentUserId; if(uid==null) return 0;
    final cloudService = cloud;
    if (cloudService != null && cloudService.uid != null) {
      final connectivity = await Connectivity().checkConnectivity();
      if (connectivity.contains(ConnectivityResult.none)) return 0;
      int completed = 0;
      final pending = await db.query('trips', where:'user_id=? AND synced=0', whereArgs:[uid], orderBy:'id');
      for (final row in pending) {
        final localId = row['id'] as int;
        final docId = (row['firestore_id'] as String?) ?? 'trip_${DateTime.now().microsecondsSinceEpoch}_$localId';
        if (row['deleted'] == 1) {
          await cloudService.delete(docId).timeout(const Duration(seconds:5));
          await db.delete('trips', where:'id=?', whereArgs:[localId]);
        } else {
          final trip = Trip(id:localId, title:row['title'] as String, destination:row['destination'] as String,
            startDate:row['start_date'] as String, endDate:row['end_date'] as String,
            notes:row['notes'] as String? ?? '');
          await db.update('trips', {'firestore_id':docId}, where:'id=?', whereArgs:[localId]);
          await cloudService.put(docId, trip).timeout(const Duration(seconds:5));
          await db.update('trips', {'firestore_id':docId, 'synced':1}, where:'id=?', whereArgs:[localId]);
        }
        completed++;
      }
      final remote = await cloudService.fetch().timeout(const Duration(seconds:5));
      for (final doc in remote.docs) {
        final data = doc.data();
        final local = await db.query('trips', where:'user_id=? AND firestore_id=?', whereArgs:[uid,doc.id]);
        final values = {'firestore_id':doc.id, 'title':data['title'] ?? '', 'destination':data['destination'] ?? '',
          'start_date':data['startDate'] ?? '', 'end_date':data['endDate'] ?? '', 'notes':data['notes'] ?? '', 'synced':1, 'deleted':0};
        if (local.isEmpty) { await db.insert('trips', {'user_id':uid, ...values}); }
        else if (local.first['synced'] == 1) { await db.update('trips', values, where:'id=?', whereArgs:[local.first['id']]); }
      }
      return completed;
    }
    // Retain the original REST API sync as a fallback when Firebase is not configured.
    final session=await db.query('app_session',where:'id=1');
    final token=session.isEmpty?null:session.first['api_token'] as String?;
    if(token==null||token.isEmpty) return 0;
    api.token=token; int completed=0;
    final pending=await db.query('trips',where:'user_id=? AND synced=0',whereArgs:[uid],orderBy:'id');
    for(final row in pending){
      final localId=row['id'] as int; final serverId=row['server_id'] as int?;
      if(row['deleted']==1){if(serverId!=null)await api.deleteTrip(serverId);await db.delete('trips',where:'id=?',whereArgs:[localId]);completed++;continue;}
      final payload=<String,Object?>{'title':row['title'],'destination':row['destination'],'start_date':row['start_date'],'end_date':row['end_date'],'notes':row['notes']};
      final remote=serverId==null?await api.createTrip(payload):await api.updateTrip(serverId,payload);
      await db.update('trips',{'server_id':remote['id'],'synced':1},where:'id=?',whereArgs:[localId]);completed++;
    }
    final remoteTrips=await api.getTrips();
    for(final remote in remoteTrips){
      final serverId=remote['id'] as int;
      final local=await db.query('trips',where:'user_id=? AND server_id=?',whereArgs:[uid,serverId]);
      final values={'server_id':serverId,'title':remote['title'],'destination':remote['destination'],'start_date':remote['start_date'].toString().substring(0,10),'end_date':remote['end_date'].toString().substring(0,10),'notes':remote['notes']??'','synced':1,'deleted':0};
      if(local.isEmpty){await db.insert('trips',{'user_id':uid,...values});} else if(local.first['synced']==1){await db.update('trips',values,where:'id=?',whereArgs:[local.first['id']]);}
    }
    return completed;
  }

  Stream<QuerySnapshot<Map<String,dynamic>>>? watchCloudTrips() => cloud?.watchTrips();

  Future<void> applyCloudSnapshot(QuerySnapshot<Map<String,dynamic>> snapshot) async {
    final uid = await currentUserId; if (uid == null) return;
    final activeIds = snapshot.docs.map((d) => d.id).toSet();
    final previous = await db.query('trips', where:'user_id=? AND firestore_id IS NOT NULL AND synced=1', whereArgs:[uid]);
    if (!snapshot.metadata.isFromCache) for (final row in previous) {
      final cloudId = row['firestore_id'] as String;
      if (!activeIds.contains(cloudId)) await db.delete('trips', where:'id=?', whereArgs:[row['id']]);
    }
    for (final doc in snapshot.docs) {
      final data = doc.data();
      final local = await db.query('trips', where:'user_id=? AND firestore_id=?', whereArgs:[uid,doc.id]);
      final values = {'firestore_id':doc.id, 'title':data['title'] ?? '', 'destination':data['destination'] ?? '',
        'start_date':data['startDate'] ?? '', 'end_date':data['endDate'] ?? '', 'notes':data['notes'] ?? '', 'synced':1, 'deleted':0};
      if (local.isEmpty) await db.insert('trips', {'user_id':uid, ...values});
      else if (local.first['synced'] == 1) await db.update('trips', values, where:'id=?', whereArgs:[local.first['id']]);
    }
  }
}
