import '../core/rule.dart';
import 'color/clr_001_with_opacity.dart';
import 'color/clr_003_rgb_accessors.dart';
import 'color/clr_004_value.dart';
import 'theme/thm_rules.dart';
import 'text_theme/txt_001_to_007.dart';
import 'widgets/wgt_rules.dart';

export 'color/clr_001_with_opacity.dart';
export 'color/clr_003_rgb_accessors.dart';
export 'color/clr_004_value.dart';
export 'theme/thm_rules.dart';
export 'text_theme/txt_001_to_007.dart';
export 'widgets/wgt_rules.dart';

class DefaultRules {
  static List<MigrationRule> all() => [
    Clr001WithOpacity(),
    Clr003RgbAccessors(),
    Clr004Value(),
    Thm001AccentColor(),
    Thm002Background(),
    Thm003OnBackground(),
    Thm004BackgroundColor(),
    ...getTextThemeRules(),
    Wgt001RaisedButton(),
    Wgt002FlatButton(),
    Wgt003OutlineButton(),
    Wgt005WillPopScope(),
  ];
}
