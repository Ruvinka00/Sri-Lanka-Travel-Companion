class Trip {
  final int? id;
  final String title, destination, startDate, endDate, notes;
  final bool synced;
  const Trip({this.id, required this.title, required this.destination,
    required this.startDate, required this.endDate, this.notes = '', this.synced = false});
  Map<String,Object?> toMap() => {'id':id,'title':title,'destination':destination,
    'start_date':startDate,'end_date':endDate,'notes':notes,'synced':synced ? 1 : 0};
  factory Trip.fromMap(Map<String,Object?> m) => Trip(
    id:m['id'] as int?, title:m['title'] as String, destination:m['destination'] as String,
    startDate:m['start_date'] as String, endDate:m['end_date'] as String,
    notes:(m['notes'] as String?) ?? '', synced:(m['synced'] as int? ?? 0)==1);
}
