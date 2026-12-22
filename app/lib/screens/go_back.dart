import 'package:flutter/widgets.dart';
import 'package:foreman_app/screens/paths.dart';
import 'package:go_router/go_router.dart';

/// Goes back to where Didi came from, or to [otherwise] when the app was opened here.
void goBack(BuildContext context, {String otherwise = Paths.chat}) =>
    context.canPop() ? context.pop() : context.go(otherwise);
