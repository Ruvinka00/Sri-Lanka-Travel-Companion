import 'firebase_options.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_core/firebase_core.dart';
import 'data/trip_repository.dart';
import 'data/firebase_state.dart';
import 'features/trips/trip_provider.dart';
import 'features/home/home_screen.dart';
import 'features/auth/auth_screen.dart';

const Color brandTeal = Color(0xFF087E72);
const Color deepNavy = Color(0xFF123047);
const Color coral = Color(0xFFFF765E);
const Color sunshine = Color(0xFFFFC857);

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    FirebaseState.ready = true;
  } catch (e) {
    // The app remains usable locally until the developer adds Firebase Android configuration.
    debugPrint("Firebase is not configured yet: $e");
  }
  final repository = TripRepository();
  await repository.initialise();
  runApp(ChangeNotifierProvider(
    create: (_) => TripProvider(repository)..load(),
    child: TravelApp(repository: repository),
  ));
}

class TravelApp extends StatelessWidget {
  final TripRepository repository;
  const TravelApp({super.key, required this.repository});

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Sri Lanka Travel Companion',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: const Color(0xFFF5F8F7),
      colorScheme: ColorScheme.fromSeed(
        seedColor: brandTeal,
        primary: brandTeal,
        secondary: coral,
        surface: Colors.white,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Color(0xFFF5F8F7),
        foregroundColor: deepNavy,
        elevation: 0,
        centerTitle: false,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: const Color(0xFFF1F5F4),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
      ),
    ),
    home: _AuthGate(repository: repository),
  );
}

class _AuthGate extends StatefulWidget {
  final TripRepository repository;
  const _AuthGate({required this.repository});
  @override State<_AuthGate> createState()=>_AuthGateState();
}
class _AuthGateState extends State<_AuthGate> {
  bool? signedIn;
  @override void initState(){super.initState();_check();}
  Future<void> _check() async {final u=await widget.repository.currentUser();if(mounted){setState(()=>signedIn=u!=null);if(u!=null){context.read<TripProvider>().startCloudListener();context.read<TripProvider>().load();}}}
  void _authenticated(){context.read<TripProvider>().startCloudListener();context.read<TripProvider>().load();setState(()=>signedIn=true);}
  void _loggedOut(){context.read<TripProvider>().load();setState(()=>signedIn=false);}
  @override Widget build(BuildContext context){
    if(signedIn==null)return const Scaffold(body:Center(child:CircularProgressIndicator()));
    if(!signedIn!)return AuthScreen(repository:widget.repository,onAuthenticated:_authenticated);
    return HomeScreen(onLogout:_loggedOut);
  }
}
