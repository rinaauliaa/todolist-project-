import 'package:material_ui/material_ui.dart';

import 'package:todolist_flutter/config/app_colors.dart';

class LoadingWidget extends StatelessWidget {
  const LoadingWidget({super.key});
  @override
  Widget build(BuildContext context) =>
      const Center(child: CircularProgressIndicator(color: AppColors.primary));
}
