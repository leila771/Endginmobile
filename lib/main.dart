import 'package:endgin/features/translation/data/repositories/local/remote/translation_api_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'core/theme/app_theme.dart';
import 'features/translation/data/repositories/local/local_database_repository.dart';
import 'features/translation/business_logic/cubit/translation_cubit.dart';
import 'features/translation/presentation/pages/chat_screen.dart';

void main() async {
  // Ensure Flutter binding is initialized
  WidgetsFlutterBinding.ensureInitialized();

  // Set preferred orientations (portrait only)
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Set system UI overlay style
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      systemNavigationBarColor: Colors.white,
      systemNavigationBarIconBrightness: Brightness.dark,
    ),
  );

  runApp(const PidginTranslatorApp());
}

class PidginTranslatorApp extends StatelessWidget {
  const PidginTranslatorApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        // Local Database Repository
        RepositoryProvider<LocalDatabaseRepository>(
          create: (context) => LocalDatabaseRepository(),
        ),

        // Translation API Repository
        RepositoryProvider<TranslationApiRepository>(
          create: (context) => TranslationApiRepository(),
        ),
      ],
      child: BlocProvider(
        create: (context) => TranslationCubit(
          localRepository: context.read<LocalDatabaseRepository>(),
          apiRepository: context.read<TranslationApiRepository>(),
        ),
        child: MaterialApp(
          title: 'Pidgin Translator',
          debugShowCheckedModeBanner: false,

          // Theme configuration
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: ThemeMode.system,

          // Home screen
          home: const ChatScreen(),

          // Builder for handling system UI changes
          builder: (context, child) {
            return AnnotatedRegion<SystemUiOverlayStyle>(
              value: SystemUiOverlayStyle(
                statusBarColor: Colors.transparent,
                statusBarIconBrightness:
                    Theme.of(context).brightness == Brightness.dark
                    ? Brightness.light
                    : Brightness.dark,
                systemNavigationBarColor: Theme.of(
                  context,
                ).scaffoldBackgroundColor,
                systemNavigationBarIconBrightness:
                    Theme.of(context).brightness == Brightness.dark
                    ? Brightness.light
                    : Brightness.dark,
              ),
              child: child!,
            );
          },
        ),
      ),
    );
  }
}
