import 'package:flutter/foundation.dart';
import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../data/trip_repository.dart';
import '../../domain/trip.dart';

class TripProvider extends ChangeNotifier {
  final TripRepository repository;
  StreamSubscription<QuerySnapshot<Map<String,dynamic>>>? _cloudSubscription;
  TripProvider(this.repository);
  void startCloudListener() {
    _cloudSubscription?.cancel();
    _listenForCloudChanges();
  }
  void _listenForCloudChanges() {
    try {
      _cloudSubscription = repository.watchCloudTrips()?.listen((snapshot) async {
        await repository.applyCloudSnapshot(snapshot);
        trips = await repository.all();
        syncMessage = 'Live updates received from Cloud Firestore';
        notifyListeners();
      }, onError: (_) { syncMessage = 'Live sync unavailable; local trips remain available'; notifyListeners(); });
    } catch (_) { /* Firebase setup is optional until project configuration is supplied. */ }
  }
  @override void dispose() { _cloudSubscription?.cancel(); super.dispose(); }
  List<Trip> trips=[];
  bool loading=false;
  bool syncing=false;
  String? error;
  String syncMessage='Offline changes are saved on this device';
  Future<void> load() async {
    loading=true; error=null; notifyListeners();
    try {
      syncing=true; notifyListeners();
      final count=await repository.syncPending();
      syncMessage=count>0?'Synced $count change(s) with the cloud':'Your trips are up to date';
    } catch(e) { syncMessage='Offline mode: changes will sync when the server is reachable'; }
    try { trips=await repository.all(); } catch(e) { error=e.toString(); }
    syncing=false; loading=false; notifyListeners();
  }
  Future<void> save(Trip trip) async {
    try {
      error = null;

      // Save the trip locally in SQLite first.
      await repository.save(trip);

      // Immediately refresh the locally stored trips.
      trips = await repository.all();

      syncMessage = 'Trip saved on this device';

      notifyListeners();

      // Synchronisation is attempted separately.
      try {
        final count = await repository.syncPending();

        syncMessage = count > 0
            ? 'Trip saved and synchronised with the cloud'
            : 'Trip saved on this device. Waiting for cloud synchronisation';
      } catch (_) {
        syncMessage = 'Trip saved locally. Cloud synchronisation is pending';
      }

      // Refresh the local records again.
      trips = await repository.all();
      notifyListeners();

    } catch (e) {
      error = 'Unable to save trip: $e';
      notifyListeners();
      rethrow;
    }
  }
  Future<void> remove(int id) async { await repository.remove(id); await load(); }
}
