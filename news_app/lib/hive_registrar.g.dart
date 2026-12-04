

import 'package:hive_ce/hive_ce.dart';
import 'package:news_app/models/post.dart';

extension HiveRegistrar on HiveInterface {
  void registerAdapters() {
    registerAdapter(PostAdapter());
  }
}

extension IsolatedHiveRegistrar on IsolatedHiveInterface {
  void registerAdapters() {
    registerAdapter(PostAdapter());
  }
}
