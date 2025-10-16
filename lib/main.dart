import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'core/network/network_bloc/network_bloc.dart';
import 'core/network/network_bloc/network_event.dart';
import 'core/theme/app_theme.dart';
import 'features/authentication/presentation/bloc/auth_bloc.dart';
import 'features/authentication/presentation/bloc/auth_event.dart';
import 'features/authentication/presentation/pages/splash_screen.dart';
import 'features/authentication/presentation/widgets/no_internet_wrapper.dart';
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
    return ScreenUtilInit(
      designSize: const Size(360, 690),
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (_, child) {
        return MultiBlocProvider(
          providers: [
            BlocProvider(
              create: (_) => di.sl<NetworkBloc>()..add(NetworkObserve()),
            ),
            BlocProvider(
              create: (_) => di.sl<AuthBloc>(),
            ),
          ],
          child: MaterialApp(
            title: 'Clip Cuts',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.lightTheme,
            home: const NoInternetWrapper(child: SplashScreen()),
          ),
        );
      },
    );
  }
}
