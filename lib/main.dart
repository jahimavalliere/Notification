import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz;

const Color kVert      = Color(0xFF4CAF50);
const Color kVertKle   = Color(0xFFA5D6A7);
const Color kVertFon   = Color(0xFF388E3C);
const Color kFond      = Color(0xFFE8F5E9);

final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
    FlutterLocalNotificationsPlugin();

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  tz.initializeTimeZones();

  const AndroidInitializationSettings androidInit =
      AndroidInitializationSettings('@mipmap/ic_launcher');

  const DarwinInitializationSettings iosInit = DarwinInitializationSettings(
    requestAlertPermission: true,
    requestBadgePermission: true,
    requestSoundPermission: true,
  );

  await flutterLocalNotificationsPlugin.initialize(
    const InitializationSettings(android: androidInit, iOS: iosInit),
    onDidReceiveNotificationResponse: (NotificationResponse r) {
      debugPrint('Klike: ${r.payload} | Aksyon: ${r.actionId}');
    },
  );

  await flutterLocalNotificationsPlugin
      .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>()
      ?.requestNotificationsPermission();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Sonje Sante Ou',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: kVert, primary: kVert),
        useMaterial3: true,
        scaffoldBackgroundColor: kFond,
      ),
      home: const SplashScreen(),
    );
  }
}


class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnim;
  late Animation<double> _scaleAnim;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 1200));
    _fadeAnim  = Tween<double>(begin: 0, end: 1)
        .animate(CurvedAnimation(parent: _controller, curve: Curves.easeIn));
    _scaleAnim = Tween<double>(begin: 0.6, end: 1)
        .animate(CurvedAnimation(parent: _controller, curve: Curves.elasticOut));
    _controller.forward();

    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) {
        Navigator.of(context).pushReplacement(PageRouteBuilder(
          pageBuilder: (_, __, ___) => const SanteHomePage(),
          transitionsBuilder: (_, anim, __, child) =>
              FadeTransition(opacity: anim, child: child),
          transitionDuration: const Duration(milliseconds: 600),
        ));
      }
    });
  }

  @override
  void dispose() { _controller.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kVert,
      body: Center(
        child: FadeTransition(
          opacity: _fadeAnim,
          child: ScaleTransition(
            scale: _scaleAnim,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 120, height: 120,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    boxShadow: [BoxShadow(
                      color: Colors.black.withOpacity(0.2),
                      blurRadius: 20, offset: const Offset(0, 8),
                    )],
                  ),
                  child: const Icon(Icons.favorite, size: 65, color: kVert),
                ),
                const SizedBox(height: 30),
                const Text('Sonje Sante Ou',
                    style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold,
                        color: Colors.white, letterSpacing: 1.2)),
                const SizedBox(height: 10),
                const Text('Rappèl sante chak jou 🌿',
                    style: TextStyle(fontSize: 16, color: Colors.white70,
                        fontStyle: FontStyle.italic)),
                const SizedBox(height: 60),
                const SizedBox(
                  width: 36, height: 36,
                  child: CircularProgressIndicator(
                      color: Colors.white, strokeWidth: 3),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}


class SanteHomePage extends StatefulWidget {
  const SanteHomePage({super.key});
  @override
  State<SanteHomePage> createState() => _SanteHomePageState();
}

class _SanteHomePageState extends State<SanteHomePage> {

  Future<void> notifBweDlo() async {
    const AndroidNotificationDetails android = AndroidNotificationDetails(
      'bwe_dlo_channel', 'Rappèl Bwe Dlo',
      channelDescription: 'Notifikasyon imedya pou raple ou bwe dlo',
      importance: Importance.max,
      priority: Priority.high,
    );
    await flutterLocalNotificationsPlugin.show(
      1,
      '💧 Sonje Bwe Dlo!',
      'Ou pa bwe dlo depi lontan. Leve pran yon vè dlo kounye a — kò ou bezwen l!',
      const NotificationDetails(android: android),
      payload: 'bwe_dlo',
    );
    _snack('✅ Notifikasyon imedya voye!');
  }

  Future<void> notifFeSpo() async {
    const AndroidNotificationDetails android = AndroidNotificationDetails(
      'fe_spo_channel', 'Rappèl Fè Spò',
      channelDescription: 'Notifikasyon pwograme pou spò',
      importance: Importance.high,
      priority: Priority.high,
    );
    await flutterLocalNotificationsPlugin.zonedSchedule(
      2,
      '🏃 Lè Fè Spò a Rive!',
      'Sesyon egzèsis ou pwograme a kòmanse. Ale mete rad spò ou kounye a!',
      tz.TZDateTime.now(tz.local).add(const Duration(seconds: 10)),
      const NotificationDetails(android: android),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      payload: 'fe_spo',
    );
    _snack('⏰ Notifikasyon ap parèt nan 10 segonn!');
  }

  Future<void> notifManjeSen() async {
    final BigTextStyleInformation bigText = BigTextStyleInformation(
      '🥗 Benefis manje sèn chak jou:\n\n'
      '✅ Redui risk maladi kè ak tansyon.\n'
      '✅ Bay kò a vitamin, minèral ak fibè li bezwen.\n'
      '✅ Ede kò a goumen kont enfeksyon ak maladi.\n'
      '✅ Amelyore dijesyon ou epi redui konstipasyon.\n'
      '✅ Kenbe pwa ou estab san ou pa gen grangou.\n'
      '✅ Bay ou plis enèji pandan tout jounen an.\n\n'
      '🍎 Bon egzanp: bannann, zaboka, bwokoli,\n'
      'pwa, pwason, legim vèt, ak diri konplè.',
      htmlFormatBigText: false,
      contentTitle: '🥗 Benefis Manje Sèn',
      summaryText: 'Louvri pou wè plis benefis...',
    );

    final AndroidNotificationDetails android = AndroidNotificationDetails(
      'manje_sen_channel', 'Rappèl Manje Sèn',
      channelDescription: 'Notifikasyon tèks long pou manje sèn',
      importance: Importance.high,
      priority: Priority.high,
      styleInformation: bigText,
    );
    await flutterLocalNotificationsPlugin.show(
      3,
      '🥗 Sonje Manje Sèn!',
      'Louvri pou wè tout benefis manje sèn chak jou...',
      NotificationDetails(android: android),
      payload: 'manje_sen',
    );
    _snack('📄 Notifikasyon tèks long voye!');
  }

  Future<void> notifEgzesis() async {
    const AndroidNotificationDetails android = AndroidNotificationDetails(
      'egzesis_channel', 'Rappèl Egzèsis',
      channelDescription: 'Notifikasyon ak bouton aksyon pou egzèsis',
      importance: Importance.max,
      priority: Priority.high,
      actions: <AndroidNotificationAction>[
        AndroidNotificationAction(
          'action_komanse', '💪 Kòmanse Kounye a',
          showsUserInterface: true,
        ),
        AndroidNotificationAction(
          'action_pita', '⏱️ Raple Mwen Pita',
          cancelNotification: false,
        ),
      ],
    );
    await flutterLocalNotificationsPlugin.show(
      4,
      '💪 Lè pou Fè Egzèsis!',
      '30 minit egzèsis pa jou ka chanje lavi ou. Ou prè pou kòmanse?',
      const NotificationDetails(android: android),
      payload: 'egzesis',
    );
    _snack('💪 Notifikasyon ak bouton aksyon voye!');
  }

  Future<void> kanpeTout() async {
    await flutterLocalNotificationsPlugin.cancelAll();
    _snack('🛑 Tout notifikasyon kanpe!');
  }

  void _snack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg),
      duration: const Duration(seconds: 2),
      behavior: SnackBarBehavior.floating,
      backgroundColor: kVertFon,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kFond,
      appBar: AppBar(
        backgroundColor: kVertFon,
        foregroundColor: Colors.white,
        title: const Text('🌿 Sonje Sante Ou',
            style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
        elevation: 2,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 8),

           
            Container(
              padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                    colors: [kVert, kVertFon],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight),
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Row(children: [
                Icon(Icons.health_and_safety, color: Colors.white, size: 32),
                SizedBox(width: 12),
                Expanded(child: Text(
                  'Klike yon bouton pou resevwa yon rappèl sante!',
                  style: TextStyle(color: Colors.white, fontSize: 14,
                      fontWeight: FontWeight.w600),
                )),
              ]),
            ),

            const SizedBox(height: 20),

            _Kat(
              icon: Icons.water_drop,
              color: const Color(0xFF29B6F6),
              title: '💧 Sonje Bwe Dlo',
              tip: 'Tip: Notifikasyon Imedya',
              description:
                  'Parèt tousuit ou klike bouton an. Raple ou bwe '
                  'dlo kounye a paske kò ou bezwen l chak lè.',
              label: 'Voye Imedyatman',
              onPressed: notifBweDlo,
            ),

            const SizedBox(height: 14),

            _Kat(
              icon: Icons.directions_run,
              color: const Color(0xFFFF9800),
              title: '🏃 Sonje Fè Spò',
              tip: 'Tip: Notifikasyon Pwograme',
              description:
                  'Pwograme yon notifikasyon ki ap parèt nan 10 segonn '
                  'apre ou klike. Parfè pou planifye sesyon spò ou.',
              label: 'Pwograme (10 sèk)',
              onPressed: notifFeSpo,
            ),

            const SizedBox(height: 14),

           
            _Kat(
              icon: Icons.restaurant,
              color: kVert,
              title: '🥗 Sonje Manje Sèn',
              tip: 'Tip: Notifikasyon Tèks Long',
              description:
                  'Montre yon long mesaj ak benefis manje sèn lè ou '
                  'swipe desann sou notifikasyon an.',
              label: 'Wè Benefis Manje Sèn',
              onPressed: notifManjeSen,
            ),

            const SizedBox(height: 14),

        
            _Kat(
              icon: Icons.fitness_center,
              color: const Color(0xFF7E57C2),
              title: '💪 Rappèl Egzèsis',
              tip: 'Tip: Notifikasyon ak Bouton Aksyon',
              description:
                  'Notifikasyon ak 2 bouton: "Kòmanse Kounye a" ak '
                  '"Raple Mwen Pita". Ou ka reponn san ouvri aplikasyon an.',
              label: 'Voye ak Aksyon',
              onPressed: notifEgzesis,
            ),

            const SizedBox(height: 28),

            OutlinedButton.icon(
              onPressed: kanpeTout,
              icon: const Icon(Icons.cancel_outlined, color: Colors.red),
              label: const Text('Kanpe Tout Notifikasyon',
                  style: TextStyle(color: Colors.red,
                      fontWeight: FontWeight.w600)),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14),
                side: const BorderSide(color: Colors.red),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10)),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}

class _Kat extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title;
  final String tip;
  final String description;
  final String label;
  final VoidCallback onPressed;

  const _Kat({
    required this.icon, required this.color, required this.title,
    required this.tip,  required this.description, required this.label,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 3,
      color: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color.withOpacity(0.15),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: color, size: 26),
            ),
            const SizedBox(width: 12),
            Expanded(child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: TextStyle(fontSize: 16,
                    fontWeight: FontWeight.bold, color: color)),
                const SizedBox(height: 2),
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(tip, style: TextStyle(
                      fontSize: 11, color: color,
                      fontWeight: FontWeight.w500)),
                ),
              ],
            )),
          ]),
          const SizedBox(height: 10),
          Text(description, style: const TextStyle(
              fontSize: 13, color: Colors.black54, height: 1.4)),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: onPressed,
              style: ElevatedButton.styleFrom(
                backgroundColor: color,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 13),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10)),
                elevation: 2,
              ),
              child: Text(label, style: const TextStyle(
                  fontWeight: FontWeight.w700, fontSize: 14)),
            ),
          ),
        ]),
      ),
    );
  }
}