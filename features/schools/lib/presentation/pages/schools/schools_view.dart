import 'package:app_core/core/utils/enums_type_def.dart';
import 'package:feature_discovery_module/school_feature_discovery.dart';
import 'package:flutter/material.dart';
import 'package:schools/core/theme/schools_theme_extension.dart';
import 'package:schools/presentation/pages/schools/widgets/schools_offline_actions.dart';
import 'package:schools/presentation/ui_models/schools_ui_model.dart';
import 'package:schools/shared/models/school_view_model.dart';
import 'package:ui_kit/extensions/extensions.dart';
import 'package:ui_kit/mixins/helper_widgets_mixin.dart';
import 'package:ui_kit/widgets/responsive_widgets/widgets.dart';

class SchoolsView extends StatelessWidget with HelperWidget {
  const SchoolsView({required this.schools, required this.onTap, super.key});

  final List<SchoolViewModel> schools;
  final Function(SchoolViewModel school, SchoolActionType type) onTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SchoolsOfflineActions(),
        Expanded(child: _buildRegisteredSchools(schools)),
      ],
    ).screenPadding();
  }

  Widget _buildRegisteredSchools(List<SchoolViewModel> schools) {
    if (schools.isEmpty) {
      return emptyMessage('No Schools Found, Create a new School');
    }

    return AdaptiveContainer(
      child: _buildSchoolListView(schools),
    );
  }

  Widget _buildSchoolListView(List<SchoolViewModel> schools) {
    return ListView.separated(
        itemCount: schools.length,
        itemBuilder: (context, index) {
          var school = schools.elementAt(index);
          final schoolsTheme = SchoolsThemeExtension.of(context);
          return ListTile(
            leading: const Icon(Icons.school),
            title: Text(school.schoolName),
            subtitle: RichText(
                text: TextSpan(
                    style: TextStyle(
                        color: Theme.of(context).colorScheme.onSurface),
                    children: [
                  TextSpan(
                      text: 'Country :',
                      style: Theme.of(context)
                          .textTheme
                          .bodyMedium
                          ?.apply(color: schoolsTheme.editAction)),
                  TextSpan(text: school.country),
                ])),
            trailing: Wrap(
              children: [
                SchoolScreenFeatureDiscovery().aboutSchoolDiscovery(
                    type: SchoolDiscoverFeatureType.edit,
                    child: IconButton(
                        icon: Icon(Icons.edit, color: schoolsTheme.editAction),
                        onPressed: () => onTap(school, SchoolActionType.edit))),
                SchoolScreenFeatureDiscovery().aboutSchoolDiscovery(
                    type: SchoolDiscoverFeatureType.delete,
                    child: IconButton(
                        icon: Icon(Icons.delete,
                            color: schoolsTheme.destructiveAction),
                        onPressed: () =>
                            onTap(school, SchoolActionType.delete)))
              ],
            ),
            onTap: () => onTap(school, SchoolActionType.select),
          );
        },
        separatorBuilder: (BuildContext context, int index) => const Divider());
  }
}
