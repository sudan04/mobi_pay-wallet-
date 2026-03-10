import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class BlocBuilder2<
  A extends StateStreamable<S>,
  S,
  B extends StateStreamable<T>,
  T
>
    extends StatelessWidget {
  final Widget Function(BuildContext, S, T) builder;

  const BlocBuilder2({super.key, required this.builder});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<A, S>(
      builder: (context, aState) {
        return BlocBuilder<B, T>(
          builder: (context, bState) {
            return builder(context, aState, bState);
          },
        );
      },
    );
  }
}
