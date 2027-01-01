// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Hindi (`hi`).
class AppLocalizationsHi extends AppLocalizations {
  AppLocalizationsHi([String locale = 'hi']) : super(locale);

  @override
  String get localization => 'स्थानीयकरण';

  @override
  String get lightTheme => 'Light Theme';

  @override
  String get darkTheme => 'Dark Theme';

  @override
  String get selectLanguage => 'Select Language : ';

  @override
  String get overridingTheLanguage =>
      'Overriding the Language in a specific place/widget';

  @override
  String get selectOverrideLanguage => 'Select Override Language';

  @override
  String get simplifiedStrings =>
      'Simplified the below strings using Intl package : ';

  @override
  String get passingDynamicValue => 'Passing dynamic value to a String';

  @override
  String get pluralOrSingular =>
      'Showing the plural or singular based on the count';

  @override
  String get selectMessageBasedOnString =>
      'Show the message based on the passed string using select';

  @override
  String get typeBasedOnCount => 'Showing the type based on the count';

  @override
  String get escapeInterpolation => 'Escaping the Interpolation in a string';

  @override
  String get passingDynamicValueDes =>
      'Passing Hello and Brother as dynamic value to localized string, below was the output';

  @override
  String get pluralOrSingularDes =>
      'Showing the pluralizing the word, here based on the count pluralize will be displayed people/peoples.. ';

  @override
  String get selectMessageBasedOnStringDes =>
      'Similar to Plural we can shown the message based on the passed value, below based on the noun gender will be shown';

  @override
  String get escapeInterpolationDes =>
      'By default dart consider interpolation as a place holder, In below string we are escaping it using single quotation';

  @override
  String get representingCurrencies =>
      'Representing the Currencies with currency symbol based on the locale';

  @override
  String get compact => 'Compact :';

  @override
  String get compactCurrency => 'Compact currency :';

  @override
  String get compactSimpleCurrency => 'Compact Simple currency :';

  @override
  String get compactLong => 'Compact Long :';

  @override
  String get currency => 'Currency :';

  @override
  String get decimalPercent => 'Decimal Percent :';

  @override
  String get description => 'Des :';

  @override
  String greetings(String firstName, String lastName) {
    return 'हैलो $firstName $lastName';
  }

  @override
  String pluralMessage(num peoplesCount, Object count) {
    String _temp0 = intl.Intl.pluralLogic(
      peoplesCount,
      locale: localeName,
      other: '$count peoples',
      two: '2 people',
      one: '1 person',
      zero: '0 people',
    );
    return 'कुल हैं $_temp0 मांद में';
  }

  @override
  String pluralSampleOne(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count students',
      many: 'many persons',
      few: 'few persons',
      two: 'krishna',
      one: 'raza',
      zero: 'ramesh',
    );
    return '$_temp0';
  }

  @override
  String countDetails(num count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.compact(
      locale: localeName,
    );
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString peoples',
      one: '1 persons',
      zero: '0 persons',
    );
    return '$_temp0';
  }

  @override
  String selectSample(String gender) {
    String _temp0 = intl.Intl.selectLogic(
      gender,
      {
        'he': 'पुरुष',
        'she': 'महिला',
        'other': 'उसे कोई जानकारी नहीं है',
      },
    );
    return 'व्यक्ति है $_temp0';
  }

  @override
  String get escapingTheInterpolation => 'नमस्ते, मैं जॉन कार्टर हूं {is n\'t}';

  @override
  String amountWithCompact(Object amount) {
    return 'Current Budget of application : $amount';
  }

  @override
  String amountWithCompactCurrency(Object amount) {
    return 'आवेदन का वर्तमान बजट: $amount';
  }

  @override
  String amountWithCompactSimpleCurrency(Object amount) {
    return 'आवेदन का वर्तमान बजट: $amount';
  }

  @override
  String amountWithCompactLong(Object amount) {
    return 'आवेदन का वर्तमान बजट: $amount';
  }

  @override
  String amountWithCurrency(Object amount) {
    return 'आवेदन का वर्तमान बजट: $amount';
  }

  @override
  String amountWithDecimalPercentPattern(Object amount) {
    return 'आवेदन का वर्तमान बजट: $amount';
  }

  @override
  String get dateFormat => 'Date Format';

  @override
  String currentDate(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return 'आज की तारीख़ : $dateString';
  }

  @override
  String get sampleText1 =>
      'Lorem Ipsum is simply dummy text of the printing and typesetting industry. Lorem Ipsum has been the {industry\'s} standard dummy text ever since the 1500s, when an unknown printer took a galley of type and scrambled it to make a type specimen book.';

  @override
  String get sampleText2 =>
      'There are many variations of passages of Lorem Ipsum available, but the majority have suffered alteration in some form, by injected humour, or randomised words which dont look even slightly believable. If you are going to use a passage of Lorem Ipsum, you need to be sure there isnt anything embarrassing hidden in the middle of text. All the Lorem Ipsum generators on the Internet tend to repeat predefined chunks as necessary';

  @override
  String get sampleText3 =>
      'It uses a dictionary of over 200 Latin words, combined with a handful of model sentence structures, to generate Lorem Ipsum which looks reasonable';

  @override
  String get errorNoInternet => 'अपना इंटरनेट कनेक्शन जांचें';

  @override
  String get errorTimeout => 'अनुरोध का समय समाप्त हो गया';

  @override
  String get errorUnauthorized => 'आपको फिर से साइन इन करना होगा';

  @override
  String get errorForbidden => 'आपको यह करने की अनुमति नहीं है';

  @override
  String get errorNotFound => 'अनुरोधित आइटम नहीं मिला';

  @override
  String get errorValidation => 'जानकारी जांचें और फिर प्रयास करें';

  @override
  String get errorConflict =>
      'यह आइटम पहले ही बदल दिया गया है। रीफ़्रेश करें और फिर से प्रयास करें';

  @override
  String get errorRateLimited => 'बहुत अधिक अनुरोध। बाद में प्रयास करें';

  @override
  String get errorServer => 'सर्वर अस्थायी रूप से उपलब्ध नहीं है';

  @override
  String get errorUnknown => 'कुछ गलत हो गया';

  @override
  String get errorCancelled => 'अनुरोध रद्द कर दिया गया';

  @override
  String get errorStaleState =>
      'यह आइटम बदल गया है। कृपया रीफ़्रेश करें और फिर से प्रयास करें';
}
