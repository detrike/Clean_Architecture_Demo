import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'features/posts/presentation/pages/posts_page.dart';
import 'features/home/presentation/pages/dashboard_page.dart';
import 'features/posts/presentation/providers/posts_provider.dart';
import 'injection_container.dart' as di;

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await di.init();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => di.sl<PostsProvider>()),
      ],
      child: MaterialApp(
        title: 'Clean Architecture Demo',
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
          useMaterial3: true,
        ),
        home: const DashboardPage(),
      ),
    );
  }
}
