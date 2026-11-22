class AppAssets {
  AppAssets._();
  static AppImages get img => const AppImages();
  static AppIcons get icons => const AppIcons();
}

class AppImages {
  const AppImages();

  // static const String _base = 'assets/images/';
}

class AppIcons {
  const AppIcons();

  static const String _base = 'assets/icons/';

  /// [Navigation]
  ///
  final String back = '${_base}back.svg';
  final String chevronDown = '${_base}chevronDown.svg';
  final String chevronLeft = '${_base}chevronLeft.svg';
  final String chevronRight = '${_base}chevronRight.svg';
  final String home = '${_base}home.svg';
  final String more = '${_base}more.svg';
  final String x = '${_base}x.svg';

  /// [Actions]
  ///
  final String check = '${_base}check.svg';
  final String download = '${_base}download.svg';
  final String edit = '${_base}edit.svg';
  final String filter = '${_base}filter.svg';
  final String minus = '${_base}minus.svg';
  final String plus = '${_base}plus.svg';
  final String refresh = '${_base}refresh.svg';
  final String scan = '${_base}scan.svg';
  final String search = '${_base}search.svg';
  final String share = '${_base}share.svg';
  final String trash = '${_base}trash.svg';

  /// [User & Account]
  ///
  final String user = '${_base}user.svg';
  final String userPlus = '${_base}userPlus.svg';
  final String users = '${_base}users.svg';
  final String lock = '${_base}lock.svg';
  final String logout = '${_base}logout.svg';
  final String shield = '${_base}shield.svg';
  final String settings = '${_base}settings.svg';

  /// [Communication]
  ///
  final String bell = '${_base}bell.svg';
  final String mail = '${_base}mail.svg';
  final String mic = '${_base}mic.svg';
  final String phone = '${_base}phone.svg';
  final String volume = '${_base}volume.svg';

  /// [Health]
  ///
  final String activity = '${_base}activity.svg';
  final String droplet = '${_base}droplet.svg';
  final String heart = '${_base}heart.svg';
  final String pill = '${_base}pill.svg';

  /// [Shop & Order]
  ///
  final String cart = '${_base}cart.svg';
  final String creditCard = '${_base}creditcard.svg';
  final String package = '${_base}package.svg';
  final String store = '${_base}store.svg';
  final String tag = '${_base}tag.svg';
  final String truck = '${_base}truck.svg';

  /// [Location]
  ///
  final String globe = '${_base}globe.svg';
  final String map = '${_base}map.svg';
  final String pin = '${_base}pin.svg';

  /// [Info & Status]
  ///
  final String alert = '${_base}alert.svg';
  final String help = '${_base}help.svg';
  final String info = '${_base}info.svg';
  final String star = '${_base}star.svg';
  final String wifiOff = '${_base}wifiOff.svg';

  /// [Misc]
  ///
  final String calendar = '${_base}calendar.svg';
  final String camera = '${_base}camera.svg';
  final String chart = '${_base}chart.svg';
  final String clock = '${_base}clock.svg';
  final String eye = '${_base}eye.svg';
  final String file = '${_base}file.svg';
  final String moon = '${_base}moon.svg';
  final String sun = '${_base}sun.svg';
}
