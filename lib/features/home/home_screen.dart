import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../domain/trip.dart';
import '../trips/trip_provider.dart';
import '../../data/trip_repository.dart';

const _navy = Color(0xFF123047);
const _teal = Color(0xFF087E72);
const _coral = Color(0xFFFF765E);
const _cream = Color(0xFFFFF5E8);

class Destination {
  final String name, region, category, description, image;
  final Color tint;
  const Destination(this.name, this.region, this.category, this.description,
      this.image, this.tint);
}



const destinations = <Destination>[
  Destination(
    'Ella', 'Badulla District', 'Mountains',
    'Cloud-kissed hills, tea estates and scenic railway journeys.',
    'assets/ella.webp',
    Color(0xFFDDF1E7),
  ),
  Destination(
    'Galle Fort', 'Southern Province', 'Culture',
    'Walk through historic streets, cafés and ocean-side ramparts.',
    'assets/galle_fort.jpg',
    Color(0xFFFFE6D8),
  ),
  Destination(
    'Sigiriya', 'Central Province', 'Heritage',
    'Discover the iconic rock fortress and its surrounding gardens.',
    'assets/sigiriya.jpeg',
    Color(0xFFFFEFC2),
  ),
  Destination(
    'Mirissa', 'Southern Province', 'Beach',
    'Relax beside turquoise water and a palm-fringed coastline.',
    'assets/mirissa.jpeg',
    Color(0xFFDCEFF7),
  ),
  Destination(
    'Nuwara Eliya', 'Central Province', 'Culture',
    'Explore the lakeside city, gardens and cultural landmarks.',
    'assets/nuwara_eliya.jpg',
    Color(0xFFE8E2F7),
  ),
  Destination(
    'Yala', 'Southern Province', 'Wildlife',
    'Experience dry-zone landscapes and guided wildlife safaris.',
    'assets/yala.jpeg',
    Color(0xFFE5EBCF),
  ),
  Destination(
    'Anuradhapura', 'North Central Province', 'Heritage',
    'Discover an ancient royal capital with sacred stupas, monasteries and archaeological landmarks.',
    'assets/anuradhapura.jpg',
    Color(0xFFFFEFC2),
  ),
  Destination(
    'Polonnaruwa', 'North Central Province', 'Heritage',
    'Explore the medieval capital and its remarkable stone Buddha sculptures at Gal Vihara.',
    'assets/polonnaruwa.jpeg',
    Color(0xFFFFEFC2),
  ),
  Destination(
    'Dambulla Cave Temple', 'Matale District', 'Culture',
    'Visit a historic cave temple known for Buddhist statues and colourful murals.',
    'assets/dabulla.jpeg',
    Color(0xFFFFE6D8),
  ),
  Destination(
    'Nilaveli Beach', 'Trincomalee District', 'Beach',
    'Relax on a white-sand beach beside clear coastal waters near Pigeon Island.',
    'assets/nilaveli.jpg',
    Color(0xFFDCEFF7),
  ),
  Destination(
    'Pasikudah Beach', 'Batticaloa District', 'Beach',
    'Enjoy a broad, reef-sheltered bay known for shallow water and a peaceful coastline.',
    'assets/pasikudah_beach.jpeg',
    Color(0xFFDCEFF7),
  ),
  Destination(
    'Kalpitiya', 'Puttalam District', 'Coastal Adventure',
    'Explore the lagoon, try kite surfing and join responsible marine wildlife excursions.',
    'assets/kalpitiya.jpg',
    Color(0xFFDCEFF7),
  ),
  Destination(
    'Horton Plains', 'Nuwara Eliya District', 'Nature',
    'Walk through highland grasslands and cloud forest to the famous viewpoint at Worlds End.',
    'assets/hortan_plains.jpg',
    Color(0xFFE5EBCF),
  ),
  Destination(
    'Sinharaja Forest Reserve', 'Sabaragamuwa and Southern Provinces', 'Rainforest',
    'Experience a UNESCO-listed tropical rainforest rich in endemic plants, birds and wildlife.',
    'assets/sinharaja.jpg',
    Color(0xFFE5EBCF),
  ),
  Destination(
    'Kitulgala', 'Kegalle District', 'Adventure',
    'Enjoy river scenery, guided white-water rafting and outdoor activities around the Kelani River.',
    'assets/kitulgala.jpg',
    Color(0xFFDDF1E7),
  ),
  Destination(
    'Wilpattu National Park', 'North Western and North Central Provinces', 'Wildlife',
    'Discover natural lakes called villus and explore the park on a guided wildlife safari.',
    'assets/wilpattu.webp',
    Color(0xFFE5EBCF),
  ),
];
class HomeScreen extends StatefulWidget {
  final VoidCallback onLogout;
  const HomeScreen({super.key, required this.onLogout});
  @override State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int tab = 0;
  final Set<String> saved = {};
  void toggleSaved(String name) => setState(() {
    saved.contains(name) ? saved.remove(name) : saved.add(name);
  });

  @override
  Widget build(BuildContext context) {
    final pages = [
      _Dashboard(onExplore: () => setState(() => tab = 1),
          onAdd: () => _openTripForm(context), savedCount: saved.length),
      _ExplorePage(saved: saved, onToggle: toggleSaved),
      _TripsPage(onAdd: () => _openTripForm(context),
          onEdit: (trip) => _openTripForm(context, trip: trip)),
      _SavedPage(saved: saved, onToggle: toggleSaved),
      _ProfilePage(onLogout: widget.onLogout),
    ];
    return Scaffold(
      body: SafeArea(child: IndexedStack(index: tab, children: pages)),
      bottomNavigationBar: NavigationBar(
        height: 72,
        backgroundColor: Colors.white,
        indicatorColor: const Color(0xFFDDF1E7),
        selectedIndex: tab,
        onDestinationSelected: (v) => setState(() => tab = v),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_rounded), label: 'Home'),
          NavigationDestination(icon: Icon(Icons.travel_explore_rounded), label: 'Explore'),
          NavigationDestination(icon: Icon(Icons.luggage_rounded), label: 'My Trips'),
          NavigationDestination(icon: Icon(Icons.bookmark_rounded), label: 'Saved'),
          NavigationDestination(icon: Icon(Icons.person_rounded), label: 'Profile'),
        ],
      ),
    );
  }

  Future<void> _openTripForm(BuildContext context, {Trip? trip}) async {
    await showModalBottomSheet(
      context: context, isScrollControlled: true, backgroundColor: Colors.transparent,
      builder: (_) => _TripForm(trip: trip),
    );
  }
}

class _Dashboard extends StatelessWidget {
  final VoidCallback onExplore, onAdd;
  final int savedCount;
  const _Dashboard({required this.onExplore, required this.onAdd, required this.savedCount});

  @override
  Widget build(BuildContext context) {
    final p = context.watch<TripProvider>();
    final next = [...p.trips]..sort((a,b)=>a.startDate.compareTo(b.startDate));
    return RefreshIndicator(
      onRefresh: p.load,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
        children: [
          Row(children: [
            const CircleAvatar(radius: 22, backgroundColor: Color(0xFFDDF1E7),
              child: Icon(Icons.waving_hand_rounded, color: _teal)),
            const SizedBox(width: 11),
            const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('AYUBOWAN!', style: TextStyle(fontSize: 11, letterSpacing: 2, fontWeight: FontWeight.w800, color: _teal)),
              Text('Ready for an adventure?', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: _navy)),
            ])),
            IconButton(onPressed: () {}, icon: const Icon(Icons.notifications_none_rounded, color: _navy)),
          ]),
          const SizedBox(height: 20),
          _HeroBanner(onExplore: onExplore),
          const SizedBox(height: 22),
          Row(children: [
            Expanded(child: _StatCard(icon: Icons.luggage_rounded, label: 'My trips', value: '${p.trips.length}', color: const Color(0xFFDDF1E7))),
            const SizedBox(width: 12),
            Expanded(child: _StatCard(icon: Icons.bookmark_rounded, label: 'Saved places', value: '$savedCount', color: const Color(0xFFFFE6D8))),
          ]),
          const SizedBox(height: 26),
          _SectionTitle(title: 'Popular destinations', action: 'See all', onTap: onExplore),
          const SizedBox(height: 13),
          SizedBox(height: 194, child: ListView.separated(
            scrollDirection: Axis.horizontal, itemCount: destinations.take(4).length,
            separatorBuilder: (_,__) => const SizedBox(width: 13),
            itemBuilder: (_,i) => _DestinationMiniCard(destination: destinations[i]),
          )),
          const SizedBox(height: 25),
          _SectionTitle(title: 'Your travel plans', action: 'Add trip', onTap: onAdd),
          const SizedBox(height: 12),
          if (p.loading) const Center(child: Padding(padding: EdgeInsets.all(24), child: CircularProgressIndicator()))
          else if (next.isEmpty) _EmptyCard(onTap: onAdd)
          else ...next.take(2).map((t) => _TripTile(trip: t, onTap: onAdd)),
        ],
      ),
    );
  }
}

class _HeroBanner extends StatelessWidget {
  final VoidCallback onExplore;
  const _HeroBanner({required this.onExplore});
  @override
  Widget build(BuildContext context) => Container(
    height: 224, decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(28),
      gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight,
        colors: [Color(0xFF087E72), Color(0xFF164C62), Color(0xFF123047)]),
      boxShadow: [BoxShadow(color: _teal.withOpacity(.2), blurRadius: 20, offset: const Offset(0,10))],
    ),
    child: Stack(children: [
      Positioned(right: -28, top: -25, child: Icon(Icons.wb_sunny_rounded, size: 150, color: Colors.white.withOpacity(.09))),
      Positioned(right: 8, bottom: -10, child: Icon(Icons.landscape_rounded, size: 170, color: Colors.white.withOpacity(.13))),
      Padding(padding: const EdgeInsets.all(22), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
          decoration: BoxDecoration(color: Colors.white.withOpacity(.16), borderRadius: BorderRadius.circular(30)),
          child: const Text('YOUR ISLAND, YOUR STORY', style: TextStyle(color: Colors.white, fontSize: 10, letterSpacing: 1.4, fontWeight: FontWeight.bold))),
        const Spacer(),
        const Text('Discover the\nwonder of Sri Lanka', style: TextStyle(color: Colors.white, fontSize: 27, height: 1.12, fontWeight: FontWeight.w900)),
        const SizedBox(height: 13),
        FilledButton.icon(onPressed: onExplore,
          style: FilledButton.styleFrom(backgroundColor: const Color(0xFFFFC857), foregroundColor: _navy),
          icon: const Icon(Icons.explore_rounded), label: const Text('Explore island')),
      ])),
    ]),
  );
}

class _StatCard extends StatelessWidget {
  final IconData icon; final String label, value; final Color color;
  const _StatCard({required this.icon, required this.label, required this.value, required this.color});
  @override Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(20)),
    child: Row(children: [
      CircleAvatar(backgroundColor: Colors.white.withOpacity(.8), child: Icon(icon, color: _navy, size: 20)),
      const SizedBox(width: 10),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(value, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: _navy)),
        Text(label, style: const TextStyle(fontSize: 11, color: _navy)),
      ])),
    ]),
  );
}

class _SectionTitle extends StatelessWidget {
  final String title, action; final VoidCallback onTap;
  const _SectionTitle({required this.title, required this.action, required this.onTap});
  @override Widget build(BuildContext context) => Row(children: [
    Expanded(child: Text(title, style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w900, color: _navy))),
    TextButton(onPressed: onTap, child: Text(action, style: const TextStyle(color: _teal, fontWeight: FontWeight.bold))),
  ]);
}

class _DestinationMiniCard extends StatelessWidget {
  final Destination destination;
  const _DestinationMiniCard({required this.destination});
  @override Widget build(BuildContext context) => SizedBox(width: 150, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Expanded(child: ClipRRect(borderRadius: BorderRadius.circular(18), child: _Photo(url: destination.image))),
    const SizedBox(height: 8),
    Text(destination.name, style: const TextStyle(fontWeight: FontWeight.w800, color: _navy)),
    Text(destination.region, style: const TextStyle(fontSize: 11, color: Colors.black54)),
  ]));
}

class _ExplorePage extends StatefulWidget {
  final Set<String> saved; final ValueChanged<String> onToggle;
  const _ExplorePage({required this.saved, required this.onToggle});
  @override State<_ExplorePage> createState() => _ExplorePageState();
}
class _ExplorePageState extends State<_ExplorePage> {
  String query = ''; String category = 'All';
  final categories = const ['All','Beach','Mountains','Culture','Heritage','Wildlife'];
  @override Widget build(BuildContext context) {
    final filtered = destinations.where((d) =>
      (category == 'All' || d.category == category) &&
      ('${d.name} ${d.region} ${d.category}'.toLowerCase().contains(query.toLowerCase()))).toList();
    return ListView(padding: const EdgeInsets.fromLTRB(20,18,20,28), children: [
      Row(children:[const Expanded(child:Text('Explore Sri Lanka',style:TextStyle(fontSize:27,fontWeight:FontWeight.w900,color:_navy))),IconButton(tooltip:'Refresh destinations',onPressed:()=>setState(()=>query=''),icon:const Icon(Icons.refresh_rounded))]),
      const SizedBox(height:2),
      const Text('Find a place that feels like your next story.', style: TextStyle(color: Colors.black54)),
      const SizedBox(height: 18),
      TextField(onChanged: (v)=>setState(()=>query=v),
        decoration: const InputDecoration(prefixIcon: Icon(Icons.search), hintText: 'Search destinations')),
      const SizedBox(height: 14),
      SizedBox(height: 38, child: ListView(scrollDirection: Axis.horizontal, children: categories.map((c) =>
        Padding(padding: const EdgeInsets.only(right: 8), child: ChoiceChip(label: Text(c),
          selected: category==c, onSelected: (_)=>setState(()=>category=c),
          selectedColor: const Color(0xFFDDF1E7)))).toList())),
      const SizedBox(height: 18),
      Text('${filtered.length} places to discover', style: const TextStyle(fontWeight: FontWeight.bold, color: _navy)),
      const SizedBox(height: 10),
      if (filtered.isEmpty) const Padding(padding: EdgeInsets.all(30), child: Text('No destinations match your search.')),
      ...filtered.map((d) => _DestinationCard(destination: d, isSaved: widget.saved.contains(d.name),
        onSave: ()=>widget.onToggle(d.name), onTap: ()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>DestinationDetailPage(destination:d))))),
    ]);
  }
}

class _DestinationCard extends StatelessWidget {
  final Destination destination; final bool isSaved; final VoidCallback onSave; final VoidCallback? onTap;
  const _DestinationCard({required this.destination, required this.isSaved, required this.onSave, this.onTap});
  @override Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 15),
    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(22),
      boxShadow: [BoxShadow(color: Colors.black.withOpacity(.04), blurRadius: 14, offset: const Offset(0,5))]),
    child: InkWell(onTap:onTap,borderRadius:BorderRadius.circular(22),child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Stack(children: [
        ClipRRect(borderRadius: const BorderRadius.vertical(top: Radius.circular(22)),
          child: SizedBox(height: 155, width: double.infinity, child: _Photo(url: destination.image))),
        Positioned(top: 12, right: 12, child: CircleAvatar(backgroundColor: Colors.white,
          child: IconButton(onPressed: onSave, icon: Icon(isSaved?Icons.bookmark:Icons.bookmark_border, color: _coral)))),
        Positioned(left: 12, bottom: 12, child: Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(color: Colors.white.withOpacity(.92), borderRadius: BorderRadius.circular(20)),
          child: Text(destination.category, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: _navy)))),
      ]),
      Padding(padding: const EdgeInsets.fromLTRB(15,12,15,16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(destination.name, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: _navy)),
        Text(destination.region, style: const TextStyle(fontSize: 12, color: _teal, fontWeight: FontWeight.w700)),
        const SizedBox(height: 6),
        Text(destination.description, style: const TextStyle(height: 1.35, color: Colors.black54)),
      ])),
    ])),
  );
}

class _TripsPage extends StatelessWidget {
  final VoidCallback onAdd; final ValueChanged<Trip> onEdit;
  const _TripsPage({required this.onAdd, required this.onEdit});
  @override Widget build(BuildContext context) {
    final p = context.watch<TripProvider>();
    return Scaffold(backgroundColor: Colors.transparent,
      appBar: AppBar(title: const Text('My travel plans', style: TextStyle(fontWeight: FontWeight.w900)),
        actions: [IconButton(onPressed: p.load, icon: const Icon(Icons.refresh_rounded))]),
      floatingActionButton: FloatingActionButton.extended(onPressed: onAdd,
        backgroundColor: _teal, foregroundColor: Colors.white,
        icon: const Icon(Icons.add_rounded), label: const Text('New trip')),
      body: p.loading ? const Center(child:CircularProgressIndicator())
        : p.error != null ? Center(child: Text(p.error!))
        : p.trips.isEmpty ? Center(child: _EmptyCard(onTap:onAdd))
        : ListView(padding: const EdgeInsets.fromLTRB(18,8,18,90), children: [
          Text('${p.trips.length} saved journey${p.trips.length==1?'':'s'}', style: const TextStyle(color: Colors.black54)),
          const SizedBox(height: 12),
          ...p.trips.map((t) => _TripTile(trip:t, onTap:()=>onEdit(t), onDelete:()=>_confirmDelete(context,t))),
        ]),
    );
  }
  Future<void> _confirmDelete(BuildContext context, Trip t) async {
    final ok = await showDialog<bool>(context:context,builder:(c)=>AlertDialog(
      title: const Text('Delete this trip?'), content: Text('Remove "${t.title}" from your plans?'),
      actions:[TextButton(onPressed:()=>Navigator.pop(c,false),child:const Text('Cancel')),
        FilledButton(onPressed:()=>Navigator.pop(c,true),child:const Text('Delete'))]));
    if(ok==true && t.id!=null) await context.read<TripProvider>().remove(t.id!);
  }
}


/// Custom coursework widget: communicates whether a trip is locally queued or synced.
class TripSyncStatusChip extends StatelessWidget {
  final bool synced;
  const TripSyncStatusChip({super.key, required this.synced});
  @override Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
    decoration: BoxDecoration(
      color: synced ? const Color(0xFFDDF1E7) : const Color(0xFFFFEFC2),
      borderRadius: BorderRadius.circular(20),
    ),
    child: Row(mainAxisSize: MainAxisSize.min, children: [
      Icon(synced ? Icons.cloud_done_rounded : Icons.cloud_off_rounded, size: 13,
        color: synced ? const Color(0xFF087E72) : const Color(0xFF9A6500)),
      const SizedBox(width: 5),
      Text(synced ? 'Synced' : 'Saved on device', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700)),
    ]),
  );
}

class _TripTile extends StatelessWidget {
  final Trip trip; final VoidCallback onTap; final VoidCallback? onDelete;
  const _TripTile({required this.trip, required this.onTap, this.onDelete});
  @override Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 12),
    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18)),
    child: ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 7),
      leading: Container(width: 48,height: 48, decoration: BoxDecoration(color: const Color(0xFFDDF1E7),borderRadius: BorderRadius.circular(15)),
        child: const Icon(Icons.flight_takeoff_rounded,color:_teal)),
      title: Text(trip.title,style:const TextStyle(fontWeight:FontWeight.w800,color:_navy)),
      subtitle: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('${trip.destination}\n${trip.startDate}  →  ${trip.endDate}',style:const TextStyle(height:1.5)), const SizedBox(height:5), TripSyncStatusChip(synced: trip.synced)]),
      isThreeLine: true, onTap: onTap,
      trailing: onDelete==null ? const Icon(Icons.chevron_right) : PopupMenuButton<String>(
        onSelected:(v){if(v=='edit')onTap();if(v=='delete')onDelete!();},
        itemBuilder:(_)=>const [PopupMenuItem(value:'edit',child:Text('Edit')),PopupMenuItem(value:'delete',child:Text('Delete'))]),
    ),
  );
}

class _SavedPage extends StatelessWidget {
  final Set<String> saved; final ValueChanged<String> onToggle;
  const _SavedPage({required this.saved, required this.onToggle});
  @override Widget build(BuildContext context) {
    final items = destinations.where((d)=>saved.contains(d.name)).toList();
    return ListView(padding: const EdgeInsets.fromLTRB(20,20,20,28), children: [
      const Text('Saved places',style:TextStyle(fontSize:27,fontWeight:FontWeight.w900,color:_navy)),
      const Text('Keep your favourite places close.',style:TextStyle(color:Colors.black54)),
      const SizedBox(height:18),
      if(items.isEmpty) Container(padding:const EdgeInsets.all(24),decoration:BoxDecoration(color:_cream,borderRadius:BorderRadius.circular(22)),
        child:const Column(children:[Icon(Icons.bookmark_add_outlined,size:42,color:_coral),SizedBox(height:10),
          Text('No saved places yet',style:TextStyle(fontWeight:FontWeight.bold,color:_navy)),
          Text('Open Explore and tap the bookmark on a destination.',textAlign:TextAlign.center,style:TextStyle(color:Colors.black54))]))
      else ...items.map((d)=>_DestinationCard(destination:d,isSaved:true,onSave:()=>onToggle(d.name),onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>DestinationDetailPage(destination:d))))),
    ]);
  }
}

class _ProfilePage extends StatelessWidget {
  final VoidCallback onLogout;
  const _ProfilePage({required this.onLogout});
  @override Widget build(BuildContext context) {
    final p=context.watch<TripProvider>();
    final repo=p.repository;
    return FutureBuilder<Map<String,Object?>?>(future:repo.currentUser(),builder:(context,snapshot){
      final user=snapshot.data;
      if(snapshot.connectionState==ConnectionState.waiting)return const Center(child:CircularProgressIndicator());
      if(user==null)return const Center(child:Text('Profile unavailable'));
      final id=user['id'] as int;
      return RefreshIndicator(onRefresh:()=>p.load(),child:ListView(padding:const EdgeInsets.all(20),children:[
        Row(children:[const Expanded(child:Text('Your profile',style:TextStyle(fontSize:27,fontWeight:FontWeight.w900,color:_navy))),IconButton(tooltip:'Refresh profile',onPressed:()=>context.findAncestorStateOfType<_HomeScreenState>()?.setState((){}),icon:const Icon(Icons.refresh_rounded))]),
        const SizedBox(height:18),
        Container(padding:const EdgeInsets.all(22),decoration:BoxDecoration(gradient:const LinearGradient(colors:[_teal,Color(0xFF164C62)]),borderRadius:BorderRadius.circular(24)),child:Column(children:[
          const CircleAvatar(radius:38,backgroundColor:Colors.white,child:Icon(Icons.person_rounded,size:42,color:_teal)),const SizedBox(height:12),
          Text('${user['name']}',style:const TextStyle(color:Colors.white,fontSize:20,fontWeight:FontWeight.w900)),Text('${user['email']}',style:const TextStyle(color:Colors.white70)),
        ])),
        const SizedBox(height:18),
        _SettingRow(icon:Icons.person_outline,title:'Full name',value:'${user['name']}'),
        _SettingRow(icon:Icons.email_outlined,title:'Email address',value:'${user['email']}'),
        _SettingRow(icon:Icons.phone_outlined,title:'Phone number',value:((user['phone'] as String?)?.isEmpty??true)?'Not added':'${user['phone']}'),
        _SettingRow(icon:Icons.info_outline,title:'About me',value:((user['bio'] as String?)?.isEmpty??true)?'Not added':'${user['bio']}'),
        _SettingRow(icon:Icons.luggage_outlined,title:'Saved trip plans',value:'${p.trips.length}'),
        const SizedBox(height:12),
        FilledButton.icon(onPressed:()=>_editProfile(context,repo,id,user),icon:const Icon(Icons.edit_outlined),label:const Text('Update profile')) ,
        const SizedBox(height:8),OutlinedButton.icon(onPressed:()async{await repo.logout();onLogout();},icon:const Icon(Icons.logout),label:const Text('Sign out')),
        const SizedBox(height:8),TextButton.icon(style:TextButton.styleFrom(foregroundColor:Colors.red),onPressed:()=>_deleteAccount(context,repo,id),icon:const Icon(Icons.delete_forever_outlined),label:const Text('Delete account and my trips')),
        const SizedBox(height:10),const Text('Your account and travel plans are stored locally on this device in this coursework version.',style:TextStyle(color:Colors.black54,height:1.5)),
      ]));
    });
  }
  Future<void> _editProfile(BuildContext context,TripRepository repo,int id,Map<String,Object?> user) async {
    final name=TextEditingController(text:'${user['name']}'),email=TextEditingController(text:'${user['email']}'),phone=TextEditingController(text:'${user['phone']??''}'),bio=TextEditingController(text:'${user['bio']??''}');
    final key=GlobalKey<FormState>();
    await showDialog(context:context,builder:(c)=>AlertDialog(title:const Text('Update your profile'),content:SingleChildScrollView(child:Form(key:key,child:Column(mainAxisSize:MainAxisSize.min,children:[TextFormField(controller:name,decoration:const InputDecoration(labelText:'Full name'),validator:(v)=>v==null||v.trim().isEmpty?'Enter your name':null),TextFormField(controller:email,decoration:const InputDecoration(labelText:'Email'),validator:(v)=>v==null||!v.contains('@')?'Enter a valid email':null),TextFormField(controller:phone,decoration:const InputDecoration(labelText:'Phone number')),TextFormField(controller:bio,maxLines:3,decoration:const InputDecoration(labelText:'About me'))]))),actions:[TextButton(onPressed:()=>Navigator.pop(c),child:const Text('Cancel')),FilledButton(onPressed:()async{if(!key.currentState!.validate())return;try{await repo.updateProfile(id,name:name.text,email:email.text,phone:phone.text,bio:bio.text);if(c.mounted)Navigator.pop(c);(context as Element).markNeedsBuild();}catch(e){ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text('Could not update profile: $e')));}},child:const Text('Save changes'))]));
    name.dispose();email.dispose();phone.dispose();bio.dispose();
  }
  Future<void> _deleteAccount(BuildContext context,TripRepository repo,int id) async {
    final ok=await showDialog<bool>(context:context,builder:(c)=>AlertDialog(title:const Text('Delete account?'),content:const Text('This permanently deletes your local profile and all trips saved under it.'),actions:[TextButton(onPressed:()=>Navigator.pop(c,false),child:const Text('Cancel')),FilledButton(style:FilledButton.styleFrom(backgroundColor:Colors.red),onPressed:()=>Navigator.pop(c,true),child:const Text('Delete account'))]));
    if(ok==true){await repo.deleteAccount(id);onLogout();}
  }
}

class _SettingRow extends StatelessWidget {
  final IconData icon; final String title,value;
  const _SettingRow({required this.icon,required this.title,required this.value});
  @override Widget build(BuildContext context)=>Container(
    margin:const EdgeInsets.only(bottom:10),padding:const EdgeInsets.all(15),
    decoration:BoxDecoration(color:Colors.white,borderRadius:BorderRadius.circular(17)),
    child:Row(children:[Icon(icon,color:_teal),const SizedBox(width:12),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      Text(title,style:const TextStyle(fontWeight:FontWeight.bold,color:_navy)),
      Text(value,style:const TextStyle(fontSize:12,color:Colors.black54)),
    ]))]));
}

class _EmptyCard extends StatelessWidget {
  final VoidCallback onTap; const _EmptyCard({required this.onTap});
  @override Widget build(BuildContext context)=>Container(
    padding:const EdgeInsets.all(22),decoration:BoxDecoration(color:const Color(0xFFE8F3EF),borderRadius:BorderRadius.circular(22)),
    child:Column(children:[const Icon(Icons.add_location_alt_rounded,size:40,color:_teal),
      const SizedBox(height:8),const Text('Your next journey starts here',style:TextStyle(fontWeight:FontWeight.w900,color:_navy)),
      const SizedBox(height:5),const Text('Create a trip to keep your travel plans organised.',textAlign:TextAlign.center,style:TextStyle(color:Colors.black54)),
      const SizedBox(height:12),FilledButton(onPressed:onTap,child:const Text('Create your first trip'))]));
}

class _Photo extends StatelessWidget {
  final String url;

  const _Photo({required this.url});
  @override
  Widget build(BuildContext context) {
    return Image.asset(
      url,
      fit: BoxFit.cover,
      width: double.infinity,
      height: double.infinity,
      errorBuilder: (context, error, stackTrace) {
        return Container(
          color: const Color(0xFFDDEAE5),
          alignment: Alignment.center,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.image_not_supported_outlined,
                size: 42,
                color: _teal,
              ),
              const SizedBox(height: 5),
              const Text(
                'Image unavailable',
                style: TextStyle(
                  fontSize: 11,
                  color: _navy,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _TripForm extends StatefulWidget {
  final Trip? trip; const _TripForm({this.trip});
  @override State<_TripForm> createState()=>_TripFormState();
}
class _TripFormState extends State<_TripForm> {
  final formKey=GlobalKey<FormState>();
  late final title=TextEditingController(text:widget.trip?.title??'');
  late final destination=TextEditingController(text:widget.trip?.destination??'');
  late final start=TextEditingController(text:widget.trip?.startDate??'');
  late final end=TextEditingController(text:widget.trip?.endDate??'');
  late final notes=TextEditingController(text:widget.trip?.notes??'');
  @override void dispose(){title.dispose();destination.dispose();start.dispose();end.dispose();notes.dispose();super.dispose();}
  String? requiredField(String? v)=>v==null||v.trim().isEmpty?'Please complete this field':null;
  bool validDate(String v)=>RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(v)&&DateTime.tryParse(v)!=null;
  @override Widget build(BuildContext context)=>Container(
    padding:EdgeInsets.fromLTRB(20,12,20,MediaQuery.of(context).viewInsets.bottom+22),
    decoration:const BoxDecoration(color:Colors.white,borderRadius:BorderRadius.vertical(top:Radius.circular(28))),
    child:SingleChildScrollView(child:Form(key:formKey,child:Column(crossAxisAlignment:CrossAxisAlignment.start,mainAxisSize:MainAxisSize.min,children:[
      Center(child:Container(width:42,height:4,decoration:BoxDecoration(color:Colors.black12,borderRadius:BorderRadius.circular(5)))),
      const SizedBox(height:18),
      Text(widget.trip==null?'Plan a new trip':'Update your trip',style:const TextStyle(fontSize:23,fontWeight:FontWeight.w900,color:_navy)),
      const SizedBox(height:5),const Text('Add the details and keep your journey organised.',style:TextStyle(color:Colors.black54)),
      const SizedBox(height:18),
      _input(title,'Trip title',Icons.edit_rounded),
      const SizedBox(height:11),_input(destination,'Destination',Icons.place_rounded),
      const SizedBox(height:8),
      Wrap(spacing:7, runSpacing:7, children: destinations.map((place) => ActionChip(
        label: Text(place.name, style: const TextStyle(fontSize:11)),
        onPressed: () => setState(() => destination.text = place.name),
        visualDensity: VisualDensity.compact,
        backgroundColor: place.tint,
        side: BorderSide.none,
      )).toList()),
      const SizedBox(height:11),_input(start,'Start date (YYYY-MM-DD)',Icons.calendar_today_rounded),
      const SizedBox(height:11),_input(end,'End date (YYYY-MM-DD)',Icons.event_available_rounded),
      const SizedBox(height:11),TextFormField(controller:notes,maxLines:3,decoration:const InputDecoration(labelText:'Notes (optional)',prefixIcon:Icon(Icons.notes_rounded))),
      const SizedBox(height:20),SizedBox(width:double.infinity,height:52,child:FilledButton.icon(
        onPressed:save,icon:const Icon(Icons.check_rounded),label:Text(widget.trip==null?'Save trip':'Update trip'))),
    ]))),
  );
  Widget _input(TextEditingController c,String label,IconData icon)=>TextFormField(controller:c,validator:requiredField,
    decoration:InputDecoration(labelText:label,prefixIcon:Icon(icon)));
  Future<void> save() async {
    if(!formKey.currentState!.validate())return;
    if(!validDate(start.text.trim())||!validDate(end.text.trim())){
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Enter dates using YYYY-MM-DD.')));return;
    }
    final s=DateTime.parse(start.text.trim()), e=DateTime.parse(end.text.trim());
    if(e.isBefore(s)){ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('End date cannot be before start date.')));return;}
    final trip=Trip(id:widget.trip?.id,title:title.text.trim(),destination:destination.text.trim(),
      startDate:start.text.trim(),endDate:end.text.trim(),notes:notes.text.trim());
    try {
      await context.read<TripProvider>().save(trip);

      if (mounted) {
        Navigator.pop(context);

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Trip saved successfully'),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Could not save trip: $e'),
          ),
        );
      }
    }
  }
}

class DestinationDetailPage extends StatelessWidget {
  final Destination destination;
  const DestinationDetailPage({super.key,required this.destination});
  @override Widget build(BuildContext context){
    final photos=[destination.image];
    final details=<String,String>{
      'Ella':'Visit Nine Arch Bridge, Little Adam’s Peak and nearby tea estates. Enjoy scenic train journeys and cool highland weather.',
      'Galle Fort':'Explore the historic fort walls, lighthouse, colonial streets, museums and independent cafés.',
      'Sigiriya':'Climb the ancient rock fortress, explore water gardens and visit the nearby Dambulla cave temples.',
      'Mirissa':'Enjoy the beach, coastal cafés, surfing and seasonal whale-watching tours with responsible operators.',
      'Kandy':'Discover the Temple of the Tooth, Kandy Lake, botanical gardens and traditional cultural performances.',
      'Yala':'Explore the national park with a licensed guide and follow wildlife-safe viewing practices.',
      'Anuradhapura':'Visit Ruwanwelisaya, Jaya Sri Maha Bodhi, Jetavanaramaya and the ancient monastery complexes.',
      'Polonnaruwa':'Explore the Royal Palace ruins, Quadrangle, Gal Vihara and the vast Parakrama Samudra reservoir.',
      'Dambulla Cave Temple':'See the five cave shrines, historic Buddhist paintings and statues within the cave complex.',
      'Nilaveli Beach':'Relax by the coast or arrange a permitted boat excursion to Pigeon Island Marine National Park.',
      'Pasikudah Beach':'Enjoy the shallow bay, beach walks and water activities when sea conditions are suitable.',
      'Kalpitiya':'Explore Kalpitiya Lagoon, try kite surfing with qualified operators and choose responsible dolphin-watching trips.',
      'Horton Plains':'Follow the marked trail to Worlds End and Baker’s Falls. Start early for the clearest views.',
      'Sinharaja Forest Reserve':'Take a guided rainforest walk to learn about endemic birds, plants and the forest ecosystem.',
      'Kitulgala':'Join a licensed rafting operator for suitable river conditions, or enjoy guided rainforest and nature activities.',
      'Wilpattu National Park':'Take a guided safari to explore the villus and observe wildlife from a safe and respectful distance.',
    };
    final best=<String,String>{
      'Ella':'January–April and July–September','Galle Fort':'December–April','Sigiriya':'January–April and July–September','Mirissa':'November–April','Kandy':'January–April and July–September','Yala':'February–July',
      'Anuradhapura':'May–September is generally drier; check local conditions.','Polonnaruwa':'May–September is generally drier; check local conditions.','Dambulla Cave Temple':'January–April and July–September are generally favourable.','Nilaveli Beach':'April–September is generally favourable.','Pasikudah Beach':'April–September is generally favourable.','Kalpitiya':'May–October for kite-surfing season; check marine conditions.','Horton Plains':'January–March often offers clearer mornings.','Sinharaja Forest Reserve':'January–March is generally drier, but rain is possible year-round.','Kitulgala':'Check river levels and operator safety advice year-round.','Wilpattu National Park':'February–October is generally favourable; check park notices.'};
    return Scaffold(appBar:AppBar(title:Text(destination.name),actions:[IconButton(onPressed:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>DestinationGalleryPage(title:destination.name,photos:photos))),icon:const Icon(Icons.photo_library_outlined),tooltip:'View photos')]),body:ListView(padding:const EdgeInsets.only(bottom:28),children:[
      SizedBox(height:250,child:PageView(children:photos.map((u)=>_Photo(url:u)).toList())),
      Padding(padding:const EdgeInsets.all(20),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
        Container(padding:const EdgeInsets.symmetric(horizontal:12,vertical:6),decoration:BoxDecoration(color:destination.tint,borderRadius:BorderRadius.circular(20)),child:Text(destination.category,style:const TextStyle(fontWeight:FontWeight.bold,color:_navy))),
        const SizedBox(height:12),Text(destination.name,style:const TextStyle(fontSize:28,fontWeight:FontWeight.w900,color:_navy)),Text(destination.region,style:const TextStyle(color:_teal,fontWeight:FontWeight.w700)),const SizedBox(height:12),Text(destination.description,style:const TextStyle(fontSize:16,height:1.5)),
        const SizedBox(height:22),const Text('Things to experience',style:TextStyle(fontSize:19,fontWeight:FontWeight.w900,color:_navy)),const SizedBox(height:8),Text(details[destination.name]??destination.description,style:const TextStyle(height:1.5,color:Colors.black87)),
        const SizedBox(height:20),const Text('Best time to visit',style:TextStyle(fontSize:19,fontWeight:FontWeight.w900,color:_navy)),const SizedBox(height:6),Text(best[destination.name]??'Check local seasonal conditions before travelling.'),
        const SizedBox(height:20),const Text('Travel tips',style:TextStyle(fontSize:19,fontWeight:FontWeight.w900,color:_navy)),const SizedBox(height:6),const Text('Check current opening hours, entry fees and transport options before departure. Respect local customs, protect natural areas and follow official safety advice.',style:TextStyle(height:1.5)),
        const SizedBox(height:18),OutlinedButton.icon(onPressed:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>DestinationGalleryPage(title:destination.name,photos:photos))),icon:const Icon(Icons.collections_outlined),label:const Text('View destination photos')),
      ]))]));
  }
}
class DestinationGalleryPage extends StatelessWidget {final String title;final List<String> photos;const DestinationGalleryPage({super.key,required this.title,required this.photos});
  @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:Text('$title photos')),body:GridView.builder(padding:const EdgeInsets.all(12),gridDelegate:const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount:2,crossAxisSpacing:10,mainAxisSpacing:10),itemCount:photos.length,itemBuilder:(_,i)=>ClipRRect(borderRadius:BorderRadius.circular(16),child:_Photo(url:photos[i]))));}
