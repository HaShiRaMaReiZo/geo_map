import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/map_bloc.dart';
import '../bloc/map_event.dart';
import '../widgets/yangon_map_widget.dart';

/// Main screen that hosts the Yangon map widget
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BlocProvider(
        create: (context) => MapBloc()..add(const LoadYangonBoundary()),
        child: const YangonMapWidget(),
      ),
    );
  }
}
