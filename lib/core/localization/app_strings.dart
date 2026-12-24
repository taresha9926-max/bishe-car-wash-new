enum AppLanguage {
  en('English', 'EN'),
  om('Afaan Oromoo', 'OM'),
  am('አማርኛ', 'AM');

  final String label;
  final String code;
  const AppLanguage(this.label, this.code);

  static AppLanguage fromCode(String code) {
    switch (code.toUpperCase()) {
      case 'OM':
        return AppLanguage.om;
      case 'AM':
        return AppLanguage.am;
      default:
        return AppLanguage.en;
    }
  }
}

class AppStrings {
  AppStrings._();

  static const Map<String, Map<AppLanguage, String>> _strings = {
    // Daily closing cash lines (Prompt 3)
    'closingCashCollected': {
      AppLanguage.en: 'Cash collected this shift:',
      AppLanguage.om: 'Maallaqa callaa shiftii kanaan sassaabame:',
      AppLanguage.am: 'በዚህ ፈረቃ የተሰበሰበ ጥሬ ገንዘብ፦',
    },
    'closingCashTipsIncluded': {
      AppLanguage.en: 'Tips received this shift (go to the washers)',
      AppLanguage.om: 'Tiippii shiftii kanaan argame (dhiqattootaaf)',
      AppLanguage.am: 'በዚህ ፈረቃ የተገኘ ጉርሻ (ለአጣቢዎች)',
    },
    'closingLessPetty': {
      AppLanguage.en: 'Petty cash paid out:',
      AppLanguage.om: 'Baasii xixiqqoo kaffalame:',
      AppLanguage.am: 'የተከፈለ አነስተኛ ወጪ፦',
    },
    'closingLessDeposits': {
      AppLanguage.en: 'Deposited to bank:',
      AppLanguage.om: 'Baankiitti galfame:',
      AppLanguage.am: 'ባንክ የገባ፦',
    },
    'closingCarriedFromDay': {
      AppLanguage.en: 'Cash received from day cashier:',
      AppLanguage.om: 'Maallaqa kaasharii guyyaa irraa fudhatame:',
      AppLanguage.am: 'ከቀን ገንዘብ ተቀባይ የተረከቡት ጥሬ ገንዘብ፦',
    },
    'closingNightCashCollected': {
      AppLanguage.en: 'Night cash collected:',
      AppLanguage.om: 'Maallaqa callaa halkanii sassaabame:',
      AppLanguage.am: 'የሌሊት የተሰበሰበ ጥሬ ገንዘብ፦',
    },
    'closingDayPettyNote': {
      AppLanguage.en: 'Day shift petty cash (already taken out before handover)',
      AppLanguage.om: 'Baasii xixiqqoo shiftii guyyaa (dabarsuun dura baafame)',
      AppLanguage.am: 'የቀን ፈረቃ አነስተኛ ወጪ (ከርክክቡ በፊት የወጣ)',
    },
    'commissionSharesWarning': {
      AppLanguage.en: 'Washer shares on duty add up to {total}%, not 100%. Each share is scaled until the admin fixes it.',
      AppLanguage.om: 'Qooddiin dhiqattoota hojii irra jiranii {total}% ta\'a, 100% miti. Hanga bulchaan sirreessutti qooddiin hundi ni madaalama.',
      AppLanguage.am: 'በሥራ ላይ ያሉ አጣቢዎች ድርሻ {total}% ነው እንጂ 100% አይደለም። አስተዳዳሪው እስኪያስተካክል ድርሻዎቹ በተመጣጣኝ ይስተካከላሉ።',
    },
    'commissionPoolLabel': {
      AppLanguage.en: 'Each car: price ÷ assigned washers × each washer\'s own rate (paid to Brighten: after 15% VAT)',
      AppLanguage.om: 'Konkolaataa tokkoon: gatii ÷ dhiqxoota ramadaman × sadarkaa dhiqaa tokkoo tokkoo (Brighten-tti kan kaffalame: VAT 15% booda)',
      AppLanguage.am: 'በእያንዳንዱ መኪና፡ ዋጋ ÷ የተመደቡ አጣቢዎች × የእያንዳንዱ አጣቢ የራሱ መጠን (ወደ ብራይተን የተከፈለ፡ ከ15% ቫት በኋላ)',
    },
    'missedCarPickWasher': {
      AppLanguage.en: 'Tick at least one washer who washed it.',
      AppLanguage.om: 'Yoo xiqqaate dhiqaa tokko kan dhiqe mallattoo godhi.',
      AppLanguage.am: 'ያጠበውን ቢያንስ አንድ አጣቢ ምልክት ያድርጉ።',
    },
    'aiQueryVatSummary': {
      AppLanguage.en: 'How much VAT is due, and which money is VAT free (showers)?',
      AppLanguage.om: 'VAT meeqatu kaffalama, maallaqni kamtu VAT irraa bilisa (dhiqannaa)?',
      AppLanguage.am: 'ምን ያህል ቫት ይከፈላል፣ የትኛው ገንዘብ ከቫት ነጻ ነው (ሻወር)?',
    },
    'carType': {
      AppLanguage.en: 'Car type',
      AppLanguage.om: 'Gosa konkolaataa',
      AppLanguage.am: 'የመኪና ዓይነት',
    },
    'carpetTypeSelection': {
      AppLanguage.en: 'Carpet type',
      AppLanguage.om: 'Gosa kaarpeetii',
      AppLanguage.am: 'የምንጣፍ ዓይነት',
    },
    'clear': {
      AppLanguage.en: 'Clear',
      AppLanguage.om: 'Haqi',
      AppLanguage.am: 'አጽዳ',
    },
    'delete': {
      AppLanguage.en: 'Delete',
      AppLanguage.om: 'Haqi',
      AppLanguage.am: 'ሰርዝ',
    },
    'editPrice': {
      AppLanguage.en: 'Edit price',
      AppLanguage.om: 'Gatii gulaali',
      AppLanguage.am: 'ዋጋ አስተካክል',
    },
    'handoverVerifiedSuccess': {
      AppLanguage.en: 'Handover confirmed. The cash is now with you.',
      AppLanguage.om: 'Harka-wal-jijjiirraan mirkanaa\'eera. Maallaqni amma si bira jira.',
      AppLanguage.am: 'ርክክቡ ተረጋግጧል። ጥሬ ገንዘቡ አሁን እርስዎ ጋር ነው።',
    },
    'home': {
      AppLanguage.en: 'Home',
      AppLanguage.om: 'Mana',
      AppLanguage.am: 'መነሻ',
    },
    'invalidHandoverOtp': {
      AppLanguage.en: 'Wrong handover code. Check it and try again.',
      AppLanguage.om: 'Koodiin harka-wal-jijjiirraa dogoggora. Ilaalii irra deebi\'ii yaali.',
      AppLanguage.am: 'የርክክብ ኮዱ ትክክል አይደለም። አረጋግጠው እንደገና ይሞክሩ።',
    },
    'loading': {
      AppLanguage.en: 'Loading…',
      AppLanguage.om: 'Fe\'aa jira…',
      AppLanguage.am: 'በመጫን ላይ…',
    },
    'notesOrSpecialInstructions': {
      AppLanguage.en: 'Notes or special instructions',
      AppLanguage.om: 'Yaadannoo ykn qajeelfama addaa',
      AppLanguage.am: 'ማስታወሻ ወይም ልዩ መመሪያ',
    },
    'onDutyWashers': {
      AppLanguage.en: 'Washers on duty',
      AppLanguage.om: 'Dhiqdoota hojii irra jiran',
      AppLanguage.am: 'በሥራ ላይ ያሉ አጣቢዎች',
    },
    'plateNumber': {
      AppLanguage.en: 'Plate number',
      AppLanguage.om: 'Lakkoofsa gabatee',
      AppLanguage.am: 'የሰሌዳ ቁጥር',
    },
    'price': {
      AppLanguage.en: 'Price',
      AppLanguage.om: 'Gatii',
      AppLanguage.am: 'ዋጋ',
    },
    'search': {
      AppLanguage.en: 'Search',
      AppLanguage.om: 'Barbaadi',
      AppLanguage.am: 'ፈልግ',
    },
    'searchPlaceholder': {
      AppLanguage.en: 'Search…',
      AppLanguage.om: 'Barbaadi…',
      AppLanguage.am: 'ፈልግ…',
    },
    'status': {
      AppLanguage.en: 'Status',
      AppLanguage.om: 'Haala',
      AppLanguage.am: 'ሁኔታ',
    },
    'totalLabel': {
      AppLanguage.en: 'Total',
      AppLanguage.om: 'Waliigala',
      AppLanguage.am: 'ጠቅላላ',
    },
    'unlockShiftAction': {
      AppLanguage.en: 'Unlock shift',
      AppLanguage.om: 'Shiftii bani',
      AppLanguage.am: 'ፈረቃውን ክፈት',
    },
    'vehicleType': {
      AppLanguage.en: 'Vehicle type',
      AppLanguage.om: 'Gosa konkolaataa',
      AppLanguage.am: 'የተሽከርካሪ ዓይነት',
    },
    'walkInStation': {
      AppLanguage.en: 'Walk-in (station)',
      AppLanguage.om: 'Kallattiin dhufe (buufata)',
      AppLanguage.am: 'በቀጥታ የመጣ (ጣቢያ)',
    },
    'expense_vat': {
      AppLanguage.en: 'VAT (15%)',
      AppLanguage.om: 'VAT (15%)',
      AppLanguage.am: 'ቫት (15%)',
    },
    'saveFailedTryAgain': {
      AppLanguage.en: 'Not saved. Check the connection and try again.',
      AppLanguage.om: 'Hin olkaa\'amne. Walqunnamtii ilaalii irra deebi\'ii yaali.',
      AppLanguage.am: 'አልተቀመጠም። ግንኙነቱን አረጋግጠው እንደገና ይሞክሩ።',
    },
    'staffSalaryUpdated': {
      AppLanguage.en: 'Salary updated',
      AppLanguage.om: 'Mindaan haaromfameera',
      AppLanguage.am: 'ደመወዝ ተሻሽሏል',
    },
    'staffDeleteConfirm': {
      AppLanguage.en: 'Remove this staff member from the app?',
      AppLanguage.om: 'Hojjetaa kana appii keessaa haquu barbaaddaa?',
      AppLanguage.am: 'ይህን ሠራተኛ ከመተግበሪያው ማስወገድ ይፈልጋሉ?',
    },
    'staffDeleteAsSecondary': {
      AppLanguage.en: 'As a Secondary Admin, this request goes to the Super Admin to confirm.',
      AppLanguage.om: 'Akka Bulchaa Lammaffaatti, gaaffiin kun mirkaneessuuf Bulchaa Olaanaatti ergama.',
      AppLanguage.am: 'እንደ ሁለተኛ አስተዳዳሪ፣ ይህ ጥያቄ ለማረጋገጫ ወደ ዋና አስተዳዳሪ ይላካል።',
    },
    'staffDeletedToast': {
      AppLanguage.en: 'Deleted',
      AppLanguage.om: 'Haqameera',
      AppLanguage.am: 'ተሰርዟል',
    },
    'staffDeleteRequested': {
      AppLanguage.en: 'Sent to the Super Admin to confirm',
      AppLanguage.om: 'Mirkaneessuuf Bulchaa Olaanaatti ergameera',
      AppLanguage.am: 'ለማረጋገጫ ወደ ዋና አስተዳዳሪ ተልኳል',
    },
    'enterRolePinHint': {
      AppLanguage.en: 'Enter the PIN set by the Admin to open this view',
      AppLanguage.om: 'Mul\'ata kana banuuf PIN Bulchaan kaa\'e galchi',
      AppLanguage.am: 'ይህን ገጽ ለመክፈት አስተዳዳሪው ያስቀመጠውን ፒን ያስገቡ',
    },
    'rolesHeading': {
      AppLanguage.en: 'Roles',
      AppLanguage.om: 'Gaheewwan',
      AppLanguage.am: 'ሚናዎች',
    },
    'deleteLoginTitle': {
      AppLanguage.en: 'Delete login',
      AppLanguage.om: 'Seensa haqi',
      AppLanguage.am: 'መግቢያ ሰርዝ',
    },
    'deleteLoginConfirm': {
      AppLanguage.en: 'This person will no longer be able to sign in.',
      AppLanguage.om: 'Namni kun kana booda seenuu hin danda\'u.',
      AppLanguage.am: 'ይህ ሰው ከዚህ በኋላ መግባት አይችልም።',
    },
    'reportExportedCsv': {
      AppLanguage.en: 'Report saved as a CSV file',
      AppLanguage.om: 'Gabaasni faayilii CSV ta\'ee olkaa\'ameera',
      AppLanguage.am: 'ሪፖርቱ እንደ CSV ፋይል ተቀምጧል',
    },
    'deletedToast': {
      AppLanguage.en: 'Deleted',
      AppLanguage.om: 'Haqameera',
      AppLanguage.am: 'ተሰርዟል',
    },
    'paidCarDeleteSuperAdminOnly': {
      AppLanguage.en: 'This car is paid. Only the Super Admin can remove it (with a reason).',
      AppLanguage.om: 'Konkolaataan kun kaffalameera. Bulchaa Olaanaa qofatu (sababa waliin) haquu danda\'a.',
      AppLanguage.am: 'ይህ መኪና ተከፍሎበታል። ማስወገድ የሚችለው ዋና አስተዳዳሪ ብቻ ነው (ከምክንያት ጋር)።',
    },
    'carpetSizeRequired': {
      AppLanguage.en: 'Enter the carpet length and width (above 0).',
      AppLanguage.om: 'Dheerinaafi bal\'ina kaarpeetii galchi (0 ol).',
      AppLanguage.am: 'የምንጣፉን ርዝመትና ስፋት ያስገቡ (ከ0 በላይ)።',
    },
    'credHotlineTitle': {
      AppLanguage.en: 'Customer booking hotline',
      AppLanguage.om: 'Bilbila ajaja maamilaa',
      AppLanguage.am: 'የደንበኛ ቦታ ማስያዣ ስልክ',
    },
    'credHotlineHint': {
      AppLanguage.en: 'Shown to customers so they can book a wash by phone.',
      AppLanguage.om: 'Maamiltootaaf ni mul\'ata, akka bilbilaan dhiqaa ajajataniif.',
      AppLanguage.am: 'ደንበኞች በስልክ እጥበት እንዲያስይዙ ይታያል።',
    },
    'credHotlineNumber': {
      AppLanguage.en: 'Hotline number',
      AppLanguage.om: 'Lakkoofsa bilbilaa',
      AppLanguage.am: 'የስልክ ቁጥር',
    },
    'credHotlineUpdated': {
      AppLanguage.en: 'Hotline updated',
      AppLanguage.om: 'Bilbilli haaromfameera',
      AppLanguage.am: 'ስልኩ ተቀይሯል',
    },
    'credSmsTitle': {
      AppLanguage.en: 'Cashier SMS phone',
      AppLanguage.om: 'Bilbila SMS Kaashiraa',
      AppLanguage.am: 'የገንዘብ ተቀባይ የኤስኤምኤስ ስልክ',
    },
    'credSmsHint': {
      AppLanguage.en: 'The phone that sends customers the \'wash finished\' SMS.',
      AppLanguage.om: 'Bilbila maamiltootaaf SMS \'dhiqaan xumurameera\' ergu.',
      AppLanguage.am: 'ለደንበኞች \'እጥበቱ አልቋል\' የሚል ኤስኤምኤስ የሚልከው ስልክ።',
    },
    'credSmsNumber': {
      AppLanguage.en: 'Cashier phone number',
      AppLanguage.om: 'Lakkoofsa bilbila Kaashiraa',
      AppLanguage.am: 'የገንዘብ ተቀባይ ስልክ ቁጥር',
    },
    'credSmsUpdated': {
      AppLanguage.en: 'SMS phone updated',
      AppLanguage.om: 'Bilbilli SMS haaromfameera',
      AppLanguage.am: 'የኤስኤምኤስ ስልኩ ተቀይሯል',
    },
    'credAssignTitle': {
      AppLanguage.en: 'New staff login',
      AppLanguage.om: 'Seensa hojjetaa haaraa',
      AppLanguage.am: 'አዲስ የሠራተኛ መግቢያ',
    },
    'credAssignPin': {
      AppLanguage.en: 'Assign PIN',
      AppLanguage.om: 'PIN kenni',
      AppLanguage.am: 'ፒን ስጥ',
    },
    'credAssigned': {
      AppLanguage.en: 'Login created',
      AppLanguage.om: 'Seensi uumameera',
      AppLanguage.am: 'መግቢያ ተፈጥሯል',
    },
    'credRole': {
      AppLanguage.en: 'Role',
      AppLanguage.om: 'Gahee',
      AppLanguage.am: 'ሚና',
    },
    'credSecondaryAdmin': {
      AppLanguage.en: 'Secondary Admin',
      AppLanguage.om: 'Bulchaa Lammaffaa',
      AppLanguage.am: 'ሁለተኛ አስተዳዳሪ',
    },
    'credUsername': {
      AppLanguage.en: 'Username',
      AppLanguage.om: 'Maqaa fayyadamaa',
      AppLanguage.am: 'የተጠቃሚ ስም',
    },
    'credFillAll': {
      AppLanguage.en: 'Enter the name, the username and a PIN of at least 4 digits.',
      AppLanguage.om: 'Maqaa, maqaa fayyadamaa fi PIN yoo xiqqaate dijiitii 4 galchi.',
      AppLanguage.am: 'ስም፣ የተጠቃሚ ስም እና ቢያንስ 4 አሃዝ ያለው ፒን ያስገቡ።',
    },
    'credPinWord': {
      AppLanguage.en: 'PIN',
      AppLanguage.om: 'PIN',
      AppLanguage.am: 'ፒን',
    },
    'credPinLabel': {
      AppLanguage.en: 'PIN (4–6 digits)',
      AppLanguage.om: 'PIN (dijiitii 4–6)',
      AppLanguage.am: 'ፒን (4–6 አሃዝ)',
    },
    'skcReopenTitle': {
      AppLanguage.en: 'Reopen my closing',
      AppLanguage.om: 'Cufiinsa koo deebisii bani',
      AppLanguage.am: 'መዝጊያዬን እንደገና ክፈት',
    },
    'skcReopenHint': {
      AppLanguage.en: 'Enter your PIN to reopen today\'s closing. Hand out items, exchange or sign a delivery, then close again.',
      AppLanguage.om: 'Cufiinsa har\'aa deebisanii banuuf PIN kee galchi. Meeshaa kenni, jijjiiri ykn geejjiba mallattoo godhi, achi booda irra deebi\'ii cufi.',
      AppLanguage.am: 'የዛሬውን መዝጊያ እንደገና ለመክፈት ፒንሽን አስገቢ። ዕቃ ስጪ፣ ቀይሪ ወይም ርክክብ ፈርሚ፤ ከዚያ እንደገና ዝጊ።',
    },
    'skcReopenBtn': {
      AppLanguage.en: 'Reopen my closing',
      AppLanguage.om: 'Cufiinsa koo deebisii bani',
      AppLanguage.am: 'መዝጊያዬን እንደገና ክፈት',
    },
    'skcReopenedOk': {
      AppLanguage.en: 'Closing reopened. Close again when you are done.',
      AppLanguage.om: 'Cufiinsi deebi\'ee baname. Yeroo xumurte irra deebi\'ii cufi.',
      AppLanguage.am: 'መዝጊያው እንደገና ተከፍቷል። ስትጨርሺ እንደገና ዝጊ።',
    },
    'skcWrongPin': {
      AppLanguage.en: 'Wrong PIN.',
      AppLanguage.om: 'PIN dogoggora.',
      AppLanguage.am: 'ፒኑ ትክክል አይደለም።',
    },
    'skcReopenedBanner': {
      AppLanguage.en: 'Closing reopened — close again when done',
      AppLanguage.om: 'Cufiinsi deebi\'ee baname — yeroo xumurte irra deebi\'ii cufi',
      AppLanguage.am: 'መዝጊያው እንደገና ተከፍቷል — ስትጨርሺ እንደገና ዝጊ',
    },
    'skcReopenedTimes': {
      AppLanguage.en: 'Reopened',
      AppLanguage.om: 'Irra deebi\'ee baname',
      AppLanguage.am: 'እንደገና የተከፈተ',
    },
    'rdKeptOvernight': {
      AppLanguage.en: 'Kept for tomorrow',
      AppLanguage.om: 'Boruuf kan hafe',
      AppLanguage.am: 'ለነገ የተያዘ',
    },
    'rdKeptShort': {
      AppLanguage.en: 'Kept',
      AppLanguage.om: 'Kan hafe',
      AppLanguage.am: 'የተያዘ',
    },
    'skGroupWash': {
      AppLanguage.en: 'Washing (used up)',
      AppLanguage.om: 'Dhiqaa (ni dhuma)',
      AppLanguage.am: 'ለእጥበት (የሚያልቅ)',
    },
    'skGroupWear': {
      AppLanguage.en: 'Washing (replaced when worn)',
      AppLanguage.om: 'Dhiqaa (yeroo dhume jijjiirama)',
      AppLanguage.am: 'ለእጥበት (ሲያልቅ የሚቀየር)',
    },
    'skGroupMaintenance': {
      AppLanguage.en: 'Maintenance (not for washing)',
      AppLanguage.om: 'Suphaa (dhiqaaf miti)',
      AppLanguage.am: 'ለጥገና (ለእጥበት ያልሆነ)',
    },
    'skGroupShower': {
      AppLanguage.en: 'Shower',
      AppLanguage.om: 'Dhiqannaa qaamaa',
      AppLanguage.am: 'ሻወር',
    },
    'skUsedFor': {
      AppLanguage.en: 'Used for',
      AppLanguage.om: 'Kan itti fayyadu',
      AppLanguage.am: 'የሚያገለግለው ለ',
    },
    'skIssueWord': {
      AppLanguage.en: 'Issue',
      AppLanguage.om: 'Kenni',
      AppLanguage.am: 'ስጪ',
    },
    'skMaintenanceHint': {
      AppLanguage.en: 'Maintenance supply: given on request, the Admin\'s own cost (not in the washers\' share).',
      AppLanguage.om: 'Meeshaa suphaa: gaaffiin kennama, baasii Bulchaa qofa (qooda dhiqdootaa keessa hin jiru).',
      AppLanguage.am: 'የጥገና ዕቃ፡ ሲጠየቅ ይሰጣል፤ የአስተዳዳሪው ወጪ ብቻ ነው (በአጣቢዎች ድርሻ ውስጥ የለም)።',
    },
    'skRequestedBy': {
      AppLanguage.en: 'Requested by',
      AppLanguage.om: 'Kan gaafate',
      AppLanguage.am: 'የጠየቀው',
    },
    'skPurpose': {
      AppLanguage.en: 'What it is for (optional)',
      AppLanguage.om: 'Maaliif (yoo barbaachise)',
      AppLanguage.am: 'ለምን (ካስፈለገ)',
    },
    'skIssuedOk': {
      AppLanguage.en: 'Issued',
      AppLanguage.om: 'Kennameera',
      AppLanguage.am: 'ተሰጥቷል',
    },
    'ibTitle': {
      AppLanguage.en: 'Item balance',
      AppLanguage.om: 'Haala meeshaa',
      AppLanguage.am: 'የዕቃ ሚዛን',
    },
    'ibTitleHint': {
      AppLanguage.en: 'Store, head washer, empties and used — item by item',
      AppLanguage.om: 'Kuusaa, itti-gaafatamaa miicaa, duwwaa fi kan itti fayyadame — meeshaa meeshaan',
      AppLanguage.am: 'መጋዘን፣ ዋና አጣቢ፣ ባዶዎች እና የተጠቀሙት — በየዕቃው',
    },
    'ibHint': {
      AppLanguage.en: 'Where every unit is: full in the store, full with the head washer, empties you keep until an audit, and what was used in the period you pick. Tap an item for its history.',
      AppLanguage.om: 'Tokkoon tokkoon meeshaa eessa akka jiru: kuusaa keessatti guutuu, itti-gaafatamaa miicaa biratti guutuu, duwwaa hanga sakatta\'iinsaatti qabattu, fi yeroo filatte keessatti kan itti fayyadame. Seenaa isaa ilaaluuf meeshaa tuqi.',
      AppLanguage.am: 'እያንዳንዱ ዕቃ የት እንዳለ፦ በመጋዘን ሙሉ፣ ከዋና አጣቢው ጋር ሙሉ፣ እስከ ኦዲት የምትይዟቸው ባዶዎች፣ እና በመረጡት ጊዜ የተጠቀሙት። ታሪኩን ለማየት ዕቃውን ይንኩ።',
    },
    'ibUsed': {
      AppLanguage.en: 'Used',
      AppLanguage.om: 'Kan itti fayyadame',
      AppLanguage.am: 'የተጠቀሙት',
    },
    'ibAllItems': {
      AppLanguage.en: 'All items',
      AppLanguage.om: 'Meeshaalee hunda',
      AppLanguage.am: 'ሁሉም ዕቃዎች',
    },
    'ibNothing': {
      AppLanguage.en: 'No items to show',
      AppLanguage.om: 'Meeshaan agarsiifamu hin jiru',
      AppLanguage.am: 'የሚታይ ዕቃ የለም',
    },
    'ibMin': {
      AppLanguage.en: 'min',
      AppLanguage.om: 'xiqqaate',
      AppLanguage.am: 'ዝቅተኛ',
    },
    'ibInStore': {
      AppLanguage.en: 'In store',
      AppLanguage.om: 'Kuusaa keessa',
      AppLanguage.am: 'በመጋዘን',
    },
    'ibIssuedTo': {
      AppLanguage.en: 'Issued to',
      AppLanguage.om: 'Kan kennameef',
      AppLanguage.am: 'የተሰጠው ለ',
    },
    'ibWithWasher': {
      AppLanguage.en: 'With head washer',
      AppLanguage.om: 'Itti-gaafatamaa miicaa biratti',
      AppLanguage.am: 'ከዋና አጣቢ ጋር',
    },
    'ibEmptiesKept': {
      AppLanguage.en: 'Empties kept',
      AppLanguage.om: 'Duwwaa qabame',
      AppLanguage.am: 'የተያዙ ባዶዎች',
    },
    'ibTotal': {
      AppLanguage.en: 'Total at station',
      AppLanguage.om: 'Waliigala buufata keessa',
      AppLanguage.am: 'በጣቢያው ያለ ጠቅላላ',
    },
    'ibTxReceived': {
      AppLanguage.en: 'Received',
      AppLanguage.om: 'Galfame',
      AppLanguage.am: 'ገቢ ሆነ',
    },
    'ibTxFloat': {
      AppLanguage.en: 'Float to head washer',
      AppLanguage.om: 'Itti-gaafatamaa miicaaf kenname',
      AppLanguage.am: 'ለዋና አጣቢ የተሰጠ',
    },
    'ibTxExchange': {
      AppLanguage.en: 'Exchange (empty for full)',
      AppLanguage.om: 'Jijjiirraa (duwwaa guutuuf)',
      AppLanguage.am: 'ልውውጥ (ባዶ በሙሉ)',
    },
    'ibTxIssued': {
      AppLanguage.en: 'Issued on request',
      AppLanguage.om: 'Gaaffiin kenname',
      AppLanguage.am: 'በጥያቄ የተሰጠ',
    },
    'ibTxEmptiesCleared': {
      AppLanguage.en: 'Empties handed over',
      AppLanguage.om: 'Duwwaan dabarfame',
      AppLanguage.am: 'ባዶዎች ተረከቡ',
    },
    'ibTxWriteOff': {
      AppLanguage.en: 'Written off',
      AppLanguage.om: 'Haqame',
      AppLanguage.am: 'ከመዝገብ የተሰረዘ',
    },
    'ibTxShower': {
      AppLanguage.en: 'Shower soap',
      AppLanguage.om: 'Saamunaa shaawarii',
      AppLanguage.am: 'የሻወር ሳሙና',
    },
    'ibTxSpotCheck': {
      AppLanguage.en: 'Spot check',
      AppLanguage.om: 'Sakatta\'iinsa tasaa',
      AppLanguage.am: 'ድንገተኛ ቁጥጥር',
    },
    'ibTxOther': {
      AppLanguage.en: 'Other',
      AppLanguage.om: 'Kan biraa',
      AppLanguage.am: 'ሌላ',
    },
    'ibLedgerHint': {
      AppLanguage.en: 'Newest first. The balances shown are right after each movement.',
      AppLanguage.om: 'Kan haaraan dura. Haalli agarsiifame sochii tokkoon tokkoon booda kan jirudha.',
      AppLanguage.am: 'አዲሱ ቀድሞ። የሚታዩት ሚዛኖች ከእያንዳንዱ እንቅስቃሴ በኋላ ያሉት ናቸው።',
    },
    'ibClearEmpties': {
      AppLanguage.en: 'Hand over empties',
      AppLanguage.om: 'Duwwaa dabarsi',
      AppLanguage.am: 'ባዶዎችን አስረክብ',
    },
    'ibNoHistory': {
      AppLanguage.en: 'No movements yet',
      AppLanguage.om: 'Ammaaf sochiin hin jiru',
      AppLanguage.am: 'እስካሁን እንቅስቃሴ የለም',
    },
    'ibClearHint': {
      AppLanguage.en: 'Record the empties or worn items that were checked and taken away (after an audit by the Accountant or Admin, or with a stock request).',
      AppLanguage.om: 'Duwwaa ykn meeshaalee moofaa sakatta\'amanii fudhataman galmeessi (Herregaa ykn Bulchaan erga sakatta\'een booda, ykn gaaffii meeshaa waliin).',
      AppLanguage.am: 'የተቆጠሩትንና የተወሰዱትን ባዶዎች ወይም ያረጁ ዕቃዎች ይመዝግቡ (ከሂሳብ ሹሙ ወይም ከአስተዳዳሪው ኦዲት በኋላ፣ ወይም ከዕቃ ጥያቄ ጋር)።',
    },
    'ibAuditedBy': {
      AppLanguage.en: 'Checked by (name)',
      AppLanguage.om: 'Kan sakatte\'e (maqaa)',
      AppLanguage.am: 'የቆጠረው (ስም)',
    },
    'ibAuditedByNeeded': {
      AppLanguage.en: 'Enter who checked them and how many',
      AppLanguage.om: 'Eenyu akka sakatte\'ee fi meeqa akka ta\'e galchi',
      AppLanguage.am: 'ማን እንደቆጠረና ስንት እንደሆነ ያስገቡ',
    },
    'ibClearedOk': {
      AppLanguage.en: 'Empties handed over and recorded',
      AppLanguage.om: 'Duwwaan dabarfamee galmaa\'e',
      AppLanguage.am: 'ባዶዎቹ ተረክበው ተመዝግበዋል',
    },
    'ibClearFailed': {
      AppLanguage.en: 'Could not record it',
      AppLanguage.om: 'Galmeessuun hin danda\'amne',
      AppLanguage.am: 'መመዝገብ አልተቻለም',
    },
    'lsNotifyTitle': {
      AppLanguage.en: 'Tell the Admin: low stock',
      AppLanguage.om: 'Bulchaaf beeksisi: meeshaan xiqqaateera',
      AppLanguage.am: 'ለአስተዳዳሪው አሳውቅ፦ ዕቃ አንሷል',
    },
    'lsItemsSelected': {
      AppLanguage.en: 'Items selected',
      AppLanguage.om: 'Meeshaalee filataman',
      AppLanguage.am: 'የተመረጡ ዕቃዎች',
    },
    'lsNoteOptional': {
      AppLanguage.en: 'Note (optional)',
      AppLanguage.om: 'Yaadannoo (yoo barbaachise)',
      AppLanguage.am: 'ማስታወሻ (ካስፈለገ)',
    },
    'lsSend': {
      AppLanguage.en: 'Send',
      AppLanguage.om: 'Ergi',
      AppLanguage.am: 'ላክ',
    },
    'lsSendFailed': {
      AppLanguage.en: 'Could not send',
      AppLanguage.om: 'Erguun hin danda\'amne',
      AppLanguage.am: 'መላክ አልተቻለም',
    },
    'lsSentOk': {
      AppLanguage.en: 'Sent to the Admin',
      AppLanguage.om: 'Bulchaaf ergameera',
      AppLanguage.am: 'ለአስተዳዳሪው ተልኳል',
    },
    'lsNotifyAdmin': {
      AppLanguage.en: 'Notify Admin',
      AppLanguage.om: 'Bulchaa beeksisi',
      AppLanguage.am: 'አስተዳዳሪውን አሳውቅ',
    },
    'lsSendToAdmin': {
      AppLanguage.en: 'Send to Admin',
      AppLanguage.om: 'Bulchaaf ergi',
      AppLanguage.am: 'ለአስተዳዳሪው ላክ',
    },
    'lsRequested': {
      AppLanguage.en: 'Requested',
      AppLanguage.om: 'Gaafatameera',
      AppLanguage.am: 'ተጠይቋል',
    },
    'lsOpenRequests': {
      AppLanguage.en: 'Requests from the Storekeeper',
      AppLanguage.om: 'Gaaffiilee Kuusaa Eegduu irraa',
      AppLanguage.am: 'ከመጋዘን ኃላፊዋ የመጡ ጥያቄዎች',
    },
    'lsMarkDone': {
      AppLanguage.en: 'Mark done',
      AppLanguage.om: 'Xumurameera jedhi',
      AppLanguage.am: 'ተጠናቋል በል',
    },
    'lsRequestsFromStore': {
      AppLanguage.en: 'requests',
      AppLanguage.om: 'gaaffiilee',
      AppLanguage.am: 'ጥያቄዎች',
    },
    'trfNeedsConfirmation': {
      AppLanguage.en: 'Needs confirmation',
      AppLanguage.om: 'Mirkaneessa barbaada',
      AppLanguage.am: 'ማረጋገጫ ይፈልጋል',
    },
    'trfReceived': {
      AppLanguage.en: 'Received',
      AppLanguage.om: 'Ga\'eera',
      AppLanguage.am: 'ደርሷል',
    },
    'trfNotReceived': {
      AppLanguage.en: 'Not received',
      AppLanguage.om: 'Hin geenye',
      AppLanguage.am: 'አልደረሰም',
    },
    'trfViewPhoto': {
      AppLanguage.en: 'Photo',
      AppLanguage.om: 'Suuraa',
      AppLanguage.am: 'ፎቶ',
    },
    'trfUploadPhoto': {
      AppLanguage.en: 'Upload photo (optional)',
      AppLanguage.om: 'Suuraa olkaa\'i (yoo barbaachise)',
      AppLanguage.am: 'ፎቶ ይጫኑ (ካስፈለገ)',
    },
    'trfPhotoAttached': {
      AppLanguage.en: 'Photo attached',
      AppLanguage.om: 'Suuraan maxxanfameera',
      AppLanguage.am: 'ፎቶ ተያይዟል',
    },
    'trfToConfirmTitle': {
      AppLanguage.en: 'Manager\'s transfers to confirm',
      AppLanguage.om: 'Ergaa Hogganaa mirkaneessuu qabdu',
      AppLanguage.am: 'የሚረጋገጡ የኃላፊው ዝውውሮች',
    },
    'trfToConfirmHint': {
      AppLanguage.en: 'Money the Operational Manager says he sent to the owner\'s or Brighten\'s account. Check the account, then mark each one Received or Not received.',
      AppLanguage.om: 'Maallaqa Hogganaan Hojii gara herrega abbaa qabeenyaa ykn Brighten ergeera jedhu. Herrega ilaaliitii tokkoon tokkoon isaa Ga\'eera ykn Hin geenye jedhii mallattoo godhi.',
      AppLanguage.am: 'ኦፕሬሽን ኃላፊው ወደ ባለቤቱ ወይም ወደ ብራይተን ሂሳብ ላክሁ ያለው ገንዘብ። ሂሳቡን ፈትሸው እያንዳንዱን ደርሷል ወይም አልደረሰም ብለው ምልክት ያድርጉ።',
    },
    'dcwAtClosing': {
      AppLanguage.en: 'At closing',
      AppLanguage.om: 'Yeroo cufamu',
      AppLanguage.am: 'ሲዘጋ',
    },
    'dcwNow': {
      AppLanguage.en: 'Now',
      AppLanguage.om: 'Amma',
      AppLanguage.am: 'አሁን',
    },
    'arrivalOnlineBooking': {
      AppLanguage.en: 'Online booking arrived',
      AppLanguage.om: 'Beellama toora interneetii ga\'eera',
      AppLanguage.am: 'የኦንላይን ቀጠሮ ደርሷል',
    },
    'arrivalBookedPrice': {
      AppLanguage.en: 'Booked price',
      AppLanguage.om: 'Gatii beellamame',
      AppLanguage.am: 'የተያዘው ዋጋ',
    },
    'arrivalHint': {
      AppLanguage.en: 'Agree the price, check the services, pick the bay and washers, then approve.',
      AppLanguage.om: 'Gatii irratti waliigalaa, tajaajila mirkaneessaa, iddoo miicaa fi miicuu filadhaa, achiis raggaasisaa.',
      AppLanguage.am: 'ዋጋውን ተስማሙ፣ አገልግሎቶቹን ያረጋግጡ፣ ቤይና አጣቢዎችን ይምረጡ፣ ከዚያ ያጽድቁ።',
    },
    'floatTitle': {
      AppLanguage.en: 'Float (emergency cash)',
      AppLanguage.om: 'Maallaqa qophaa (ariifachiisaa)',
      AppLanguage.am: 'የመጠባበቂያ ገንዘብ (ለአስቸኳይ)',
    },
    'floatDeskCashier': {
      AppLanguage.en: 'Cashier',
      AppLanguage.om: 'Kaashiyeera',
      AppLanguage.am: 'ገንዘብ ተቀባይ',
    },
    'floatDeskManager': {
      AppLanguage.en: 'Manager',
      AppLanguage.om: 'Hogganaa',
      AppLanguage.am: 'ኃላፊ',
    },
    'floatStartToday': {
      AppLanguage.en: 'At the start of today',
      AppLanguage.om: 'Jalqaba har\'aa',
      AppLanguage.am: 'የዛሬ መነሻ',
    },
    'floatInDrawerNow': {
      AppLanguage.en: 'In the drawer now (float + cash in − paid out)',
      AppLanguage.om: 'Amma sanduuqa keessa (qophaa + kan seene − kan kaffalame)',
      AppLanguage.am: 'አሁን በመሳቢያ (መጠባበቂያ + የገባ − የወጣ)',
    },
    'floatKeptAtClosing': {
      AppLanguage.en: 'Kept at closing (for tomorrow)',
      AppLanguage.om: 'Yeroo cufamu kan hafe (boriif)',
      AppLanguage.am: 'ሲዘጋ የቀረ (ለነገ)',
    },
    'floatShortNote': {
      AppLanguage.en: '{short} short of the full {full}: refilled from the cash at closing.',
      AppLanguage.om: '{full} guutuu irraa {short} hir\'ata: yeroo cufamu maallaqa callaa irraa guutama.',
      AppLanguage.am: 'ከሙሉው {full} {short} ጎድሏል፦ ሲዘጋ ከጥሬ ገንዘቡ ይሞላል።',
    },
    'floatFullNote': {
      AppLanguage.en: 'Full. Payments made before any cash comes in come out of it.',
      AppLanguage.om: 'Guutuu dha. Kaffaltiin osoo maallaqni hin seenin taasifamu isa irraa ba\'a.',
      AppLanguage.am: 'ሙሉ ነው። ገንዘብ ሳይገባ የሚከፈሉ ክፍያዎች ከዚህ ይወጣሉ።',
    },
    'floatShortTomorrow': {
      AppLanguage.en: 'Not enough cash to refill the float: {amount} stays as tomorrow\'s float.',
      AppLanguage.om: 'Qophaa guutuuf maallaqni gahaan hin jiru: {amount} qophaa boruu ta\'ee hafa.',
      AppLanguage.am: 'መጠባበቂያውን ለመሙላት በቂ ጥሬ ገንዘብ የለም፦ {amount} የነገ መጠባበቂያ ሆኖ ይቀራል።',
    },
    'postponedMidnightReason': {
      AppLanguage.en: 'Not finished before midnight',
      AppLanguage.om: 'Halkan walakkaa dura hin xumuramne',
      AppLanguage.am: 'ከእኩለ ሌሊት በፊት አልተጠናቀቀም',
    },
    'managerCloseBeforeMidnightBanner': {
      AppLanguage.en: 'Close the night shift before midnight. Unfinished cars will move to tomorrow.',
      AppLanguage.om: 'Halkan walakkaa dura sagantaa halkanii cufi. Konkolaattonni hin xumuramne gara boruutti ce\'u.',
      AppLanguage.am: 'ከእኩለ ሌሊት በፊት የማታ ፈረቃውን ይዝጉ። ያልተጠናቀቁ መኪኖች ወደ ነገ ይዛወራሉ።',
    },
    'managerCloseYesterdayBanner': {
      AppLanguage.en: 'Yesterday\'s night shift is still open: close it now (it counts for yesterday).',
      AppLanguage.om: 'Sagantaan halkan kalee ammallee banaa dha: amma cufi (kan kaleessaatti lakkaa\'ama).',
      AppLanguage.am: 'የትናንት የማታ ፈረቃ አሁንም ክፍት ነው፦ አሁን ይዝጉት (ለትናንት ይቆጠራል)።',
    },
    'assetNeedsRepairRequest': {
      AppLanguage.en: 'needs repair (reported by the Storekeeper)',
      AppLanguage.om: 'suphaa barbaada (Kuusaan gabaase)',
      AppLanguage.am: 'ጥገና ያስፈልገዋል (በመጋዘን ኃላፊ የተዘገበ)',
    },
    'assetRepairRequestSent': {
      AppLanguage.en: 'repair request sent to the Admin',
      AppLanguage.om: 'gaaffiin suphaa Adminiif ergameera',
      AppLanguage.am: 'የጥገና ጥያቄ ለአስተዳዳሪው ተልኳል',
    },
    'assetRepairRequested': {
      AppLanguage.en: 'Repair requested',
      AppLanguage.om: 'Suphaan gaafatameera',
      AppLanguage.am: 'ጥገና ተጠይቋል',
    },
    'methodFixButton': {
      AppLanguage.en: 'Fix a payment method',
      AppLanguage.om: 'Mala kaffaltii sirreessi',
      AppLanguage.am: 'የክፍያ ዘዴ አስተካክል',
    },
    'methodFixTitle': {
      AppLanguage.en: 'Fix a payment method',
      AppLanguage.om: 'Mala kaffaltii sirreessi',
      AppLanguage.am: 'የክፍያ ዘዴ አስተካክል',
    },
    'methodFixHelp': {
      AppLanguage.en: 'Pick a car your desk was paid for (today or yesterday) and the method it was really paid with. The amount stays the same; only the Admin can change an amount.',
      AppLanguage.om: 'Konkolaataa deeskiin kee kaffaltii fudhate (har\'a ykn kaleessa) fi mala dhugaan itti kaffalame filadhu. Hanqinni hin jijjiiramu; hanga jijjiiruu kan danda\'u Admin qofa.',
      AppLanguage.am: 'ዴስክዎ ክፍያ የተቀበለበትን መኪና (ዛሬ ወይም ትናንት) እና በእውነት የተከፈለበትን ዘዴ ይምረጡ። መጠኑ አይቀየርም፤ መጠን መቀየር የሚችለው አስተዳዳሪው ብቻ ነው።',
    },
    'methodFixNone': {
      AppLanguage.en: 'No paid cars of your desk today or yesterday.',
      AppLanguage.om: 'Har\'a ykn kaleessa konkolaataan deeskii keetiin kaffalame hin jiru.',
      AppLanguage.am: 'ዛሬ ወይም ትናንት በዴስክዎ የተከፈለ መኪና የለም።',
    },
    'methodFixNewMethod': {
      AppLanguage.en: 'Really paid with',
      AppLanguage.om: 'Dhugaan kan itti kaffalame',
      AppLanguage.am: 'በእውነት የተከፈለበት',
    },
    'methodFixSave': {
      AppLanguage.en: 'Save the method',
      AppLanguage.om: 'Mala olkaa\'i',
      AppLanguage.am: 'ዘዴውን አስቀምጥ',
    },
    'methodFixSaved': {
      AppLanguage.en: 'Payment method corrected',
      AppLanguage.om: 'Malli kaffaltii sirreeffameera',
      AppLanguage.am: 'የክፍያ ዘዴው ተስተካክሏል',
    },
    'methodFixNotFound': {
      AppLanguage.en: 'This car was not found.',
      AppLanguage.om: 'Konkolaataan kun hin argamne.',
      AppLanguage.am: 'ይህ መኪና አልተገኘም።',
    },
    'methodFixNotAllowed': {
      AppLanguage.en: 'Only a paid car with one payment method can be corrected.',
      AppLanguage.om: 'Konkolaataa kaffalame mala tokkoon qofa sirreessuun ni danda\'ama.',
      AppLanguage.am: 'ማስተካከል የሚቻለው በአንድ ዘዴ የተከፈለ መኪና ብቻ ነው።',
    },
    'methodFixOtherDesk': {
      AppLanguage.en: 'Only the desk that took this payment can correct it.',
      AppLanguage.om: 'Deeskii kaffaltii kana fudhate qofatu sirreessuu danda\'a.',
      AppLanguage.am: 'ይህን ክፍያ የተቀበለው ዴስክ ብቻ ነው ማስተካከል የሚችለው።',
    },
    'methodFixPickAccount': {
      AppLanguage.en: 'Tick the account it was paid to.',
      AppLanguage.om: 'Herrega itti kaffalame mallattoo godhi.',
      AppLanguage.am: 'የተከፈለበትን አካውንት ምልክት ያድርጉ።',
    },
    'refundButton': {
      AppLanguage.en: 'Refund a car',
      AppLanguage.om: 'Konkolaataaf maallaqa deebisi',
      AppLanguage.am: 'ለመኪና ገንዘብ መልስ',
    },
    'refundTitle': {
      AppLanguage.en: 'Refund a car',
      AppLanguage.om: 'Konkolaataaf maallaqa deebisi',
      AppLanguage.am: 'ለመኪና ገንዘብ መልስ',
    },
    'refundHelp': {
      AppLanguage.en: 'The price goes back to the customer in cash from the desk drawer you choose (today). The washers get no commission on this car; the tip stays with them.',
      AppLanguage.om: 'Gatiin qarshii callaan sanduuqa deeskii ati filattu irraa (har\'a) maamilaaf deebi\'a. Dhiqxonni konkolaataa kana irraa komishinii hin argatan; tiippiin isaanuma waliin tura.',
      AppLanguage.am: 'ዋጋው ከመረጡት ዴስክ መሳቢያ (ዛሬ) በጥሬ ገንዘብ ለደንበኛው ይመለሳል። አጣቢዎቹ በዚህ መኪና ኮሚሽን አያገኙም፤ ቲፑ ከእነሱ ጋር ይቆያል።',
    },
    'refundSearchHint': {
      AppLanguage.en: 'Search plate or name',
      AppLanguage.om: 'Lakkoofsa gabatee ykn maqaa barbaadi',
      AppLanguage.am: 'ሰሌዳ ወይም ስም ይፈልጉ',
    },
    'refundNone': {
      AppLanguage.en: 'No paid cars in the last 7 days.',
      AppLanguage.om: 'Guyyoota 7n darban keessa konkolaataan kaffalame hin jiru.',
      AppLanguage.am: 'ባለፉት 7 ቀናት የተከፈለ መኪና የለም።',
    },
    'refundReasonLabel': {
      AppLanguage.en: 'Reason (required)',
      AppLanguage.om: 'Sababa (dirqama)',
      AppLanguage.am: 'ምክንያት (ግዴታ)',
    },
    'refundFromDrawer': {
      AppLanguage.en: 'Cash comes from the drawer of',
      AppLanguage.om: 'Qarshiin sanduuqa kanarraa ba\'a',
      AppLanguage.am: 'ገንዘቡ የሚወጣው ከዚህ መሳቢያ ነው',
    },
    'refundDeskCashier': {
      AppLanguage.en: 'Cashier',
      AppLanguage.om: 'Kaashiyeera',
      AppLanguage.am: 'ገንዘብ ተቀባይ',
    },
    'refundDeskManager': {
      AppLanguage.en: 'Operational Manager',
      AppLanguage.om: 'Hoji Gaggeessaa',
      AppLanguage.am: 'ኦፕሬሽን ማኔጀር',
    },
    'refundSave': {
      AppLanguage.en: 'Refund',
      AppLanguage.om: 'Deebisi',
      AppLanguage.am: 'መልስ',
    },
    'refundSaved': {
      AppLanguage.en: 'Refund saved',
      AppLanguage.om: 'Deebiin olkaa\'ameera',
      AppLanguage.am: 'ተመላሹ ተቀምጧል',
    },
    'refundAdminOnly': {
      AppLanguage.en: 'Only the Admin can refund.',
      AppLanguage.om: 'Admin qofatu deebisuu danda\'a.',
      AppLanguage.am: 'ገንዘብ መመለስ የሚችለው አስተዳዳሪው ብቻ ነው።',
    },
    'refundNeedsReason': {
      AppLanguage.en: 'Write the reason for the refund.',
      AppLanguage.om: 'Sababa deebii barreessi.',
      AppLanguage.am: 'የተመላሹን ምክንያት ይጻፉ።',
    },
    'refundNotAllowed': {
      AppLanguage.en: 'This car is not paid or was already refunded.',
      AppLanguage.om: 'Konkolaataan kun hin kaffalamne ykn duraan deebi\'eera.',
      AppLanguage.am: 'ይህ መኪና አልተከፈለም ወይም ቀደም ብሎ ተመልሷል።',
    },
    'creditCarWashService': {
      AppLanguage.en: 'Credit car wash',
      AppLanguage.om: 'Dhiqannaa konkolaataa liqii',
      AppLanguage.am: 'የዱቤ መኪና እጥበት',
    },
    'creditCarWashDetailing': {
      AppLanguage.en: 'Credit car wash detailing',
      AppLanguage.om: 'Tajaajila dhiqannaa konkolaataa liqii',
      AppLanguage.am: 'የዱቤ መኪና እጥበት አገልግሎቶች',
    },
    'creditBadge': {
      AppLanguage.en: 'Credit',
      AppLanguage.om: 'Liqii',
      AppLanguage.am: 'ዱቤ',
    },
    'creditNewCar': {
      AppLanguage.en: 'New credit car',
      AppLanguage.om: 'Konkolaataa liqii haaraa',
      AppLanguage.am: 'አዲስ የዱቤ መኪና',
    },
    'creditDeskHelp': {
      AppLanguage.en: 'Cars of institutions that pay later. The price comes from the institution\'s credit prices. When the wash is finished, settle the car with the signed coupon.',
      AppLanguage.om: 'Konkolaattota dhaabbilee booda kaffalanii. Gatiin gatii liqii dhaabbatichaa irraa dhufa. Dhiqannaan yoo xumurame, kuupoonii mallattaa\'een xumuri.',
      AppLanguage.am: 'በኋላ የሚከፍሉ ተቋማት መኪኖች። ዋጋው ከተቋሙ የዱቤ ዋጋ ይመጣል። እጥበቱ ሲያልቅ በተፈረመው ኩፖን ያጠናቅቁ።',
    },
    'creditInstitution': {
      AppLanguage.en: 'Institution',
      AppLanguage.om: 'Dhaabbata',
      AppLanguage.am: 'ተቋም',
    },
    'creditInstitutions': {
      AppLanguage.en: 'institutions',
      AppLanguage.om: 'dhaabbilee',
      AppLanguage.am: 'ተቋማት',
    },
    'creditNoInstitutions': {
      AppLanguage.en: 'No credit institutions yet. The Admin adds them in Pricing & master inventory.',
      AppLanguage.om: 'Ammaaf dhaabbileen liqii hin jiran. Admin Gatii fi kuusaa keessatti ni dabala.',
      AppLanguage.am: 'እስካሁን የዱቤ ተቋማት የሉም። አስተዳዳሪው በዋጋ እና ዋና ክምችት ውስጥ ይጨምራቸዋል።',
    },
    'creditNoInstitutionsAdmin': {
      AppLanguage.en: 'No institutions yet. Add one, then set its credit prices.',
      AppLanguage.om: 'Ammaaf dhaabbileen hin jiran. Tokko dabaliitii gatii liqii isaa kaa\'i.',
      AppLanguage.am: 'እስካሁን ተቋማት የሉም። አንዱን ጨምረው የዱቤ ዋጋውን ያስቀምጡ።',
    },
    'creditDriverPhone': {
      AppLanguage.en: 'Driver\'s phone',
      AppLanguage.om: 'Bilbila konkolaachisaa',
      AppLanguage.am: 'የሹፌሩ ስልክ',
    },
    'creditCarType': {
      AppLanguage.en: 'Car type',
      AppLanguage.om: 'Gosa konkolaataa',
      AppLanguage.am: 'የመኪና አይነት',
    },
    'creditServices': {
      AppLanguage.en: 'Services',
      AppLanguage.om: 'Tajaajilawwan',
      AppLanguage.am: 'አገልግሎቶች',
    },
    'creditNoServicesForType': {
      AppLanguage.en: 'This institution has no credit price for this car type. The Admin sets it.',
      AppLanguage.om: 'Dhaabbanni kun gosa konkolaataa kanaaf gatii liqii hin qabu. Admin ni kaa\'a.',
      AppLanguage.am: 'ይህ ተቋም ለዚህ የመኪና አይነት የዱቤ ዋጋ የለውም። አስተዳዳሪው ያስቀምጣል።',
    },
    'creditPriceLocked': {
      AppLanguage.en: 'Credit price (set by the Admin, can\'t be changed here)',
      AppLanguage.om: 'Gatii liqii (Adminiin kan kaa\'ame, asitti hin jijjiiramu)',
      AppLanguage.am: 'የዱቤ ዋጋ (በአስተዳዳሪው የተቀመጠ፣ እዚህ አይቀየርም)',
    },
    'creditRegisterCar': {
      AppLanguage.en: 'Book credit car',
      AppLanguage.om: 'Konkolaataa liqii galmeessi',
      AppLanguage.am: 'የዱቤ መኪና መዝግብ',
    },
    'creditCarRegistered': {
      AppLanguage.en: 'Credit car booked',
      AppLanguage.om: 'Konkolaataan liqii galmaa\'eera',
      AppLanguage.am: 'የዱቤ መኪና ተመዝግቧል',
    },
    'creditPickInstitution': {
      AppLanguage.en: 'Pick the institution.',
      AppLanguage.om: 'Dhaabbata filadhu.',
      AppLanguage.am: 'ተቋሙን ይምረጡ።',
    },
    'creditPlateNotListed': {
      AppLanguage.en: 'This plate is not on the institution\'s list of cars.',
      AppLanguage.om: 'Lakkoofsi gabatee kun tarree konkolaattota dhaabbatichaa irra hin jiru.',
      AppLanguage.am: 'ይህ ሰሌዳ በተቋሙ የመኪኖች ዝርዝር ውስጥ የለም።',
    },
    'creditNoPriceForService': {
      AppLanguage.en: 'A picked service has no credit price for this car type.',
      AppLanguage.om: 'Tajaajilli filatame gosa konkolaataa kanaaf gatii liqii hin qabu.',
      AppLanguage.am: 'የተመረጠ አገልግሎት ለዚህ የመኪና አይነት የዱቤ ዋጋ የለውም።',
    },
    'creditSettleAction': {
      AppLanguage.en: 'On account – coupon',
      AppLanguage.om: 'Liqiin – kuupoonii',
      AppLanguage.am: 'በዱቤ – ኩፖን',
    },
    'creditOnAccountTitle': {
      AppLanguage.en: 'On account – signed coupon',
      AppLanguage.om: 'Liqiin – kuupoonii mallattaa\'e',
      AppLanguage.am: 'በዱቤ – የተፈረመ ኩፖን',
    },
    'creditOnAccountShort': {
      AppLanguage.en: 'On account',
      AppLanguage.om: 'Liqiin',
      AppLanguage.am: 'በዱቤ',
    },
    'creditOnAccountHelp': {
      AppLanguage.en: 'No cash or digital money is taken: the institution pays later. The driver signs the coupon.',
      AppLanguage.om: 'Qarshiin callaa ykn dijitaalaa hin fudhatamu: dhaabbanni booda kaffala. Konkolaachisaan kuupoonii mallatteessa.',
      AppLanguage.am: 'ጥሬ ወይም ዲጂታል ገንዘብ አይወሰድም፤ ተቋሙ በኋላ ይከፍላል። ሹፌሩ ኩፖኑን ይፈርማል።',
    },
    'creditTotalPrice': {
      AppLanguage.en: 'Total price',
      AppLanguage.om: 'Gatii waliigalaa',
      AppLanguage.am: 'ጠቅላላ ዋጋ',
    },
    'creditCouponNumber': {
      AppLanguage.en: 'Coupon number',
      AppLanguage.om: 'Lakkoofsa kuupoonii',
      AppLanguage.am: 'የኩፖን ቁጥር',
    },
    'creditCouponShort': {
      AppLanguage.en: 'Coupon',
      AppLanguage.om: 'Kuupoonii',
      AppLanguage.am: 'ኩፖን',
    },
    'creditDriverName': {
      AppLanguage.en: 'Driver\'s name',
      AppLanguage.om: 'Maqaa konkolaachisaa',
      AppLanguage.am: 'የሹፌሩ ስም',
    },
    'creditCouponPhoto': {
      AppLanguage.en: 'Photo of the signed coupon',
      AppLanguage.om: 'Suuraa kuupoonii mallattaa\'e',
      AppLanguage.am: 'የተፈረመው ኩፖን ፎቶ',
    },
    'creditSettleSave': {
      AppLanguage.en: 'Save on account',
      AppLanguage.om: 'Liqiidhaan olkaa\'i',
      AppLanguage.am: 'በዱቤ አስቀምጥ',
    },
    'creditSettledSaved': {
      AppLanguage.en: 'Saved on account',
      AppLanguage.om: 'Liqiidhaan olkaa\'ameera',
      AppLanguage.am: 'በዱቤ ተቀምጧል',
    },
    'creditCouponNumberInvalid': {
      AppLanguage.en: 'Write the coupon number.',
      AppLanguage.om: 'Lakkoofsa kuupoonii barreessi.',
      AppLanguage.am: 'የኩፖኑን ቁጥር ይጻፉ።',
    },
    'creditCouponNotInBook': {
      AppLanguage.en: 'This coupon number is not in the institution\'s coupon books.',
      AppLanguage.om: 'Lakkoofsi kuupoonii kun kitaaba kuupoonii dhaabbatichaa keessa hin jiru.',
      AppLanguage.am: 'ይህ የኩፖን ቁጥር በተቋሙ የኩፖን ደብተሮች ውስጥ የለም።',
    },
    'creditCouponAlreadyUsed': {
      AppLanguage.en: 'This coupon was already used.',
      AppLanguage.om: 'Kuupooniin kun duraan itti fayyadameera.',
      AppLanguage.am: 'ይህ ኩፖን ቀድሞ ጥቅም ላይ ውሏል።',
    },
    'creditNeedsDriver': {
      AppLanguage.en: 'Write the driver\'s name.',
      AppLanguage.om: 'Maqaa konkolaachisaa barreessi.',
      AppLanguage.am: 'የሹፌሩን ስም ይጻፉ።',
    },
    'creditNeedsPhoto': {
      AppLanguage.en: 'Take or upload the photo of the signed coupon.',
      AppLanguage.om: 'Suuraa kuupoonii mallattaa\'e kaasi ykn olkaa\'i.',
      AppLanguage.am: 'የተፈረመውን ኩፖን ፎቶ ያንሱ ወይም ይስቀሉ።',
    },
    'creditNotCreditCar': {
      AppLanguage.en: 'This is not a credit car.',
      AppLanguage.om: 'Kun konkolaataa liqii miti.',
      AppLanguage.am: 'ይህ የዱቤ መኪና አይደለም።',
    },
    'creditFinishWashFirst': {
      AppLanguage.en: 'Finish the wash first: a car is paid only after its wash.',
      AppLanguage.om: 'Jalqaba dhiqannaa xumuri: konkolaataan kan kaffalamu dhiqannaa booda qofa.',
      AppLanguage.am: 'መጀመሪያ እጥበቱን ያጠናቅቁ፤ መኪና የሚከፈለው ከእጥበት በኋላ ብቻ ነው።',
    },
    'creditOnAccountToday': {
      AppLanguage.en: 'On account today',
      AppLanguage.om: 'Har\'a liqiidhaan',
      AppLanguage.am: 'ዛሬ በዱቤ',
    },
    'creditNotInDrawer': {
      AppLanguage.en: 'Not in the drawer or digital money: the institutions pay later.',
      AppLanguage.om: 'Sanduuqa ykn qarshii dijitaalaa keessa hin jiru: dhaabbileen booda kaffalu.',
      AppLanguage.am: 'በመሳቢያው ወይም በዲጂታል ገንዘብ ውስጥ አይደለም፤ ተቋማቱ በኋላ ይከፍላሉ።',
    },
    'creditNoneToday': {
      AppLanguage.en: 'No credit cars settled today.',
      AppLanguage.om: 'Har\'a konkolaataan liqii xumurame hin jiru.',
      AppLanguage.am: 'ዛሬ የተጠናቀቀ የዱቤ መኪና የለም።',
    },
    'closingCreditOnAccount': {
      AppLanguage.en: 'Credit cars on account',
      AppLanguage.om: 'Konkolaattota liqii',
      AppLanguage.am: 'የዱቤ መኪኖች',
    },
    'creditAccountsTitle': {
      AppLanguage.en: 'Credit car wash accounts',
      AppLanguage.om: 'Herrega dhiqannaa liqii',
      AppLanguage.am: 'የዱቤ እጥበት ሂሳቦች',
    },
    'creditTotalOwed': {
      AppLanguage.en: 'Owed',
      AppLanguage.om: 'Kan irra jiru',
      AppLanguage.am: 'ያለባቸው',
    },
    'creditNewWashes': {
      AppLanguage.en: 'New credit cars',
      AppLanguage.om: 'Konkolaattota liqii haaraa',
      AppLanguage.am: 'አዲስ የዱቤ መኪኖች',
    },
    'creditMarkSeen': {
      AppLanguage.en: 'Mark as seen',
      AppLanguage.om: 'Akka argameetti mallatteessi',
      AppLanguage.am: 'እንደታየ ምልክት አድርግ',
    },
    'creditInactive': {
      AppLanguage.en: 'not active',
      AppLanguage.om: 'hojii irra hin jiru',
      AppLanguage.am: 'ንቁ ያልሆነ',
    },
    'creditWashedTotal': {
      AppLanguage.en: 'Washed',
      AppLanguage.om: 'Kan dhiqame',
      AppLanguage.am: 'የታጠበ',
    },
    'creditPaidTotal': {
      AppLanguage.en: 'Paid',
      AppLanguage.om: 'Kan kaffalame',
      AppLanguage.am: 'የተከፈለ',
    },
    'creditBalanceOwed': {
      AppLanguage.en: 'Balance owed',
      AppLanguage.om: 'Hanqina hafe',
      AppLanguage.am: 'ቀሪ እዳ',
    },
    'creditRecordPayment': {
      AppLanguage.en: 'Record payment',
      AppLanguage.om: 'Kaffaltii galmeessi',
      AppLanguage.am: 'ክፍያ መዝግብ',
    },
    'creditStatement': {
      AppLanguage.en: 'Statement',
      AppLanguage.om: 'Ibsa herregaa',
      AppLanguage.am: 'የሂሳብ መግለጫ',
    },
    'creditPaymentAmount': {
      AppLanguage.en: 'Amount paid',
      AppLanguage.om: 'Hanga kaffalame',
      AppLanguage.am: 'የተከፈለ መጠን',
    },
    'creditPaidOn': {
      AppLanguage.en: 'Paid on',
      AppLanguage.om: 'Guyyaa kaffalame',
      AppLanguage.am: 'የተከፈለበት ቀን',
    },
    'creditChangeDate': {
      AppLanguage.en: 'Change date',
      AppLanguage.om: 'Guyyaa jijjiiri',
      AppLanguage.am: 'ቀን ቀይር',
    },
    'creditPaidInto': {
      AppLanguage.en: 'Paid into',
      AppLanguage.om: 'Kan itti kaffalame',
      AppLanguage.am: 'የተከፈለበት',
    },
    'creditAccount_brighten': {
      AppLanguage.en: 'Brighten\'s account',
      AppLanguage.om: 'Herrega Brighten',
      AppLanguage.am: 'የብራይተን አካውንት',
    },
    'creditAccount_owner': {
      AppLanguage.en: 'Owner\'s account',
      AppLanguage.om: 'Herrega abbaa qabeenyaa',
      AppLanguage.am: 'የባለቤቱ አካውንት',
    },
    'creditAccount_manager': {
      AppLanguage.en: 'Manager\'s account',
      AppLanguage.om: 'Herrega Hoji Gaggeessaa',
      AppLanguage.am: 'የማኔጀሩ አካውንት',
    },
    'creditAccount_bank': {
      AppLanguage.en: 'Other bank account',
      AppLanguage.om: 'Herrega baankii biraa',
      AppLanguage.am: 'ሌላ የባንክ አካውንት',
    },
    'creditAccount_cash': {
      AppLanguage.en: 'Cash',
      AppLanguage.om: 'Qarshii callaa',
      AppLanguage.am: 'ጥሬ ገንዘብ',
    },
    'creditPaymentReference': {
      AppLanguage.en: 'Bank reference',
      AppLanguage.om: 'Lakkoofsa baankii',
      AppLanguage.am: 'የባንክ ማጣቀሻ',
    },
    'creditNote': {
      AppLanguage.en: 'Note',
      AppLanguage.om: 'Yaadannoo',
      AppLanguage.am: 'ማስታወሻ',
    },
    'creditPaymentSaved': {
      AppLanguage.en: 'Payment saved',
      AppLanguage.om: 'Kaffaltiin olkaa\'ameera',
      AppLanguage.am: 'ክፍያው ተቀምጧል',
    },
    'creditPaymentAdminAccountant': {
      AppLanguage.en: 'Only the Admin or the Accountant records institution payments.',
      AppLanguage.om: 'Kaffaltii dhaabbilee kan galmeessu Admin ykn Herregaa qofa.',
      AppLanguage.am: 'የተቋማትን ክፍያ የሚመዘግቡት አስተዳዳሪው ወይም ሂሳብ ሹሙ ብቻ ናቸው።',
    },
    'creditPaymentAmountInvalid': {
      AppLanguage.en: 'Write the amount paid.',
      AppLanguage.om: 'Hanga kaffalame barreessi.',
      AppLanguage.am: 'የተከፈለውን መጠን ይጻፉ።',
    },
    'creditNoneThisMonth': {
      AppLanguage.en: 'No credit cars this month.',
      AppLanguage.om: 'Ji\'a kana konkolaataan liqii hin jiru.',
      AppLanguage.am: 'በዚህ ወር የዱቤ መኪና የለም።',
    },
    'creditPaymentReceived': {
      AppLanguage.en: 'Payment received',
      AppLanguage.om: 'Kaffaltiin argame',
      AppLanguage.am: 'የተቀበለው ክፍያ',
    },
    'creditPaidThisMonth': {
      AppLanguage.en: 'Paid this month',
      AppLanguage.om: 'Ji\'a kana kan kaffalame',
      AppLanguage.am: 'በዚህ ወር የተከፈለ',
    },
    'creditPreparedBy': {
      AppLanguage.en: 'Prepared by',
      AppLanguage.om: 'Kan qopheesse',
      AppLanguage.am: 'ያዘጋጀው',
    },
    'creditReceivedBy': {
      AppLanguage.en: 'Received by (institution)',
      AppLanguage.om: 'Kan fudhate (dhaabbata)',
      AppLanguage.am: 'የተቀበለው (ተቋም)',
    },
    'creditAddInstitution': {
      AppLanguage.en: 'Add institution',
      AppLanguage.om: 'Dhaabbata dabali',
      AppLanguage.am: 'ተቋም ጨምር',
    },
    'creditEditDetails': {
      AppLanguage.en: 'Edit details',
      AppLanguage.om: 'Odeeffannoo gulaali',
      AppLanguage.am: 'ዝርዝሩን አስተካክል',
    },
    'creditAnyPlate': {
      AppLanguage.en: 'Any car of the institution',
      AppLanguage.om: 'Konkolaataa dhaabbatichaa kamiyyuu',
      AppLanguage.am: 'የተቋሙ ማንኛውም መኪና',
    },
    'creditPlates': {
      AppLanguage.en: 'Plates',
      AppLanguage.om: 'Lakkoofsota gabatee',
      AppLanguage.am: 'ሰሌዳዎች',
    },
    'creditNoCoupons': {
      AppLanguage.en: 'No coupon book yet: add one to settle cars.',
      AppLanguage.om: 'Ammaaf kitaabni kuupoonii hin jiru: konkolaattota xumuruuf tokko dabali.',
      AppLanguage.am: 'እስካሁን የኩፖን ደብተር የለም፤ መኪኖችን ለማጠናቀቅ አንዱን ይጨምሩ።',
    },
    'creditCouponBooks': {
      AppLanguage.en: 'Coupon books',
      AppLanguage.om: 'Kitaabota kuupoonii',
      AppLanguage.am: 'የኩፖን ደብተሮች',
    },
    'creditPricesTitle': {
      AppLanguage.en: 'Credit prices',
      AppLanguage.om: 'Gatii liqii',
      AppLanguage.am: 'የዱቤ ዋጋዎች',
    },
    'creditPricesHelp': {
      AppLanguage.en: 'This institution\'s own price per service and car type (below or above the normal price). \'—\' = not offered on credit.',
      AppLanguage.om: 'Gatii dhaabbata kanaa tajaajilaa fi gosa konkolaataa tokkoon tokkoon (gatii idilee gadi ykn ol). \'—\' = liqiidhaan hin kennamu.',
      AppLanguage.am: 'የዚህ ተቋም የራሱ ዋጋ በአገልግሎትና በመኪና አይነት (ከመደበኛው ዋጋ በታች ወይም በላይ)። \'—\' = በዱቤ አይሰጥም።',
    },
    'creditNormalShort': {
      AppLanguage.en: 'normal',
      AppLanguage.om: 'idilee',
      AppLanguage.am: 'መደበኛ',
    },
    'creditNormalPrice': {
      AppLanguage.en: 'Normal price',
      AppLanguage.om: 'Gatii idilee',
      AppLanguage.am: 'መደበኛ ዋጋ',
    },
    'creditSetPrice': {
      AppLanguage.en: 'Set credit price',
      AppLanguage.om: 'Gatii liqii kaa\'i',
      AppLanguage.am: 'የዱቤ ዋጋ አስቀምጥ',
    },
    'creditPriceDialogHelp': {
      AppLanguage.en: 'Leave a box empty if this service is not offered on credit for that car type.',
      AppLanguage.om: 'Tajaajilli kun gosa konkolaataa sanaaf liqiidhaan yoo hin kennamne saanduqa duwwaa dhiisi.',
      AppLanguage.am: 'ይህ አገልግሎት ለዚያ የመኪና አይነት በዱቤ ካልተሰጠ ሳጥኑን ባዶ ይተዉት።',
    },
    'creditCopyNormalPrices': {
      AppLanguage.en: 'Copy the normal prices',
      AppLanguage.om: 'Gatii idilee garagalchi',
      AppLanguage.am: 'መደበኛ ዋጋዎችን ቅዳ',
    },
    'creditInstitutionName': {
      AppLanguage.en: 'Institution name',
      AppLanguage.om: 'Maqaa dhaabbataa',
      AppLanguage.am: 'የተቋሙ ስም',
    },
    'creditContactPerson': {
      AppLanguage.en: 'Contact person',
      AppLanguage.om: 'Nama quunnamtii',
      AppLanguage.am: 'የሚገናኙት ሰው',
    },
    'creditTerms': {
      AppLanguage.en: 'Payment terms',
      AppLanguage.om: 'Haala kaffaltii',
      AppLanguage.am: 'የክፍያ ሁኔታ',
    },
    'creditTermsHint': {
      AppLanguage.en: 'e.g. End of month',
      AppLanguage.om: 'fkn. Dhuma ji\'aa',
      AppLanguage.am: 'ለምሳሌ፡ የወሩ መጨረሻ',
    },
    'creditPlatesHint': {
      AppLanguage.en: 'One plate per line. Empty: any car.',
      AppLanguage.om: 'Sararaa tokkotti gabatee tokko. Duwwaa: konkolaataa kamiyyuu.',
      AppLanguage.am: 'በአንድ መስመር አንድ ሰሌዳ። ባዶ፡ ማንኛውም መኪና።',
    },
    'creditCouponBooksHint': {
      AppLanguage.en: 'From–to, one per line, e.g. 1-100',
      AppLanguage.om: 'Irraa–hanga, sararaa tokkotti, fkn. 1-100',
      AppLanguage.am: 'ከ–እስከ፣ በአንድ መስመር፣ ለምሳሌ 1-100',
    },
    'creditCouponRangeInvalid': {
      AppLanguage.en: 'Coupon book not valid',
      AppLanguage.om: 'Kitaabni kuupoonii sirrii miti',
      AppLanguage.am: 'የኩፖን ደብተሩ ትክክል አይደለም',
    },
    'creditNeedsName': {
      AppLanguage.en: 'Write the institution\'s name.',
      AppLanguage.om: 'Maqaa dhaabbataa barreessi.',
      AppLanguage.am: 'የተቋሙን ስም ይጻፉ።',
    },
    'creditAdminOnly': {
      AppLanguage.en: 'Only the Admin changes credit institutions.',
      AppLanguage.om: 'Dhaabbilee liqii kan jijjiiru Admin qofa.',
      AppLanguage.am: 'የዱቤ ተቋማትን የሚቀይረው አስተዳዳሪው ብቻ ነው።',
    },
    'creditCarsInPeriod': {
      AppLanguage.en: 'Credit cars',
      AppLanguage.om: 'Konkolaattota liqii',
      AppLanguage.am: 'የዱቤ መኪኖች',
    },
    'creditTotalOwedAll': {
      AppLanguage.en: 'Total owed (all institutions)',
      AppLanguage.om: 'Waliigala kan irra jiru (dhaabbilee hunda)',
      AppLanguage.am: 'ጠቅላላ እዳ (ሁሉም ተቋማት)',
    },
    'creditExportAll': {
      AppLanguage.en: 'Export all',
      AppLanguage.om: 'Hunda baasi',
      AppLanguage.am: 'ሁሉንም ላክ',
    },
    'creditExport': {
      AppLanguage.en: 'Export',
      AppLanguage.om: 'Baasi',
      AppLanguage.am: 'ላክ',
    },
    'creditPrintBill': {
      AppLanguage.en: 'Print bill',
      AppLanguage.om: 'Bilii maxxansi',
      AppLanguage.am: 'ደረሰኝ አትም',
    },
    'creditBillTitle': {
      AppLanguage.en: 'Bill – credit car wash',
      AppLanguage.om: 'Bilii – dhiqannaa konkolaataa liqii',
      AppLanguage.am: 'ደረሰኝ – የዱቤ መኪና እጥበት',
    },
    'creditPeriodToday': {
      AppLanguage.en: 'Today',
      AppLanguage.om: 'Har\'a',
      AppLanguage.am: 'ዛሬ',
    },
    'creditPeriodThisMonth': {
      AppLanguage.en: 'This month',
      AppLanguage.om: 'Ji\'a kana',
      AppLanguage.am: 'ይህ ወር',
    },
    'creditPeriodLastMonth': {
      AppLanguage.en: 'Last month',
      AppLanguage.om: 'Ji\'a darbe',
      AppLanguage.am: 'ያለፈው ወር',
    },
    'creditPeriodCustom': {
      AppLanguage.en: 'Pick dates',
      AppLanguage.om: 'Guyyaa filadhu',
      AppLanguage.am: 'ቀናት ምረጥ',
    },
    'creditNoCarsInPeriod': {
      AppLanguage.en: 'No credit cars in this period.',
      AppLanguage.om: 'Yeroo kana keessa konkolaataan liqii hin jiru.',
      AppLanguage.am: 'በዚህ ጊዜ ውስጥ የዱቤ መኪና የለም።',
    },
    'creditDesk': {
      AppLanguage.en: 'Desk',
      AppLanguage.om: 'Deeskii',
      AppLanguage.am: 'ዴስክ',
    },
    'creditPaymentsInPeriod': {
      AppLanguage.en: 'Payments in this period',
      AppLanguage.om: 'Kaffaltii yeroo kanaa',
      AppLanguage.am: 'በዚህ ጊዜ የተከፈሉ',
    },
    'creditNewShort': {
      AppLanguage.en: 'new',
      AppLanguage.om: 'haaraa',
      AppLanguage.am: 'አዲስ',
    },
    'creditPackageLabel': {
      AppLanguage.en: 'PACKAGE',
      AppLanguage.om: 'PAAKEEJII',
      AppLanguage.am: 'ፓኬጅ',
    },
    'creditNoPackagesForType': {
      AppLanguage.en: 'This institution has no credit price for a package on this car type. The Admin sets it.',
      AppLanguage.om: 'Dhaabbanni kun gosa konkolaataa kanaaf gatii liqii paakeejii hin qabu. Admin ni kaa\'a.',
      AppLanguage.am: 'ይህ ተቋም ለዚህ የመኪና አይነት የፓኬጅ የዱቤ ዋጋ የለውም። አስተዳዳሪው ያስቀምጣል።',
    },
    'creditStationOnly': {
      AppLanguage.en: 'Credit cars are washed at the station only (Bay 1 or Bay 2).',
      AppLanguage.om: 'Konkolaattonni liqii buufata qofatti dhiqamu (Iddoo 1 ykn Iddoo 2).',
      AppLanguage.am: 'የዱቤ መኪኖች የሚታጠቡት በጣቢያው ብቻ ነው (ቤይ 1 ወይም ቤይ 2)።',
    },
    'sectionMoney': {
      AppLanguage.en: 'Money',
      AppLanguage.om: 'Maallaqa',
      AppLanguage.am: 'ገንዘብ',
    },
    'sectionStaff': {
      AppLanguage.en: 'Staff',
      AppLanguage.om: 'Hojjettoota',
      AppLanguage.am: 'ሰራተኞች',
    },
    'sectionStockPrices': {
      AppLanguage.en: 'Stock & prices',
      AppLanguage.om: 'Kuusaa fi gatii',
      AppLanguage.am: 'ክምችት እና ዋጋ',
    },
    'sectionCustomersCredit': {
      AppLanguage.en: 'Customers & credit',
      AppLanguage.om: 'Maamiltoota fi liqii',
      AppLanguage.am: 'ደንበኞች እና ዱቤ',
    },
    'sectionHistory': {
      AppLanguage.en: 'History',
      AppLanguage.om: 'Seenaa',
      AppLanguage.am: 'ታሪክ',
    },
    'historyKindsHint': {
      AppLanguage.en: 'Cars, carpets, shop, shower, credit',
      AppLanguage.om: 'Konkolaataa, kaarpeetii, suuqii, shaawarii, liqii',
      AppLanguage.am: 'መኪና፣ ምንጣፍ፣ ሱቅ፣ ሻወር፣ ዱቤ',
    },
    'tabReports': {
      AppLanguage.en: 'Reports',
      AppLanguage.om: 'Gabaasa',
      AppLanguage.am: 'ሪፖርቶች',
    },
    'tabPettyCash': {
      AppLanguage.en: 'Petty cash',
      AppLanguage.om: 'Baasii xixiqqaa',
      AppLanguage.am: 'አነስተኛ ወጪ',
    },
    'tabStaffCommission': {
      AppLanguage.en: 'Staff & commission',
      AppLanguage.om: 'Hojjettoota fi komishinii',
      AppLanguage.am: 'ሰራተኞች እና ኮሚሽን',
    },
    'tabMonthlyPayroll': {
      AppLanguage.en: 'Monthly payroll',
      AppLanguage.om: 'Mindaa ji\'aa',
      AppLanguage.am: 'ወርሃዊ ደመወዝ',
    },
    'tabPricesRecipes': {
      AppLanguage.en: 'Prices & recipes',
      AppLanguage.om: 'Gatii fi hammaa fayyadamaa',
      AppLanguage.am: 'ዋጋ እና የአቅርቦት አጠቃቀም',
    },
    'tabStore': {
      AppLanguage.en: 'Store',
      AppLanguage.om: 'Kuusaa',
      AppLanguage.am: 'መጋዘን',
    },
    'tabShowerShop': {
      AppLanguage.en: 'Shower & shop',
      AppLanguage.om: 'Shaawarii fi suuqii',
      AppLanguage.am: 'ሻወር እና ሱቅ',
    },
    'tabReviews': {
      AppLanguage.en: 'Reviews',
      AppLanguage.om: 'Yaada maamiltootaa',
      AppLanguage.am: 'የደንበኛ አስተያየቶች',
    },
    'tabHotlineSms': {
      AppLanguage.en: 'Hotline & SMS',
      AppLanguage.om: 'Bilbila fi SMS',
      AppLanguage.am: 'የስልክ መስመር እና ኤስኤምኤስ',
    },
    'tabTiktokReels': {
      AppLanguage.en: 'TikTok reels',
      AppLanguage.om: 'Viidiyoo TikTok',
      AppLanguage.am: 'የቲክቶክ ቪዲዮዎች',
    },
    'creditOpenAccounts': {
      AppLanguage.en: 'Open credit accounts',
      AppLanguage.om: 'Herrega liqii bani',
      AppLanguage.am: 'የዱቤ ሂሳቦችን ክፈት',
    },
    'creditWaitingCoupon': {
      AppLanguage.en: 'Waiting for coupon',
      AppLanguage.om: 'Kuupoonii eeggachaa',
      AppLanguage.am: 'ኩፖን በመጠበቅ ላይ',
    },
    'shopHistoryTitle': {
      AppLanguage.en: 'Shop sales history',
      AppLanguage.om: 'Seenaa gurgurtaa suuqii',
      AppLanguage.am: 'የሱቅ ሽያጭ ታሪክ',
    },
    'showerHistoryTitle': {
      AppLanguage.en: 'Shower history',
      AppLanguage.om: 'Seenaa shaawarii',
      AppLanguage.am: 'የሻወር ታሪክ',
    },
    'previewOpenHint': {
      AppLanguage.en: 'Pick a line to open it, or tap the tile again.',
      AppLanguage.om: 'Sarara tokko filadhu banuuf, ykn kaardii irra deebiin tuqi.',
      AppLanguage.am: 'ለመክፈት አንዱን መስመር ይምረጡ፣ ወይም ካርዱን እንደገና ይንኩ።',
    },
    'pvMoneyReports': {
      AppLanguage.en: 'Closing & financial reports, Accountant hub, refund a car, P&L statement, missed cars',
      AppLanguage.om: 'Gabaasa cufiinsaa fi faayinaansii, giddugala Herregaa, maallaqa konkolaataa deebisuu, ibsa bu\'aa fi kasaaraa, konkolaattota irraanfataman',
      AppLanguage.am: 'የመዝጊያ እና የፋይናንስ ሪፖርቶች፣ የሂሳብ ሹም ማዕከል፣ የመኪና ገንዘብ ተመላሽ፣ የትርፍ እና ኪሳራ መግለጫ፣ ያመለጡ መኪኖች',
    },
    'pvMoneyPayments': {
      AppLanguage.en: 'Desk floats, bank accounts & VAT, payments to confirm, bank SMS & receipts check',
      AppLanguage.om: 'Maallaqa qophii deeskii, herrega baankii fi VAT, kaffaltii mirkaneessuu, SMS baankii fi ragaa kaffaltii',
      AppLanguage.am: 'የዴስክ መጠባበቂያ ገንዘብ፣ የባንክ ሂሳቦች እና ቫት፣ የሚረጋገጡ ክፍያዎች፣ የባንክ ኤስኤምኤስ እና ደረሰኝ ማረጋገጫ',
    },
    'pvMoneyPetty': {
      AppLanguage.en: 'Petty cash expenses of the chosen period',
      AppLanguage.om: 'Baasii xixiqqaa yeroo filatame',
      AppLanguage.am: 'የተመረጠው ጊዜ አነስተኛ ወጪዎች',
    },
    'pvMoneyDeleted': {
      AppLanguage.en: 'Records the Super Admin deleted, with the reason',
      AppLanguage.om: 'Galmeewwan Super Admin haqe, sababa isaanii waliin',
      AppLanguage.am: 'ሱፐር አድሚን የሰረዛቸው መዝገቦች ከምክንያታቸው ጋር',
    },
    'pvTeamStaff': {
      AppLanguage.en: 'Staff payroll, staff PINs, washer commission hub, staff attendance',
      AppLanguage.om: 'Mindaa hojjettootaa, PIN hojjettootaa, giddugala komishinii dhiqaatotaa, argama hojjettootaa',
      AppLanguage.am: 'የሰራተኞች ደመወዝ፣ የሰራተኞች ፒን፣ የአጣቢዎች ኮሚሽን ማዕከል፣ የሰራተኞች መገኘት',
    },
    'pvTeamPayroll': {
      AppLanguage.en: 'Monthly expenses, washer shares, payroll of all staff',
      AppLanguage.om: 'Baasii ji\'aa, qooda dhiqaatotaa, mindaa hojjettoota hundaa',
      AppLanguage.am: 'ወርሃዊ ወጪዎች፣ የአጣቢዎች ድርሻ፣ የሁሉም ሰራተኞች ደመወዝ',
    },
    'pvCatalogPrices': {
      AppLanguage.en: 'Pricing & inventory editor, shop items & prices, supplies used per service',
      AppLanguage.om: 'Gulaalaa gatii fi kuusaa, meeshaalee suuqii fi gatii, meeshaa tajaajila tokkoon fayyadamu',
      AppLanguage.am: 'የዋጋ እና የክምችት ማስተካከያ፣ የሱቅ እቃዎች እና ዋጋ፣ በአገልግሎት የሚውሉ አቅርቦቶች',
    },
    'pvCatalogStore': {
      AppLanguage.en: 'Stock purchases, write-off requests, storekeeper closings',
      AppLanguage.om: 'Bittaa kuusaa, gaaffii haquu, cufiinsa kuusaa eegduu',
      AppLanguage.am: 'የክምችት ግዢዎች፣ የመሰረዝ ጥያቄዎች፣ የመጋዘን ሰራተኛ መዝጊያዎች',
    },
    'pvCatalogShowerShop': {
      AppLanguage.en: 'Shower batches, shop stock',
      AppLanguage.om: 'Garee shaawarii, kuusaa suuqii',
      AppLanguage.am: 'የሻወር ጥቅሎች፣ የሱቅ ክምችት',
    },
    'pvCustomersCredit': {
      AppLanguage.en: 'Institutions, amount owed, new credit cars, bills & payments',
      AppLanguage.om: 'Dhaabbilee, maallaqa liqii, konkolaattota liqii haaraa, biilii fi kaffaltii',
      AppLanguage.am: 'ተቋማት፣ ያለባቸው ዕዳ፣ አዲስ የዱቤ መኪኖች፣ ደረሰኞች እና ክፍያዎች',
    },
    'pvCustomersReviews': {
      AppLanguage.en: 'Customer reviews waiting for approval',
      AppLanguage.om: 'Yaada maamiltootaa mirkaneessa eeggatu',
      AppLanguage.am: 'ማረጋገጫ የሚጠብቁ የደንበኛ አስተያየቶች',
    },
    'pvCustomersHotline': {
      AppLanguage.en: 'Hotline and SMS numbers',
      AppLanguage.om: 'Lakkoofsa bilbilaa fi SMS',
      AppLanguage.am: 'የስልክ መስመር እና የኤስኤምኤስ ቁጥሮች',
    },
    'pvCustomersReels': {
      AppLanguage.en: 'TikTok videos on the welcome screen',
      AppLanguage.om: 'Viidiyoo TikTok fuula simannaa irratti',
      AppLanguage.am: 'በእንኳን ደህና መጡ ገጽ ላይ ያሉ የቲክቶክ ቪዲዮዎች',
    },
    'pvHistoryCars': {
      AppLanguage.en: 'All car washes, search by plate',
      AppLanguage.om: 'Dhiqaa konkolaataa hunda, lakkoofsa gabateetiin barbaadi',
      AppLanguage.am: 'ሁሉም የመኪና እጥበቶች፣ በሰሌዳ ቁጥር ይፈልጉ',
    },
    'pvHistoryCarpets': {
      AppLanguage.en: 'All carpet washes',
      AppLanguage.om: 'Dhiqaa kaarpeetii hunda',
      AppLanguage.am: 'ሁሉም የምንጣፍ እጥበቶች',
    },
    'pvHistoryShop': {
      AppLanguage.en: 'Shop sales of the chosen period',
      AppLanguage.om: 'Gurgurtaa suuqii yeroo filatame',
      AppLanguage.am: 'የተመረጠው ጊዜ የሱቅ ሽያጮች',
    },
    'pvHistoryShower': {
      AppLanguage.en: 'Shower entries of the chosen period',
      AppLanguage.om: 'Galmee shaawarii yeroo filatame',
      AppLanguage.am: 'የተመረጠው ጊዜ የሻወር መዝገቦች',
    },
    'pvHistoryCredit': {
      AppLanguage.en: 'Institution cars with coupon and amount',
      AppLanguage.om: 'Konkolaattota dhaabbilee kuupoonii fi maallaqa waliin',
      AppLanguage.am: 'የተቋማት መኪኖች ከኩፖን እና ከገንዘብ መጠን ጋር',
    },
    'loyaltyLevelNone': {
      AppLanguage.en: 'No level yet',
      AppLanguage.om: 'Sadarkaa hin qabu',
      AppLanguage.am: 'ደረጃ የለም',
    },
    'loyaltyLevelSilver': {
      AppLanguage.en: 'Silver',
      AppLanguage.om: 'Silver',
      AppLanguage.am: 'ሲልቨር',
    },
    'loyaltyLevelGold': {
      AppLanguage.en: 'Gold',
      AppLanguage.om: 'Gold',
      AppLanguage.am: 'ጎልድ',
    },
    'loyaltyLevelPlatinum': {
      AppLanguage.en: 'Platinum',
      AppLanguage.om: 'Platinum',
      AppLanguage.am: 'ፕላቲኒየም',
    },
    'loyaltyPeriodWeeks': {
      AppLanguage.en: '{n} weeks',
      AppLanguage.om: 'torban {n}',
      AppLanguage.am: '{n} ሳምንት',
    },
    'loyaltyPeriodDays': {
      AppLanguage.en: '{n} days',
      AppLanguage.om: 'guyyaa {n}',
      AppLanguage.am: '{n} ቀን',
    },
    'loyaltySmsLevelUp': {
      AppLanguage.en: 'BISHE Car Wash: Congratulations! Your car {plate} is now {level}. You get {pct}% off every wash. Wash at least once every {period} to keep it. Wash more, get more discount!',
      AppLanguage.om: 'BISHE Car Wash: Baga gammaddan! Konkolaataan keessan {plate} amma sadarkaa {level} irra ga\'eera. Dhiqaa hunda irratti hir\'isa {pct}% argattu. Sadarkaa kana eeguuf yoo xiqqaate {period} keessatti al tokko dhiqadhaa. Baay\'ee dhiqadhaa, hir\'isa caalu argadhaa!',
      AppLanguage.am: 'BISHE Car Wash: እንኳን ደስ አለዎት! መኪናዎ {plate} አሁን {level} ደረጃ ላይ ደርሷል። በእያንዳንዱ እጥበት {pct}% ቅናሽ ያገኛሉ። ደረጃውን ለማቆየት ቢያንስ በ{period} አንድ ጊዜ ያሳጥቡ።',
    },
    'loyaltySmsPlatinum': {
      AppLanguage.en: 'BISHE Car Wash: Congratulations! Your car {plate} is now {level}, our highest level. You get {pct}% off every wash. Wash at least once every {period} to keep it. Thank you for your loyalty!',
      AppLanguage.om: 'BISHE Car Wash: Baga gammaddan! Konkolaataan keessan {plate} amma sadarkaa keenya isa olaanaa {level} irra ga\'eera. Dhiqaa hunda irratti hir\'isa {pct}% argattu. Sadarkaa kana eeguuf yoo xiqqaate {period} keessatti al tokko dhiqadhaa. Amanamummaa keessaniif galatoomaa!',
      AppLanguage.am: 'BISHE Car Wash: እንኳን ደስ አለዎት! መኪናዎ {plate} አሁን ከፍተኛው {level} ደረጃ ላይ ደርሷል። በእያንዳንዱ እጥበት {pct}% ቅናሽ ያገኛሉ። ደረጃውን ለማቆየት ቢያንስ በ{period} አንድ ጊዜ ያሳጥቡ። ስለ ታማኝነትዎ እናመሰግናለን!',
    },
    'loyaltyTitle': {
      AppLanguage.en: 'Loyalty',
      AppLanguage.om: 'Amanamummaa',
      AppLanguage.am: 'ታማኝነት',
    },
    'loyaltyDiscountThisWash': {
      AppLanguage.en: '{pct}% off this wash',
      AppLanguage.om: 'Dhiqaa kana irratti hir\'isa {pct}%',
      AppLanguage.am: 'በዚህ እጥበት {pct}% ቅናሽ',
    },
    'loyaltyNoDiscountThisWash': {
      AppLanguage.en: 'No loyalty discount on this wash',
      AppLanguage.om: 'Dhiqaa kana irratti hir\'isni amanamummaa hin jiru',
      AppLanguage.am: 'በዚህ እጥበት የታማኝነት ቅናሽ የለም',
    },
    'loyaltyDroppedNote': {
      AppLanguage.en: 'Away {days} days: was {from}, charged as {to}',
      AppLanguage.om: 'Guyyaa {days} hafe: {from} ture, akka {to}tti kaffala',
      AppLanguage.am: '{days} ቀን ቀርቷል፦ {from} ነበር፣ እንደ {to} ይከፍላል',
    },
    'loyaltyToNext': {
      AppLanguage.en: '{washes} more washes or {money} to {level}',
      AppLanguage.om: '{level} ga\'uuf dhiqaa {washes} ykn {money} dabalataa',
      AppLanguage.am: 'ወደ {level} ለመድረስ {washes} ተጨማሪ እጥበት ወይም {money}',
    },
    'loyaltyKeepUntil': {
      AppLanguage.en: 'Wash before {date} to keep {level}',
      AppLanguage.om: '{level} eeguuf {date} dura dhiqadhaa',
      AppLanguage.am: '{level}ን ለማቆየት ከ{date} በፊት ያሳጥቡ',
    },
    'loyaltyPriceLine': {
      AppLanguage.en: 'Price {from} → {to} with the loyalty discount',
      AppLanguage.om: 'Gatii {from} → {to} hir\'isa amanamummaatiin',
      AppLanguage.am: 'ዋጋ {from} → {to} በታማኝነት ቅናሽ',
    },
    'loyaltyReceiptLine': {
      AppLanguage.en: 'Loyalty discount ({level} {pct}%)',
      AppLanguage.om: 'Hir\'isa amanamummaa ({level} {pct}%)',
      AppLanguage.am: 'የታማኝነት ቅናሽ ({level} {pct}%)',
    },
    'loyaltyLevelUpTitle': {
      AppLanguage.en: '{plate} reached {level}!',
      AppLanguage.om: '{plate} sadarkaa {level} ga\'e!',
      AppLanguage.am: '{plate} {level} ደረጃ ደረሰ!',
    },
    'loyaltyLevelUpBody': {
      AppLanguage.en: 'Send the congratulations SMS to the customer?',
      AppLanguage.om: 'Ergaa SMS baga gammaddan maamilaaf erguu?',
      AppLanguage.am: 'የእንኳን ደስ አለዎት ኤስኤምኤስ ለደንበኛው ይላክ?',
    },
    'loyaltySendSms': {
      AppLanguage.en: 'Send SMS',
      AppLanguage.om: 'SMS ergi',
      AppLanguage.am: 'ኤስኤምኤስ ላክ',
    },
    'loyaltyLater': {
      AppLanguage.en: 'Not now',
      AppLanguage.om: 'Amma miti',
      AppLanguage.am: 'አሁን አይደለም',
    },
    'loyaltyNoPhone': {
      AppLanguage.en: 'No phone number on this car. The SMS text was copied.',
      AppLanguage.om: 'Lakkoofsi bilbilaa hin jiru. Barreeffamni SMS garagalfameera.',
      AppLanguage.am: 'ስልክ ቁጥር የለም። የኤስኤምኤስ ጽሑፉ ተቀድቷል።',
    },
    'loyaltySettingsTitle': {
      AppLanguage.en: 'Loyalty levels',
      AppLanguage.om: 'Sadarkaa amanamummaa',
      AppLanguage.am: 'የታማኝነት ደረጃዎች',
    },
    'loyaltySettingsHint': {
      AppLanguage.en: 'A car reaches a level at the number of washes OR the money paid, whichever comes first. It drops one level for every period without a wash and must earn the higher levels again.',
      AppLanguage.om: 'Konkolaataan lakkoofsa dhiqaa YKN maallaqa kaffale, kan dursee ga\'een sadarkaa ga\'a. Yeroo dhiqaa malee darbe hundaaf sadarkaa tokko gad bu\'ee sadarkaa olaanaa irra deebiin argachuu qaba.',
      AppLanguage.am: 'መኪና በእጥበት ብዛት ወይም በከፈለው ገንዘብ፣ በቀደመው፣ ደረጃ ይደርሳል። ያለ እጥበት ለሚያልፍ ለእያንዳንዱ ጊዜ አንድ ደረጃ ይወርዳል፤ ከፍተኛ ደረጃዎችን እንደገና ማግኘት አለበት።',
    },
    'loyaltyEnabled': {
      AppLanguage.en: 'Loyalty discounts on',
      AppLanguage.om: 'Hir\'isni amanamummaa hojii irra jira',
      AppLanguage.am: 'የታማኝነት ቅናሽ በርቷል',
    },
    'loyaltyColLevel': {
      AppLanguage.en: 'Level',
      AppLanguage.om: 'Sadarkaa',
      AppLanguage.am: 'ደረጃ',
    },
    'loyaltyColWashes': {
      AppLanguage.en: 'Washes',
      AppLanguage.om: 'Dhiqaa',
      AppLanguage.am: 'እጥበት',
    },
    'loyaltyColMoney': {
      AppLanguage.en: 'or money (ETB)',
      AppLanguage.om: 'ykn maallaqa (ETB)',
      AppLanguage.am: 'ወይም ገንዘብ (ብር)',
    },
    'loyaltyColPercent': {
      AppLanguage.en: 'Discount %',
      AppLanguage.om: 'Hir\'isa %',
      AppLanguage.am: 'ቅናሽ %',
    },
    'loyaltyKeepDaysLabel': {
      AppLanguage.en: 'Days without a wash before dropping one level',
      AppLanguage.om: 'Guyyoota dhiqaa malee sadarkaa tokko gad bu\'uun dura',
      AppLanguage.am: 'አንድ ደረጃ ከመውረዱ በፊት ያለ እጥበት ቀናት',
    },
    'loyaltySaved': {
      AppLanguage.en: 'Loyalty rules saved',
      AppLanguage.om: 'Seerri amanamummaa olkaa\'ameera',
      AppLanguage.am: 'የታማኝነት ደንቦች ተቀምጠዋል',
    },
    'loyaltySuperAdminOnly': {
      AppLanguage.en: 'Only the Super Admin can change the loyalty rules.',
      AppLanguage.om: 'Seera amanamummaa Super Admin qofatu jijjiiruu danda\'a.',
      AppLanguage.am: 'የታማኝነት ደንቦችን መቀየር የሚችለው ሱፐር አድሚን ብቻ ነው።',
    },
    'loyaltyRulePositive': {
      AppLanguage.en: 'Washes, money and days must be above zero.',
      AppLanguage.om: 'Dhiqaan, maallaqni fi guyyoonni zeeroo ol ta\'uu qabu.',
      AppLanguage.am: 'እጥበት፣ ገንዘብ እና ቀናት ከዜሮ በላይ መሆን አለባቸው።',
    },
    'loyaltyRulePercent': {
      AppLanguage.en: 'A discount must be between 0 and 90%.',
      AppLanguage.om: 'Hir\'isni 0 fi 90% gidduu ta\'uu qaba.',
      AppLanguage.am: 'ቅናሽ ከ0 እስከ 90% መሆን አለበት።',
    },
    'loyaltyRuleOrder': {
      AppLanguage.en: 'Gold must need at least as much as Silver, and Platinum at least as much as Gold (also the discount).',
      AppLanguage.om: 'Gold hanga Silver yoo xiqqaate barbaachisuu qaba, Platinum immoo hanga Gold (hir\'isnis akkasuma).',
      AppLanguage.am: 'ጎልድ ቢያንስ እንደ ሲልቨር፣ ፕላቲኒየም ቢያንስ እንደ ጎልድ መጠየቅ አለበት (ቅናሹም እንዲሁ)።',
    },
    'tabLoyalty': {
      AppLanguage.en: 'Loyalty',
      AppLanguage.om: 'Amanamummaa',
      AppLanguage.am: 'ታማኝነት',
    },
    'pvCustomersLoyalty': {
      AppLanguage.en: 'Silver, Gold and Platinum rules and discounts',
      AppLanguage.om: 'Seera fi hir\'isa Silver, Gold fi Platinum',
      AppLanguage.am: 'የሲልቨር፣ ጎልድ እና ፕላቲኒየም ደንቦች እና ቅናሾች',
    },
    'loyaltyReportTitle': {
      AppLanguage.en: 'Loyalty discounts',
      AppLanguage.om: 'Hir\'isa amanamummaa',
      AppLanguage.am: 'የታማኝነት ቅናሾች',
    },
    'loyaltyDiscountsGiven': {
      AppLanguage.en: 'Discounts given',
      AppLanguage.om: 'Hir\'isa kenname',
      AppLanguage.am: 'የተሰጠ ቅናሽ',
    },
    'loyaltyDiscountedWashes': {
      AppLanguage.en: 'washes with a discount',
      AppLanguage.om: 'dhiqaa hir\'isa qabu',
      AppLanguage.am: 'ቅናሽ ያገኙ እጥበቶች',
    },
    'loyaltyPerDay': {
      AppLanguage.en: 'Per day',
      AppLanguage.om: 'Guyyaatti',
      AppLanguage.am: 'በቀን',
    },
    'loyaltyRegularCars': {
      AppLanguage.en: 'Regular cars',
      AppLanguage.om: 'Konkolaattota yeroo hunda dhufan',
      AppLanguage.am: 'ቋሚ መኪኖች',
    },
    'loyaltyRegularCarsHint': {
      AppLanguage.en: 'Level at their last visit (washes loaded on this device)',
      AppLanguage.om: 'Sadarkaa yeroo dhuma dhufanii (dhiqaa meeshaa kana irra jiru)',
      AppLanguage.am: 'በመጨረሻ ጉብኝታቸው ያላቸው ደረጃ (በዚህ መሣሪያ ላይ ካሉ እጥበቶች)',
    },
    'loyaltyNoCarsYet': {
      AppLanguage.en: 'No car has reached a level yet.',
      AppLanguage.om: 'Ammaaf konkolaataan sadarkaa ga\'e hin jiru.',
      AppLanguage.am: 'እስካሁን ደረጃ የደረሰ መኪና የለም።',
    },
    'loyaltyCustomerTitle': {
      AppLanguage.en: 'Your car\'s loyalty level',
      AppLanguage.om: 'Sadarkaa amanamummaa konkolaataa keessanii',
      AppLanguage.am: 'የመኪናዎ የታማኝነት ደረጃ',
    },
    'loyaltyPlateHint': {
      AppLanguage.en: 'Plate number',
      AppLanguage.om: 'Lakkoofsa gabatee',
      AppLanguage.am: 'የሰሌዳ ቁጥር',
    },
    'loyaltyCheck': {
      AppLanguage.en: 'Check',
      AppLanguage.om: 'Ilaali',
      AppLanguage.am: 'ይመልከቱ',
    },
    'loyaltyNotAvailable': {
      AppLanguage.en: 'Could not check right now. Please try again.',
      AppLanguage.om: 'Amma ilaaluun hin danda\'amne. Irra deebi\'aa yaalaa.',
      AppLanguage.am: 'አሁን ማየት አልተቻለም። እባክዎ እንደገና ይሞክሩ።',
    },
    'loyaltyCustomerDiscount': {
      AppLanguage.en: 'You get {pct}% off your next wash.',
      AppLanguage.om: 'Dhiqaa itti aanu irratti hir\'isa {pct}% argattu.',
      AppLanguage.am: 'በሚቀጥለው እጥበት {pct}% ቅናሽ ያገኛሉ።',
    },
    'loyaltyCustomerNoDiscount': {
      AppLanguage.en: 'No discount yet: keep washing to reach Silver.',
      AppLanguage.om: 'Ammaaf hir\'isni hin jiru: Silver ga\'uuf dhiqachuu itti fufaa.',
      AppLanguage.am: 'እስካሁን ቅናሽ የለም፦ ሲልቨር ለመድረስ ማሳጠብዎን ይቀጥሉ።',
    },
    'loyaltyHowItWorks': {
      AppLanguage.en: 'Silver after {s} washes ({sp}% off), Gold after {g} ({gp}%), Platinum after {p} ({pp}%). Or by the money you pay, whichever comes first.',
      AppLanguage.om: 'Silver dhiqaa {s} booda (hir\'isa {sp}%), Gold {g} booda ({gp}%), Platinum {p} booda ({pp}%). Ykn maallaqa kaffaltaniin, kan dursee ga\'e.',
      AppLanguage.am: 'ሲልቨር ከ{s} እጥበት በኋላ ({sp}% ቅናሽ)፣ ጎልድ ከ{g} በኋላ ({gp}%)፣ ፕላቲኒየም ከ{p} በኋላ ({pp}%)። ወይም በሚከፍሉት ገንዘብ፣ በቀደመው።',
    },
    'loyalCarsTitle': {
      AppLanguage.en: 'Loyal customers',
      AppLanguage.om: 'Maamiltoota amanamoo',
      AppLanguage.am: 'ታማኝ ደንበኞች',
    },
    'loyalCarsHint': {
      AppLanguage.en: 'Cars with a level now, highest first. Tap the arrow to refresh.',
      AppLanguage.om: 'Konkolaattota amma sadarkaa qaban, kan olaanaa dura. Haaromsuuf xiyya tuqi.',
      AppLanguage.am: 'አሁን ደረጃ ያላቸው መኪኖች፣ ከፍተኛው መጀመሪያ። ለማደስ ቀስቱን ይንኩ።',
    },
    'loyalCarsCannotLoad': {
      AppLanguage.en: 'The list could not be loaded. Check the connection and refresh.',
      AppLanguage.om: 'Tarreen fe\'amuu hin dandeenye. Walqunnamtii ilaalii haaromsi.',
      AppLanguage.am: 'ዝርዝሩ መጫን አልተቻለም። ግንኙነቱን አረጋግጠው ያድሱ።',
    },
    'loyalCarsLastWash': {
      AppLanguage.en: 'Last wash',
      AppLanguage.om: 'Dhiqaa dhumaa',
      AppLanguage.am: 'የመጨረሻ እጥበት',
    },
    'actionNotedTooltip': {
      AppLanguage.en: 'Noted: hide until something new comes in',
      AppLanguage.om: 'Hubadhameera: hanga waan haaraan dhufutti dhoksi',
      AppLanguage.am: 'ተመልክቻለሁ፦ አዲስ ነገር እስኪመጣ ደብቅ',
    },
    'closedShiftEntryLocked': {
      AppLanguage.en: 'This entry belongs to a closed shift. Only the Super Admin can change or remove it.',
      AppLanguage.om: 'Galmeen kun shiftii cufame keessa jira. Bulchaa Olaanaa qofatu jijjiiruu ykn haquu danda\'a.',
      AppLanguage.am: 'ይህ መዝገብ የተዘጋ ፈረቃ ነው። መለወጥ ወይም ማስወገድ የሚችለው ዋና አስተዳዳሪ ብቻ ነው።',
    },
    'closedShiftEditLocked': {
      AppLanguage.en: 'This paid car belongs to a closed shift. Only the admin can change it, with a reason.',
      AppLanguage.om: 'Konkolaataan kaffalame kun shiftii cufame keessa jira. Bulchaa qofatu sababa waliin jijjiiruu danda\'a.',
      AppLanguage.am: 'ይህ የተከፈለበት መኪና የተዘጋ ፈረቃ ነው። መለወጥ የሚችለው አስተዳዳሪ ብቻ ነው፣ ከምክንያት ጋር።',
    },
    'editReasonRequired': {
      AppLanguage.en: 'Reason for changing a closed shift (required)',
      AppLanguage.om: 'Sababa shiftii cufame jijjiiruuf (dirqama)',
      AppLanguage.am: 'የተዘጋ ፈረቃ ለመለወጥ ምክንያት (ግዴታ)',
    },
    // Staff sign-in (Prompt 2)
    'offlineNoSavedLogin': {
      AppLanguage.en: 'No internet. Sign in once with internet on this device before working offline.',
      AppLanguage.om: 'Interneetiin hin jiru. Offline hojjechuun dura meeshaa kanarratti yeroo tokko interneetiin seeni.',
      AppLanguage.am: 'ኢንተርኔት የለም። ከመስመር ውጭ ከመሥራትዎ በፊት በዚህ መሣሪያ ላይ አንድ ጊዜ በኢንተርኔት ይግቡ።',
    },
    'staffLoginNotLinked': {
      AppLanguage.en: 'This login is not linked to this role. Ask the admin.',
      AppLanguage.om: 'Seensi kun gahee kanaan hin walqabatu. Bulchaa gaafadhu.',
      AppLanguage.am: 'ይህ መግቢያ ከዚህ ሚና ጋር አልተገናኘም። አስተዳዳሪውን ይጠይቁ።',
    },
    'enterNewPinHint': {
      AppLanguage.en: 'Enter new 6-digit PIN',
      AppLanguage.om: 'PIN haaraa lakkoofsa 6 galchi',
      AppLanguage.am: 'አዲስ ባለ 6 አሃዝ ፒን ያስገቡ',
    },
    'staffUsernameLabel': {
      AppLanguage.en: 'Username',
      AppLanguage.om: 'Maqaa fayyadamaa',
      AppLanguage.am: 'የተጠቃሚ ስም',
    },
    'staffLoginMissing': {
      AppLanguage.en: 'This staff member has no Supabase login yet. Create it in Supabase first.',
      AppLanguage.om: 'Hojjetaan kun ammaaf seensa Supabase hin qabu. Jalqaba Supabase keessatti uumi.',
      AppLanguage.am: 'ይህ ሠራተኛ እስካሁን የSupabase መግቢያ የለውም። መጀመሪያ በSupabase ውስጥ ይፍጠሩት።',
    },
    'pinChangeFailed': {
      AppLanguage.en: 'PIN not changed. Check the internet and use 6 digits that are not easy to guess.',
      AppLanguage.om: 'PIN hin jijjiiramne. Interneetii mirkaneessi, lakkoofsa 6 salphaatti hin tilmaamamne fayyadami.',
      AppLanguage.am: 'ፒኑ አልተቀየረም። ኢንተርኔቱን ያረጋግጡ፤ በቀላሉ የማይገመቱ 6 አሃዞችን ይጠቀሙ።',
    },
    'createLoginInSupabase': {
      AppLanguage.en: 'Create the login in Supabase (Authentication -> Add user), then link it with setup_staff_profiles.sql.',
      AppLanguage.om: 'Seensa Supabase keessatti uumi (Authentication -> Add user), achiis setup_staff_profiles.sql\'n walqabsiisi.',
      AppLanguage.am: 'መግቢያውን በSupabase ውስጥ ይፍጠሩ (Authentication -> Add user)፣ ከዚያም በsetup_staff_profiles.sql ያገናኙት።',
    },
    'pinChangeApprovalTitle': {
      AppLanguage.en: 'Change PIN for',
      AppLanguage.om: 'PIN jijjiiri:',
      AppLanguage.am: 'ፒን ቀይር ለ',
    },
    'pinChangeApprovalDesc': {
      AppLanguage.en: 'New 6-digit PIN waiting for Super Admin approval',
      AppLanguage.om: 'PIN haaraan lakkoofsa 6 mirkaneessa Super Admin eegaa jira',
      AppLanguage.am: 'አዲሱ ባለ 6 አሃዝ ፒን የሱፐር አድሚን ፈቃድ እየጠበቀ ነው',
    },
    'createLoginApprovalTitle': {
      AppLanguage.en: 'Create login:',
      AppLanguage.om: 'Seensa uumi:',
      AppLanguage.am: 'መግቢያ ፍጠር፦',
    },
    'pendingQueueFull': {
      AppLanguage.en: 'Offline storage is full: new saves are NOT being kept. Connect to the internet now.',
      AppLanguage.om: 'Kuusaan offline guutameera: kuufamni haaraan HIN qabamu. Amma interneetii walqabsiisi.',
      AppLanguage.am: 'ከመስመር ውጭ ማከማቻው ሞልቷል፤ አዲስ ማስቀመጫዎች አይያዙም። አሁኑኑ ከኢንተርኔት ጋር ያገናኙ።',
    },
    'offlineLockedOut': {
      AppLanguage.en: 'Too many wrong PINs while offline. Sign in again when the internet is back.',
      AppLanguage.om: 'Offline irratti PIN dogoggoraa baay\'ee galfamee jira. Yeroo interneetiin deebi\'u irra deebi\'ii seeni.',
      AppLanguage.am: 'ከመስመር ውጭ ብዙ የተሳሳቱ ፒኖች ገብተዋል። ኢንተርኔት ሲመለስ እንደገና ይግቡ።',
    },
    'offlineModeBanner': {
      AppLanguage.en: 'Offline mode: saves will be sent when the internet is back',
      AppLanguage.om: 'Haala offline: kuufamni yeroo interneetiin deebi\'u ni ergama',
      AppLanguage.am: 'ከመስመር ውጭ፦ የተቀመጡት ኢንተርኔት ሲመለስ ይላካሉ',
    },
    'pendingSavesWaiting': {
      AppLanguage.en: 'saves waiting for internet',
      AppLanguage.om: 'kuufamoota interneetiif eegaa jiran',
      AppLanguage.am: 'ኢንተርኔት የሚጠብቁ ማስቀመጫዎች',
    },
    // App Header & Global
    'appName': {
      AppLanguage.en: 'BISHE Car Wash',
      AppLanguage.om: 'BISHE Dhiqannaa',
      AppLanguage.am: 'ቢሼ የመኪና ማጠቢያ',
    },
    'bishoftu': {
      AppLanguage.en: 'Bishoftu • Oromia, Ethiopia',
      AppLanguage.om: 'Bishoftuu • Oromiyaa, Itoophiyaa',
      AppLanguage.am: 'ቢሾፍቱ • ኦሮሚያ፣ ኢትዮጵያ',
    },
    'tagline': {
      AppLanguage.en: 'Premier Auto Care near Crater Lakes',
      AppLanguage.om: 'Tajaajila Qulqullina Konkolaataa Bishoftuu',
      AppLanguage.am: 'ምርጥ የመኪና እጥበት እና እንክብካቤ',
    },
    'customerRole': {
      AppLanguage.en: 'Customer',
      AppLanguage.om: 'Maamila',
      AppLanguage.am: 'ደንበኛ',
    },
    'cashierRole': {
      AppLanguage.en: 'Cashier Desk',
      AppLanguage.om: 'Kaashiyara (Herregduu)',
      AppLanguage.am: 'ገንዘብ ያዥ (ካሺየር)',
    },
    'managerRole': {
      AppLanguage.en: 'Operational Manager',
      AppLanguage.om: 'Maneejara Hojii (Geggeessaa)',
      AppLanguage.am: 'ኦፕሬሽን ስራ አስኪያጅ',
    },
    'storekeeperRole': {
      AppLanguage.en: 'Storekeeper Desk',
      AppLanguage.om: 'Eegaa Kuusaa & Meeshaa',
      AppLanguage.am: 'የዕቃ ግምጃ ቤት ኃላፊ',
    },
    'accountantRole': {
      AppLanguage.en: 'Accountant Hub',
      AppLanguage.om: 'Ogeessa Herregaa & Faayinaansii',
      AppLanguage.am: 'የሂሳብና ፋይናንስ ክፍል',
    },
    'adminRole': {
      AppLanguage.en: 'Admin Hub',
      AppLanguage.om: 'Bulchiinsa',
      AppLanguage.am: 'አስተዳዳሪ',
    },
    'back': {
      AppLanguage.en: 'Back',
      AppLanguage.om: 'Deebi\'i',
      AppLanguage.am: 'ተመለስ',
    },
    'close': {
      AppLanguage.en: 'Close',
      AppLanguage.om: 'Cufi',
      AppLanguage.am: 'ዝጋ',
    },
    'cancel': {
      AppLanguage.en: 'Cancel',
      AppLanguage.om: 'Dhiisi',
      AppLanguage.am: 'ሰርዝ',
    },
    'save': {
      AppLanguage.en: 'Save',
      AppLanguage.om: 'Oolchi',
      AppLanguage.am: 'አስቀምጥ',
    },
    'confirm': {
      AppLanguage.en: 'Confirm',
      AppLanguage.om: 'Mirkaneessi',
      AppLanguage.am: 'አረጋግጥ',
    },
    'all': {
      AppLanguage.en: 'All',
      AppLanguage.om: 'Hunda',
      AppLanguage.am: 'ሁሉም',
    },
    'refresh': {
      AppLanguage.en: 'Refresh',
      AppLanguage.om: 'Haaromsi',
      AppLanguage.am: 'አድስ',
    },

    // Customer Screen & Home
    'selectServiceMode': {
      AppLanguage.en: 'Select Service Mode',
      AppLanguage.om: 'Gosa Tajaajilaa Filadhaa',
      AppLanguage.am: 'የአገልግሎት ዓይነት ይምረጡ',
    },
    'driveInStation': {
      AppLanguage.en: 'At Station',
      AppLanguage.om: 'Buufata Keessatti',
      AppLanguage.am: 'በጣቢያው ውስጥ',
    },
    'driveInSub': {
      AppLanguage.en: 'Drive in to Bishoftu Station bays',
      AppLanguage.om: 'Buufata Bishooftuutti dhiqadhaa',
      AppLanguage.am: 'ወደ ቢሾፍቱ ጣቢያ ማጠቢያ ክፍሎች በመምጣት',
    },
    'atHomeMobile': {
      AppLanguage.en: 'At Customer Home (Van Wash)',
      AppLanguage.om: 'Mana Maamilaatti (Makiinaa Socho\'aa)',
      AppLanguage.am: 'በደንበኛ ቤት (ተንቀሳቃሽ ቫን)',
    },
    'atHomeSub': {
      AppLanguage.en: 'Equipped mobile van washes the vehicle at customer home',
      AppLanguage.om: 'Makiinaan bishaanii fi jeneretara qabu mana keessanitti dhiqa',
      AppLanguage.am: 'የውሃ ታንከር እና ጄነሬተር የታጠቀ ቫን እቤትዎ ድረስ መጥቶ ያጥባል',
    },
    'availableNow': {
      AppLanguage.en: 'Available',
      AppLanguage.om: 'Qophiidha',
      AppLanguage.am: 'ክፍት ነው',
    },
    'busyWashing': {
      AppLanguage.en: 'Busy Washing',
      AppLanguage.om: 'Hojjataa Jira',
      AppLanguage.am: 'በመታጠብ ላይ',
    },
    'servicePackages': {
      AppLanguage.en: 'Service Packages & Pricing',
      AppLanguage.om: 'Gosa Dhiqannaafi Gatii',
      AppLanguage.am: 'የእጥበት ዓይነቶችና ዋጋቸው',
    },
    'myHistory': {
      AppLanguage.en: 'My History',
      AppLanguage.om: 'Seenaa Koo',
      AppLanguage.am: 'የቀደመ ታሪክ',
    },
    'bookThisWash': {
      AppLanguage.en: 'Book This Wash',
      AppLanguage.om: 'Dhiqannaa Qabadhaa',
      AppLanguage.am: 'ይህንን እጥበት ይዘዙ',
    },
    'bookNow': {
      AppLanguage.en: 'Book Now',
      AppLanguage.om: 'Amma Qabadhaa',
      AppLanguage.am: 'አሁን ይዘዙ',
    },
    'activeWashTitle': {
      AppLanguage.en: 'Active Wash Tracking',
      AppLanguage.om: 'Hordoffii Dhiqannaa Ammaa',
      AppLanguage.am: 'የአሁኑ እጥበት ሁኔታ መከታተያ',
    },
    'openFullTracker': {
      AppLanguage.en: 'Open Full Live Tracker',
      AppLanguage.om: 'Hordoffii Guutuu Bani',
      AppLanguage.am: 'ሙሉ መከታተያውን ክፈት',
    },

    // Vehicle Types (CarType: Type A Small, Type B Medium, Type C Large Trucks)
    'automobile': {
      AppLanguage.en: 'Type A (Small)',
      AppLanguage.om: 'Gosa A (Xiqqaa)',
      AppLanguage.am: 'ዓይነት ሀ (አነስተኛ)',
    },
    'minibus': {
      AppLanguage.en: 'Type B (Medium)',
      AppLanguage.om: 'Gosa B (Giddu-galeessa)',
      AppLanguage.am: 'ዓይነት ለ (መካከለኛ/ቪ8)',
    },
    'truck': {
      AppLanguage.en: 'Type C (Truck)',
      AppLanguage.om: 'Gosa C (Fe\'iisaa)',
      AppLanguage.am: 'ዓይነት ሐ (የጭነት/ኢሱዙ)',
    },
    'automobileSub': {
      AppLanguage.en: 'Corolla, Dzire, Yaris, Vitz, BYD',
      AppLanguage.om: 'Corolla, Dzire, Yaris, Vitz, BYD',
      AppLanguage.am: 'ኮሮላ፣ ዲዛየር፣ ያሪስ፣ ቪትዝ፣ ቢዋይዲ',
    },
    'minibusSub': {
      AppLanguage.en: 'V8, Bigstar, Hilux, Dolphin',
      AppLanguage.om: 'V8, Bigstar, Hilux, Dolphin',
      AppLanguage.am: 'ቪ8፣ ቢግስታር፣ ሃይሉክስ፣ ዶልፊን',
    },
    'truckSub': {
      AppLanguage.en: 'Isuzu 1200, FSR 1800',
      AppLanguage.om: 'Isuzu 1200, FSR 1800',
      AppLanguage.am: 'ኢሱዙ 1200፣ ኤፍኤስአር 1800',
    },

    // Wash Statuses (WashStatus)
    'statusPending': {
      AppLanguage.en: 'Booking Approved',
      AppLanguage.om: 'Ajajni Mirkanaa\'eera',
      AppLanguage.am: 'ቦታ ማስያዝ ጸድቋል',
    },
    'statusConfirmed': {
      AppLanguage.en: 'Approved & Arrived at Station',
      AppLanguage.om: 'Mirkanaa\'ee Buufata Gaheera',
      AppLanguage.am: 'ጸድቆ ጣቢያ ደርሷል',
    },
    'statusAssignedToBay': {
      AppLanguage.en: 'Queued in Bay',
      AppLanguage.om: 'Iddoo Dhiqaatti Qophaa\'e',
      AppLanguage.am: 'ክፍል ውስጥ ተሰይሟል',
    },
    'statusWashing': {
      AppLanguage.en: 'Washing in Progress',
      AppLanguage.om: 'Dhiqamaa Jira',
      AppLanguage.am: 'እየታጠበ ነው',
    },
    'statusDrying': {
      AppLanguage.en: 'Drying & Detailing',
      AppLanguage.om: 'Gogsamaa fi Qulqullaa\'aa Jira',
      AppLanguage.am: 'እየደረቀና እየጸዳ ነው',
    },
    'statusReadyForPickup': {
      AppLanguage.en: 'Ready for Pickup',
      AppLanguage.om: 'Fudhachuuf Qophiidha',
      AppLanguage.am: 'ለመረከብ ዝግጁ ነው',
    },
    'statusCompleted': {
      AppLanguage.en: 'Completed',
      AppLanguage.om: 'Xumurameera',
      AppLanguage.am: 'ተጠናቋል',
    },
    'statusCancelled': {
      AppLanguage.en: 'Cancelled',
      AppLanguage.om: 'Haqameera',
      AppLanguage.am: 'ተሰርዟል',
    },

    // Service Types (ServiceType)
    'serviceWalkIn': {
      AppLanguage.en: 'Walk-in Station',
      AppLanguage.om: 'Kutaa Dhiqannaa',
      AppLanguage.am: 'የጣቢያ እጥበት',
    },
    'serviceAtHome': {
      AppLanguage.en: 'At-Home Mobile Service',
      AppLanguage.om: 'Tajaajila Makiinaa Socho\'aa',
      AppLanguage.am: 'ተንቀሳቃሽ የቤት ለቤት አገልግሎት',
    },
    'serviceValetPickUp': {
      AppLanguage.en: 'VIP Driver Pick-up & Return',
      AppLanguage.om: 'Konkolaachisaa VIP (Fuudhee Deebisa)',
      AppLanguage.am: 'የቪአይፒ ሹፌር መውሰድና መመለስ (VIP)',
    },
    'serviceValetPickUpSub': {
      AppLanguage.en: 'Driver from BISHE Car Wash takes vehicle from home to the station, washes, and returns it back.',
      AppLanguage.om: 'Konkolaachisaan BISHE makiinaa mana keessanii fuudhee, buufatatti dhiqee mana keessanitti deebisa.',
      AppLanguage.am: 'የቢሼ አሽከርካሪ መኪናውን ከቤት ወስዶ ጣቢያ ካጠበ በኋላ መልሶ ያደርሳል።',
    },
    'servicePhoneCall': {
      AppLanguage.en: 'Phone Reservation',
      AppLanguage.om: 'Qabannaa Bilbilaa',
      AppLanguage.am: 'የስልክ ጥሪ ትዕዛዝ',
    },
    'servicePhoneCallSub': {
      AppLanguage.en: 'Pre-booked via Gate Phone Call',
      AppLanguage.om: 'Bilbilaan duraan qabame',
      AppLanguage.am: 'በስልክ ጥሪ አስቀድሞ የተያዘ',
    },
    'serviceWalkInCapacity': {
      AppLanguage.en: '2 Bays Available at Bishoftu Station',
      AppLanguage.om: 'Iddoowwan Dhiqa Konkolaataa 2 Bishooftuutti Qophii',
      AppLanguage.am: 'በቢሾፍቱ ጣቢያ 2 የማጠቢያ ክፍሎች ዝግጁ ናቸው',
    },
    'serviceAtHomeCapacity': {
      AppLanguage.en: '1 Mobile Van Available (Bishoftu Area)',
      AppLanguage.om: 'Makiinaa Socho\'aa 1 Qophii (Bishooftuu)',
      AppLanguage.am: '1 ተንቀሳቃሽ ቫን ዝግጁ ነው (ቢሾፍቱ)',
    },
    'serviceValetCapacity': {
      AppLanguage.en: 'Driver Dispatched to Your GPS Location',
      AppLanguage.om: 'Konkolaachisaan Bakka GPS Keessanitti Ergame',
      AppLanguage.am: 'አሽከርካሪ ወደ ጂፒኤስ መገኛዎ ይላካል',
    },
    'servicePhoneCapacity': {
      AppLanguage.en: 'Call-in Booking via Gate Reception',
      AppLanguage.om: 'Galmee Bilbilaan Balbala Seensaatti',
      AppLanguage.am: 'የስልክ ጥሪ ምዝገባ በበሩ ዴስክ',
    },
    'serviceWalkInDesc': {
      AppLanguage.en: 'Drive in to our Bishoftu main facility with dedicated pressure washing bays.',
      AppLanguage.om: 'Kutaa dhiqannaa keenya Bishooftuutti qophaa\'etti dhuftanii dhiqadhaa.',
      AppLanguage.am: 'በቢሾፍቱ ዋና ማዕከላችን ባሉ ዘመናዊ የማጠቢያ ክፍሎች መኪናዎን ያጥቡ።',
    },
    'serviceAtHomeDesc': {
      AppLanguage.en: 'Our fully equipped water-tank & power generator van comes right to your doorstep.',
      AppLanguage.om: 'Makiinaan keenya bishaaniifi jeneretara guutuu qabate mana keessanitti dhufa.',
      AppLanguage.am: 'የውሃ ታንከርና ጄነሬተር የታጠቀው ተንቀሳቃሽ ቫን እርስዎ ደጃፍ ድረስ ይመጣል።',
    },
    'serviceValetDesc': {
      AppLanguage.en: 'A dedicated driver picks up your vehicle from your location, brings it to the station for wash, and returns it safely to your doorstep.',
      AppLanguage.om: 'Konkolaachisaan keenya makiinaa keessan bakka jirtanirraa fuudhee, dhiqee qulqullinaan mana keessanitti deebisa.',
      AppLanguage.am: 'አሽከርካሪ መጥቶ መኪናዎን ካሉበት ተረክቦ፣ ወደ ማጠቢያ ጣቢያ ወስዶ ካጠበ በኋላ በታማኝነት ደጃፍዎ ድረስ ይመልሳል።',
    },
    'servicePhoneDesc': {
      AppLanguage.en: 'Pre-booked reservation received via station phone call.',
      AppLanguage.om: 'Qabannaa bilbilaan duraan qabame.',
      AppLanguage.am: 'በስልክ ጥሪ አስቀድሞ የተያዘ ቦታ።',
    },
    'valetServiceAvailable': {
      AppLanguage.en: 'Valet Service Available',
      AppLanguage.om: 'Tajaajilli Konkolaachisaa Qophiidha',
      AppLanguage.am: 'የአሽከርካሪ አገልግሎት ዝግጁ ነው',
    },
    'valetBadge': {
      AppLanguage.en: 'Valet Pick-up',
      AppLanguage.om: 'Fuudhuu & Deebisuu',
      AppLanguage.am: 'የአሽከርካሪ አገልግሎት',
    },
    'driverPickUpLocation': {
      AppLanguage.en: 'Driver Pick-up Location',
      AppLanguage.om: 'Iddoo Konkolaachisaan Itti Fudhatu',
      AppLanguage.am: 'አሽከርካሪ መኪናውን የሚረከብበት ቦታ',
    },
    'streetLandmark': {
      AppLanguage.en: 'Street / Landmark',
      AppLanguage.om: 'Daandii / Mallattoo Iddoo',
      AppLanguage.am: 'ጎዳና / መለያ ምልክት',
    },
    'streetLandmarkHint': {
      AppLanguage.en: 'e.g. Near Asham Africa Resort, House 420',
      AppLanguage.om: 'Fkn. Gammoojjii Asham Africa Resort bira, Mana 420',
      AppLanguage.am: 'ምሳሌ፡ አሻም አፍሪካ ሪዞርት አጠገብ፣ የቤት ቁጥር 420',
    },
    'streetLandmarkRequired': {
      AppLanguage.en: 'Please provide street / residence landmark in Bishoftu',
      AppLanguage.om: 'Mee daandii ykn mallattoo iddoo Bishooftuu galchaa',
      AppLanguage.am: 'እባክዎ በቢሾፍቱ ያለውን ጎዳና ወይም የመኖሪያ መለያ ምልክት ያስገቡ',
    },
    'valetPickupInBishoftu': {
      AppLanguage.en: 'Valet Pick-up in Bishoftu',
      AppLanguage.om: 'Bishooftuutti Konkolaachisaan Fuudhuu',
      AppLanguage.am: 'በቢሾፍቱ በአሽከርካሪ መኪና መረከብ',
    },
    'bishoftuMobileVan': {
      AppLanguage.en: 'Bishoftu Mobile Van',
      AppLanguage.om: 'Makiinaa Socho\'aa Bishooftuu',
      AppLanguage.am: 'የቢሾፍቱ ተንቀሳቃሽ ቫን',
    },
    'serviceMode': {
      AppLanguage.en: 'Service Mode',
      AppLanguage.om: 'Haala Tajaajilaa',
      AppLanguage.am: 'የአገልግሎት ዓይነት',
    },
    'driveInStationBays': {
      AppLanguage.en: 'Drive-in Station (Bays)',
      AppLanguage.om: 'Kutaa Dhiqannaa (Bay)',
      AppLanguage.am: 'የጣቢያ እጥበት (ቤይ)',
    },
    'atHomeMobileVan': {
      AppLanguage.en: 'At-Home Mobile Van',
      AppLanguage.om: 'Makiinaa Socho\'aa (Mana)',
      AppLanguage.am: 'ተንቀሳቃሽ የቤት ለቤት ቫን',
    },
    'houseOrLandmark': {
      AppLanguage.en: 'House / Landmark',
      AppLanguage.om: 'Mana / Mallattoo Iddoo',
      AppLanguage.am: 'የቤት ቁጥር / መለያ ምልክት',
    },
    'landmarkHintExample': {
      AppLanguage.en: 'e.g. Near Babogaya Resort',
      AppLanguage.om: 'Fkn. Haroo Baabogayyaa bira',
      AppLanguage.am: 'ምሳሌ፡ ባቦጋያ ሪዞርት አጠገብ',
    },
    'selectedWashPackage': {
      AppLanguage.en: 'Selected Wash Package',
      AppLanguage.om: 'Pakeejii Dhiqannaa Filatame',
      AppLanguage.am: 'የተመረጠ የእጥበት ፓኬጅ',
    },
    'confirmPhoneReservation': {
      AppLanguage.en: 'Confirm Phone Reservation',
      AppLanguage.om: 'Qabannaa Bilbilaa Mirkaneessi',
      AppLanguage.am: 'የስልክ ቀጠሮውን አረጋግጥ',
    },
    'arrivalSlotHint': {
      AppLanguage.en: 'e.g. Today 3:00 PM',
      AppLanguage.om: 'Fkn. Har\'a Sa\'aatii 9:00',
      AppLanguage.am: 'ምሳሌ፡ ዛሬ ከሰዓት 9:00',
    },
    'callerNameHint': {
      AppLanguage.en: 'e.g. Almaz Bekele',
      AppLanguage.om: 'Fkn. Almaz Baqqalaa',
      AppLanguage.am: 'ምሳሌ፡ አልማዝ በቀለ',
    },
    'enterCallerName': {
      AppLanguage.en: 'Please enter caller name',
      AppLanguage.om: 'Mee maqaa bilbilaa galchaa',
      AppLanguage.am: 'እባክዎ የደዋዩን ስም ያስገቡ',
    },

    // Entrance Splash Screen
    'entranceGreeting': {
      AppLanguage.en: 'Welcome to BISHE Car Wash',
      AppLanguage.om: 'Baga Nagaan Dhuftan Giddugala BISHE',
      AppLanguage.am: 'ወደ ቢሼ የመኪና ማጠቢያ በደህና መጡ',
    },
    'entranceTagline': {
      AppLanguage.en: 'Crater Lake Auto Detailing & Care Studio',
      AppLanguage.om: 'Istudiyoo Dhiqannaa fi Kunuunsa Konkolaataa Bishooftuu',
      AppLanguage.am: 'የቢሾፍቱ ሃይቆች መኪና እጥበትና ዲቴይሊንግ ስቱዲዮ',
    },
    'entranceLocation': {
      AppLanguage.en: 'Bishoftu / Debre Zeit • Near Lake Hora, Oromia',
      AppLanguage.om: 'Bishooftuu • Haroo Hoolaa cinaa, Oromiyaa',
      AppLanguage.am: 'ቢሾፍቱ / ደብረ ዘይት • ሆራ ሐይቅ አጠገብ፣ ኦሮሚያ',
    },
    'enterStationPortal': {
      AppLanguage.en: 'Enter Station Portal',
      AppLanguage.om: 'Gara Giddugalaatti Seenaa',
      AppLanguage.am: 'ወደ ማዕከሉ ይግቡ',
    },
    'tapToContinue': {
      AppLanguage.en: 'Tap anywhere to continue',
      AppLanguage.om: 'Itti fufuuf tuqaa',
      AppLanguage.am: 'ለመቀጠል ይንኩ',
    },
    'socialConnect': {
      AppLanguage.en: 'Connect With Us',
      AppLanguage.om: 'Nu Qunnamaa',
      AppLanguage.am: 'ያግኙን',
    },
    'callUs': {
      AppLanguage.en: 'Direct Call',
      AppLanguage.om: 'Bilbila Kallattii',
      AppLanguage.am: 'ቀጥታ ስልክ',
    },

    // Welcome Screen & Portal
    'welcomeTitle': {
      AppLanguage.en: 'BISHE Car Wash Hub',
      AppLanguage.om: 'Giddugala Dhiqannaa BISHE',
      AppLanguage.am: 'ቢሼ የመኪና ማጠቢያ ማዕከል',
    },
    'welcomeSubtitle': {
      AppLanguage.en: 'Premier Auto Detailing & Care in Bishoftu',
      AppLanguage.om: 'Dhiqannaafi Kunuunsa Makiinaa Qulqulluu Bishooftuutti',
      AppLanguage.am: 'በቢሾፍቱ ምርጡ የዲቴይሊንግ እና የመኪና እንክብካቤ ማዕከል',
    },
    'welcomeHub': {
      AppLanguage.en: 'Welcome Hub',
      AppLanguage.om: 'Wiirtuu Simannaa',
      AppLanguage.am: 'የመግቢያ ማዕከል',
    },
    'backToWelcome': {
      AppLanguage.en: 'Back to Welcome Hub',
      AppLanguage.om: 'Gara Wiirtuu Simannaatti Deebi\'i',
      AppLanguage.am: 'ወደ መግቢያ ማዕከል ተመለስ',
    },
    'carouselSlide1Title': {
      AppLanguage.en: 'Active Snow Foam Pre-Soak',
      AppLanguage.om: 'Dhiqannaa Hoomaa Qulqulluu',
      AppLanguage.am: 'ንክኪ-አልባ የሆም አረፋ እጥበት',
    },
    'carouselSlide1Desc': {
      AppLanguage.en: 'Scratch-free dirt breakdown with pH-neutral active shampoo',
      AppLanguage.om: 'Qulqullina olaanaa fi eegumsa rifeensa konkolaataa',
      AppLanguage.am: 'የመኪናውን ቀለም የማይጎዳ ጥልቅ ቆሻሻ ማስወገጃ',
    },
    'carouselSlide2Title': {
      AppLanguage.en: 'High-Pressure Chassis & Jet Steam',
      AppLanguage.om: 'Bishaan Dhiibbaa Ol-aanaa & Shassii',
      AppLanguage.am: 'ከፍተኛ ግፊት የታችኛው አካል እጥበት',
    },
    'carouselSlide2Desc': {
      AppLanguage.en: 'Deep wheel-well cleaning & high-power underside rinse',
      AppLanguage.om: 'Qulqullina gommaa fi jala konkolaataa cimaa',
      AppLanguage.am: 'የጎማ እና የታችኛው ክፍል ከባድ የጭቃ እጥበት',
    },
    'carouselSlide3Title': {
      AppLanguage.en: 'Diamond Polish & Ceramic Shield',
      AppLanguage.om: 'Poolishii Daayimandii & Eegumsa',
      AppLanguage.am: 'ዳይመንድ ፖሊሽ እና ሴራሚክ ከለላ',
    },
    'carouselSlide3Desc': {
      AppLanguage.en: 'Hydrophobic ceramic protection & showroom mirror gloss',
      AppLanguage.om: 'Calaqqisa addaa fi eegumsa aduu fi bishaanii',
      AppLanguage.am: 'የመስታወት ነፀብራቅ ወዝ እና የውሃ መከላከያ ከለላ',
    },
    'carouselSlide4Title': {
      AppLanguage.en: 'Rapid Express Bay Wash',
      AppLanguage.om: 'Tajaajila Dafee Qophaa\'u (Daqiiqaa 15)',
      AppLanguage.am: 'ፈጣን የ15 ደቂቃ ኤክስፕረስ እጥበት',
    },
    'carouselSlide4Desc': {
      AppLanguage.en: 'Fast automated rinse & wax with zero wait time',
      AppLanguage.om: 'Turtii malee tajaajila saffisaa fi ammayyaa',
      AppLanguage.am: 'ያለ ምንም ተራ ፈጣን እና ዘመናዊ የእጥበት አገልግሎት',
    },
    'carouselCarpetSlide1Title': {
      AppLanguage.en: 'Rotary Deep Jet Carpet Shampoo',
      AppLanguage.om: 'Dhiqannaa Karpeetii Hoomaa Cimaa',
      AppLanguage.am: 'ጥልቅ የንጣፍ ሻምፑ እና ጄት እጥበት',
    },
    'carouselCarpetSlide1Desc': {
      AppLanguage.en: 'Commercial rotary fiber scrubbing & anti-bacterial stain lift',
      AppLanguage.om: 'Qulqullina olaanaa fi eegumsa rifeensa karpeetii',
      AppLanguage.am: 'የጨርቅ እና ፀጉር ጥልቅ ቆሻሻ ማስወገጃ ቴክኖሎጂ',
    },
    'carouselCarpetSlide2Title': {
      AppLanguage.en: 'Spin Dehydration & Odor Extraction',
      AppLanguage.om: 'Bishaan Cabaqsuu & Urgooftuu',
      AppLanguage.am: 'የውሃ ማድረቂያ ስፒን እና ሽታ ማስወገጃ',
    },
    'carouselCarpetSlide2Desc': {
      AppLanguage.en: 'High-RPM centrifugal moisture extraction for fresh scent',
      AppLanguage.om: 'Saffisaan bishaan keessaa baasuu fi foolii gaarii',
      AppLanguage.am: 'በሴንትሪፊዩጋል ማድረቂያ እርጥበትን በደቂቃዎች ውስጥ ማድረቅ',
    },
    'carouselCarpetSlide3Title': {
      AppLanguage.en: 'Heated Drying Racks & Fiber Grooming',
      AppLanguage.om: 'Muka Goggogsuu & Qulqulleessuu',
      AppLanguage.am: 'በማድረቂያ መደርደሪያዎች ላይ ማድረቅ',
    },
    'carouselCarpetSlide3Desc': {
      AppLanguage.en: '100% dust-free indoor drying chambers & fiber grooming',
      AppLanguage.om: 'Bakka eegamaatti guutummaatti goggogsuu',
      AppLanguage.am: 'ከአቧራ ነፃ በሆነ ንፁህ ክፍል ውስጥ 100% ማድረቅ',
    },
    'carouselCarpetSlide4Title': {
      AppLanguage.en: 'VIP Doorstep Carpet Pick-Up & Delivery',
      AppLanguage.om: 'Fidanii Geessuu Qophii Karpeetii',
      AppLanguage.am: 'ከቤት ወስዶ አጥቦ በነፃ የማድረስ አገልግሎት',
    },
    'carouselCarpetSlide4Desc': {
      AppLanguage.en: 'Convenient pickup from your home & free delivery in Bishoftu',
      AppLanguage.om: 'Mana keessanirraa fuunnee dhiquun deebifna',
      AppLanguage.am: 'ከቤትዎ ተቀብለን አጥበን በታሸገ ሁኔታ ወደ ቤትዎ እንመልሳለን',
    },
    'carsAheadInQueue': {
      AppLanguage.en: 'Cars Ahead in Queue',
      AppLanguage.om: 'Konkolaattota Fuuldura Dabaree jiran',
      AppLanguage.am: 'በተራ ላይ ከፊትዎ ያሉ መኪኖች',
    },
    'estimatedBayArrival': {
      AppLanguage.en: 'Estimated Time to Service',
      AppLanguage.om: 'Yeroo Tilmaamaa Tajaajilaa',
      AppLanguage.am: 'የሚገመት የእጥበት መድረሻ ጊዜ',
    },
    'lookingForEarlierBooking': {
      AppLanguage.en: 'Looking for an earlier booking? Enter plate or phone',
      AppLanguage.om: 'Ajaja kanaan duraa barbaadaa jirtuu? Gabatee ykn bilbila galchaa',
      AppLanguage.am: 'ያለፈ ትዕዛዝ መፈለግ ይፈልጋሉ? ታርጋ ወይም ስልክ ያስገቡ',
    },
    'enterPlateOrPhone': {
      AppLanguage.en: 'Enter Plate or Phone Number',
      AppLanguage.om: 'Lakkoofsa Gabatee ykn Bilbilaa',
      AppLanguage.am: 'የታርጋ ወይም የስልክ ቁጥር ያስገቡ',
    },
    'onlyOwnVehicleNotice': {
      AppLanguage.en: 'You can only track active bookings associated with your vehicle or phone.',
      AppLanguage.om: 'Haala konkolaataa ykn bilbila keessanii qofa hordofuu dandeessu.',
      AppLanguage.am: 'የእርስዎን መኪና ወይም የስልክ ቁጥር ሁኔታ ብቻ መከታተል ይችላሉ።',
    },
    'phaseApprovedArrived': {
      AppLanguage.en: 'Approved & Arrived at Station',
      AppLanguage.om: 'Mirkanaa\'ee Buufata Gaheera',
      AppLanguage.am: 'ተረጋግጦ ማዕከል ደርሷል',
    },
    'phaseApprovedArrivedSub': {
      AppLanguage.en: 'Vehicle inspected & queued in reception bay',
      AppLanguage.om: 'Konkolaataan qoratamee dabaree dhiqaa galeera',
      AppLanguage.am: 'ተሽከርካሪው ተመርምሮ ወደ ማጠቢያ ተራ ገብቷል',
    },
    'phaseStartWash': {
      AppLanguage.en: 'Start Wash & Active Foam',
      AppLanguage.om: 'Dhiqannaa Jalqabuu & Saamunaa Hoomisaa',
      AppLanguage.am: 'እጥበት ጀምር እና የአረፋ ሳሙና',
    },
    'phaseStartWashSub': {
      AppLanguage.en: 'Touchless pre-soak & high-pressure jet rinse',
      AppLanguage.om: 'Saamunaa hoomisaafi bishaan dhiibbaa ol-aanaa',
      AppLanguage.am: 'የአረፋ ሳሙና እና ከፍተኛ ግፊት ውሃ',
    },
    'phaseMoveToDrying': {
      AppLanguage.en: 'Move to Drying & Detailing',
      AppLanguage.om: 'Goggogsuu & Qulqulleessuu',
      AppLanguage.am: 'ወደ ማድረቅ እና ማሳመር ሽግግር',
    },
    'phaseMoveToDryingSub': {
      AppLanguage.en: 'Microfiber hand towel dry, tire shine & interior vacuum',
      AppLanguage.om: 'Tawulaan goggogsuu, gommaa calaqqisiisuu fi vakiyuumii',
      AppLanguage.am: 'በማይክሮፋይበር ፎጣ ማድረቅ፣ ጎማ ማብረቅ እና ቫኪዩም',
    },
    'phaseCompletedReady': {
      AppLanguage.en: 'Completed & Showroom Ready',
      AppLanguage.om: 'Xumuramee Qophaa\'eera',
      AppLanguage.am: 'ተጠናቆ ዝግጁ ሆኗል',
    },
    'phaseCompletedReadySub': {
      AppLanguage.en: 'Final inspection passed & ready for handover',
      AppLanguage.om: 'Qulqullinni mirkanaa\'ee fudhachuuf qophiidha',
      AppLanguage.am: 'የመጨረሻ ምርመራ አልፎ ለርክክብ ዝግጁ ነው',
    },
    'liveVehicleStatusVisualizer': {
      AppLanguage.en: 'Live Vehicle Wash Visualizer',
      AppLanguage.om: 'Haala Dhiqannaa Konkolaataa Mul\'isaa',
      AppLanguage.am: 'የቀጥታ የተሽከርካሪ እጥበት ምስላዊ መከታተያ',
    },
    'horizontalPipelineTitle': {
      AppLanguage.en: 'Live Progress Pipeline',
      AppLanguage.om: 'Adeemsa Hordoffii Qophaa\'ina',
      AppLanguage.am: 'የቀጥታ ሂደት መከታተያ ቧንቧ',
    },
    'pipelineRealtimeNotice': {
      AppLanguage.en: 'Real-time automated status',
      AppLanguage.om: 'Haala kallattii yeroo qabatamaa',
      AppLanguage.am: 'የቅጽበት ራስ-ሰር ሁኔታ',
    },
    'waitingArrival': {
      AppLanguage.en: 'WAITING ARRIVAL',
      AppLanguage.om: 'GAA\'ITII EEGGACHAA',
      AppLanguage.am: 'መድረስን በመጠባበቅ ላይ',
    },
    'completedPhaseBadge': {
      AppLanguage.en: 'COMPLETED (4 OF 4)',
      AppLanguage.om: 'XUMURAMEERA (4 KEESSAA 4)',
      AppLanguage.am: 'ተጠናቋል (4 ከ 4)',
    },
    'pendingStepBadge': {
      AppLanguage.en: 'Pending Step',
      AppLanguage.om: 'Tarkaanfii Eeggachaa',
      AppLanguage.am: 'ደረጃ በመጠባበቅ ላይ',
    },
    'bookingApprovedStep': {
      AppLanguage.en: 'Booking Approved',
      AppLanguage.om: 'Galmeen Mirkanaa\'eera',
      AppLanguage.am: 'ትዕዛዝ ጸድቋል',
    },
    'queuedInBayStep': {
      AppLanguage.en: 'Queued in Bay',
      AppLanguage.om: 'Gola Dhiqannaa Galeera',
      AppLanguage.am: 'ወደ ማጠቢያ መስመር ገብቷል',
    },
    'washingInProgressStep': {
      AppLanguage.en: 'Washing in Progress',
      AppLanguage.om: 'Dhiqamuun Itti Jira',
      AppLanguage.am: 'እጥበት በመካሄድ ላይ',
    },
    'dryingDetailingStep': {
      AppLanguage.en: 'Drying & Detailing',
      AppLanguage.om: 'Goggogsuu & Miidhagsuu',
      AppLanguage.am: 'ማድረቅ እና ማሳመር',
    },
    'readyForPickupStep': {
      AppLanguage.en: 'Ready for Pick-Up',
      AppLanguage.om: 'Fudhachuuf Qophiidha',
      AppLanguage.am: 'ለመረከብ ዝግጁ',
    },
    'valetStepDispatched': {
      AppLanguage.en: 'Valet Driver Dispatched',
      AppLanguage.om: 'Konkolaachisaan Vaaleetii Ergameera',
      AppLanguage.am: 'ሹፌር ወደ እርስዎ ተልኳል',
    },
    'valetStepPickedUp': {
      AppLanguage.en: 'Picked Up & En Route to Station',
      AppLanguage.om: 'Fuudhamee Gara Buufataatti Deemaa Jira',
      AppLanguage.am: 'ተረክበን ወደ ማዕከሉ በመጓዝ ላይ ነው',
    },
    'valetStepWashing': {
      AppLanguage.en: 'Station Jet Wash & Detail',
      AppLanguage.om: 'Buufatatti Dhiqamuu & Qulqulleeffamuu',
      AppLanguage.am: 'በማዕከሉ ውስጥ እጥበት እና ማሳመር',
    },
    'valetStepReturning': {
      AppLanguage.en: 'Driver Returning Vehicle',
      AppLanguage.om: 'Konkolaachisaan Deebisaa Jira',
      AppLanguage.am: 'ሹፌሩ መኪናዎን ይዞ በመመለስ ላይ ነው',
    },
    'valetStepDelivered': {
      AppLanguage.en: 'Delivered to Doorstep',
      AppLanguage.om: 'Maniitti Fudhachiifameera',
      AppLanguage.am: 'በርዎ ላይ በሰላም ደርሶ ተረክበዋል',
    },
    'homeStepDispatched': {
      AppLanguage.en: 'Mobile Van Dispatched',
      AppLanguage.om: 'Garee Moobaayilaa Ergameera',
      AppLanguage.am: 'ተንቀሳቃሽ የቫን ቡድን ተልኳል',
    },
    'homeStepEnRoute': {
      AppLanguage.en: 'Van En Route to Address',
      AppLanguage.om: 'Vaanichi Karaarra Jira',
      AppLanguage.am: 'ቫኑ ወደ አድራሻዎ በመጓዝ ላይ ነው',
    },
    'homeStepSetup': {
      AppLanguage.en: 'Arrived & Driveway Setup',
      AppLanguage.om: 'Gahee Meeshaa Qopheessaa Jira',
      AppLanguage.am: 'ቦታው ደርሶ እቃዎችን በማዘጋጀት ላይ',
    },
    'homeStepWashing': {
      AppLanguage.en: 'Active Mobile Detailing',
      AppLanguage.om: 'Dhiqannaa Iddoo Sanatti',
      AppLanguage.am: 'በቦታው ላይ ንቁ እጥበት በመካሄድ ላይ',
    },
    'homeStepCompleted': {
      AppLanguage.en: 'Inspected & Completed',
      AppLanguage.om: 'Qoratamee Xumurameera',
      AppLanguage.am: 'ተመርምሮ ስራው ተጠናቋል',
    },
    'openGoogleMaps': {
      AppLanguage.en: 'Open in Google Maps',
      AppLanguage.om: 'Kaartaa Google irratti Bani',
      AppLanguage.am: 'በጉግል ካርታ ክፈት',
    },
    'locateBisheStation': {
      AppLanguage.en: 'Locate BISHE Station',
      AppLanguage.om: 'Bakka BISHE Argadhaa',
      AppLanguage.am: 'የቢሼ ማጠቢያን መገኛ አግኝ',
    },
    'customerPortal': {
      AppLanguage.en: 'Customer Portal',
      AppLanguage.om: 'Balbala Maamiltootaa',
      AppLanguage.am: 'የደንበኞች መግቢያ',
    },
    'customerPortalDesc': {
      AppLanguage.en: 'Browse 10 packages, book wash & private live wash tracking',
      AppLanguage.om: 'Gosoota 10 ilaalaa, qabadhaa fi makiinaa keessan hordofaa',
      AppLanguage.am: '10 ፓኬጆችን ይመልከቱ፣ እጥበት ይዘዙ እና ሁኔታውን ይከታተሉ',
    },
    'cashierPortal': {
      AppLanguage.en: 'Cashier Gate Desk',
      AppLanguage.om: 'Kaffaltii & Seensa Balbalaa',
      AppLanguage.am: 'የካሸር በር ዴስክ',
    },
    'cashierPortalDesc': {
      AppLanguage.en: 'Gate walk-in check-in, phone call bookings & post-wash payments',
      AppLanguage.om: 'Galmee balbalaa, bilbila, adeemsa dhiqannaafi kaffaltii',
      AppLanguage.am: 'የበር መግቢያ ምዝገባ፣ የስልክ ጥሪ፣ የእጥበት ሂደትና የድህረ-እጥበት ክፍያ',
    },
    'adminPortal': {
      AppLanguage.en: 'Admin Console',
      AppLanguage.om: 'To\'annoo Bulchiinsaa',
      AppLanguage.am: 'የአስተዳዳሪ መቆጣጠሪያ',
    },
    'adminPortalDesc': {
      AppLanguage.en: 'Staff control, 15% washer team dividends, PINs & time reports',
      AppLanguage.om: 'Hojjattoota, komishiinii 15%, koodii duraafi gabaasa yeroo',
      AppLanguage.am: 'ሰራተኞች፣ የ15% አጣቢዎች ኮሚሽን፣ ሚስጥር ቁጥርና የጊዜ ሪፖርቶች',
    },
    'staffPortals': {
      AppLanguage.en: 'Staff Portals',
      AppLanguage.om: 'Balbala Hojjettootaa',
      AppLanguage.am: 'የሰራተኞች መግቢያ',
    },
    'staffMenuDesc': {
      AppLanguage.en: 'Staff & Admin Access Only',
      AppLanguage.om: 'Seensa Hojjettootaafi Bulchiinsaa Qofa',
      AppLanguage.am: 'የሰራተኞች እና የአስተዳዳሪ ብቻ',
    },
    'cashierPinBadge': {
      AppLanguage.en: 'Gate Desk',
      AppLanguage.om: 'Balbala Seensaa',
      AppLanguage.am: 'የመግቢያ በር',
    },
    'storekeeperPortal': {
      AppLanguage.en: 'Storekeeper Inventory',
      AppLanguage.om: 'Eegaa Kuusaa',
      AppLanguage.am: 'የዕቃ ግምጃ ቤት',
    },
    'storekeeperPinBadge': {
      AppLanguage.en: 'Supplies & Assets',
      AppLanguage.om: 'Meeshaalee & Qabeenya',
      AppLanguage.am: 'እቃዎች እና ቋሚ ንብረቶች',
    },
    'accountantPortal': {
      AppLanguage.en: 'Accountant Hub',
      AppLanguage.om: 'Herrega & Faayinaansii',
      AppLanguage.am: 'የሂሳብ እና ፋይናንስ ማዕከል',
    },
    'accountantPinBadge': {
      AppLanguage.en: 'Audits & P&L',
      AppLanguage.om: 'Herrega & Bu\'aa',
      AppLanguage.am: 'ኦዲት እና ትርፍ/ኪሳራ',
    },
    'adminPinBadge': {
      AppLanguage.en: 'Super Admin Hub',
      AppLanguage.om: 'Giddugala Bulchiinsaa',
      AppLanguage.am: 'ዋና አስተዳዳሪ ማዕከል',
    },
    'managerPortal': {
      AppLanguage.en: 'Operational Manager',
      AppLanguage.om: 'Hojii Geggeessaa',
      AppLanguage.am: 'የኦፕሬሽን ስራ አስኪያጅ',
    },
    'managerPortalDesc': {
      AppLanguage.en: 'Night shift intake, cashier cash handover, washer dividends & closing',
      AppLanguage.om: 'Halkan hojjechuu, dabarsa qarshii saanduqaa, komishinii & cufiinsa',
      AppLanguage.am: 'የሌሊት ፈረቃ፣ ከካሺየር ገንዘብ ርክክብ፣ የአጣቢዎች ኮሚሽንና ሂሳብ መዝጊያ',
    },
    'managerPinBadge': {
      AppLanguage.en: 'Night Operations',
      AppLanguage.om: 'Hojii Halkan',
      AppLanguage.am: 'የሌሊት ኦፕሬሽን',
    },
    'operationalManagerTitle': {
      AppLanguage.en: 'Operations Manager Hub',
      AppLanguage.om: 'Wiirtuu Hojii Geggeessaa',
      AppLanguage.am: 'የኦፕሬሽን ስራ አስኪያጅ ማዕከል',
    },
    'cashierHandoverTitle': {
      AppLanguage.en: 'Cashier Cash Handover',
      AppLanguage.om: 'Dabarsa Qarshii Saanduqaa',
      AppLanguage.am: 'የካሺየር ጥሬ ገንዘብ ርክክብ',
    },
    'acceptCashierHandover': {
      AppLanguage.en: 'Verify Cashier Closing (OTP)',
      AppLanguage.om: 'Cufiinsa Kaasharii OTPn Mirkaneessi',
      AppLanguage.am: 'የገንዘብ ተቀባይ መዝጊያን በOTP ያረጋግጡ',
    },
    'handoverPending': {
      AppLanguage.en: 'Pending Manager Acceptance',
      AppLanguage.om: 'Fudhatama Eegaa Jira',
      AppLanguage.am: 'የስራ አስኪያጅ ማረጋገጫ በመጠባበቅ ላይ',
    },
    'handoverConfirmed': {
      AppLanguage.en: 'Confirmed',
      AppLanguage.om: 'Mirkanaa\'eera',
      AppLanguage.am: 'የተረጋገጠ',
    },
    'nightClosingTitle': {
      AppLanguage.en: 'Night Shift Closing & Payout to Admin',
      AppLanguage.om: 'Cufiinsa Halkan & Kaffaltii Bulchaaf',
      AppLanguage.am: 'የሌሊት ፈረቃ ሂሳብ መዝጊያ እና ለአስተዳዳሪ ማስረከቢያ',
    },
    'carriedCashierCash': {
      AppLanguage.en: 'Carried Cashier Cash',
      AppLanguage.om: 'Qarshii Saanduqarraa Fudhatame',
      AppLanguage.am: 'ከካሺየር የተረከቡት ጥሬ ገንዘብ',
    },
    'nightShiftGross': {
      AppLanguage.en: 'Night Shift Gross Revenue',
      AppLanguage.om: 'Galii Waliigalaa Halkan',
      AppLanguage.am: 'የሌሊት ፈረቃ ጠቅላላ ገቢ',
    },
    'totalCashHandedToAdmin': {
      AppLanguage.en: 'Total Physical Cash Handed to Admin',
      AppLanguage.om: 'Waliigala Qarshii Bulchaaf Kenname',
      AppLanguage.am: 'ለአስተዳዳሪው የሚሰጥ ጠቅላላ ጥሬ ገንዘብ',
    },
    'handoverMethod': {
      AppLanguage.en: 'Shift Closing & Verification Method',
      AppLanguage.om: 'Akkaataa Cufiinsa & Mirkaneessa',
      AppLanguage.am: 'የፈረቃ መዝጊያ እና ማረጋገጫ ዘዴ',
    },
    'handoverToManagerOption': {
      AppLanguage.en: 'Send OTP Request to Operational Manager',
      AppLanguage.om: 'Gaaffii OTP Hojii Geggeessaatti Ergi',
      AppLanguage.am: 'ለኦፕሬሽን ስራ አስኪያጅ የOTP ጥያቄ ላክ',
    },
    'handoverToAdminOption': {
      AppLanguage.en: 'Send OTP Request to Admin / Owner',
      AppLanguage.om: 'Gaaffii OTP Bulchaatti Ergi',
      AppLanguage.am: 'ለአስተዳዳሪ የOTP ጥያቄ ላክ',
    },
    'handoverToAdminSub': {
      AppLanguage.en: 'If Operational Manager is absent, off-duty, or on leave',
      AppLanguage.om: 'Hojii geggeessaan yoo hin jirre ykn boqonnaa irra jiraate',
      AppLanguage.am: 'ስራ አስኪያጁ ከሌለ፣ ስራ ላይ ካልሆነ ወይም እረፍት ላይ ከሆነ',
    },
    'bankDepositOption': {
      AppLanguage.en: 'Deposit to Owner Bank Account',
      AppLanguage.om: 'Herrega Baankii Abbaatti Galchuu',
      AppLanguage.am: 'ወደ ባለንብረቱ የባንክ ሂሳብ ማስገባት',
    },
    'bankDepositSub': {
      AppLanguage.en: 'If Manager is absent or deposited before 5 PM',
      AppLanguage.om: 'Hojii geggeessaan yoo hin jirre ykn sa\'a 11 dura',
      AppLanguage.am: 'ስራ አስኪያጁ ከሌለ ወይም ከቀኑ 11 ሰዓት በፊት',
    },
    'transferOtpCode': {
      AppLanguage.en: 'Shift Verification OTP Code',
      AppLanguage.om: 'Koodii Mirkaneessa OTP',
      AppLanguage.am: 'የፈረቃ ማረጋገጫ OTP ኮድ',
    },
    'enterHandoverOtp': {
      AppLanguage.en: 'Enter 4-Digit Handover Code',
      AppLanguage.om: 'Koodii Dabarsoo Dijitii 4 Galchaa',
      AppLanguage.am: 'ባለ 4 አሃዝ የርክክብ ኮድ ያስገቡ',
    },
    'giveOtpToReceiver': {
      AppLanguage.en: 'Give this 4-digit code to the receiver after counting physical cash',
      AppLanguage.om: 'Qarshii erga lakkooftanii kennitanii booda koodii kana fuudhataaf kennaa',
      AppLanguage.am: 'ጥሬ ገንዘቡን ቆጥረው ካስረከቡ በኋላ ይህንን ባለ 4 አሃዝ ኮድ ለተቀባዩ ይስጡ',
    },
    'verifyAndTakeCustody': {
      AppLanguage.en: 'Verify & Take Custody',
      AppLanguage.om: 'Mirkaneessi & Fudhadhu',
      AppLanguage.am: 'አረጋግጥ እና ተረከብ',
    },
    'invalidOtpCode': {
      AppLanguage.en: 'Invalid Code. Please confirm physical count with sender.',
      AppLanguage.om: 'Koodiin dogoggora. Maaloo lakkoofsa qarshii waliin mirkaneeffadhaa.',
      AppLanguage.am: 'የተሳሳተ ኮድ። እባክዎ ከላኪው ጋር የገንዘቡን መጠን ያረጋግጡ።',
    },
    'handoverSuccess': {
      AppLanguage.en: 'Cash handover verified and received successfully!',
      AppLanguage.om: 'Dabarsoon qarshii milkaa\'inaan mirkanaa\'eera!',
      AppLanguage.am: 'የጥሬ ገንዘብ ርክክቡ በተሳካ ሁኔታ ተረጋግጧል!',
    },
    'bankDepositRecorded': {
      AppLanguage.en: 'Cash deposit to Owner\'s Bank Account recorded',
      AppLanguage.om: 'Galiin herrega baankiitti galmaa\'eera',
      AppLanguage.am: 'ወደ ባለንብረቱ የባንክ ሂሳብ የተደረገው ተቀማጭ ተመዝግቧል',
    },
    'adminHandoverPending': {
      AppLanguage.en: 'Night Cash Pending Admin Acceptance',
      AppLanguage.om: 'Qarshii Halkan Bulchaan Fudhatamu',
      AppLanguage.am: 'የሌሊት ጥሬ ገንዘብ በአስተዳዳሪው እንዲረጋገጥ የሚጠብቅ',
    },
    'verifyAdminOtp': {
      AppLanguage.en: 'Verify & Accept Night Cash',
      AppLanguage.om: 'Mirkaneessi & Qarshii Halkan Fudhadhu',
      AppLanguage.am: 'አረጋግጥ እና የሌሊት ጥሬ ገንዘብ ተረከብ',
    },
    'enterCustomerPortal': {
      AppLanguage.en: 'Enter Customer Portal',
      AppLanguage.om: 'Gara Balbala Maamilaa Seenaa',
      AppLanguage.am: 'ወደ ደንበኛ መግቢያ ይግቡ',
    },
    'customerTrustPill': {
      AppLanguage.en: 'Instant Wash Booking • Live Queue Tracker',
      AppLanguage.om: 'Ajaja Dhiqannaa Battalaa • Hordoffii Dabaree Kallattii',
      AppLanguage.am: 'ፈጣን የእጥበት ትዕዛዝ • የቀጥታ የተራ መከታተያ',
    },
    'tiktokReelsTitle': {
      AppLanguage.en: 'OFFICIAL TIKTOK REELS',
      AppLanguage.om: 'REEL TIKTOOKII OFFICIAL',
      AppLanguage.am: 'ይፋዊ የቲክቶክ ቪዲዮዎች',
    },
    'tapToWatchInTikTok': {
      AppLanguage.en: 'Tap to Watch in TikTok App',
      AppLanguage.om: 'App TikTok irratti daawwadhaa',
      AppLanguage.am: 'በቲክቶክ አፕ ይመልከቱ',
    },
    'openInTikTok': {
      AppLanguage.en: 'Open in TikTok',
      AppLanguage.om: 'TikTok irratti Bani',
      AppLanguage.am: 'በቲክቶክ ክፈት',
    },
    'redirectingToTikTok': {
      AppLanguage.en: 'Redirecting to TikTok app...',
      AppLanguage.om: 'Gara App TikToktti dabarsaa jira...',
      AppLanguage.am: 'ወደ ቲክቶክ አፕ በመሄድ ላይ...',
    },
    'stationBishoftuLocation': {
      AppLanguage.en: 'Bishoftu (Debre Zeyit), Oromia, Ethiopia',
      AppLanguage.om: 'Bishoftuu (Dabrazayiti), Oromiyaa, Itoophiyaa',
      AppLanguage.am: 'ቢሾፍቱ (ደብረ ዘይት)፣ ኦሮሚያ፣ ኢትዮጵያ',
    },
    'curatedReelsPoolTitle': {
      AppLanguage.en: 'Curated Detailing & Ad Photo Pool (Tap to Apply):',
      AppLanguage.om: 'Filannoo Suuraalee Beeksisaafi Miidhaginaa (Tuqaa Fayyadamaa):',
      AppLanguage.am: 'የተመረጡ የማስታወቂያ እና ዲቴይሊንግ ፎቶዎች (ለመምረጥ ይንኩ):',
    },
    'curatedPoolArtworks': {
      AppLanguage.en: 'Official Branding Artworks & Murals',
      AppLanguage.om: 'Mallattoolee fi Fakkiiwwan Bishee Official',
      AppLanguage.am: 'ይፋዊ የቢሼ አርማዎች እና የግድግዳ ስዕሎች',
    },
    'curatedPoolAdBanners': {
      AppLanguage.en: 'Commercial Service Ad Banners (Trilingual Detailing & Carpet)',
      AppLanguage.om: 'Baanaroota Beeksisa Tajaajilaa (Miidhagina Makiinaa fi Kaarpeetii)',
      AppLanguage.am: 'የአገልግሎት ማስታወቂያ ባነሮች (የመኪና ዲቴይሊንግ እና ምንጣፍ እጥበት)',
    },
    'reelCounter': {
      AppLanguage.en: 'REEL',
      AppLanguage.om: 'Viidiyoo Gabaabaa (Reel)',
      AppLanguage.am: 'አጫጭር ቪዲዮዎች (Reel)',
    },
    'ofWord': {
      AppLanguage.en: 'OF',
      AppLanguage.om: 'IRRAA',
      AppLanguage.am: 'ከ',
    },
    'publicAccess': {
      AppLanguage.en: 'PUBLIC ACCESS',
      AppLanguage.om: 'HUNDAAF BANAA',
      AppLanguage.am: 'ለሁሉም ክፍት',
    },
    'openBadge': {
      AppLanguage.en: 'OPEN NOW',
      AppLanguage.om: 'BANAA DA',
      AppLanguage.am: 'ክፍት ነው',
    },
    'stationCapBays': {
      AppLanguage.en: '2 Pressure Bays',
      AppLanguage.om: 'Iddoo Dhiqannaa 2',
      AppLanguage.am: '2 የማጠቢያ ክፍሎች',
    },
    'stationCapVan': {
      AppLanguage.en: '1 At-Home Van',
      AppLanguage.om: 'Makiinaa Manaa 1',
      AppLanguage.am: '1 የሞባይል ቫን',
    },
    'stationCapPackages': {
      AppLanguage.en: '10 Detailing Packages',
      AppLanguage.om: 'Paakeejii 10',
      AppLanguage.am: '10 ፓኬጆች',
    },

    // Readable Progression & Payment Lock
    'startWashAction': {
      AppLanguage.en: 'Start Wash',
      AppLanguage.om: 'Dhiqannaa Jalqabi',
      AppLanguage.am: 'እጥበት ጀምር',
    },
    'moveToDryingAction': {
      AppLanguage.en: 'Move to Drying',
      AppLanguage.om: 'Gogsatti Dabarsi',
      AppLanguage.am: 'ወደ ማድረቅ አሳልፍ',
    },
    'markCompletedAction': {
      AppLanguage.en: 'Mark Completed',
      AppLanguage.om: 'Xumurameera Jedhi',
      AppLanguage.am: 'ተጠናቋል በል',
    },
    'collectPaymentAction': {
      AppLanguage.en: 'Collect Payment',
      AppLanguage.om: 'Kaffaltii Fudhadhu',
      AppLanguage.am: 'ክፍያ ተቀበል',
    },
    'paymentLockedUntilCompleted': {
      AppLanguage.en: 'Payment unlocks after vehicle is marked completed',
      AppLanguage.om: 'Kaffaltiin kan banamu erga dhiqamee xumuramee qofa',
      AppLanguage.am: 'ክፍያ የሚፈቀደው እጥበቱ ተጠናቋል ተብሎ ከተረጋገጠ በኋላ ብቻ ነው',
    },
    'registerPhoneBooking': {
      AppLanguage.en: 'Register Phone Booking',
      AppLanguage.om: 'Galmee Bilbilaa',
      AppLanguage.am: 'የስልክ ጥሪ ትዕዛዝ መዝግብ',
    },
    'phoneBookingCallerName': {
      AppLanguage.en: 'Caller / Customer Name',
      AppLanguage.om: 'Maqaa Maamilaa',
      AppLanguage.am: 'የደዋይ / ደንበኛ ስም',
    },
    'phoneBookingArrival': {
      AppLanguage.en: 'Expected Arrival Slot',
      AppLanguage.om: 'Yeroo Dhufan',
      AppLanguage.am: 'የሚመጡበት ሰዓት',
    },
    'paymentAtGateNote': {
      AppLanguage.en: 'No advance payment needed. Payment is settled at the gate once your vehicle is washed.',
      AppLanguage.om: 'Kaffaltii duroo hin barbaachisu. Kaffaltiin kan kaffalamu erga makiinaan dhiqamee booda.',
      AppLanguage.am: 'ቅድመ ክፍያ አያስፈልግም። ክፍያ የሚፈጸመው መኪናዎ ታጥቦ ሲጠናቀቅ በካሸር ዴስክ ላይ ነው።',
    },

    // Admin Time Filters & Seniority Commission
    'filterToday': {
      AppLanguage.en: 'Today (Daily)',
      AppLanguage.om: 'Har\'a (Guyyaa)',
      AppLanguage.am: 'ዛሬ (ዕለታዊ)',
    },
    'filterYesterday': {
      AppLanguage.en: 'Yesterday',
      AppLanguage.om: 'Kaleessa',
      AppLanguage.am: 'ትናንት',
    },
    'filterThisWeek': {
      AppLanguage.en: 'This Week (Weekly)',
      AppLanguage.om: 'Torban Kana (Torban)',
      AppLanguage.am: 'በዚህ ሳምንት (ሳምንታዊ)',
    },
    'filterThisMonth': {
      AppLanguage.en: 'This Month (Monthly)',
      AppLanguage.om: 'Ji\'a Kana (Ji\'a)',
      AppLanguage.am: 'በዚህ ወር (ወርሃዊ)',
    },
    'filterCustomRange': {
      AppLanguage.en: 'Custom Range',
      AppLanguage.om: 'Yeroo Filatame',
      AppLanguage.am: 'የተመረጠ የጊዜ ክልል',
    },
    'filterAllTime': {
      AppLanguage.en: 'All Time',
      AppLanguage.om: 'Yeroo Hunda',
      AppLanguage.am: 'ሁሉንም ጊዜ',
    },
    'kpiTotalRevenue': {
      AppLanguage.en: 'Total Revenue',
      AppLanguage.om: 'Galii Waliigalaa',
      AppLanguage.am: 'ጠቅላላ ገቢ',
    },
    'kpiWasherCommission': {
      AppLanguage.en: 'Washers\' gross pay',
      AppLanguage.om: 'Kaffaltii waliigalaa miciirtootaa',
      AppLanguage.am: 'የአጣቢዎች ጠቅላላ ክፍያ',
    },
    'kpiCarsWashed': {
      AppLanguage.en: 'Cars Washed',
      AppLanguage.om: 'Konkolaattota Dhiqaman',
      AppLanguage.am: 'የታጠቡ መኪኖች',
    },
    'kpiCarpetsWashed': {
      AppLanguage.en: 'Carpets Washed',
      AppLanguage.om: 'Afata Dhiqaman',
      AppLanguage.am: 'የታጠቡ ምንጣፎች',
    },
    'kpiShowersTaken': {
      AppLanguage.en: 'Showers Taken',
      AppLanguage.om: 'Dhiqannaa Qaamaa',
      AppLanguage.am: 'የተወሰዱ ሻወሮች',
    },
    'kpiRetailSold': {
      AppLanguage.en: 'Retail Merchandise Sold',
      AppLanguage.om: 'Meeshaalee Gurguraman',
      AppLanguage.am: 'የተሸጡ ሸቀጦች',
    },
    'kpiLiquidity': {
      AppLanguage.en: 'Cash & Bank Liquidity',
      AppLanguage.om: 'Qarshii fi Baankii',
      AppLanguage.am: 'የጥሬ ገንዘብ እና ባንክ ፈሳሽነት',
    },
    'kpiStationHealth': {
      AppLanguage.en: 'Station Health & Sentinel',
      AppLanguage.om: 'Fayyaa Buufataa & Seentineel',
      AppLanguage.am: 'የጣቢያው ጤና እና ሴንቲኔል',
    },
    'expandSection': {
      AppLanguage.en: 'Click to Expand',
      AppLanguage.om: 'Bal\'isuuf Tuqi',
      AppLanguage.am: 'ለመዘርጋት ይጫኑ',
    },
    'collapseSection': {
      AppLanguage.en: 'Click to Collapse',
      AppLanguage.om: 'Dachaasuuf Tuqi',
      AppLanguage.am: 'ለማጠፍ ይጫኑ',
    },
    'openAccountantHub': {
      AppLanguage.en: 'Open Accountant Audit Hub',
      AppLanguage.om: 'Wiirtuu Oodiitii Hojjetaa Herregaa Bani',
      AppLanguage.am: 'የሂሳብ ባለሙያ ኦዲት ማዕከል ክፈት',
    },
    'teamCommissionDistribution': {
      AppLanguage.en: 'Washers\' gross pay & team',
      AppLanguage.om: 'Kaffaltii waliigalaa fi garee miciirtootaa',
      AppLanguage.am: 'የአጣቢዎች ጠቅላላ ክፍያ እና ቡድን',
    },
    'disburseCommission': {
      AppLanguage.en: 'Disburse Commission Pool',
      AppLanguage.om: 'Komishiinii Raabsi',
      AppLanguage.am: 'ኮሚሽን አከፋፍል',
    },
    'commissionDisbursedSuccess': {
      AppLanguage.en: 'Commission dividends successfully approved and logged!',
      AppLanguage.om: 'Komishiiniin milkaa\'inaan raabsamee galmaa\'eera!',
      AppLanguage.am: 'የኮሚሽን ክፍፍል በተሳካ ሁኔታ ጸድቆ ተመዝግቧል!',
    },
    'seniorityWeight': {
      AppLanguage.en: 'Seniority Weight',
      AppLanguage.om: 'Ulfaatina Sadarkaa',
      AppLanguage.am: 'የደረጃ ክብደት',
    },
    'cashVsDigital': {
      AppLanguage.en: 'Cash vs Digital Settlement',
      AppLanguage.om: 'Kaffaltii Qarshii fi Dijitaalaa',
      AppLanguage.am: 'የጥሬ ገንዘብ እና ዲጂታል ክፍያ ንፅፅር',
    },

    // Bay Types (BayType)
    'bay1Name': {
      AppLanguage.en: 'Bay 1 (Station)',
      AppLanguage.om: 'Kutaa 1 (Dhiqannaa)',
      AppLanguage.am: 'ክፍል 1 (ማጠቢያ)',
    },
    'bay2Name': {
      AppLanguage.en: 'Bay 2 (Station)',
      AppLanguage.om: 'Kutaa 2 (Dhiqannaa)',
      AppLanguage.am: 'ክፍል 2 (ማጠቢያ)',
    },
    'bayVanName': {
      AppLanguage.en: 'Mobile Van 1 (At-Home)',
      AppLanguage.om: 'Makiinaa Socho\'aa 1 (Mana)',
      AppLanguage.am: 'ተንቀሳቃሽ ቫን 1 (ቤት ለቤት)',
    },

    // Payment Methods (PaymentMethod)
    'payCash': {
      AppLanguage.en: 'Cash (Gate / Handover)',
      AppLanguage.om: 'Qarshii Harkaa',
      AppLanguage.am: 'በጥሬ ገንዘብ (ካሽ)',
    },
    'payTelebirr': {
      AppLanguage.en: 'Telebirr (Ethio Telecom)',
      AppLanguage.om: 'Telebirr (Ityoo Telekom)',
      AppLanguage.am: 'ቴሌብር (ኢትዮ ቴሌኮም)',
    },
    'payCbeBirr': {
      AppLanguage.en: 'CBE Birr (Commercial Bank)',
      AppLanguage.om: 'CBE Birr (Baankii Daldala)',
      AppLanguage.am: 'ሲቢኢ ብር (ንግድ ባንክ)',
    },
    'payBank': {
      AppLanguage.en: 'Bank Transfer / Mobile Banking',
      AppLanguage.om: 'Dabarsa Baankii',
      AppLanguage.am: 'በባንክ ሒሳብ ማስተላለፍ',
    },

    // Dual Tab Bar - Service Selection
    'customDetailingTab': {
      AppLanguage.en: 'Custom Detailing (Tick Boxes)',
      AppLanguage.om: 'Filannoo Qubaa (Tajaajila Filatamaa)',
      AppLanguage.am: 'ልዩ ዲቴይሊንግ (የሚመረጡ አገልግሎቶች)',
    },
    'presetPackagesTab': {
      AppLanguage.en: 'Preset Service Packages',
      AppLanguage.om: 'Paakeejiiwwan Tajaajilaa Qophaa\'an',
      AppLanguage.am: 'የተዘጋጁ የአገልግሎት ፓኬጆች',
    },

    // Customer Feedback & Admin Moderation
    'feedbackTab': {
      AppLanguage.en: 'Feedback',
      AppLanguage.om: 'Yaada Maamilaa',
      AppLanguage.am: 'የደንበኞች አስተያየት',
    },
    'customerFeedbackHeader': {
      AppLanguage.en: 'Customer Feedback & Ratings',
      AppLanguage.om: 'Yaada fi Sadarkaa Qulqullinaa',
      AppLanguage.am: 'የደንበኞች አስተያየት እና ደረጃ',
    },
    'rateExperienceQuestion': {
      AppLanguage.en: 'How satisfied are you with our service?',
      AppLanguage.om: 'Tajaajila keenyaan hammam gammaddan?',
      AppLanguage.am: 'በአገልግሎታችን ምን ያህል ረክተዋል?',
    },
    'star1Good': {
      AppLanguage.en: '1 Star — Good',
      AppLanguage.om: 'Urjii 1 — Gaarii',
      AppLanguage.am: '1 ኮከብ — ጥሩ',
    },
    'star2Satisfactory': {
      AppLanguage.en: '2 Stars — Satisfactory',
      AppLanguage.om: 'Urjii 2 — Quubsaa',
      AppLanguage.am: '2 ኮከብ — አጥጋቢ',
    },
    'star3Excellent': {
      AppLanguage.en: '3 Stars — Excellent',
      AppLanguage.om: 'Urjii 3 — Baay\'ee Gaarii',
      AppLanguage.am: '3 ኮከብ — በጣም ጥሩ',
    },
    'star4SuperSatisfied': {
      AppLanguage.en: '4 Stars — Super Satisfied',
      AppLanguage.om: 'Urjii 4 — Hedduu Gammadeera',
      AppLanguage.am: '4 ኮከብ — እጅግ በጣም አርኪ',
    },
    'feedbackNameOptional': {
      AppLanguage.en: 'Your Name (Optional)',
      AppLanguage.om: 'Maqaa Keessan (Dirqama Miti)',
      AppLanguage.am: 'ስምዎ (አማራጭ)',
    },
    'feedbackOpinionHint': {
      AppLanguage.en: 'Write your personal opinion (Optional)',
      AppLanguage.om: 'Yaada dhuunfaa keessan barreessaa (Dirqama Miti)',
      AppLanguage.am: 'የግል አስተያየትዎን ይጻፉ (አማራጭ)',
    },
    'sendFeedback': {
      AppLanguage.en: 'Send Feedback',
      AppLanguage.om: 'Yaada Ergi',
      AppLanguage.am: 'አስተያየት ላክ',
    },
    'feedbackSentForApproval': {
      AppLanguage.en: 'Thank you! Your feedback has been sent to management for review.',
      AppLanguage.om: 'Galatoomaa! Yaadni keessan mirkaneessa bulchiinsaaf ergameera.',
      AppLanguage.am: 'እናመሰግናለን! አስተያየትዎ ለማጽደቅ ወደ አስተዳዳሪ ተልኳል።',
    },
    'selectStarRatingFirst': {
      AppLanguage.en: 'Please select a star rating (1–4) before sending.',
      AppLanguage.om: 'Erguun dura sadarkaa urjii (1–4) filadhaa.',
      AppLanguage.am: 'ከመላክዎ በፊት እባክዎ የኮከብ ደረጃ (1–4) ይምረጡ።',
    },
    'feedbackLinksBlocked': {
      AppLanguage.en: 'Links or web addresses are not allowed in feedback.',
      AppLanguage.om: 'Liinkiiwwan ykn teessoon weebsaayitii yaada keessatti hin hayyamamu.',
      AppLanguage.am: 'በአስተያየት ውስጥ ሊንኮች ወይም የድረ-ገጽ አድራሻዎች አይፈቀዱም።',
    },
    'feedbackCooldownError': {
      AppLanguage.en: 'Please wait a moment before sending another feedback.',
      AppLanguage.om: 'Yaada biroo erguuf yeroo xiqqoo eegaa.',
      AppLanguage.am: 'ሌላ አስተያየት ከመላክዎ በፊት እባክዎ ትንሽ ይጠብቁ።',
    },
    'showCustomersSuggestions': {
      AppLanguage.en: 'Show Customers Suggestions',
      AppLanguage.om: 'Yaada Maamiltootaa Agarsiisi',
      AppLanguage.am: 'የደንበኞችን አስተያየት አሳይ',
    },
    'noApprovedFeedbackYet': {
      AppLanguage.en: 'No approved customer feedback yet. Share your thoughts above!',
      AppLanguage.om: 'Hanga ammaatti yaadni mirkanaa\'e hin jiru. Yaada keessan qooddadhaa!',
      AppLanguage.am: 'እስካሁን የጸደቀ የደንበኛ አስተያየት የለም። አስተያየትዎን ከላይ ይላኩ!',
    },
    'anonymousCustomer': {
      AppLanguage.en: 'Anonymous Customer',
      AppLanguage.om: 'Maamila',
      AppLanguage.am: 'ደንበኛ',
    },
    'averageRatingLabel': {
      AppLanguage.en: 'Avg Rating',
      AppLanguage.om: 'Giddugaleessa',
      AppLanguage.am: 'አማካይ ደረጃ',
    },
    'adminFeedbackModeration': {
      AppLanguage.en: 'Customer Feedback Moderation',
      AppLanguage.om: 'To\'annoo Yaada Maamiltootaa',
      AppLanguage.am: 'የደንበኞች አስተያየት ማጽደቂያ',
    },
    'adminFeedbackModerationSub': {
      AppLanguage.en: 'Approve genuine ratings or ignore spam & inappropriate comments',
      AppLanguage.om: 'Yaada dhugaa mirkaneessaa ykn spam dhiisaa',
      AppLanguage.am: 'ትክክለኛ አስተያየቶችን ያጽድቁ ወይም አላስፈላጊዎችን ይተዉ',
    },
    'approveFeedback': {
      AppLanguage.en: 'Approve',
      AppLanguage.om: 'Mirkaneessi',
      AppLanguage.am: 'አጽድቅ',
    },
    'ignoreFeedback': {
      AppLanguage.en: 'Ignore',
      AppLanguage.om: 'Dhiisi',
      AppLanguage.am: 'ተወው',
    },
    'removeFeedback': {
      AppLanguage.en: 'Remove',
      AppLanguage.om: 'Haqi',
      AppLanguage.am: 'አስወግድ',
    },
    'pendingReviewLabel': {
      AppLanguage.en: 'Pending Review',
      AppLanguage.om: 'Mirkaneessa Eeggataa',
      AppLanguage.am: 'ማጽደቅ የሚጠባበቅ',
    },
    'approvedLabel': {
      AppLanguage.en: 'Approved',
      AppLanguage.om: 'Mirkanaa\'e',
      AppLanguage.am: 'የጸደቀ',
    },
    'ignoredLabel': {
      AppLanguage.en: 'Ignored',
      AppLanguage.om: 'Kan Dhiifame',
      AppLanguage.am: 'የተተወ',
    },
    'feedbackModerationEmpty': {
      AppLanguage.en: 'No customer feedback in this category.',
      AppLanguage.om: 'Kutaa kana keessa yaadni maamilaa hin jiru.',
      AppLanguage.am: 'በዚህ ክፍል ውስጥ ምንም የደንበኛ አስተያየት የለም።',
    },

    // Simplified Option 1 Customer Hub & 3-Step Booking Wizard
    'pricesAreNegotiable': {
      AppLanguage.en: 'Prices are negotiable',
      AppLanguage.om: 'Gatiin mariin ni sirraa\'a',
      AppLanguage.am: 'ዋጋዎች በድርድር የሚስተካከሉ ናቸው',
    },
    'whatToWashToday': {
      AppLanguage.en: 'What would you like to wash today?',
      AppLanguage.om: 'Har\'a maal dhiqachuu barbaaddu?',
      AppLanguage.am: 'ዛሬ ምን ማሳጠብ ይፈልጋሉ?',
    },
    'washMyCarTitle': {
      AppLanguage.en: 'Wash My Car',
      AppLanguage.om: 'Konkolaataa Dhiqachuu',
      AppLanguage.am: 'መኪና ማሳጠብ',
    },
    'washMyCarSub': {
      AppLanguage.en: 'Choose a ready package or pick exact items in 3 easy steps',
      AppLanguage.om: 'Paakeejii qophaa\'e ykn tajaajila barbaaddan tarkaanfii 3n filadhaa',
      AppLanguage.am: 'የተዘጋጀ ፓኬጅ ወይም የሚፈልጉትን አገልግሎት በ3 ቀላል ደረጃ ይዘዙ',
    },
    'startCarBooking': {
      AppLanguage.en: 'Start Car Booking',
      AppLanguage.om: 'Ajaja Konkolaataa Jalqabi',
      AppLanguage.am: 'የመኪና እጥበት ይዘዙ',
    },
    'washMyCarpetTitle': {
      AppLanguage.en: 'Wash My Carpet',
      AppLanguage.om: 'Karpeetii Dhiqachuu',
      AppLanguage.am: 'ምንጣፍ ማሳጠብ',
    },
    'washMyCarpetSub': {
      AppLanguage.en: 'At our station, driver pick-up, or cleaned right at your home',
      AppLanguage.om: 'Buufata keenyatti, mana keessanii fuunee ykn manatti isiniif dhiqna',
      AppLanguage.am: 'በማዕከላችን፣ ከቤትዎ ወስደን ወይም ቤትዎ ድረስ መጥተን እናጥባለን',
    },
    'startCarpetBooking': {
      AppLanguage.en: 'Start Carpet Booking',
      AppLanguage.om: 'Ajaja Karpeetii Jalqabi',
      AppLanguage.am: 'የምንጣፍ እጥበት ይዘዙ',
    },
    'needHelpCallBanner': {
      AppLanguage.en: 'New to the app? Call us and we will book for you in 30 seconds!',
      AppLanguage.om: 'Appii fayyadamuun yoo isinitti ulfaate bilbilaa — sekoondii 30 keessatti isiniif ajajna!',
      AppLanguage.am: 'መተግበሪያውን መጠቀም ካስቸገረዎት ይደውሉ — በ30 ሰከንድ እንመዘግብዎታለን!',
    },
    'step1ModeInstruction': {
      AppLanguage.en: 'Step 1 of 3: How should we serve you?',
      AppLanguage.om: 'Tarkaanfii 1/3: Akkamitti isin tajaajillu?',
      AppLanguage.am: 'ደረጃ 1 ከ 3፡ አገልግሎቱን እንዴት ማግኘት ይፈልጋሉ?',
    },
    'howShouldWeServeYou': {
      AppLanguage.en: 'How should we serve you?',
      AppLanguage.om: 'Akkamitti isin tajaajillu?',
      AppLanguage.am: 'አገልግሎቱን እንዴት ማግኘት ይፈልጋሉ?',
    },
    'mergedCarInstruction': {
      AppLanguage.en: 'Step 1 of 2: Service mode, vehicle size & wash service',
      AppLanguage.om: 'Tarkaanfii 1/2: Haala tajaajilaa, gosa konkolaataa & dhiqannaa',
      AppLanguage.am: 'ደረጃ 1 ከ 2፡ የአገልግሎት ሁኔታ፣ የመኪና መጠን እና እጥበት ይምረጡ',
    },
    'mergedCarpetInstruction': {
      AppLanguage.en: 'Step 1 of 2: Service mode, carpet type & dimensions',
      AppLanguage.om: 'Tarkaanfii 1/2: Haala tajaajilaa, gosa karpeetii & bal\'ina',
      AppLanguage.am: 'ደረጃ 1 ከ 2፡ የአገልግሎት ሁኔታ፣ የምንጣፍ አይነት እና መጠን ይምረጡ',
    },
    'pickVehicleAndWashTitle': {
      AppLanguage.en: 'Pick vehicle size & wash service',
      AppLanguage.om: 'Gosa konkolaataa fi tajaajila dhiqannaa filadhaa',
      AppLanguage.am: 'የመኪናውን መጠን እና የእጥበት አገልግሎት ይምረጡ',
    },
    'pickCarpetTypeAndSizeTitle': {
      AppLanguage.en: 'Pick carpet type & dimensions',
      AppLanguage.om: 'Gosa karpeetii fi bal\'ina filadhaa',
      AppLanguage.am: 'የምንጣፍ አይነት እና መጠን ይምረጡ',
    },
    'tapToExpandOptions': {
      AppLanguage.en: 'Tap to expand & select options',
      AppLanguage.om: 'Filannoowwan banuuf tuqaa',
      AppLanguage.am: 'ዝርዝር አማራጮችን ለመክፈት ይጫኑ',
    },
    'bottomTabWash': {
      AppLanguage.en: 'Wash',
      AppLanguage.om: 'Dhiqannaa',
      AppLanguage.am: 'እጥበት',
    },
    'bottomTabTrack': {
      AppLanguage.en: 'Track',
      AppLanguage.om: 'Hordoffii',
      AppLanguage.am: 'ክትትል',
    },
    'bottomTabStation': {
      AppLanguage.en: 'Station',
      AppLanguage.om: 'Buufata',
      AppLanguage.am: 'ማዕከል',
    },
    'bottomTabFeedback': {
      AppLanguage.en: 'Feedback',
      AppLanguage.om: 'Yaada',
      AppLanguage.am: 'አስተያየት',
    },
    'step2DetailsInstruction': {
      AppLanguage.en: 'Step 2 of 2: Your name, phone and plate number',
      AppLanguage.om: 'Tarkaanfii 2/2: Maqaa, bilbila fi lakkoofsa taargaa keessan',
      AppLanguage.am: 'ደረጃ 2 ከ 2፡ ስም፣ ስልክ እና የሰሌዳ ቁጥርዎን ያስገቡ',
    },
    'step2CarpetDetailsInstruction': {
      AppLanguage.en: 'Step 2 of 2: Your name, phone & carpet tag',
      AppLanguage.om: 'Tarkaanfii 2/2: Maqaa, bilbila fi koodii karpeetii keessan',
      AppLanguage.am: 'ደረጃ 2 ከ 2፡ ስም፣ ስልክ እና የምንጣፍ መለያ ቁጥርዎን ያስገቡ',
    },
    'step2CarInstruction': {
      AppLanguage.en: 'Step 2 of 3: Pick vehicle size & wash service',
      AppLanguage.om: 'Tarkaanfii 2/3: Gosa konkolaataa fi tajaajila filadhaa',
      AppLanguage.am: 'ደረጃ 2 ከ 3፡ የመኪናውን አይነት እና አገልግሎት ይምረጡ',
    },
    'step2CarpetInstruction': {
      AppLanguage.en: 'Step 2 of 3: Pick carpet type & size',
      AppLanguage.om: 'Tarkaanfii 2/3: Gosa karpeetii fi bal\'ina filadhaa',
      AppLanguage.am: 'ደረጃ 2 ከ 3፡ የምንጣፍ አይነት እና መጠን ይምረጡ',
    },
    'step3DetailsInstruction': {
      AppLanguage.en: 'Step 3 of 3: Your name, phone and plate number',
      AppLanguage.om: 'Tarkaanfii 3/3: Maqaa, bilbila fi lakkoofsa taargaa keessan',
      AppLanguage.am: 'ደረጃ 3 ከ 3፡ ስም፣ ስልክ እና የሰሌዳ ቁጥርዎን ያስገቡ',
    },
    'step3CarpetDetailsInstruction': {
      AppLanguage.en: 'Step 3 of 3: Your name, phone & carpet tag',
      AppLanguage.om: 'Tarkaanfii 3/3: Maqaa, bilbila fi koodii karpeetii keessan',
      AppLanguage.am: 'ደረጃ 3 ከ 3፡ ስም፣ ስልክ እና የምንጣፍ መለያ ቁጥርዎን ያስገቡ',
    },
    'nextStep': {
      AppLanguage.en: 'Next Step',
      AppLanguage.om: 'Itti Fufi',
      AppLanguage.am: 'ቀጥል',
    },
    'backStep': {
      AppLanguage.en: 'Back',
      AppLanguage.om: 'Duubatti',
      AppLanguage.am: 'ተመለስ',
    },
    'estimatedTotalLabel': {
      AppLanguage.en: 'Estimated Total',
      AppLanguage.om: 'Tilmaama Waliigalaa',
      AppLanguage.am: 'ግምታዊ ጠቅላላ ዋጋ',
    },
    'finalNegotiatedPriceEtb': {
      AppLanguage.en: 'Final Negotiated Price (ETB)',
      AppLanguage.om: 'Gatii Xumuraa Mariin Murtaa\'e (ETB)',
      AppLanguage.am: 'በድርድር የጸደቀው የመጨረሻ ዋጋ (ብር)',
    },
    'bookedReferenceTariff': {
      AppLanguage.en: 'Booked Reference Tariff',
      AppLanguage.om: 'Gatii Jalqabaa Galmaa\'e',
      AppLanguage.am: 'በትዕዛዝ የተመዘገበ መነሻ ዋጋ',
    },
    'carpetOrderRegistered': {
      AppLanguage.en: 'Carpet order {tag} registered successfully!',
      AppLanguage.om: 'Ajajni kaarpeetii {tag} milkaa\'inaan galmaa\'eera!',
      AppLanguage.am: 'የምንጣፍ ትዕዛዝ {tag} በተሳካ ሁኔታ ተመዝግቧል!',
    },
    'carCrewLogTitle': {
      AppLanguage.en: "Today's cars: who shared each one",
      AppLanguage.om: 'Konkolaattota har\'aa: eenyutu tokkoon tokkoon isaanii qoode',
      AppLanguage.am: 'የዛሬ መኪኖች፡ እያንዳንዱን ማን ተካፈለ',
    },
    'carCrewLogEmpty': {
      AppLanguage.en: 'No car has started or been paid today yet.',
      AppLanguage.om: 'Har\'a konkolaataan jalqabe ykn kaffalame hin jiru.',
      AppLanguage.am: 'ዛሬ እስካሁን የተጀመረ ወይም የተከፈለ መኪና የለም።',
    },
    'colStarted': {AppLanguage.en: 'Started', AppLanguage.om: 'Jalqabe', AppLanguage.am: 'የተጀመረ'},
    'colCar': {AppLanguage.en: 'Car / Carpet', AppLanguage.om: 'Konkolaataa / Kaarpeetii', AppLanguage.am: 'መኪና / ምንጣፍ'},
    'colPrice': {AppLanguage.en: 'Price', AppLanguage.om: 'Gatii', AppLanguage.am: 'ዋጋ'},
    'colCommission': {AppLanguage.en: 'Gross pay', AppLanguage.om: 'Kaffaltii waliigalaa', AppLanguage.am: 'ጠቅላላ ክፍያ'},
    'colSharedBy': {AppLanguage.en: 'Washers (assigned)', AppLanguage.om: 'Miciirtoota (ramadaman)', AppLanguage.am: 'አጣቢዎች (የተመደቡ)'},
    'colAssigned': {AppLanguage.en: 'Assigned (tips)', AppLanguage.om: 'Kan ramadaman (tippii)', AppLanguage.am: 'የተመደቡ (ቲፕ)'},
    'notPaidYet': {AppLanguage.en: 'Not paid yet', AppLanguage.om: 'Ammallee hin kaffalamne', AppLanguage.am: 'ገና አልተከፈለም'},
    'missedCarTitle': {
      AppLanguage.en: 'Missed car or carpet services',
      AppLanguage.om: 'Tajaajila konkolaataa ykn kaarpeetii irraanfatame',
      AppLanguage.am: 'የተረሱ የመኪና ወይም የምንጣፍ አገልግሎቶች',
    },
    'missedCarRecord': {
      AppLanguage.en: 'Record a missed car or carpet service',
      AppLanguage.om: 'Tajaajila konkolaataa ykn kaarpeetii irraanfatame galmeessi',
      AppLanguage.am: 'የተረሳ የመኪና ወይም የምንጣፍ አገልግሎት መዝግብ',
    },
    'missedCarDesc': {
      AppLanguage.en: 'Washed and paid, but never registered? Report it here. The Admin checks it and approves it.',
      AppLanguage.om: 'Dhiqamee kaffalame garuu hin galmoofne? Asitti gabaasi. Bulchaan ilaalee ni mirkaneessa.',
      AppLanguage.am: 'ታጥቦ ተከፍሎ ግን ያልተመዘገበ? እዚህ ያሳውቁ። አስተዳዳሪው አይቶ ያጸድቃል።',
    },
    'missedCarAdminHint': {
      AppLanguage.en: 'Check each one (e.g. on CCTV) before approving. An approved car or carpet counts on the day it was washed; its washer commission goes into the desk\'s next payout.',
      AppLanguage.om: 'Tokkoon tokkoon isaa (fkn CCTV irratti) mirkaneessuun dura ilaali. Konkolaataan mirkanaa\'e guyyaa itti dhiqame lakkaa\'ama; komishiniin isaa kaffaltii itti aanu keessa seena.',
      AppLanguage.am: 'ከማጽደቅዎ በፊት እያንዳንዱን (ለምሳሌ በCCTV) ያረጋግጡ። የጸደቀ መኪና በታጠበበት ቀን ይቆጠራል፤ የአጣቢዎቹ ኮሚሽን በሚቀጥለው ክፍያ ይጨመራል።',
    },
    'missedCarPlate': {
      AppLanguage.en: 'Plate / carpet tag',
      AppLanguage.om: 'Lakkoofsa gabatee / mallattoo kaarpeetii',
      AppLanguage.am: 'ታርጋ / የምንጣፍ መለያ',
    },
    // Admin "at a glance" home
    'needsYourAction': {
      AppLanguage.en: 'Needs your action',
      AppLanguage.om: 'Kan si eeggatu',
      AppLanguage.am: 'እርምጃዎን የሚጠብቁ',
    },
    'allClearNothingWaiting': {
      AppLanguage.en: 'All clear — nothing is waiting for you',
      AppLanguage.om: 'Hundi tooraan jira — wanti si eeggatu hin jiru',
      AppLanguage.am: 'ሁሉም ደህና ነው — የሚጠብቅዎት ነገር የለም',
    },
    'glanceMissedPending': {
      AppLanguage.en: 'Missed cars or carpets to approve',
      AppLanguage.om: 'Konkolaattota ykn kaarpeetota hafan mirkaneessuuf',
      AppLanguage.am: 'ለማጽደቅ የሚጠብቁ ያመለጡ መኪኖች ወይም ምንጣፎች',
    },
    'glanceReviewsWaiting': {
      AppLanguage.en: 'Customer reviews waiting',
      AppLanguage.om: 'Yaadota maamiltootaa eeggatan',
      AppLanguage.am: 'የሚጠብቁ የደንበኛ አስተያየቶች',
    },
    'glanceOpen': {
      AppLanguage.en: 'Open',
      AppLanguage.om: 'Bani',
      AppLanguage.am: 'ክፈት',
    },
    'glanceCarWash': {
      AppLanguage.en: 'Car wash',
      AppLanguage.om: 'Dhiqannaa konkolaataa',
      AppLanguage.am: 'የመኪና እጥበት',
    },
    'glanceCarpet': {
      AppLanguage.en: 'Carpet',
      AppLanguage.om: 'Kaarpeetii',
      AppLanguage.am: 'ምንጣፍ',
    },
    'glanceShower': {
      AppLanguage.en: 'Shower',
      AppLanguage.om: 'Shaawarii',
      AppLanguage.am: 'ሻወር',
    },
    'glanceShop': {
      AppLanguage.en: 'Shop',
      AppLanguage.om: 'Suuqii',
      AppLanguage.am: 'ሱቅ',
    },
    'glanceCash': {
      AppLanguage.en: 'Cash',
      AppLanguage.om: 'Callaa',
      AppLanguage.am: 'ጥሬ ገንዘብ',
    },
    'glanceDigital': {
      AppLanguage.en: 'Telebirr · CBE Birr',
      AppLanguage.om: 'Telebirr · CBE Birr (dijitaalaa)',
      AppLanguage.am: 'ቴሌብር · ሲቢኢ ብር',
    },
    'glancePettyCash': {
      AppLanguage.en: 'Petty cash out',
      AppLanguage.om: 'Baasii xixiqqoo',
      AppLanguage.am: 'የተከፈለ አነስተኛ ወጪ',
    },
    'glanceStationNow': {
      AppLanguage.en: 'Station now',
      AppLanguage.om: 'Buufata amma',
      AppLanguage.am: 'ጣቢያው አሁን',
    },
    'glanceCashierDrawer': {
      AppLanguage.en: 'Cashier drawer',
      AppLanguage.om: 'Saanduqa kaashiraa',
      AppLanguage.am: 'የገንዘብ ተቀባይ መሳቢያ',
    },
    'glanceManagerCash': {
      AppLanguage.en: 'Operational Manager cash',
      AppLanguage.om: 'Maallaqa Hoji Gaggeessaa',
      AppLanguage.am: 'የኦፕሬሽን ሥራ አስኪያጅ ገንዘብ',
    },
    'glanceOpenDetails': {
      AppLanguage.en: 'Open details',
      AppLanguage.om: 'Bal\'ina bani',
      AppLanguage.am: 'ዝርዝሮችን ክፈት',
    },
    'sectionMoneyReports': {
      AppLanguage.en: 'Money & reports',
      AppLanguage.om: 'Maallaqaa fi gabaasa',
      AppLanguage.am: 'ገንዘብ እና ሪፖርቶች',
    },
    'sectionTeamPayroll': {
      AppLanguage.en: 'Team & payroll',
      AppLanguage.om: 'Garee fi mindaa',
      AppLanguage.am: 'ቡድን እና ደመወዝ',
    },
    'sectionPricesStock': {
      AppLanguage.en: 'Prices & stock',
      AppLanguage.om: 'Gatii fi kuusaa',
      AppLanguage.am: 'ዋጋ እና ክምችት',
    },
    'sectionCustomersMedia': {
      AppLanguage.en: 'Customers & media',
      AppLanguage.om: 'Maamiltoota fi miidiyaa',
      AppLanguage.am: 'ደንበኞች እና ሚዲያ',
    },
    'backToOverview': {
      AppLanguage.en: 'Back to overview',
      AppLanguage.om: 'Gara ilaalcha waliigalaatti deebi\'i',
      AppLanguage.am: 'ወደ አጠቃላይ እይታ ተመለስ',
    },
    'glanceClosings': {
      AppLanguage.en: 'Closings',
      AppLanguage.om: 'Cufiinsota',
      AppLanguage.am: 'መዝጊያዎች',
    },
    'glanceDigitalPayments': {
      AppLanguage.en: 'Digital payments',
      AppLanguage.om: 'Kaffaltii dijitaalaa',
      AppLanguage.am: 'ዲጂታል ክፍያዎች',
    },
    'glanceStaff': {
      AppLanguage.en: 'Staff',
      AppLanguage.om: 'Hojjettoota',
      AppLanguage.am: 'ሠራተኞች',
    },
    'glancePrices': {
      AppLanguage.en: 'Prices',
      AppLanguage.om: 'Gatiiwwan',
      AppLanguage.am: 'ዋጋዎች',
    },
    'glanceShopItems': {
      AppLanguage.en: 'Shop items',
      AppLanguage.om: 'Meeshaalee suuqii',
      AppLanguage.am: 'የሱቅ እቃዎች',
    },
    'glanceBookings': {
      AppLanguage.en: 'Bookings',
      AppLanguage.om: 'Galmeewwan',
      AppLanguage.am: 'ምዝገባዎች',
    },
    'glanceSearchHint': {
      AppLanguage.en: 'Search any plate or phone',
      AppLanguage.om: 'Lakkoofsa gabatee ykn bilbilaa barbaadi',
      AppLanguage.am: 'ማንኛውንም ሰሌዳ ወይም ስልክ ይፈልጉ',
    },
    // Accountant & Storekeeper front screens
    'acctSectionAudits': {
      AppLanguage.en: 'Cashier, Manager & bank audits',
      AppLanguage.om: 'Odiitii kaashiraa, hoji-gaggeessaa fi baankii',
      AppLanguage.am: 'የገንዘብ ተቀባይ፣ የማኔጀር እና የባንክ ኦዲት',
    },
    'acctSectionPayroll': {
      AppLanguage.en: 'Washer payroll',
      AppLanguage.om: 'Mindaa dhiqattootaa',
      AppLanguage.am: 'የአጣቢዎች ደመወዝ',
    },
    'acctSectionExpenses': {
      AppLanguage.en: 'Supplies & expenses',
      AppLanguage.om: 'Meeshaalee fi baasii',
      AppLanguage.am: 'አቅርቦቶች እና ወጪዎች',
    },
    'acctSectionStatements': {
      AppLanguage.en: 'Financial statements',
      AppLanguage.om: 'Ibsa maallaqaa',
      AppLanguage.am: 'የፋይናንስ መግለጫዎች',
    },
    'glanceHandoversToReconcile': {
      AppLanguage.en: 'Shift handovers to reconcile',
      AppLanguage.om: 'Dabarsa shiftii walsimsiisuuf',
      AppLanguage.am: 'ለማስታረቅ የሚጠብቁ የፈረቃ ርክክቦች',
    },
    'glanceVat': {
      AppLanguage.en: 'VAT (15%, car wash)',
      AppLanguage.om: 'VAT (15%, dhiqannaa konkolaataa)',
      AppLanguage.am: 'ቫት (15%፣ የመኪና እጥበት)',
    },
    'glanceBankDeposits': {
      AppLanguage.en: 'Bank deposits',
      AppLanguage.om: 'Galii baankii',
      AppLanguage.am: 'የባንክ ገቢዎች',
    },
    'glanceDrawerRemaining': {
      AppLanguage.en: 'Cash left in drawers',
      AppLanguage.om: 'Callaa saanduqa keessatti hafe',
      AppLanguage.am: 'በመሳቢያ የቀረ ጥሬ ገንዘብ',
    },
    'glanceNetRevenue': {
      AppLanguage.en: 'Net revenue',
      AppLanguage.om: 'Galii qulqulluu',
      AppLanguage.am: 'የተጣራ ገቢ',
    },
    'glanceWashers': {
      AppLanguage.en: 'Washers',
      AppLanguage.om: 'Dhiqattoota',
      AppLanguage.am: 'አጣቢዎች',
    },
    'glanceReports': {
      AppLanguage.en: 'Reports',
      AppLanguage.om: 'Gabaasota',
      AppLanguage.am: 'ሪፖርቶች',
    },
    'glanceRestockSpend': {
      AppLanguage.en: 'Restock spend',
      AppLanguage.om: 'Baasii meeshaa haaraa',
      AppLanguage.am: 'የመሙያ ወጪ',
    },
    'storeOutOfStock': {
      AppLanguage.en: 'Items out of stock',
      AppLanguage.om: 'Meeshaalee kuusaa keessaa dhumatan',
      AppLanguage.am: 'ከክምችት ያለቁ እቃዎች',
    },
    'storeLowStock': {
      AppLanguage.en: 'Items below reorder level',
      AppLanguage.om: 'Meeshaalee sadarkaa ajajaa gadi',
      AppLanguage.am: 'ከመሙያ ደረጃ በታች ያሉ እቃዎች',
    },
    'storeAssetsNeedService': {
      AppLanguage.en: 'Equipment needing service',
      AppLanguage.om: 'Meeshaalee tajaajila barbaadan',
      AppLanguage.am: 'አገልግሎት የሚፈልጉ መሳሪያዎች',
    },
    'storeHandedOutToday': {
      AppLanguage.en: 'Handed out today',
      AppLanguage.om: 'Har\'a kennaman',
      AppLanguage.am: 'ዛሬ የተሰጡ',
    },
    'storeItemsInStore': {
      AppLanguage.en: 'Items in store',
      AppLanguage.om: 'Meeshaalee kuusaa keessa jiran',
      AppLanguage.am: 'በመጋዘን ያሉ እቃዎች',
    },
    'storeStockValue': {
      AppLanguage.en: 'Stock value',
      AppLanguage.om: 'Gatii kuusaa',
      AppLanguage.am: 'የክምችት ዋጋ',
    },
    'storeFixedAssets': {
      AppLanguage.en: 'Equipment',
      AppLanguage.om: 'Meeshaalee dhaabbataa',
      AppLanguage.am: 'ቋሚ መሳሪያዎች',
    },
    'storeWorking': {
      AppLanguage.en: 'working',
      AppLanguage.om: 'hojjechaa jira',
      AppLanguage.am: 'እየሰራ',
    },
    'storeRefillHint': {
      AppLanguage.en: 'Hand out supplies to washers',
      AppLanguage.om: 'Meeshaalee dhiqattootaaf kenni',
      AppLanguage.am: 'ለአጣቢዎች አቅርቦቶችን ይስጡ',
    },
    // Accountant detail screens
    'acctNewClosingAlert': {
      AppLanguage.en: 'New cashier daily closing submitted',
      AppLanguage.om: 'Cufiinsi guyyaa kaashiraa haaraan galmaa\'eera',
      AppLanguage.am: 'አዲስ የገንዘብ ተቀባይ የቀን መዝጊያ ገብቷል',
    },
    'acctCashier': {
      AppLanguage.en: 'Cashier',
      AppLanguage.om: 'Kaashiraa',
      AppLanguage.am: 'ገንዘብ ተቀባይ',
    },
    'acctGross': {
      AppLanguage.en: 'Gross',
      AppLanguage.om: 'Waliigala',
      AppLanguage.am: 'ጠቅላላ',
    },
    'acctOrdersSettled': {
      AppLanguage.en: 'orders settled',
      AppLanguage.om: 'ajajoota xumuraman',
      AppLanguage.am: 'የተከፈሉ ትዕዛዞች',
    },
    'acctViewAudit': {
      AppLanguage.en: 'View audit',
      AppLanguage.om: 'Odiitii ilaali',
      AppLanguage.am: 'ኦዲቱን ይመልከቱ',
    },
    'acctDismiss': {
      AppLanguage.en: 'Dismiss',
      AppLanguage.om: 'Cufi',
      AppLanguage.am: 'ዝጋ',
    },
    'acctSubmittedClosings': {
      AppLanguage.en: 'Submitted daily closings',
      AppLanguage.om: 'Cufiinsota guyyaa galmaa\'an',
      AppLanguage.am: 'የገቡ የቀን መዝጊያዎች',
    },
    'acctSubmittedClosingsSub': {
      AppLanguage.en: 'Drawer cash and digital receipts checked for each shift',
      AppLanguage.om: 'Callaa saanduqaa fi nagahee dijitaalaa shiftii hundaaf ilaalame',
      AppLanguage.am: 'ለእያንዳንዱ ፈረቃ የመሳቢያ ገንዘብ እና ዲጂታል ደረሰኞች',
    },
    'acctNoClosings': {
      AppLanguage.en: 'No daily shift closings for this period.',
      AppLanguage.om: 'Yeroo kanaaf cufiinsi shiftii hin jiru.',
      AppLanguage.am: 'ለዚህ ጊዜ የፈረቃ መዝጊያ የለም።',
    },
    'acctDigitalReceiptsTitle': {
      AppLanguage.en: 'Digital payment receipts',
      AppLanguage.om: 'Nagahee kaffaltii dijitaalaa',
      AppLanguage.am: 'የዲጂታል ክፍያ ደረሰኞች',
    },
    'acctDigitalReceiptsSub': {
      AppLanguage.en: 'Telebirr, CBE Birr & Awash mobile bank slips',
      AppLanguage.om: 'Nagahee Telebirr, CBE Birr fi Awash',
      AppLanguage.am: 'የቴሌብር፣ ሲቢኢ ብር እና አዋሽ ደረሰኞች',
    },
    'acctReceipts': {
      AppLanguage.en: 'Receipts',
      AppLanguage.om: 'Nagaheewwan',
      AppLanguage.am: 'ደረሰኞች',
    },
    'acctNoDigitalReceipts': {
      AppLanguage.en: 'No digital payment receipts for this period.',
      AppLanguage.om: 'Yeroo kanaaf nagaheen dijitaalaa hin jiru.',
      AppLanguage.am: 'ለዚህ ጊዜ የዲጂታል ደረሰኝ የለም።',
    },
    'acctCashToBank': {
      AppLanguage.en: 'Cash deposited to bank (Account A & B)',
      AppLanguage.om: 'Callaa baankiitti galfame (Herrega A fi B)',
      AppLanguage.am: 'ወደ ባንክ የገባ ጥሬ ገንዘብ (ሂሳብ ሀ እና ለ)',
    },
    'acctCashToBankSub': {
      AppLanguage.en: 'CBE & Awash stamped slips and drawer balance',
      AppLanguage.om: 'Nagahee chaappaa CBE fi Awash fi haftee saanduqaa',
      AppLanguage.am: 'የሲቢኢ እና አዋሽ ደረሰኞች እና የመሳቢያ ቀሪ',
    },
    'acctDeposits': {
      AppLanguage.en: 'Deposits',
      AppLanguage.om: 'Galiiwwan',
      AppLanguage.am: 'ገቢዎች',
    },
    'acctNoDeposits': {
      AppLanguage.en: 'No bank deposit slips for this period.',
      AppLanguage.om: 'Yeroo kanaaf nagaheen baankii hin jiru.',
      AppLanguage.am: 'ለዚህ ጊዜ የባንክ ደረሰኝ የለም።',
    },
    'acctPettyTitle': {
      AppLanguage.en: 'Petty cash & emergency spends',
      AppLanguage.om: 'Baasii xixiqqoo fi tasaa',
      AppLanguage.am: 'አነስተኛ እና ድንገተኛ ወጪዎች',
    },
    'acctPettySub': {
      AppLanguage.en: 'Small expenses paid from the cashier drawer',
      AppLanguage.om: 'Baasii xixiqqoo saanduqa kaashiraa irraa',
      AppLanguage.am: 'ከገንዘብ ተቀባይ መሳቢያ የተከፈሉ ወጪዎች',
    },
    'acctLogs': {
      AppLanguage.en: 'Entries',
      AppLanguage.om: 'Galmeewwan',
      AppLanguage.am: 'መዝገቦች',
    },
    'acctNoPetty': {
      AppLanguage.en: 'No petty cash expenses for this period.',
      AppLanguage.om: 'Yeroo kanaaf baasiin xixiqqoon hin jiru.',
      AppLanguage.am: 'ለዚህ ጊዜ አነስተኛ ወጪ የለም።',
    },
    'acctSlipNo': {
      AppLanguage.en: 'Slip #',
      AppLanguage.om: 'Lakk. nagahee',
      AppLanguage.am: 'የደረሰኝ ቁ.',
    },
    'acctViewSlip': {
      AppLanguage.en: 'View slip',
      AppLanguage.om: 'Nagahee ilaali',
      AppLanguage.am: 'ደረሰኙን ይመልከቱ',
    },
    'acctNoPhoto': {
      AppLanguage.en: 'No photo',
      AppLanguage.om: 'Suuraan hin jiru',
      AppLanguage.am: 'ፎቶ የለም',
    },
    'acctBy': {
      AppLanguage.en: 'By',
      AppLanguage.om: 'Kan galmeesse',
      AppLanguage.am: 'የመዘገበው',
    },
    'acctVoucher': {
      AppLanguage.en: 'Voucher',
      AppLanguage.om: 'Nagahee baasii',
      AppLanguage.am: 'ቫውቸር',
    },
    'acctViewReceipt': {
      AppLanguage.en: 'View receipt',
      AppLanguage.om: 'Nagahee ilaali',
      AppLanguage.am: 'ደረሰኙን ይመልከቱ',
    },
    'acctDigitalReceiptsDialog': {
      AppLanguage.en: 'Digital receipts',
      AppLanguage.om: 'Nagahee dijitaalaa',
      AppLanguage.am: 'ዲጂታል ደረሰኞች',
    },
    'acctNoDigitalForDate': {
      AppLanguage.en: 'No digital payments recorded for this date.',
      AppLanguage.om: 'Guyyaa kanaaf kaffaltiin dijitaalaa hin galmoofne.',
      AppLanguage.am: 'ለዚህ ቀን ዲጂታል ክፍያ አልተመዘገበም።',
    },
    'acctView': {
      AppLanguage.en: 'View',
      AppLanguage.om: 'Ilaali',
      AppLanguage.am: 'ይመልከቱ',
    },
    'acctClose': {
      AppLanguage.en: 'Close',
      AppLanguage.om: 'Cufi',
      AppLanguage.am: 'ዝጋ',
    },
    'acctActiveWashers': {
      AppLanguage.en: 'Active washers',
      AppLanguage.om: 'Dhiqattoota hojii irra jiran',
      AppLanguage.am: 'በሥራ ላይ ያሉ አጣቢዎች',
    },
    'acctWeeklyReportsTitle': {
      AppLanguage.en: 'Weekly commission reports',
      AppLanguage.om: 'Gabaasota komishinii torbanii',
      AppLanguage.am: 'ሳምንታዊ የኮሚሽን ሪፖርቶች',
    },
    'acctWeeklySubmitted': {
      AppLanguage.en: 'reports submitted by the Cashier',
      AppLanguage.om: 'gabaasota kaashiraan galchaman',
      AppLanguage.am: 'በገንዘብ ተቀባይ የቀረቡ ሪፖርቶች',
    },
    'acctNoWeekly': {
      AppLanguage.en: 'No weekly commission reports submitted yet.',
      AppLanguage.om: 'Gabaasni komishinii torbanii hin galmoofne.',
      AppLanguage.am: 'እስካሁን ሳምንታዊ ሪፖርት አልቀረበም።',
    },
    'acctPool': {
      AppLanguage.en: 'Pool',
      AppLanguage.om: 'Waliigala komishinii',
      AppLanguage.am: 'የኮሚሽን ድምር',
    },
    'acctReportedBy': {
      AppLanguage.en: 'Reported by',
      AppLanguage.om: 'Kan gabaase',
      AppLanguage.am: 'ሪፖርት ያደረገው',
    },
    'acctWeeklyDisbursed': {
      AppLanguage.en: 'Weekly commission paid out.',
      AppLanguage.om: 'Komishiniin torbanii kaffalameera.',
      AppLanguage.am: 'ሳምንታዊ ኮሚሽን ተከፍሏል።',
    },
    'acctConsumed': {
      AppLanguage.en: 'Consumed',
      AppLanguage.om: 'Itti fayyadaman',
      AppLanguage.am: 'ጥቅም ላይ የዋሉ',
    },
    'acctPurchases': {
      AppLanguage.en: 'Purchases',
      AppLanguage.om: 'Bittaa',
      AppLanguage.am: 'ግዢዎች',
    },
    'acctConsumedTitle': {
      AppLanguage.en: 'Supplies used (empty-for-full)',
      AppLanguage.om: 'Meeshaalee itti fayyadaman (duwwaa-guutuuf)',
      AppLanguage.am: 'ጥቅም ላይ የዋሉ አቅርቦቶች (ባዶ በሙሉ)',
    },
    'acctConsumedSub': {
      AppLanguage.en: 'Chemical use reported by the Storekeeper',
      AppLanguage.om: 'Itti fayyadama keemikaalaa kuusaa eegduun gabaafame',
      AppLanguage.am: 'በመጋዘን ጠባቂው የተመዘገበ የኬሚካል አጠቃቀም',
    },
    'acctNoConsumed': {
      AppLanguage.en: 'No supply use reported by the Storekeeper yet.',
      AppLanguage.om: 'Itti fayyadamni meeshaalee hin gabaafamne.',
      AppLanguage.am: 'እስካሁን የአቅርቦት አጠቃቀም አልተመዘገበም።',
    },
    'acctConsumedWord': {
      AppLanguage.en: 'used',
      AppLanguage.om: 'itti fayyadame',
      AppLanguage.am: 'ጥቅም ላይ የዋለ',
    },
    'acctGrnTitle': {
      AppLanguage.en: 'Goods received (GRN)',
      AppLanguage.om: 'Meeshaalee galan (GRN)',
      AppLanguage.am: 'የገቡ እቃዎች (GRN)',
    },
    'acctGrnSub': {
      AppLanguage.en: 'Supplier purchases and invoices',
      AppLanguage.om: 'Bittaa dhiyeessitootaa fi nagahee',
      AppLanguage.am: 'የአቅራቢ ግዢዎች እና ደረሰኞች',
    },
    'acctInvoices': {
      AppLanguage.en: 'Invoices',
      AppLanguage.om: 'Nagaheewwan',
      AppLanguage.am: 'ደረሰኞች',
    },
    'acctNoGrn': {
      AppLanguage.en: 'No purchases logged by the Storekeeper yet.',
      AppLanguage.om: 'Bittaan hin galmoofne.',
      AppLanguage.am: 'እስካሁን ግዢ አልተመዘገበም።',
    },
    'acctSupplier': {
      AppLanguage.en: 'Supplier',
      AppLanguage.om: 'Dhiyeessaa',
      AppLanguage.am: 'አቅራቢ',
    },
    'acctViewInvoice': {
      AppLanguage.en: 'View invoice',
      AppLanguage.om: 'Nagahee ilaali',
      AppLanguage.am: 'ደረሰኙን ይመልከቱ',
    },
    'acctMarginWord': {
      AppLanguage.en: 'Margin',
      AppLanguage.om: 'Bu\'aa',
      AppLanguage.am: 'ህዳግ',
    },
    'acctUnablePreview': {
      AppLanguage.en: 'Unable to preview image.',
      AppLanguage.om: 'Suuraa agarsiisuun hin danda\'amne.',
      AppLanguage.am: 'ምስሉን ማሳየት አልተቻለም።',
    },
    'acctDayShiftCashier': {
      AppLanguage.en: 'Day shift (Cashier)',
      AppLanguage.om: 'Shiftii guyyaa (Kaashiraa)',
      AppLanguage.am: 'የቀን ፈረቃ (ገንዘብ ተቀባይ)',
    },
    'acctNightShiftManager': {
      AppLanguage.en: 'Night shift (Operational Manager)',
      AppLanguage.om: 'Shiftii halkanii (Hoji Gaggeessaa)',
      AppLanguage.am: 'የሌሊት ፈረቃ (ኦፕሬሽን ሥራ አስኪያጅ)',
    },
    'acctNightDelivered': {
      AppLanguage.en: 'Night cash handed to Admin via OTP',
      AppLanguage.om: 'Callaan halkanii OTP-dhaan Adminiif kenname',
      AppLanguage.am: 'የሌሊት ገንዘብ በOTP ለአስተዳዳሪ ተሰጥቷል',
    },
    'acctNightPending': {
      AppLanguage.en: 'Night cash waiting for Admin OTP check',
      AppLanguage.om: 'Callaan halkanii mirkaneessa OTP Adminii eegaa jira',
      AppLanguage.am: 'የሌሊት ገንዘብ የአስተዳዳሪ OTP ማረጋገጫ እየጠበቀ ነው',
    },
    'acctBankDepositedTo': {
      AppLanguage.en: 'Deposited to bank:',
      AppLanguage.om: 'Baankiitti galfame:',
      AppLanguage.am: 'ወደ ባንክ ገብቷል፦',
    },
    'acctDirectConfirmed': {
      AppLanguage.en: 'Cashier handover confirmed by Admin via OTP',
      AppLanguage.om: 'Dabarsi kaashiraa Adminiin OTP-dhaan mirkanaa\'e',
      AppLanguage.am: 'የገንዘብ ተቀባይ ርክክብ በአስተዳዳሪ በOTP ተረጋግጧል',
    },
    'acctDirectPending': {
      AppLanguage.en: 'Cashier handover waiting for Admin OTP check',
      AppLanguage.om: 'Dabarsi kaashiraa mirkaneessa OTP Adminii eegaa jira',
      AppLanguage.am: 'የገንዘብ ተቀባይ ርክክብ የአስተዳዳሪ OTP ማረጋገጫ እየጠበቀ ነው',
    },
    'acctHandoverConfirmed': {
      AppLanguage.en: 'Handover confirmed by Operational Manager via OTP',
      AppLanguage.om: 'Dabarsi Hoji Gaggeessaan OTP-dhaan mirkanaa\'e',
      AppLanguage.am: 'ርክክቡ በኦፕሬሽን ሥራ አስኪያጅ በOTP ተረጋግጧል',
    },
    'acctHandoverPending': {
      AppLanguage.en: 'Handover waiting for Manager OTP check',
      AppLanguage.om: 'Dabarsi mirkaneessa OTP Hoji Gaggeessaa eegaa jira',
      AppLanguage.am: 'ርክክቡ የሥራ አስኪያጅ OTP ማረጋገጫ እየጠበቀ ነው',
    },
    'acctConfirmed': {
      AppLanguage.en: 'Confirmed',
      AppLanguage.om: 'Mirkanaa\'eera',
      AppLanguage.am: 'ተረጋግጧል',
    },
    'acctPending': {
      AppLanguage.en: 'Pending',
      AppLanguage.om: 'Eegaa jira',
      AppLanguage.am: 'በመጠባበቅ ላይ',
    },
    'acctGrossRevenue': {
      AppLanguage.en: 'Gross revenue',
      AppLanguage.om: 'Galii waliigalaa',
      AppLanguage.am: 'ጠቅላላ ገቢ',
    },
    'acctWasherAccrued': {
      AppLanguage.en: 'Washers\' gross pay (before expenses)',
      AppLanguage.om: 'Kaffaltii waliigalaa miciirtootaa (baasii dura)',
      AppLanguage.am: 'የአጣቢዎች ጠቅላላ ክፍያ (ከወጪ በፊት)',
    },
    'acctPhysicalCash': {
      AppLanguage.en: 'Physical cash',
      AppLanguage.om: 'Callaa harkaa',
      AppLanguage.am: 'በእጅ ያለ ጥሬ ገንዘብ',
    },
    'acctBankDeposited': {
      AppLanguage.en: 'Bank deposited',
      AppLanguage.om: 'Baankiitti galfame',
      AppLanguage.am: 'ወደ ባንክ የገባ',
    },
    'acctPettyCash': {
      AppLanguage.en: 'Petty cash',
      AppLanguage.om: 'Baasii xixiqqoo',
      AppLanguage.am: 'አነስተኛ ወጪ',
    },
    'acctDrawerRemaining': {
      AppLanguage.en: 'Drawer remaining',
      AppLanguage.om: 'Saanduqa keessatti hafe',
      AppLanguage.am: 'በመሳቢያ የቀረ',
    },
    'acctOtpCode': {
      AppLanguage.en: 'OTP code',
      AppLanguage.om: 'Koodii OTP',
      AppLanguage.am: 'የOTP ኮድ',
    },
    'acctBankStamped': {
      AppLanguage.en: 'Bank slip stamped · reconciled to',
      AppLanguage.om: 'Nagaheen baankii chaappaa qaba · walsimeera:',
      AppLanguage.am: 'የባንክ ደረሰኝ ማህተም አለው · ታርቋል፦',
    },
    'acctDigitalBreakdown': {
      AppLanguage.en: 'Digital money breakdown',
      AppLanguage.om: 'Qoqqoodama maallaqa dijitaalaa',
      AppLanguage.am: 'የዲጂታል ገንዘብ ዝርዝር',
    },
    'acctReceiptsAvailable': {
      AppLanguage.en: 'receipts available',
      AppLanguage.om: 'nagaheewwan jiru',
      AppLanguage.am: 'ደረሰኞች አሉ',
    },
    'acctVatExemptNote': {
      AppLanguage.en: 'Carpet, shower & shop (0%)',
      AppLanguage.om: 'Kaarpeetii, shaawarii fi suuqii (0%)',
      AppLanguage.am: 'ምንጣፍ፣ ሻወር እና ሱቅ (0%)',
    },
    'acctPreTaxNote': {
      AppLanguage.en: 'Business revenue before tax',
      AppLanguage.om: 'Galii daldalaa gibiraan dura',
      AppLanguage.am: 'ከግብር በፊት የንግድ ገቢ',
    },
    'acctRestockSpendGrn': {
      AppLanguage.en: 'Restock spend (GRN)',
      AppLanguage.om: 'Baasii bittaa meeshaa (GRN)',
      AppLanguage.am: 'የመሙያ ግዢ ወጪ (GRN)',
    },
    'acctSuppliesConsumed': {
      AppLanguage.en: 'Supplies consumed',
      AppLanguage.om: 'Meeshaalee itti fayyadaman',
      AppLanguage.am: 'ጥቅም ላይ የዋሉ አቅርቦቶች',
    },
    'acctPettyCashOutflow': {
      AppLanguage.en: 'Petty cash paid out',
      AppLanguage.om: 'Baasii xixiqqoo kaffalame',
      AppLanguage.am: 'የተከፈለ አነስተኛ ወጪ',
    },
    'pnlHeroAll': {
      AppLanguage.en: 'ALL TIME NET OPERATING PROFIT (EBITDA)',
      AppLanguage.om: 'BU\'AA HOJII QULQULLUU YEROO HUNDAA (EBITDA)',
      AppLanguage.am: 'የሁሉም ጊዜ የተጣራ የሥራ ትርፍ (EBITDA)',
    },
    'pnlHeroPeriod': {
      AppLanguage.en: 'PERIOD NET OPERATING PROFIT',
      AppLanguage.om: 'BU\'AA HOJII QULQULLUU YEROO',
      AppLanguage.am: 'የጊዜው የተጣራ የሥራ ትርፍ',
    },
    'pnlDays': {
      AppLanguage.en: 'DAYS',
      AppLanguage.om: 'GUYYAA',
      AppLanguage.am: 'ቀናት',
    },
    'pnlHeroToday': {
      AppLanguage.en: 'TODAY NET OPERATING PROFIT (EBITDA)',
      AppLanguage.om: 'BU\'AA HOJII QULQULLUU HAR\'AA (EBITDA)',
      AppLanguage.am: 'የዛሬ የተጣራ የሥራ ትርፍ (EBITDA)',
    },
    'pnlSubAll': {
      AppLanguage.en: 'Gross Revenue − Direct COGS − 30-Day Benchmark Overheads (Rent, Utilities, Staff Salaries) & Machinery Depreciation',
      AppLanguage.om: 'Galii waliigalaa − baasii kallattii − baasii guyyaa 30 (kiraa, tajaajila, mindaa) fi hir\'ina gatii maashinii',
      AppLanguage.am: 'ጠቅላላ ገቢ − ቀጥተኛ ወጪ − የ30 ቀን ወጪዎች (ኪራይ፣ አገልግሎቶች፣ ደመወዝ) እና የማሽን እርጅና',
    },
    'pnlSubToday': {
      AppLanguage.en: 'Gross Revenue − Direct COGS (Commissions + Soap) − Daily Accrued Overheads (Rent/30, Utilities/30, Salaries/30)',
      AppLanguage.om: 'Galii waliigalaa − baasii kallattii (komishinii + saamunaa) − baasii guyyaa (kiraa/30, tajaajila/30, mindaa/30)',
      AppLanguage.am: 'ጠቅላላ ገቢ − ቀጥተኛ ወጪ (ኮሚሽን + ሳሙና) − የቀን ወጪዎች (ኪራይ/30፣ አገልግሎቶች/30፣ ደመወዝ/30)',
    },
    'pnlSubPeriodA': {
      AppLanguage.en: 'Gross Revenue − Direct COGS −',
      AppLanguage.om: 'Galii waliigalaa − baasii kallattii −',
      AppLanguage.am: 'ጠቅላላ ገቢ − ቀጥተኛ ወጪ −',
    },
    'pnlSubPeriodB': {
      AppLanguage.en: '-Day Accrued Overheads (Rent, Utilities, Staff Salaries) & Machinery Depreciation',
      AppLanguage.om: ' guyyaa: baasii kuufame (kiraa, tajaajila, mindaa) fi hir\'ina gatii maashinii',
      AppLanguage.am: ' ቀናት የተጠራቀሙ ወጪዎች (ኪራይ፣ አገልግሎቶች፣ ደመወዝ) እና የማሽን እርጅና',
    },
    'pnlStmtDaily': {
      AppLanguage.en: 'Daily Operational Income Statement (Real-Truth Model):',
      AppLanguage.om: 'Ibsa galii hojii guyyaa:',
      AppLanguage.am: 'የቀን የሥራ ገቢ መግለጫ፦',
    },
    'pnlStmtMonthly': {
      AppLanguage.en: 'Full Monthly Station Income Statement (30-Day Budget):',
      AppLanguage.om: 'Ibsa galii buufataa ji\'a guutuu (guyyaa 30):',
      AppLanguage.am: 'የሙሉ ወር የጣቢያ ገቢ መግለጫ (30 ቀን)፦',
    },
    'pnlStmtPeriodA': {
      AppLanguage.en: 'Station Operational Income Statement (',
      AppLanguage.om: 'Ibsa galii hojii buufataa (',
      AppLanguage.am: 'የጣቢያ የሥራ ገቢ መግለጫ (',
    },
    'pnlStmtPeriodB': {
      AppLanguage.en: '-Day Period):',
      AppLanguage.om: ' guyyaa):',
      AppLanguage.am: ' ቀናት)፦',
    },
    'pnlSec1': {
      AppLanguage.en: 'I. OPERATING REVENUE & TAX TREATMENT',
      AppLanguage.om: 'I. GALII HOJII FI GIBIRA',
      AppLanguage.am: 'I. የሥራ ገቢ እና ግብር',
    },
    'pnlCarWash': {
      AppLanguage.en: '1. Car Washing Services (Vatable Gross)',
      AppLanguage.om: '1. Tajaajila dhiqannaa konkolaataa (VAT qaba)',
      AppLanguage.am: '1. የመኪና እጥበት አገልግሎት (ቫት ያለበት)',
    },
    'pnlLessVat': {
      AppLanguage.en: 'Less VAT (15% of money into Brighten)',
      AppLanguage.om: 'VAT hir\'isi (Brightenitti gale irraa 15%)',
      AppLanguage.am: 'ቫት ቀንስ (ወደ ብራይተን ከገባ 15%)',
    },
    'pnlNetCarWash': {
      AppLanguage.en: 'Car wash after VAT',
      AppLanguage.om: 'Dhiqa konkolaataa VAT booda',
      AppLanguage.am: 'የመኪና እጥበት ከቫት በኋላ',
    },
    'pnlCarpet': {
      AppLanguage.en: '2. Carpet Washing Services (VAT Exempt 0%)',
      AppLanguage.om: '2. Tajaajila dhiqannaa kaarpeetii (VAT 0%)',
      AppLanguage.am: '2. የምንጣፍ እጥበት አገልግሎት (ከቫት ነፃ 0%)',
    },
    'pnlShower': {
      AppLanguage.en: '3. Shower Services Facility (VAT Exempt 0%)',
      AppLanguage.om: '3. Tajaajila shaawarii (VAT 0%)',
      AppLanguage.am: '3. የሻወር አገልግሎት (ከቫት ነፃ 0%)',
    },
    'pnlRetail': {
      AppLanguage.en: '4. Retail Merchandise Sales (ሽያጮች)',
      AppLanguage.om: '4. Gurgurtaa meeshaalee suuqii',
      AppLanguage.am: '4. የሱቅ እቃዎች ሽያጭ',
    },
    'pnlTotalNetRev': {
      AppLanguage.en: 'TOTAL NET OPERATING REVENUE',
      AppLanguage.om: 'GALII HOJII QULQULLUU WALIIGALAA',
      AppLanguage.am: 'ጠቅላላ የተጣራ የሥራ ገቢ',
    },
    'pnlSec2': {
      AppLanguage.en: 'II. DIRECT COST OF GOODS SOLD (COGS)',
      AppLanguage.om: 'II. BAASII KALLATTII (COGS)',
      AppLanguage.am: 'II. ቀጥተኛ የሽያጭ ወጪ (COGS)',
    },
    'pnlWasherComm': {
      AppLanguage.en: 'Washers\' gross pay',
      AppLanguage.om: 'Kaffaltii waliigalaa miciirtootaa',
      AppLanguage.am: 'የአጣቢዎች ጠቅላላ ክፍያ',
    },
    'pnlSoap': {
      AppLanguage.en: 'Storekeeper Soap Consumed (ዕቃ በዕቃ Exchange)',
      AppLanguage.om: 'Saamunaa itti fayyadame (jijjiirraa kuusaa)',
      AppLanguage.am: 'ጥቅም ላይ የዋለ ሳሙና (ዕቃ በዕቃ)',
    },
    'pnlTotalCogs': {
      AppLanguage.en: 'Total Cost of Goods Sold',
      AppLanguage.om: 'Baasii kallattii waliigalaa',
      AppLanguage.am: 'ጠቅላላ ቀጥተኛ ወጪ',
    },
    'pnlGrossProfit': {
      AppLanguage.en: 'GROSS OPERATING PROFIT',
      AppLanguage.om: 'BU\'AA HOJII WALIIGALAA',
      AppLanguage.am: 'ጠቅላላ የሥራ ትርፍ',
    },
    'pnlSec3Daily': {
      AppLanguage.en: 'III. DAILY ACCRUED OPERATING OVERHEADS (Monthly ÷ 30)',
      AppLanguage.om: 'III. BAASII HOJII GUYYAA (ji\'aa ÷ 30)',
      AppLanguage.am: 'III. የቀን የሥራ ወጪዎች (ወርሃዊ ÷ 30)',
    },
    'pnlSec3Monthly': {
      AppLanguage.en: 'III. FULL MONTHLY OPERATING OVERHEADS (30 Days Budget)',
      AppLanguage.om: 'III. BAASII HOJII JI\'A GUUTUU (guyyaa 30)',
      AppLanguage.am: 'III. የሙሉ ወር የሥራ ወጪዎች (30 ቀን)',
    },
    'pnlSec3Period': {
      AppLanguage.en: 'III. ACCRUED OPERATING OVERHEADS',
      AppLanguage.om: 'III. BAASII HOJII KUUFAME',
      AppLanguage.am: 'III. የተጠራቀሙ የሥራ ወጪዎች',
    },
    'pnlDaysWord': {
      AppLanguage.en: 'Days',
      AppLanguage.om: 'Guyyaa',
      AppLanguage.am: 'ቀናት',
    },
    'pnlMonthlyWord': {
      AppLanguage.en: 'Monthly',
      AppLanguage.om: 'Ji\'aan',
      AppLanguage.am: 'ወርሃዊ',
    },
    'pnlDep': {
      AppLanguage.en: 'Machinery Depreciation',
      AppLanguage.om: 'Hir\'ina gatii maashinii',
      AppLanguage.am: 'የማሽን እርጅና',
    },
    'pnlPetty': {
      AppLanguage.en: 'Cashier Petty Cash / Emergency Spends',
      AppLanguage.om: 'Baasii xixiqqoo fi tasaa kaashiraa',
      AppLanguage.am: 'የገንዘብ ተቀባይ አነስተኛ እና ድንገተኛ ወጪ',
    },
    'pnlTotalOpex': {
      AppLanguage.en: 'Total Operating Expenses (OpEx)',
      AppLanguage.om: 'Baasii hojii waliigalaa (OpEx)',
      AppLanguage.am: 'ጠቅላላ የሥራ ወጪዎች (OpEx)',
    },
    'pnlNetToday': {
      AppLanguage.en: 'NET STATION OPERATING PROFIT (TODAY)',
      AppLanguage.om: 'BU\'AA HOJII BUUFATAA QULQULLUU (HAR\'A)',
      AppLanguage.am: 'የጣቢያው የተጣራ የሥራ ትርፍ (ዛሬ)',
    },
    'pnlNetMonth': {
      AppLanguage.en: 'NET STATION OPERATING PROFIT (MONTH)',
      AppLanguage.om: 'BU\'AA HOJII BUUFATAA QULQULLUU (JI\'A)',
      AppLanguage.am: 'የጣቢያው የተጣራ የሥራ ትርፍ (ወር)',
    },
    'pnlNetPeriod': {
      AppLanguage.en: 'NET STATION OPERATING PROFIT',
      AppLanguage.om: 'BU\'AA HOJII BUUFATAA QULQULLUU',
      AppLanguage.am: 'የጣቢያው የተጣራ የሥራ ትርፍ',
    },
    'pnlMonthlyBudget': {
      AppLanguage.en: 'Monthly',
      AppLanguage.om: 'Ji\'aan',
      AppLanguage.am: 'ወርሃዊ',
    },
    // Storekeeper detail screens
    'skExchangesToday': {
      AppLanguage.en: 'Exchanges Today',
      AppLanguage.om: 'Jijjiirraa har\'aa',
      AppLanguage.am: 'የዛሬ ልውውጦች',
    },
    'skSlowItemsSub': {
      AppLanguage.en: 'Abro Polish, Grinder Pads, Water Spot Remover, Headlight, Degreasers',
      AppLanguage.om: 'Abro Polish, Grinder Pads, Water Spot Remover, Headlight, Degreasers',
      AppLanguage.am: 'አብሮ ፖሊሽ፣ ግራይንደር ፓድ፣ የውሃ ነጠብጣብ ማስወገጃ፣ የፊት መብራት፣ ቅባት ማስወገጃ',
    },
    'skItems': {
      AppLanguage.en: 'Items',
      AppLanguage.om: 'Meeshaalee',
      AppLanguage.am: 'እቃዎች',
    },
    'skLiveAudit': {
      AppLanguage.en: 'Live Audit',
      AppLanguage.om: 'Odiitii yeroo ammaa',
      AppLanguage.am: 'የቀጥታ ኦዲት',
    },
    'skRecorded': {
      AppLanguage.en: 'Recorded',
      AppLanguage.om: 'Galmaa\'e',
      AppLanguage.am: 'ተመዝግቧል',
    },
    'skNoExchangesToday': {
      AppLanguage.en: 'No container refill exchanges logged yet today.',
      AppLanguage.om: 'Har\'a jijjiirraan qodaa hin galmoofne.',
      AppLanguage.am: 'ዛሬ የእቃ መሙያ ልውውጥ አልተመዘገበም።',
    },
    'skInStore': {
      AppLanguage.en: 'in store',
      AppLanguage.om: 'kuusaa keessa',
      AppLanguage.am: 'በመጋዘን',
    },
    'skItemWord': {
      AppLanguage.en: 'Item',
      AppLanguage.om: 'Meeshaa',
      AppLanguage.am: 'እቃ',
    },
    'skQtyWord': {
      AppLanguage.en: 'Qty',
      AppLanguage.om: 'Baay\'ina',
      AppLanguage.am: 'ብዛት',
    },
    'skReceiverWord': {
      AppLanguage.en: 'Receiver',
      AppLanguage.om: 'Fudhataa',
      AppLanguage.am: 'ተቀባይ',
    },
    'skBelowReorder': {
      AppLanguage.en: 'item(s) below reorder threshold',
      AppLanguage.om: 'meeshaalee sadarkaa ajajaa gadi',
      AppLanguage.am: 'ከመሙያ ደረጃ በታች ያሉ እቃዎች',
    },
    'skAddItem': {
      AppLanguage.en: 'Add Item',
      AppLanguage.om: 'Meeshaa dabali',
      AppLanguage.am: 'እቃ ጨምር',
    },
    'skFilterAll': {
      AppLanguage.en: 'All',
      AppLanguage.om: 'Hunda',
      AppLanguage.am: 'ሁሉም',
    },
    'skFilterLow': {
      AppLanguage.en: 'Low Stock',
      AppLanguage.om: 'Kuusaa xiqqaa',
      AppLanguage.am: 'ዝቅተኛ ክምችት',
    },
    'skFilterHealthy': {
      AppLanguage.en: 'Healthy',
      AppLanguage.om: 'Gaarii',
      AppLanguage.am: 'ጤናማ',
    },
    'skNoItemsMatch': {
      AppLanguage.en: 'No inventory items match your search filter.',
      AppLanguage.om: 'Meeshaan barbaacha kee wajjin walsimu hin jiru.',
      AppLanguage.am: 'ከፍለጋዎ ጋር የሚዛመድ እቃ የለም።',
    },
    'skEmptyZero': {
      AppLanguage.en: 'EMPTY (0)',
      AppLanguage.om: 'DUWWAA (0)',
      AppLanguage.am: 'ባዶ (0)',
    },
    'skReorderAlert': {
      AppLanguage.en: 'REORDER ALERT',
      AppLanguage.om: 'AKEEKKACHIISA AJAJAA',
      AppLanguage.am: 'የመሙያ ማስጠንቀቂያ',
    },
    'skHealthy': {
      AppLanguage.en: 'HEALTHY',
      AppLanguage.om: 'GAARII',
      AppLanguage.am: 'ጤናማ',
    },
    'skStockWord': {
      AppLanguage.en: 'Stock',
      AppLanguage.om: 'Kuusaa',
      AppLanguage.am: 'ክምችት',
    },
    'skMinWord': {
      AppLanguage.en: 'Min',
      AppLanguage.om: 'Xiqqaa',
      AppLanguage.am: 'ዝቅተኛ',
    },
    'skSuperDelete': {
      AppLanguage.en: 'Super Admin Permanent Delete',
      AppLanguage.om: 'Haqaa dhaabbataa Super Admin',
      AppLanguage.am: 'የሱፐር አስተዳዳሪ ቋሚ ማጥፊያ',
    },
    'skAddAsset': {
      AppLanguage.en: 'Add Asset',
      AppLanguage.om: 'Meeshaa dhaabbataa dabali',
      AppLanguage.am: 'ቋሚ እቃ ጨምር',
    },
    'skSearchMachinery': {
      AppLanguage.en: 'Search machinery by name, ID, or bay...',
      AppLanguage.om: 'Maqaa, ID ykn iddoon maashinii barbaadi...',
      AppLanguage.am: 'መሳሪያን በስም፣ መለያ ወይም ቦታ ይፈልጉ...',
    },
    'skNoMachinery': {
      AppLanguage.en: 'No machinery or tools match your search.',
      AppLanguage.om: 'Maashiniin barbaacha kee wajjin walsimu hin jiru.',
      AppLanguage.am: 'ከፍለጋዎ ጋር የሚዛመድ መሳሪያ የለም።',
    },
    'skMarkedOperational': {
      AppLanguage.en: 'marked operational!',
      AppLanguage.om: 'hojii irra jira jedhame!',
      AppLanguage.am: 'እየሰራ ተብሎ ተመዝግቧል!',
    },
    'skFlaggedRepair': {
      AppLanguage.en: 'flagged as needing repair.',
      AppLanguage.om: 'suphaa akka barbaadu mallattaa\'e.',
      AppLanguage.am: 'ጥገና እንደሚያስፈልገው ተመዝግቧል።',
    },
    'skSelectLeader': {
      AppLanguage.en: 'Select Washer Leader or type name:',
      AppLanguage.om: 'Hogganaa dhiqattootaa filadhu ykn maqaa barreessi:',
      AppLanguage.am: 'የአጣቢዎች መሪን ይምረጡ ወይም ስም ይጻፉ፦',
    },
    'skCustomReceiver': {
      AppLanguage.en: 'Custom Receiver Name',
      AppLanguage.om: 'Maqaa fudhataa biraa',
      AppLanguage.am: 'የሌላ ተቀባይ ስም',
    },
    'skSetReceiver': {
      AppLanguage.en: 'Set Receiver',
      AppLanguage.om: 'Fudhataa murteessi',
      AppLanguage.am: 'ተቀባይ አስቀምጥ',
    },
    'skExchangeWord': {
      AppLanguage.en: 'Exchange',
      AppLanguage.om: 'Jijjiiri',
      AppLanguage.am: 'ቀይር',
    },
    'skCurrentStock': {
      AppLanguage.en: 'Current Stock',
      AppLanguage.om: 'Kuusaa ammaa',
      AppLanguage.am: 'አሁን ያለ ክምችት',
    },
    'skQtyExchanged': {
      AppLanguage.en: 'Quantity Exchanged',
      AppLanguage.om: 'Baay\'ina jijjiirame',
      AppLanguage.am: 'የተቀየረ ብዛት',
    },
    'skNotesOptional': {
      AppLanguage.en: 'Notes (Optional)',
      AppLanguage.om: 'Yaada (dirqama miti)',
      AppLanguage.am: 'ማስታወሻ (አማራጭ)',
    },
    'skSelectItemIssue': {
      AppLanguage.en: 'Select Item to Issue:',
      AppLanguage.om: 'Meeshaa kennamu filadhu:',
      AppLanguage.am: 'የሚሰጥ እቃ ይምረጡ፦',
    },
    'skQtyToIssue': {
      AppLanguage.en: 'Quantity to Issue',
      AppLanguage.om: 'Baay\'ina kennamu',
      AppLanguage.am: 'የሚሰጥ ብዛት',
    },
    'skReceiverName': {
      AppLanguage.en: 'Receiver Name',
      AppLanguage.om: 'Maqaa fudhataa',
      AppLanguage.am: 'የተቀባይ ስም',
    },
    'skNotesFloat': {
      AppLanguage.en: 'Notes (e.g. New washer assigned, monthly float)',
      AppLanguage.om: 'Yaada (fkn. dhiqataa haaraa, kennaa ji\'aa)',
      AppLanguage.am: 'ማስታወሻ (ለምሳሌ አዲስ አጣቢ፣ ወርሃዊ)',
    },
    'skIssued': {
      AppLanguage.en: 'Issued',
      AppLanguage.om: 'Kenname',
      AppLanguage.am: 'ተሰጥቷል',
    },
    'skOf': {
      AppLanguage.en: 'of',
      AppLanguage.om: 'kan',
      AppLanguage.am: 'ከ',
    },
    'skSuccessfully': {
      AppLanguage.en: 'successfully!',
      AppLanguage.om: 'milkaa\'inaan!',
      AppLanguage.am: 'በተሳካ ሁኔታ!',
    },
    'skConfirmIssue': {
      AppLanguage.en: 'Confirm Issue',
      AppLanguage.om: 'Kennuu mirkaneessi',
      AppLanguage.am: 'መስጠቱን አረጋግጥ',
    },
    'skSelectItemReceived': {
      AppLanguage.en: 'Select Item Received:',
      AppLanguage.om: 'Meeshaa gale filadhu:',
      AppLanguage.am: 'የገባውን እቃ ይምረጡ፦',
    },
    'skQtyToAdd': {
      AppLanguage.en: 'Quantity to Add',
      AppLanguage.om: 'Baay\'ina dabalamu',
      AppLanguage.am: 'የሚጨመር ብዛት',
    },
    'skUnitCostReq': {
      AppLanguage.en: 'Unit Cost (ETB) *',
      AppLanguage.om: 'Gatii tokkoo (ETB) *',
      AppLanguage.am: 'የአንዱ ዋጋ (ብር) *',
    },
    'skTotalCalculated': {
      AppLanguage.en: 'Total Calculated Cost:',
      AppLanguage.om: 'Baasii waliigalaa shallagame:',
      AppLanguage.am: 'የተሰላ ጠቅላላ ወጪ፦',
    },
    'skSupplierVendor': {
      AppLanguage.en: 'Supplier / Vendor',
      AppLanguage.om: 'Dhiyeessaa / Gurgurtaa',
      AppLanguage.am: 'አቅራቢ / ሻጭ',
    },
    'skAttachSlip': {
      AppLanguage.en: 'Attach Delivery Note / Slip Photo',
      AppLanguage.om: 'Suuraa nagahee geejjibaa maxxansi',
      AppLanguage.am: 'የማድረሻ ደረሰኝ ፎቶ ያያይዙ',
    },
    'skReceived': {
      AppLanguage.en: 'Received',
      AppLanguage.om: 'Fudhatame',
      AppLanguage.am: 'ተቀብሏል',
    },
    'skConfirmReceive': {
      AppLanguage.en: 'Confirm Receive',
      AppLanguage.om: 'Fudhachuu mirkaneessi',
      AppLanguage.am: 'መቀበሉን አረጋግጥ',
    },
    'skReceiveWord': {
      AppLanguage.en: 'Receive',
      AppLanguage.om: 'Fudhadhu',
      AppLanguage.am: 'ተቀበል',
    },
    'skTotalCost': {
      AppLanguage.en: 'Total Cost:',
      AppLanguage.om: 'Baasii waliigalaa:',
      AppLanguage.am: 'ጠቅላላ ወጪ፦',
    },
    'skSupplierName': {
      AppLanguage.en: 'Supplier Name',
      AppLanguage.om: 'Maqaa dhiyeessaa',
      AppLanguage.am: 'የአቅራቢ ስም',
    },
    'skAttachNote': {
      AppLanguage.en: 'Attach Delivery Note Photo',
      AppLanguage.om: 'Suuraa nagahee geejjibaa maxxansi',
      AppLanguage.am: 'የማድረሻ ደረሰኝ ፎቶ ያያይዙ',
    },
    'skAddConsumable': {
      AppLanguage.en: 'Add Consumable Item',
      AppLanguage.om: 'Meeshaa itti fayyadamu dabali',
      AppLanguage.am: 'አላቂ እቃ ጨምር',
    },
    'skNameEn': {
      AppLanguage.en: 'Item Name (English)',
      AppLanguage.om: 'Maqaa meeshaa (Afaan Ingiliffaa)',
      AppLanguage.am: 'የእቃ ስም (እንግሊዝኛ)',
    },
    'skNameAm': {
      AppLanguage.en: 'Item Name (Amharic)',
      AppLanguage.om: 'Maqaa meeshaa (Afaan Amaaraa)',
      AppLanguage.am: 'የእቃ ስም (አማርኛ)',
    },
    'skCategory': {
      AppLanguage.en: 'Category',
      AppLanguage.om: 'Gosa',
      AppLanguage.am: 'ምድብ',
    },
    'skUnitHint': {
      AppLanguage.en: 'Unit (e.g. Liters, Pieces, Cans)',
      AppLanguage.om: 'Safartuu (fkn. Liitira, Baay\'ina, Qodaa)',
      AppLanguage.am: 'መለኪያ (ለምሳሌ ሊትር፣ ቁጥር፣ ጣሳ)',
    },
    'skInitialStock': {
      AppLanguage.en: 'Initial Stock',
      AppLanguage.om: 'Kuusaa jalqabaa',
      AppLanguage.am: 'የመጀመሪያ ክምችት',
    },
    'skMinReorder': {
      AppLanguage.en: 'Min Reorder Threshold',
      AppLanguage.om: 'Sadarkaa ajajaa xiqqaa',
      AppLanguage.am: 'ዝቅተኛ የመሙያ ደረጃ',
    },
    'skUnitCost': {
      AppLanguage.en: 'Unit Cost (ETB)',
      AppLanguage.om: 'Gatii tokkoo (ETB)',
      AppLanguage.am: 'የአንዱ ዋጋ (ብር)',
    },
    'skSaveItem': {
      AppLanguage.en: 'Save Item',
      AppLanguage.om: 'Meeshaa olkaa\'i',
      AppLanguage.am: 'እቃ አስቀምጥ',
    },
    'skDecommission': {
      AppLanguage.en: 'Decommission',
      AppLanguage.om: 'Tajaajila irraa baasi',
      AppLanguage.am: 'ከአገልግሎት አስወጣ',
    },
    'skDecommissionInfo': {
      AppLanguage.en: 'Mark item as retired from daily use while preserving historical audit logs.',
      AppLanguage.om: 'Meeshaa itti fayyadama guyyaa irraa baasi; galmeen seenaa ni turu.',
      AppLanguage.am: 'እቃውን ከዕለት አገልግሎት ያስወጡ፤ የቀደሙ መዝገቦች ይቀመጣሉ።',
    },
    'skDecommissionReason': {
      AppLanguage.en: 'Reason for Decommissioning',
      AppLanguage.om: 'Sababa tajaajila irraa baasuu',
      AppLanguage.am: 'ከአገልግሎት የማስወጣት ምክንያት',
    },
    'skDeleteConsumableTitle': {
      AppLanguage.en: 'Super Admin: Delete Consumable',
      AppLanguage.om: 'Super Admin: Meeshaa haqi',
      AppLanguage.am: 'ሱፐር አስተዳዳሪ፦ አላቂ እቃ አጥፋ',
    },
    'skDeleteConfirm': {
      AppLanguage.en: 'Are you sure you want to permanently delete',
      AppLanguage.om: 'Dhaabbataan haquu barbaaddaa',
      AppLanguage.am: 'በቋሚነት ማጥፋት እንደሚፈልጉ እርግጠኛ ነዎት',
    },
    'skDeletePermanently': {
      AppLanguage.en: 'Delete Permanently',
      AppLanguage.om: 'Dhaabbataan haqi',
      AppLanguage.am: 'በቋሚነት አጥፋ',
    },
    'skAddFixedAsset': {
      AppLanguage.en: 'Add Fixed Asset',
      AppLanguage.om: 'Meeshaa dhaabbataa dabali',
      AppLanguage.am: 'ቋሚ እቃ ጨምር',
    },
    'skAssetNameEn': {
      AppLanguage.en: 'Asset Name (English)',
      AppLanguage.om: 'Maqaa meeshaa (Afaan Ingiliffaa)',
      AppLanguage.am: 'የእቃ ስም (እንግሊዝኛ)',
    },
    'skAssetNameAm': {
      AppLanguage.en: 'Asset Name (Amharic)',
      AppLanguage.om: 'Maqaa meeshaa (Afaan Amaaraa)',
      AppLanguage.am: 'የእቃ ስም (አማርኛ)',
    },
    'skSerial': {
      AppLanguage.en: 'Serial Number / Asset Tag',
      AppLanguage.om: 'Lakkoofsa addaa / Mallattoo meeshaa',
      AppLanguage.am: 'ተከታታይ ቁጥር / መለያ',
    },
    'skLocation': {
      AppLanguage.en: 'Assigned Location',
      AppLanguage.om: 'Iddoo ramadame',
      AppLanguage.am: 'የተመደበበት ቦታ',
    },
    'skNotesSpecs': {
      AppLanguage.en: 'Notes / Specifications',
      AppLanguage.om: 'Yaada / Ibsa',
      AppLanguage.am: 'ማስታወሻ / ዝርዝር',
    },
    'skSaveAsset': {
      AppLanguage.en: 'Save Asset',
      AppLanguage.om: 'Meeshaa olkaa\'i',
      AppLanguage.am: 'እቃ አስቀምጥ',
    },
    'skEdit': {
      AppLanguage.en: 'Edit',
      AppLanguage.om: 'Gulaali',
      AppLanguage.am: 'አርትዕ',
    },
    'skCondition': {
      AppLanguage.en: 'Working Condition',
      AppLanguage.om: 'Haala hojii',
      AppLanguage.am: 'የሥራ ሁኔታ',
    },
    'skMaintNotes': {
      AppLanguage.en: 'Maintenance Notes',
      AppLanguage.om: 'Yaada suphaa',
      AppLanguage.am: 'የጥገና ማስታወሻ',
    },
    'skDeleteAssetTitle': {
      AppLanguage.en: 'Super Admin: Delete Asset',
      AppLanguage.om: 'Super Admin: Meeshaa dhaabbataa haqi',
      AppLanguage.am: 'ሱፐር አስተዳዳሪ፦ ቋሚ እቃ አጥፋ',
    },
    'skEnterNameEn': {
      AppLanguage.en: 'Please enter item name in English',
      AppLanguage.om: 'Maaloo maqaa meeshaa Afaan Ingiliffaan galchi',
      AppLanguage.am: 'እባክዎ የእቃውን ስም በእንግሊዝኛ ያስገቡ',
    },
    'skEnterPrice': {
      AppLanguage.en: 'Please enter a valid selling price',
      AppLanguage.om: 'Maaloo gatii gurgurtaa sirrii galchi',
      AppLanguage.am: 'እባክዎ ትክክለኛ የመሸጫ ዋጋ ያስገቡ',
    },
    'skSaved': {
      AppLanguage.en: 'saved successfully!',
      AppLanguage.om: 'milkaa\'inaan olkaa\'ame!',
      AppLanguage.am: 'በተሳካ ሁኔታ ተቀምጧል!',
    },
    'skUnitCostOpt': {
      AppLanguage.en: 'Unit Cost (ETB, optional)',
      AppLanguage.om: 'Gatii tokkoo (ETB, dirqama miti)',
      AppLanguage.am: 'የአንዱ ዋጋ (ብር፣ አማራጭ)',
    },
    'skSupplierOpt': {
      AppLanguage.en: 'Supplier (optional)',
      AppLanguage.om: 'Dhiyeessaa (dirqama miti)',
      AppLanguage.am: 'አቅራቢ (አማራጭ)',
    },
    // Storekeeper tank gauge
    'skReorderAt': {
      AppLanguage.en: 'reorder at',
      AppLanguage.om: 'sadarkaa ajajaa',
      AppLanguage.am: 'የመሙያ ደረጃ',
    },
    // Storekeeper period picker
    'storeHandedOut': {
      AppLanguage.en: 'Handed out',
      AppLanguage.om: 'Kenname',
      AppLanguage.am: 'የተሰጡ',
    },
    'storeSuppliesUsedValue': {
      AppLanguage.en: 'Supplies used (value)',
      AppLanguage.om: 'Gatii meeshaalee itti fayyadaman',
      AppLanguage.am: 'ጥቅም ላይ የዋሉ አቅርቦቶች ዋጋ',
    },
    // Supplies used per service (recipes, supplies check, supplies cost)
    'supTitleRecipes': {
      AppLanguage.en: 'Supplies used per service',
      AppLanguage.om: 'Meeshaalee tajaajila tokkoon fayyadaman',
      AppLanguage.am: 'በአገልግሎት የሚውሉ ዕቃዎች',
    },
    'supAdminCardSub': {
      AppLanguage.en: 'How much of each storeroom item one service or package uses',
      AppLanguage.om: 'Tajaajilli ykn paakeejiin tokko meeshaa kuusaa hammam akka fayyadamu',
      AppLanguage.am: 'አንድ አገልግሎት ወይም ፓኬጅ ከመጋዘን ዕቃ ምን ያህል እንደሚጠቀም',
    },
    'supStartingEstimates': {
      AppLanguage.en: 'Starting estimates — correct them as real numbers come in',
      AppLanguage.om: 'Tilmaama jalqabaa — lakkoofsi dhugaa yoo dhufu sirreessaa',
      AppLanguage.am: 'የመነሻ ግምቶች ናቸው — እውነተኛ ቁጥሮች ሲመጡ ያስተካክሏቸው',
    },
    'supVehicleSize': {
      AppLanguage.en: 'Vehicle size',
      AppLanguage.om: 'Guddina konkolaataa',
      AppLanguage.am: 'የተሽከርካሪ መጠን',
    },
    'supVehicleHint': {
      AppLanguage.en: 'Amounts are written for an Automobile. Bigger vehicles use more:',
      AppLanguage.om: 'Hamtaan Automobiilii tokkoof barreeffame. Konkolaattonni guguddaan caalaa fayyadamu:',
      AppLanguage.am: 'መጠኖቹ ለአንድ አውቶሞቢል የተጻፉ ናቸው። ትልልቅ ተሽከርካሪዎች የበለጠ ይጠቀማሉ፦',
    },
    'supTabServices': {
      AppLanguage.en: 'Services',
      AppLanguage.om: 'Tajaajilota',
      AppLanguage.am: 'አገልግሎቶች',
    },
    'supTabPackages': {
      AppLanguage.en: 'Packages',
      AppLanguage.om: 'Paakeejota',
      AppLanguage.am: 'ፓኬጆች',
    },
    'supTabOther': {
      AppLanguage.en: 'Carpet & shower',
      AppLanguage.om: 'Kaarpeetii fi shaawarii',
      AppLanguage.am: 'ምንጣፍ እና ሻወር',
    },
    'supItems': {
      AppLanguage.en: 'items',
      AppLanguage.om: 'meeshaalee',
      AppLanguage.am: 'ዕቃዎች',
    },
    'supServicesWord': {
      AppLanguage.en: 'services',
      AppLanguage.om: 'tajaajilota',
      AppLanguage.am: 'አገልግሎቶች',
    },
    'supKindService': {
      AppLanguage.en: 'SERVICE · EDITABLE',
      AppLanguage.om: 'TAJAAJILA · KAN SIRRAA\'U',
      AppLanguage.am: 'አገልግሎት · የሚስተካከል',
    },
    'supKindPackage': {
      AppLanguage.en: 'PACKAGE · ADDED UP FROM ITS SERVICES',
      AppLanguage.om: 'PAAKEEJII · TAJAAJILOOTA ISAA IRRAA IDA\'AME',
      AppLanguage.am: 'ፓኬጅ · ከአገልግሎቶቹ የተደመረ',
    },
    'supKindOther': {
      AppLanguage.en: 'CARPET & SHOWER · EDITABLE',
      AppLanguage.om: 'KAARPEETII FI SHAAWARII · KAN SIRRAA\'U',
      AppLanguage.am: 'ምንጣፍ እና ሻወር · የሚስተካከል',
    },
    'supMadeOf': {
      AppLanguage.en: 'Made of:',
      AppLanguage.om: 'Kan of keessaa qabu:',
      AppLanguage.am: 'የያዘው፦',
    },
    'supClayExtra': {
      AppLanguage.en: '+ Clay bar',
      AppLanguage.om: '+ Kileey baarii',
      AppLanguage.am: '+ ክሌይ ባር',
    },
    'supNotInStock': {
      AppLanguage.en: 'Not in stock yet',
      AppLanguage.om: 'Ammaaf kuusaa keessa hin jiru',
      AppLanguage.am: 'እስካሁን መጋዘን ውስጥ የለም',
    },
    'supPriceGuess': {
      AppLanguage.en: 'guess',
      AppLanguage.om: 'tilmaama',
      AppLanguage.am: 'ግምት',
    },
    'supRealUsePending': {
      AppLanguage.en: 'Real use: the laptop Super AI fills this after a few weeks of exchanges',
      AppLanguage.om: 'Itti fayyadama dhugaa: Super AI laaptooppii torbanoota muraasa booda ni guuta',
      AppLanguage.am: 'እውነተኛ አጠቃቀም፦ የላፕቶፑ ሱፐር AI ከጥቂት ሳምንታት ልውውጥ በኋላ ይሞላዋል',
    },
    'supPackageNote': {
      AppLanguage.en: 'A package adds up the recipes of its services, so you only correct the services. Tap a service above to edit it.',
      AppLanguage.om: 'Paakeejiin tajaajilootaa isaa ida\'a; kanaaf tajaajilota qofa sirreessitu. Gulaaluuf tajaajila olii tuqaa.',
      AppLanguage.am: 'ፓኬጅ የአገልግሎቶቹን መጠን ይደምራል፤ ስለዚህ አገልግሎቶቹን ብቻ ያስተካክላሉ። ለማስተካከል ከላይ አገልግሎት ይንኩ።',
    },
    'supCarpetNote': {
      AppLanguage.en: 'Carpet amounts are per square metre; shower soap is per person. Vehicle size does not apply.',
      AppLanguage.om: 'Hamtaan kaarpeetii meetira iskuweerii tokkoof; saamunni shaawarii nama tokkoof. Guddinni konkolaataa hin ilaallatu.',
      AppLanguage.am: 'የምንጣፍ መጠን በካሬ ሜትር ነው፤ የሻወር ሳሙና በሰው ነው። የተሽከርካሪ መጠን አይመለከተውም።',
    },
    'supSaveNote': {
      AppLanguage.en: 'Estimates for any period use the amounts saved here.',
      AppLanguage.om: 'Tilmaamni yeroo kamiyyuu hamta asitti olkaa\'ame fayyadama.',
      AppLanguage.am: 'የማንኛውም ጊዜ ግምት እዚህ የተቀመጡትን መጠኖች ይጠቀማል።',
    },
    'supChanged': {
      AppLanguage.en: 'Changed — press Save to use it',
      AppLanguage.om: 'Jijjiirame — fayyadamuuf Olkaa\'i tuqi',
      AppLanguage.am: 'ተቀይሯል — ለመጠቀም አስቀምጥ ይጫኑ',
    },
    'supSaved': {
      AppLanguage.en: 'Saved — Storekeeper and Accountant now use these amounts',
      AppLanguage.om: 'Olkaa\'ame — Kuusaa eegduu fi Herregaan amma hamta kana fayyadamu',
      AppLanguage.am: 'ተቀምጧል — ንብረት ክፍል እና ሂሳብ ሰራተኛ አሁን እነዚህን መጠኖች ይጠቀማሉ',
    },
    'supBackToEstimate': {
      AppLanguage.en: 'Back to starting estimate',
      AppLanguage.om: 'Gara tilmaama jalqabaatti deebi\'i',
      AppLanguage.am: 'ወደ መነሻ ግምት መልስ',
    },
    'supSave': {
      AppLanguage.en: 'Save recipes',
      AppLanguage.om: 'Olkaa\'i',
      AppLanguage.am: 'አስቀምጥ',
    },
    'supStartingTag': {
      AppLanguage.en: 'Starting estimate',
      AppLanguage.om: 'Tilmaama jalqabaa',
      AppLanguage.am: 'የመነሻ ግምት',
    },
    'supCorrectedTag': {
      AppLanguage.en: 'Corrected',
      AppLanguage.om: 'Sirreeffame',
      AppLanguage.am: 'ተስተካክሏል',
    },
    'supPerM2': {
      AppLanguage.en: 'per m²',
      AppLanguage.om: 'm² tokkoof',
      AppLanguage.am: 'በካሬ ሜትር',
    },
    'supPerPerson': {
      AppLanguage.en: 'per person',
      AppLanguage.om: 'nama tokkoof',
      AppLanguage.am: 'በሰው',
    },
    'supCarpetA': {
      AppLanguage.en: 'Carpet — Standard (Type A)',
      AppLanguage.om: 'Kaarpeetii — Idilee (Gosa A)',
      AppLanguage.am: 'ምንጣፍ — መደበኛ (ዓይነት A)',
    },
    'supCarpetB': {
      AppLanguage.en: 'Carpet — Deep clean (Type B)',
      AppLanguage.om: 'Kaarpeetii — Gadi-fageenyaan (Gosa B)',
      AppLanguage.am: 'ምንጣፍ — ጥልቅ እጥበት (ዓይነት B)',
    },
    'supShower': {
      AppLanguage.en: 'Shower',
      AppLanguage.om: 'Shaawarii',
      AppLanguage.am: 'ሻወር',
    },
    'supNoItems': {
      AppLanguage.en: 'No items in this recipe',
      AppLanguage.om: 'Meeshaan kana keessa hin jiru',
      AppLanguage.am: 'በዚህ ውስጥ ዕቃ የለም',
    },
    'supSectionStore': {
      AppLanguage.en: 'Supplies check',
      AppLanguage.om: 'Sakatta\'a meeshaalee',
      AppLanguage.am: 'የዕቃ ፍጆታ ማረጋገጫ',
    },
    'supSectionStoreHint': {
      AppLanguage.en: 'Expected use vs empties returned',
      AppLanguage.om: 'Kan eegamu vs duwwaa deebi\'e',
      AppLanguage.am: 'የሚጠበቅ ፍጆታ ከተመለሱ ባዶዎች ጋር',
    },
    'supSectionAcct': {
      AppLanguage.en: 'Supplies cost',
      AppLanguage.om: 'Baasii meeshaalee',
      AppLanguage.am: 'የዕቃ ወጪ',
    },
    'supSectionAcctHint': {
      AppLanguage.en: 'Estimated cost per package',
      AppLanguage.om: 'Baasii tilmaamaa paakeejii tokkoon',
      AppLanguage.am: 'በፓኬጅ የሚገመት ወጪ',
    },
    'supWorkDone': {
      AppLanguage.en: 'Work done',
      AppLanguage.om: 'Hojii hojjetame',
      AppLanguage.am: 'የተሰራ ስራ',
    },
    'supCarsWord': {
      AppLanguage.en: 'cars',
      AppLanguage.om: 'konkolaattota',
      AppLanguage.am: 'መኪኖች',
    },
    'supShowersWord': {
      AppLanguage.en: 'showers',
      AppLanguage.om: 'shaawarii',
      AppLanguage.am: 'ሻወር',
    },
    'supExpected': {
      AppLanguage.en: 'Expected supplies',
      AppLanguage.om: 'Meeshaalee eegaman',
      AppLanguage.am: 'የሚጠበቅ ዕቃ',
    },
    'supExpectedSub': {
      AppLanguage.en: 'recipes × finished jobs (in-stock items)',
      AppLanguage.om: 'hamta × hojii xumurame (meeshaalee kuusaa keessa jiran)',
      AppLanguage.am: 'መጠን × የተጠናቀቁ ስራዎች (በመጋዘን ያሉ ዕቃዎች)',
    },
    'supFromRecipes': {
      AppLanguage.en: 'Admin recipes × finished jobs',
      AppLanguage.om: 'Hamta Admin × hojii xumurame',
      AppLanguage.am: 'የአድሚን መጠን × የተጠናቀቁ ስራዎች',
    },
    'supUsed': {
      AppLanguage.en: 'Used (empties returned)',
      AppLanguage.om: 'Kan fayyadame (duwwaa deebi\'e)',
      AppLanguage.am: 'የዋለ (የተመለሱ ባዶዎች)',
    },
    'supUsedSub': {
      AppLanguage.en: 'from empty-for-full exchanges',
      AppLanguage.om: 'jijjiirraa duwwaa-guutuu irraa',
      AppLanguage.am: 'ከባዶ-በሙሉ ልውውጦች',
    },
    'supDifference': {
      AppLanguage.en: 'Difference',
      AppLanguage.om: 'Garaagarummaa',
      AppLanguage.am: 'ልዩነት',
    },
    'supItemsUsedMore': {
      AppLanguage.en: 'items used more than expected',
      AppLanguage.om: 'meeshaalee eegamee ol fayyadaman',
      AppLanguage.am: 'ከሚጠበቀው በላይ የዋሉ ዕቃዎች',
    },
    'supPerItem': {
      AppLanguage.en: 'Per storeroom item',
      AppLanguage.om: 'Meeshaa kuusaa tokkoon',
      AppLanguage.am: 'በእያንዳንዱ የመጋዘን ዕቃ',
    },
    'supLumpyNote': {
      AppLanguage.en: 'Empties come back one container at a time, so single days jump around. Compare over a week or more.',
      AppLanguage.om: 'Duwwaan qodaa tokkoon deebi\'a; kanaaf guyyaan tokko ni jijjiirama. Torban tokkoo ol walbira qabaa.',
      AppLanguage.am: 'ባዶዎች አንድ በአንድ ስለሚመለሱ የአንድ ቀን ቁጥር ይዋዥቃል። ከሳምንት በላይ ያወዳድሩ።',
    },
    'supNoWork': {
      AppLanguage.en: 'No finished work in this period yet',
      AppLanguage.om: 'Yeroo kana keessa hojiin xumurame hin jiru',
      AppLanguage.am: 'በዚህ ጊዜ የተጠናቀቀ ስራ የለም',
    },
    'supNotInRecipe': {
      AppLanguage.en: 'Not in any recipe',
      AppLanguage.om: 'Hamta kamiyyuu keessa hin jiru',
      AppLanguage.am: 'በየትኛውም መጠን ውስጥ የለም',
    },
    'supMore': {
      AppLanguage.en: 'More than expected',
      AppLanguage.om: 'Eegamee ol',
      AppLanguage.am: 'ከሚጠበቀው በላይ',
    },
    'supLess': {
      AppLanguage.en: 'Less than expected',
      AppLanguage.om: 'Eegamee gadi',
      AppLanguage.am: 'ከሚጠበቀው በታች',
    },
    'supOnTrack': {
      AppLanguage.en: 'On track',
      AppLanguage.om: 'Sirrii',
      AppLanguage.am: 'በትክክል',
    },
    'supColExpected': {
      AppLanguage.en: 'Expected',
      AppLanguage.om: 'Eegame',
      AppLanguage.am: 'የሚጠበቅ',
    },
    'supColUsed': {
      AppLanguage.en: 'Used',
      AppLanguage.om: 'Fayyadame',
      AppLanguage.am: 'የዋለ',
    },
    'supWhereFrom': {
      AppLanguage.en: 'Where "expected" comes from',
      AppLanguage.om: '"Eegame" eessaa dhufa',
      AppLanguage.am: '"የሚጠበቅ" ከየት ይመጣል',
    },
    'supWhereFromHint': {
      AppLanguage.en: 'Each finished car, carpet and shower × its recipe set by the Admin.',
      AppLanguage.om: 'Konkolaataa, kaarpeetii fi shaawarii xumurame hunda × hamta Admin kaa\'e.',
      AppLanguage.am: 'እያንዳንዱ የተጠናቀቀ መኪና፣ ምንጣፍ እና ሻወር × አድሚን ያስቀመጠው መጠን።',
    },
    'supUnmatched': {
      AppLanguage.en: 'checklist services not recognised (left out)',
      AppLanguage.om: 'tajaajilota hin beekamne (hin hammatamne)',
      AppLanguage.am: 'ያልታወቁ አገልግሎቶች (አልተካተቱም)',
    },
    'supEstimateNote': {
      AppLanguage.en: 'Estimates come from the Admin recipes (starting guesses until corrected). Items not in stock yet use guessed prices.',
      AppLanguage.om: 'Tilmaamni hamta Admin irraa dhufa (hanga sirreeffamutti tilmaama jalqabaa). Meeshaaleen kuusaa keessa hin jirre gatii tilmaamaa fayyadamu.',
      AppLanguage.am: 'ግምቶቹ ከአድሚን መጠኖች ይመጣሉ (እስኪስተካከሉ የመነሻ ግምት ናቸው)። በመጋዘን የሌሉ ዕቃዎች የተገመተ ዋጋ ይጠቀማሉ።',
    },
    'supCustomGroup': {
      AppLanguage.en: 'Custom detailing (checklist)',
      AppLanguage.om: 'Tajaajila filatame (tarree)',
      AppLanguage.am: 'በምርጫ የሚሰራ ዲቴይሊንግ',
    },
    'supCarpetGroup': {
      AppLanguage.en: 'Carpet washing',
      AppLanguage.om: 'Kaarpeetii dhiquu',
      AppLanguage.am: 'የምንጣፍ እጥበት',
    },
    'supRevenue': {
      AppLanguage.en: 'Revenue',
      AppLanguage.om: 'Galii',
      AppLanguage.am: 'ገቢ',
    },
    'supRevenueSub': {
      AppLanguage.en: 'finished cars, carpets and showers',
      AppLanguage.om: 'konkolaataa, kaarpeetii fi shaawarii xumurame',
      AppLanguage.am: 'የተጠናቀቁ መኪኖች፣ ምንጣፎች እና ሻወሮች',
    },
    'supShare': {
      AppLanguage.en: 'Supplies share',
      AppLanguage.om: 'Qooda meeshaalee',
      AppLanguage.am: 'የዕቃ ድርሻ',
    },
    'supShareSub': {
      AppLanguage.en: 'of revenue goes to supplies',
      AppLanguage.om: 'galii keessaa meeshaaleef',
      AppLanguage.am: 'ከገቢው ለዕቃ የሚውል',
    },
    'supAfter': {
      AppLanguage.en: 'Revenue after supplies',
      AppLanguage.om: 'Galii meeshaalee booda',
      AppLanguage.am: 'ከዕቃ ወጪ በኋላ ገቢ',
    },
    'supAfterSub': {
      AppLanguage.en: 'before commission, VAT and overheads',
      AppLanguage.om: 'koomishinii, VAT fi baasii biroo dura',
      AppLanguage.am: 'ከኮሚሽን፣ ቫት እና ሌሎች ወጪዎች በፊት',
    },
    'supPerGroup': {
      AppLanguage.en: 'Per package and service',
      AppLanguage.om: 'Paakeejii fi tajaajila tokkoon',
      AppLanguage.am: 'በፓኬጅ እና በአገልግሎት',
    },
    'supShareBarHint': {
      AppLanguage.en: 'Bar = supplies as a share of that package\'s revenue',
      AppLanguage.om: 'Sararri = qooda meeshaalee galii paakeejii sana keessaa',
      AppLanguage.am: 'አሞሌው = ከዚያ ፓኬጅ ገቢ ለዕቃ የሚውለው ድርሻ',
    },
    'supColDone': {
      AppLanguage.en: 'Done',
      AppLanguage.om: 'Hojjetame',
      AppLanguage.am: 'የተሰራ',
    },
    'supColEstCost': {
      AppLanguage.en: 'Est. supplies',
      AppLanguage.om: 'Meeshaalee tilmaamaa',
      AppLanguage.am: 'የሚገመት ዕቃ',
    },
    'supUsedLine': {
      AppLanguage.en: 'Supplies really used in this period (empties returned, recorded by the Storekeeper)',
      AppLanguage.om: 'Meeshaalee yeroo kana dhugumaan fayyadaman (duwwaa deebi\'e, Kuusaa eegduun galmeesse)',
      AppLanguage.am: 'በዚህ ጊዜ በእውነት የዋሉ ዕቃዎች (የተመለሱ ባዶዎች፣ በንብረት ክፍል የተመዘገቡ)',
    },
    'supRealComputedOn': {
      AppLanguage.en: 'Real use last calculated by the laptop Super AI',
      AppLanguage.om: 'Itti fayyadamni dhugaa yeroo dhumaa Super AI laaptooppiin herregame',
      AppLanguage.am: 'እውነተኛ አጠቃቀም ለመጨረሻ ጊዜ በላፕቶፑ ሱፐር AI የተሰላው',
    },
    'supDaysWord': {
      AppLanguage.en: 'days',
      AppLanguage.om: 'guyyoota',
      AppLanguage.am: 'ቀናት',
    },
    'supRealNoData': {
      AppLanguage.en: 'No empties returned yet',
      AppLanguage.om: 'Ammaaf duwwaan hin deebine',
      AppLanguage.am: 'እስካሁን ባዶ አልተመለሰም',
    },
    'supCollecting': {
      AppLanguage.en: 'Collecting',
      AppLanguage.om: 'Walitti qabaa jira',
      AppLanguage.am: 'በመሰብሰብ ላይ',
    },
    'supEmpties': {
      AppLanguage.en: 'empties returned',
      AppLanguage.om: 'duwwaa deebi\'e',
      AppLanguage.am: 'የተመለሱ ባዶዎች',
    },
    'supRealValue': {
      AppLanguage.en: 'Real',
      AppLanguage.om: 'Dhugaa',
      AppLanguage.am: 'እውነተኛ',
    },
    'supUseReal': {
      AppLanguage.en: 'Use real',
      AppLanguage.om: 'Kan dhugaa fayyadami',
      AppLanguage.am: 'እውነተኛውን ተጠቀም',
    },
    'missedCarKindCar': {
      AppLanguage.en: 'Car wash',
      AppLanguage.om: 'Dhiqannaa konkolaataa',
      AppLanguage.am: 'የመኪና እጥበት',
    },
    'missedCarIsCarpet': {
      AppLanguage.en: 'Carpet',
      AppLanguage.om: 'Kaarpeetii',
      AppLanguage.am: 'ምንጣፍ',
    },
    'missedCarService': {
      AppLanguage.en: 'Service',
      AppLanguage.om: 'Tajaajila',
      AppLanguage.am: 'አገልግሎት',
    },
    'missedCarPrice': {
      AppLanguage.en: 'Price paid (ETB)',
      AppLanguage.om: 'Gatii kaffalame (ETB)',
      AppLanguage.am: 'የተከፈለ ዋጋ (ብር)',
    },
    'missedCarTip': {
      AppLanguage.en: 'Tip (ETB)',
      AppLanguage.om: 'Tippii (ETB)',
      AppLanguage.am: 'ቲፕ (ብር)',
    },
    'missedCarWashedAt': {
      AppLanguage.en: 'Washed at',
      AppLanguage.om: 'Yeroo itti dhiqame',
      AppLanguage.am: 'የታጠበበት ሰዓት',
    },
    'missedCarTime': {
      AppLanguage.en: 'Change time',
      AppLanguage.om: 'Yeroo jijjiiri',
      AppLanguage.am: 'ሰዓት ቀይር',
    },
    'missedCarDate': {
      AppLanguage.en: 'Change date & time',
      AppLanguage.om: 'Guyyaa fi yeroo jijjiiri',
      AppLanguage.am: 'ቀን እና ሰዓት ቀይር',
    },
    'missedCarPaidHow': {
      AppLanguage.en: 'Paid by',
      AppLanguage.om: 'Akkaataa kaffaltii',
      AppLanguage.am: 'የክፍያ ዘዴ',
    },
    'missedCarReceivedBy': {
      AppLanguage.en: 'Money received by',
      AppLanguage.om: 'Maallaqa kan fudhate',
      AppLanguage.am: 'ገንዘቡን የተቀበለው',
    },
    'receivedCashier': {
      AppLanguage.en: 'Cashier',
      AppLanguage.om: 'Kaashiyeera',
      AppLanguage.am: 'ገንዘብ ተቀባይ',
    },
    'receivedManager': {
      AppLanguage.en: 'Operational Manager',
      AppLanguage.om: 'Hoji-gaggeessaa',
      AppLanguage.am: 'ኦፕሬሽን ማኔጀር',
    },
    'receivedAdminBank': {
      AppLanguage.en: 'Admin\'s bank account',
      AppLanguage.om: 'Herrega baankii Bulchaa',
      AppLanguage.am: 'የአስተዳዳሪው የባንክ ሂሳብ',
    },
    'missedCarRef': {
      AppLanguage.en: 'Transaction reference (digital)',
      AppLanguage.om: 'Lakkoofsa daldalaa (dijitaalaa)',
      AppLanguage.am: 'የግብይት ቁጥር (ዲጂታል)',
    },
    'missedCarWashers': {
      AppLanguage.en: 'Washers who washed it',
      AppLanguage.om: 'Dhiqaa kan dhiqan',
      AppLanguage.am: 'ያጠቡት አጣቢዎች',
    },
    'missedCarReason': {
      AppLanguage.en: 'What happened? (e.g. forgot to register)',
      AppLanguage.om: 'Maaltu ta\'e? (fkn galmeessuu irraanfate)',
      AppLanguage.am: 'ምን ሆነ? (ለምሳሌ መመዝገብ ተረስቷል)',
    },
    'missedCarSubmit': {
      AppLanguage.en: 'Send for approval',
      AppLanguage.om: 'Mirkaneessaaf ergi',
      AppLanguage.am: 'ለማጽደቅ ላክ',
    },
    'missedCarSaveAdmin': {
      AppLanguage.en: 'Record (approved)',
      AppLanguage.om: 'Galmeessi (mirkanaa\'eera)',
      AppLanguage.am: 'መዝግብ (ጸድቋል)',
    },
    'missedCarSent': {
      AppLanguage.en: 'Sent to the Admin for approval.',
      AppLanguage.om: 'Mirkaneessaaf Bulchaatti ergameera.',
      AppLanguage.am: 'ለማጽደቅ ለአስተዳዳሪው ተልኳል።',
    },
    'missedCarApproved': {
      AppLanguage.en: 'Approved and recorded.',
      AppLanguage.om: 'Mirkanaa\'ee galmaa\'eera.',
      AppLanguage.am: 'ጸድቆ ተመዝግቧል።',
    },
    'missedCarFutureTime': {
      AppLanguage.en: 'The wash time cannot be in the future.',
      AppLanguage.om: 'Yeroon dhiqannaa kan gara fuulduraa ta\'uu hin danda\'u.',
      AppLanguage.am: 'የእጥበት ሰዓት ወደፊት ሊሆን አይችልም።',
    },
    'missedCarTodayOnly': {
      AppLanguage.en: 'Desks can only report a car washed today. Ask the Admin for older days.',
      AppLanguage.om: 'Deeskiin konkolaataa har\'a dhiqame qofa gabaasuu danda\'a. Guyyoota darbaniif Bulchaa gaafadhu.',
      AppLanguage.am: 'ዴስኮች የዛሬ መኪና ብቻ ማሳወቅ ይችላሉ። ለቀደሙት ቀናት አስተዳዳሪውን ይጠይቁ።',
    },
    'missedCarNotFound': {
      AppLanguage.en: 'This report was not found.',
      AppLanguage.om: 'Gabaasni kun hin argamne.',
      AppLanguage.am: 'ይህ ሪፖርት አልተገኘም።',
    },
    'missedCarPending': {
      AppLanguage.en: 'Waiting for Admin',
      AppLanguage.om: 'Bulchaa eegaa jira',
      AppLanguage.am: 'አስተዳዳሪውን በመጠበቅ ላይ',
    },
    'missedCarStatusApproved': {
      AppLanguage.en: 'Approved',
      AppLanguage.om: 'Mirkanaa\'eera',
      AppLanguage.am: 'ጸድቋል',
    },
    'missedCarStatusRejected': {
      AppLanguage.en: 'Rejected',
      AppLanguage.om: 'Didameera',
      AppLanguage.am: 'ውድቅ ተደርጓል',
    },
    'missedCarApprove': {
      AppLanguage.en: 'Approve',
      AppLanguage.om: 'Mirkaneessi',
      AppLanguage.am: 'አጽድቅ',
    },
    'missedCarReject': {
      AppLanguage.en: 'Reject',
      AppLanguage.om: 'Didi',
      AppLanguage.am: 'ውድቅ አድርግ',
    },
    'missedCarNote': {
      AppLanguage.en: 'Note (optional)',
      AppLanguage.om: 'Yaada (filannoo)',
      AppLanguage.am: 'ማስታወሻ (አማራጭ)',
    },
    'missedCarNone': {
      AppLanguage.en: 'No missed car or carpet services.',
      AppLanguage.om: 'Tajaajilli konkolaataa ykn kaarpeetii irraanfatame hin jiru.',
      AppLanguage.am: 'የተረሳ የመኪና ወይም የምንጣፍ አገልግሎት የለም።',
    },
    'missedCarFillAll': {
      AppLanguage.en: 'Fill in the plate, service, price and what happened.',
      AppLanguage.om: 'Lakkoofsa gabatee, tajaajila, gatii fi maaltu akka ta\'e guuti.',
      AppLanguage.am: 'ታርጋ፣ አገልግሎት፣ ዋጋ እና ምን እንደሆነ ይሙሉ።',
    },
    'gateEntryRegistered': {
      AppLanguage.en: 'Gate entry {plate} registered at {bay}!',
      AppLanguage.om: 'Seensi karraa {plate} {bay} irratti galmaa\'eera!',
      AppLanguage.am: 'የበር መግቢያ {plate} በ{bay} ተመዝግቧል!',
    },
    'phoneBookingRecorded': {
      AppLanguage.en: 'Phone booking {plate} recorded successfully!',
      AppLanguage.om: 'Ajajni bilbilaa {plate} milkaa\'inaan galmaa\'eera!',
      AppLanguage.am: 'የስልክ ትዕዛዝ {plate} በተሳካ ሁኔታ ተመዝግቧል!',
    },
    'bookingNotSavedServer': {
      AppLanguage.en: 'Booking NOT saved: the station server refused it. Nothing was recorded. Try again, or ask the admin.',
      AppLanguage.om: 'Ajajni HIN kuufamne: sarviisiin buufataa didee jira. Homtuu hin galmoofne. Irra deebi\'ii yaali, ykn bulchaa gaafadhu.',
      AppLanguage.am: 'ትዕዛዙ አልተቀመጠም፦ የጣቢያው ሰርቨር አልተቀበለውም። ምንም አልተመዘገበም። እንደገና ይሞክሩ ወይም አስተዳዳሪውን ይጠይቁ።',
    },
    'bookingFailedPrefix': {
      AppLanguage.en: 'Could not complete booking',
      AppLanguage.om: 'Ajaja xumuruun hin danda\'amne',
      AppLanguage.am: 'ትዕዛዙን ማጠናቀቅ አልተቻለም',
    },
    'callingStationPrefix': {
      AppLanguage.en: 'Calling BISHE Station',
      AppLanguage.om: 'Buufata BISHE\'tti bilbilamaa jira',
      AppLanguage.am: 'ወደ ቢሼ ማዕከል እየተደወለ ነው',
    },

    // Database / SQL Packages Localization
    'pkg_silver_name': {
      AppLanguage.en: 'Basic / Silver Package',
      AppLanguage.om: 'Paakeejii Bu\'uuraa / Meetaa',
      AppLanguage.am: 'ቤሲክ / ሲልቨር ፓኬጅ',
    },
    'pkg_silver_desc': {
      AppLanguage.en: 'Basic wash for exterior body and glass clean.',
      AppLanguage.om: 'Dhiqannaa bu\'uuraa qaama alaa fi fuula daawwitii.',
      AppLanguage.am: 'መሰረታዊ የውጭ አካል እና የመስታወት እጥበት።',
    },
    'pkg_gold_name': {
      AppLanguage.en: 'Gold Package (Polish)',
      AppLanguage.om: 'Paakeejii Warqee (Pooliishii)',
      AppLanguage.am: 'ጎልድ ፓኬጅ (ፖሊሽ)',
    },
    'pkg_gold_desc': {
      AppLanguage.en: 'Basic wash plus premium protective body polish.',
      AppLanguage.om: 'Dhiqannaa bu\'uuraa fi pooliishii qulqulluu eegumsa qaamaa.',
      AppLanguage.am: 'መሰረታዊ እጥበት ከፕሪሚየም የቦዲ ፖሊሽ ማብሪያ ጋር።',
    },
    'pkg_plat_interior_name': {
      AppLanguage.en: 'Platinum Interior Detailing',
      AppLanguage.om: 'Pulaatiiniyemii Dhiqannaa Keessoo Guutuu',
      AppLanguage.am: 'ፕላቲነም የውስጥ ሙሉ ዲቴይሊንግ',
    },
    'pkg_plat_interior_desc': {
      AppLanguage.en: 'Seat & floor carpet removed & washing + roof deep cleaning + dashboard detailing.',
      AppLanguage.om: 'Barcuma & karpeeta lafaa baasanii dhiqquu + baaxii qulqulleessuu + daashboordii.',
      AppLanguage.am: 'ወንበርና ምንጣፍ ወጥቶ የሚታጠብ + የጣሪያ ጥልቅ ጽዳት + የዳሽቦርድ ዲቴይሊንግ።',
    },
    'pkg_plat_ext_a_name': {
      AppLanguage.en: 'Platinum Exterior - A',
      AppLanguage.om: 'Pulaatiiniyemii Alaa - Sadarkaa A',
      AppLanguage.am: 'ፕላቲነም የውጭ - ደረጃ ኤ',
    },
    'pkg_plat_ext_a_desc': {
      AppLanguage.en: 'Body Polish + Water Spot removal and gloss treatment.',
      AppLanguage.om: 'Pooliishii qaamaa + bakkoota bishaanii balleessuu fi calaqqisiisuu.',
      AppLanguage.am: 'የቦዲ ፖሊሽ እና የውሃ ምልክት ማጥፊያ ህክምና።',
    },
    'pkg_plat_ext_b_name': {
      AppLanguage.en: 'Platinum Exterior - B',
      AppLanguage.om: 'Pulaatiiniyemii Alaa - Sadarkaa B',
      AppLanguage.am: 'ፕላቲነም የውጭ - ደረጃ ቢ',
    },
    'pkg_plat_ext_b_desc': {
      AppLanguage.en: 'Body + Water Spot + Tire Detailing & rim protection.',
      AppLanguage.om: 'Qaama + bakkoota bishaanii + dhiqannaa & eegumsa gommaa.',
      AppLanguage.am: 'የቦዲ + የውሃ ምልክት ማጥፊያ + የጎማ እና ሪም ዲቴይሊንግ።',
    },
    'pkg_plat_ext_c_name': {
      AppLanguage.en: 'Platinum Exterior - C',
      AppLanguage.om: 'Pulaatiiniyemii Alaa - Sadarkaa C',
      AppLanguage.am: 'ፕላቲነም የውጭ - ደረጃ ሲ',
    },
    'pkg_plat_ext_c_desc': {
      AppLanguage.en: 'Body + Water Spot + Tire Detailing + Headlight restoration.',
      AppLanguage.om: 'Qaama + bishaan + gommaa + ifa ija konkolaataa haaromsuu.',
      AppLanguage.am: 'የቦዲ + የውሃ ምልክት + የጎማ ዲቴይሊንግ + የፊት መብራት ማብሪያ።',
    },
    'pkg_diamond_a_name': {
      AppLanguage.en: 'Diamond Package A',
      AppLanguage.om: 'Paakeejii Daayimandii A',
      AppLanguage.am: 'ዳይመንድ ፓኬጅ ኤ',
    },
    'pkg_diamond_a_desc': {
      AppLanguage.en: 'Interior Full Detailing & Body Polish + Water Spot treatment.',
      AppLanguage.om: 'Dhiqannaa keessoo guutuu & pooliishii qaamaa + bishaan dhabamsiisuu.',
      AppLanguage.am: 'የውስጥ ሙሉ ዲቴይሊንግ እና የቦዲ ፖሊሽ + የውሃ ምልክት ማጥፊያ።',
    },
    'pkg_diamond_b_name': {
      AppLanguage.en: 'Diamond Package B',
      AppLanguage.om: 'Paakeejii Daayimandii B',
      AppLanguage.am: 'ዳይመንድ ፓኬጅ ቢ',
    },
    'pkg_diamond_b_desc': {
      AppLanguage.en: 'Interior Full Detailing & Body + Water Spot + Tire Detailing.',
      AppLanguage.om: 'Dhiqannaa keessoo guutuu & qaama + bishaan + gommaa.',
      AppLanguage.am: 'የውስጥ ሙሉ ዲቴይሊንግ እና ቦዲ + የውሃ ምልክት + የጎማ ዲቴይሊንግ።',
    },
    'pkg_diamond_full_name': {
      AppLanguage.en: 'Diamond Package C (Full)',
      AppLanguage.om: 'Paakeejii Daayimandii Guutuu',
      AppLanguage.am: 'ዳይመንድ ሙሉ ፓኬጅ',
    },
    'pkg_diamond_full_desc': {
      AppLanguage.en: 'The ultimate showroom detail: Full Platinum Interior + Complete Platinum Exterior Level C.',
      AppLanguage.om: 'Sadarkaa olaanaa: Pulaatiiniyemii Keessoo Guutuu + Pulaatiiniyemii Alaa Sadarkaa C guutuu.',
      AppLanguage.am: 'የላቀ የሾውሩም ደረጃ ዲቴይሊንግ፡ ሙሉ የፕላቲነም የውስጥ + የተሟላ የፕላቲነም የውጭ ደረጃ ሲ።',
    },
    'pkg_engine_chem_name': {
      AppLanguage.en: 'Engine Chemical Cleaning',
      AppLanguage.om: 'Qulqullina Keemikaala Motoraa',
      AppLanguage.am: 'የሞተር ኬሚካል እጥበት',
    },
    'pkg_engine_chem_desc': {
      AppLanguage.en: 'Basic / Silver package wash + professional engine chemical degrease.',
      AppLanguage.om: 'Dhiqannaa bu\'uuraa meetaa + dhangala\'aa motoraa keemikaalaan qulqulleessuu.',
      AppLanguage.am: 'የቤሲክ / ሲልቨር እጥበት + የሞተር ኬሚካል ፍላሽ እና ዲግሪዝ።',
    },
    'pkg_express_name': {
      AppLanguage.en: 'Express Foam Wash',
      AppLanguage.om: 'Dhiqannaa Saamunaa Saffisaa',
      AppLanguage.am: 'ፈጣን የአረፋ ሳሙና እጥበት',
    },
    'pkg_express_desc': {
      AppLanguage.en: 'High-pressure water rinse, active snow foam soak, tire shine & hand dry.',
      AppLanguage.om: 'Bishaan dhiibbaa ol-aanaa, saamunaa hoomisaa, cululuqsa gommaafi goggogsuu harkaa.',
      AppLanguage.am: 'በከፍተኛ የውሃ ግፊት ማጠብ፣ ንቁ የሳሙና አረፋ፣ የጎማ ማብሪያና ማድረቅ።',
    },
    'pkg_standard_name': {
      AppLanguage.en: 'Standard Clean & Vacuum',
      AppLanguage.om: 'Qulqullina Idilee & Vaakiyuumii',
      AppLanguage.am: 'መደበኛ ሙሉ እጥበትና ቫኪዩም',
    },
    'pkg_standard_desc': {
      AppLanguage.en: 'Complete exterior body wash plus deep interior vacuum, dashboard wipe & glass cleaning.',
      AppLanguage.om: 'Dhiqannaa alaa guutuu, keessa vaakiyuumii gochuu, daashboordii fi fuula daawwitii qulqulleessuu.',
      AppLanguage.am: 'ሙሉ የውጭ አካል እጥበት፣ የውስጥ ቫኪዩም፣ ዳሽቦርድ ማፅዳትና መስታወት ማብራት።',
    },
    'pkg_deluxe_name': {
      AppLanguage.en: 'Deluxe Spa & Engine Detail',
      AppLanguage.om: 'Ispaa Dilaaksii & Qulqullina Motoraa',
      AppLanguage.am: 'ልዩ ስፓ እና የሞተር እጥበት',
    },
    'pkg_deluxe_desc': {
      AppLanguage.en: 'Comprehensive exterior hand polish, high-temperature interior steam sanitize, engine bay shampoo & synthetic spray wax.',
      AppLanguage.om: 'Pooliishii harkaa, hurka ho\'aan keessa qulqulleessuu, saamunaa motoraa fi waaksii alaa.',
      AppLanguage.am: 'የእጅ ፖሊሽ፣ በከፍተኛ ሙቀት እንፋሎት የውስጥ ማፅዳት፣ የሞተር ሻምፑና የሰም ቅባት።',
    },
    'pkg_executive_name': {
      AppLanguage.en: 'Executive Detailing & Wax',
      AppLanguage.om: 'Dhiqannaa Sadarkaa Olaanaa & Waaksii',
      AppLanguage.am: 'ልዩ የዲቴይሊንግ እና የሰም እጥበት',
    },
    'pkg_executive_desc': {
      AppLanguage.en: 'Showroom finish with clay treatment, machine paste wax, leather balm & underbody wash.',
      AppLanguage.om: 'Haala shooruumii wajjin yaala kileeyii, waaksii maashinii, baalmii gogaa fi dhiqannaa jalaa.',
      AppLanguage.am: 'የሾውሩም ደረጃ ማብሪያ፣ የማሽን ሰም ቅባት፣ የቆዳ ወንበር እንክብካቤ እና የታችኛው ክፍል እጥበት።',
    },
    'pkg_chassis_name': {
      AppLanguage.en: 'Chassis & Engine Flush',
      AppLanguage.om: 'Dhiqannaa Chaasii & Motoraa',
      AppLanguage.am: 'የቻሲስ እና የሞተር እጥበት',
    },
    'pkg_chassis_desc': {
      AppLanguage.en: 'Targeted high-pressure undercarriage rust prevention wash & safe steam engine bay degrease.',
      AppLanguage.om: 'Bishaan dhiibbaa guddaan jala makiinaa dhiqanii dhangala\'aa motoraa hurkaan qulqulleessuu.',
      AppLanguage.am: 'በከፍተኛ የውሃ ግፊት ዝገት መከላከያ የታችኛው ክፍል እጥበት እና የሞተር እንፋሎት ጽዳት።',
    },
    'pkg_mobile_name': {
      AppLanguage.en: 'Mobile At-Home Express Van',
      AppLanguage.om: 'Makiinaa Socho\'aa Mana Keessanitti',
      AppLanguage.am: 'ተንቀሳቃሽ ቫን (ቤትዎ ድረስ)',
    },
    'pkg_mobile_desc': {
      AppLanguage.en: 'Doorstep wash anywhere in Bishoftu. Onboard high-pressure system, spotless deionized water & silent generator.',
      AppLanguage.om: 'Bishoftuu keessatti bakka jirtanitti dhiqannaa. Bishaan qulqulluu fi jenereetara sagalee hin qabne.',
      AppLanguage.am: 'ቢሾፍቱ ውስጥ ባሉበት ቦታ ድረስ መጥቶ ማጠብ። የራሱ የውሃ ታንክና ፀጥተኛ ጄነሬተር ያለው።',
    },

    // Staff Roles
    'roleWasher': {
      AppLanguage.en: 'Washer',
      AppLanguage.om: 'Dhiqaa Konkolaataa',
      AppLanguage.am: 'መኪና አጣቢ',
    },
    'roleCashier': {
      AppLanguage.en: 'Cashier Desk',
      AppLanguage.om: 'Kaashiyara',
      AppLanguage.am: 'ገንዘብ ያዥ',
    },
    'roleAdmin': {
      AppLanguage.en: 'Admin / Manager',
      AppLanguage.om: 'Bulchaa / Hojii Geggeessaa',
      AppLanguage.am: 'አስተዳዳሪ / ስራ አስኪያጅ',
    },
    'roleLeadDetailer': {
      AppLanguage.en: 'Lead Detailer',
      AppLanguage.om: 'Gaggeessaa Qulqullinaa',
      AppLanguage.am: 'ዋና የእጥበት ባለሙያ',
    },
    'roleOperationalManager': {
      AppLanguage.en: 'Operational Manager',
      AppLanguage.om: 'Maneejara Hojii',
      AppLanguage.am: 'ኦፕሬሽን ስራ አስኪያጅ',
    },
    'roleSecondaryAdmin': {
      AppLanguage.en: 'Secondary Admin',
      AppLanguage.om: 'Bulchaa Lammaffaa',
      AppLanguage.am: 'ሁለተኛ አስተዳዳሪ',
    },
    'roleStorekeeperStaff': {
      AppLanguage.en: 'Storekeeper',
      AppLanguage.om: 'Eegaa Kuusaa',
      AppLanguage.am: 'የዕቃ ግምጃ ቤት ኃላፊ',
    },
    'roleAccountantStaff': {
      AppLanguage.en: 'Accountant',
      AppLanguage.om: 'Ogeessa Herregaa',
      AppLanguage.am: 'የሂሳብ ሰራተኛ',
    },
    'roleSecurity': {
      AppLanguage.en: 'Security',
      AppLanguage.om: 'Eegumsa',
      AppLanguage.am: 'ጥበቃ',
    },
    'roleCleaner': {
      AppLanguage.en: 'Cleaner',
      AppLanguage.om: 'Qulqulleessaa',
      AppLanguage.am: 'የጽዳት ሰራተኛ',
    },
    'roleSecretary': {
      AppLanguage.en: 'Secretary',
      AppLanguage.om: 'Barreessaa',
      AppLanguage.am: 'ጸሐፊ',
    },
    'roleCustomStaff': {
      AppLanguage.en: 'Custom (type the title)',
      AppLanguage.om: 'Kan biroo (maqaa hojii barreessi)',
      AppLanguage.am: 'ሌላ (የስራ መደቡን ይጻፉ)',
    },
    'staffMemberRoleLabel': {
      AppLanguage.en: 'Staff member role',
      AppLanguage.om: 'Gahee hojjetaa',
      AppLanguage.am: 'የሰራተኛው የስራ መደብ',
    },
    'staffFullNameLabel': {
      AppLanguage.en: 'Full name',
      AppLanguage.om: 'Maqaa guutuu',
      AppLanguage.am: 'ሙሉ ስም',
    },
    'staffPhoneLabel': {
      AppLanguage.en: 'Phone number',
      AppLanguage.om: 'Lakkoofsa bilbilaa',
      AppLanguage.am: 'ስልክ ቁጥር',
    },
    'customStaffTitle': {
      AppLanguage.en: 'Job title',
      AppLanguage.om: 'Maqaa hojii',
      AppLanguage.am: 'የስራ መደብ ስም',
    },
    'customStaffTitleHint': {
      AppLanguage.en: 'e.g. Driver',
      AppLanguage.om: 'fkn. Konkolaachisaa',
      AppLanguage.am: 'ለምሳሌ ሹፌር',
    },
    'customStaffTitleRequired': {
      AppLanguage.en: 'Type the job title for this staff member.',
      AppLanguage.om: 'Maqaa hojii hojjetaa kanaa barreessi.',
      AppLanguage.am: 'የዚህን ሰራተኛ የስራ መደብ ስም ይጻፉ።',
    },
    'staffSalaryOnly': {
      AppLanguage.en: 'Salary only (no commission)',
      AppLanguage.om: 'Mindaa qofa (komishinii malee)',
      AppLanguage.am: 'ደመወዝ ብቻ (ኮሚሽን የለም)',
    },
    'allStaffMembers': {
      AppLanguage.en: 'All staff members',
      AppLanguage.om: 'Hojjettoota hunda',
      AppLanguage.am: 'ሁሉም ሰራተኞች',
    },
    'staffAttendanceTitle': {
      AppLanguage.en: 'Other staff attendance today',
      AppLanguage.om: 'Argama hojjettoota biroo har\'aa',
      AppLanguage.am: 'የሌሎች ሰራተኞች የዛሬ ክትትል',
    },
    'staffAttendanceSub': {
      AppLanguage.en: 'Cashier, manager, security, cleaner and other staff. Washers are marked in the washer list.',
      AppLanguage.om: 'Kaashiyara, maneejara, eegumsa, qulqulleessaa fi hojjettoota biroo. Dhiqxoonni tarree dhiqxootaa keessatti mallatteeffamu.',
      AppLanguage.am: 'ገንዘብ ያዥ፣ ስራ አስኪያጅ፣ ጥበቃ፣ ጽዳት እና ሌሎች ሰራተኞች። አጣቢዎች በአጣቢዎች ዝርዝር ውስጥ ይመዘገባሉ።',
    },
    'staffAttendanceNone': {
      AppLanguage.en: 'No other staff in the staff list yet.',
      AppLanguage.om: 'Ammaaf hojjettoonni biroo tarree keessa hin jiran.',
      AppLanguage.am: 'እስካሁን በዝርዝሩ ውስጥ ሌሎች ሰራተኞች የሉም።',
    },
    'payrollAllStaffTitle': {
      AppLanguage.en: 'Monthly payroll: all staff',
      AppLanguage.om: 'Kaffaltii mindaa ji\'aa: hojjettoota hunda',
      AppLanguage.am: 'ወርሃዊ የደመወዝ ክፍያ፡ ሁሉም ሰራተኞች',
    },
    'payrollAllStaffSub': {
      AppLanguage.en: 'Salary for every staff member. Washers also get the commission the desks recorded this month. Absent days come from daily attendance.',
      AppLanguage.om: 'Mindaa hojjetaa hundaaf. Dhiqxoonni komishinii deeskiin ji\'a kana galmeesse ni argatu. Guyyoonni hin dhufne argama guyyaa irraa dhufu.',
      AppLanguage.am: 'ለእያንዳንዱ ሰራተኛ ደመወዝ። አጣቢዎች በዚህ ወር ዴስኮቹ የመዘገቡትን ኮሚሽንም ያገኛሉ። የቀሩባቸው ቀናት ከዕለታዊ ክትትል ይመጣሉ።',
    },
    'payrollColStaff': {
      AppLanguage.en: 'Staff',
      AppLanguage.om: 'Hojjetaa',
      AppLanguage.am: 'ሰራተኛ',
    },
    'payrollColAbsent': {
      AppLanguage.en: 'Absent days',
      AppLanguage.om: 'Guyyoota hin dhufne',
      AppLanguage.am: 'የቀሩባቸው ቀናት',
    },
    'payrollColSalary': {
      AppLanguage.en: 'Salary',
      AppLanguage.om: 'Mindaa',
      AppLanguage.am: 'ደመወዝ',
    },
    'payrollColCommission': {
      AppLanguage.en: 'Commission',
      AppLanguage.om: 'Komishinii',
      AppLanguage.am: 'ኮሚሽን',
    },
    'payrollColDue': {
      AppLanguage.en: 'Total due',
      AppLanguage.om: 'Waliigala kaffalamuu qabu',
      AppLanguage.am: 'ጠቅላላ የሚከፈል',
    },
    'payrollColStatus': {
      AppLanguage.en: 'Paid',
      AppLanguage.om: 'Kaffalame',
      AppLanguage.am: 'ተከፍሏል',
    },
    'payrollPayButton': {
      AppLanguage.en: 'Pay',
      AppLanguage.om: 'Kaffali',
      AppLanguage.am: 'ክፈል',
    },
    'payrollNotPaid': {
      AppLanguage.en: 'Not paid yet',
      AppLanguage.om: 'Ammallee hin kaffalamne',
      AppLanguage.am: 'ገና አልተከፈለም',
    },
    'payrollPayTitle': {
      AppLanguage.en: 'Record salary payment',
      AppLanguage.om: 'Kaffaltii mindaa galmeessi',
      AppLanguage.am: 'የደመወዝ ክፍያ መዝግብ',
    },
    'payrollDeductions': {
      AppLanguage.en: 'Deductions (absence, advance) in ETB',
      AppLanguage.om: 'Hir\'isa (hafuu, durgo) ETB',
      AppLanguage.am: 'ተቀናሽ (መቅረት፣ ቅድመ ክፍያ) በብር',
    },
    'payrollDeductionNote': {
      AppLanguage.en: 'Reason for the deduction',
      AppLanguage.om: 'Sababa hir\'isaa',
      AppLanguage.am: 'የተቀናሹ ምክንያት',
    },
    'payrollNetPay': {
      AppLanguage.en: 'Net pay',
      AppLanguage.om: 'Kaffaltii qulqulluu',
      AppLanguage.am: 'የተጣራ ክፍያ',
    },
    'payrollMethodCash': {
      AppLanguage.en: 'Cash',
      AppLanguage.om: 'Maallaqa harkaa',
      AppLanguage.am: 'ጥሬ ገንዘብ',
    },
    'payrollMethodBank': {
      AppLanguage.en: 'Bank',
      AppLanguage.om: 'Baankii',
      AppLanguage.am: 'ባንክ',
    },
    'payrollPayConfirm': {
      AppLanguage.en: 'Record payment',
      AppLanguage.om: 'Kaffaltii galmeessi',
      AppLanguage.am: 'ክፍያውን መዝግብ',
    },
    'payrollTotals': {
      AppLanguage.en: 'Totals',
      AppLanguage.om: 'Waliigala',
      AppLanguage.am: 'ድምር',
    },
    'payrollTotalPaid': {
      AppLanguage.en: 'Paid so far',
      AppLanguage.om: 'Hanga ammaatti kaffalame',
      AppLanguage.am: 'እስካሁን የተከፈለ',
    },
    'payrollCorrect': {
      AppLanguage.en: 'Correct this payment',
      AppLanguage.om: 'Kaffaltii kana sirreessi',
      AppLanguage.am: 'ይህን ክፍያ አስተካክል',
    },
    'payrollPayNotAllowed': {
      AppLanguage.en: 'Only the Accountant or the Super Admin can record salary payments.',
      AppLanguage.om: 'Kaffaltii mindaa galmeessuu kan danda\'an Ogeessa Herregaa ykn Bulchaa Olaanaa qofa.',
      AppLanguage.am: 'የደመወዝ ክፍያ መመዝገብ የሚችሉት ሂሳብ ሹሙ ወይም ዋና አስተዳዳሪው ብቻ ናቸው።',
    },
    'payrollPayFailed': {
      AppLanguage.en: 'The payment was not saved. Check the connection and try again.',
      AppLanguage.om: 'Kaffaltiin hin olkaawamne. Walqunnamtii mirkaneessiitii irra deebi\'aa yaali.',
      AppLanguage.am: 'ክፍያው አልተቀመጠም። ግንኙነቱን አረጋግጠው እንደገና ይሞክሩ።',
    },
    'payrollDeductionInvalid': {
      AppLanguage.en: 'Deductions must be between 0 and the total due.',
      AppLanguage.om: 'Hir\'isni 0 fi waliigala kaffalamuu qabu gidduu ta\'uu qaba.',
      AppLanguage.am: 'ተቀናሹ ከ0 እስከ ጠቅላላ የሚከፈለው መሆን አለበት።',
    },
    'payrollSavedToast': {
      AppLanguage.en: 'Salary payment recorded.',
      AppLanguage.om: 'Kaffaltiin mindaa galmeeffame.',
      AppLanguage.am: 'የደመወዝ ክፍያው ተመዝግቧል።',
    },
    'notSavedBanner': {
      AppLanguage.en: 'change(s) were not saved on the server. Tap to see.',
      AppLanguage.om: 'jijjiirama(ni) sarvara irratti hin olkaa\'amne. Ilaaluuf tuqi.',
      AppLanguage.am: 'ለውጥ(ጦች) በሰርቨሩ ላይ አልተቀመጡም። ለማየት ይንኩ።',
    },
    'notSavedOpen': {
      AppLanguage.en: 'Show',
      AppLanguage.om: 'Agarsiisi',
      AppLanguage.am: 'አሳይ',
    },
    'notSavedTitle': {
      AppLanguage.en: 'Changes not saved',
      AppLanguage.om: 'Jijjiiramoota hin olkaa\'amne',
      AppLanguage.am: 'ያልተቀመጡ ለውጦች',
    },
    'notSavedNone': {
      AppLanguage.en: 'Nothing waiting.',
      AppLanguage.om: 'Homtuu hin eegu.',
      AppLanguage.am: 'ምንም የሚጠብቅ የለም።',
    },
    'notSavedHint': {
      AppLanguage.en: 'The server refused these changes. Send again once the cause is fixed, or remove them (the Admin is told).',
      AppLanguage.om: 'Sarvarri jijjiiramoota kana dideera. Sababni erga sirreeffamee booda irra deebi\'ii ergi, ykn haqi (Bulchaan ni beeksifama).',
      AppLanguage.am: 'ሰርቨሩ እነዚህን ለውጦች አልተቀበለም። ምክንያቱ ከተስተካከለ በኋላ እንደገና ይላኩ ወይም ያስወግዱ (አስተዳዳሪው ይነገረዋል)።',
    },
    'notSavedRetry': {
      AppLanguage.en: 'Send again',
      AppLanguage.om: 'Irra deebi\'ii ergi',
      AppLanguage.am: 'እንደገና ላክ',
    },
    'notSavedRemove': {
      AppLanguage.en: 'Remove',
      AppLanguage.om: 'Haqi',
      AppLanguage.am: 'አስወግድ',
    },
    'notSavedRetryOk': {
      AppLanguage.en: 'Saved.',
      AppLanguage.om: 'Olkaa\'ameera.',
      AppLanguage.am: 'ተቀምጧል።',
    },
    'notSavedRetryFail': {
      AppLanguage.en: 'Still refused. Tell the Admin.',
      AppLanguage.om: 'Ammallee didameera. Bulchaatti himi.',
      AppLanguage.am: 'አሁንም አልተቀበለም። ለአስተዳዳሪው ይንገሩ።',
    },
    'whTitle': {
      AppLanguage.en: 'With the head washer',
      AppLanguage.om: 'Harka hogganaa dhiqattootaa',
      AppLanguage.am: 'በዋና አጣቢው እጅ',
    },
    'whTitleHint': {
      AppLanguage.en: 'What the head washer holds from the store. Each empty he brings back is swapped for a full one, so his float stays the same.',
      AppLanguage.om: 'Wanta hogganaan dhiqattootaa kuusaa irraa qabu. Duwwaan deebi\'u hundi guutuun bakka bu\'a, kanaaf qabeenyi isaa hin jijjiiramu.',
      AppLanguage.am: 'ዋና አጣቢው ከመጋዘን የያዛቸው። የሚመልሰው ባዶ ሁሉ በሙሉ ስለሚተካ የያዘው መጠን አይለወጥም።',
    },
    'whTitleShortHint': {
      AppLanguage.en: 'Floats, exchanges and spot checks',
      AppLanguage.om: 'Kennaa, jijjiirraa fi to\'annoo',
      AppLanguage.am: 'የተሰጡ፣ ልውውጦችና ድንገተኛ ቁጥጥር',
    },
    'whItemsHeld': {
      AppLanguage.en: 'Items held',
      AppLanguage.om: 'Meeshaalee qabaman',
      AppLanguage.am: 'የተያዙ እቃዎች',
    },
    'whToCheck': {
      AppLanguage.en: 'Items to check',
      AppLanguage.om: 'Meeshaalee to\'atamuu qaban',
      AppLanguage.am: 'መፈተሽ ያለባቸው እቃዎች',
    },
    'whWeeklyDue': {
      AppLanguage.en: 'Weekly spot check due: count what the head washer holds.',
      AppLanguage.om: 'To\'annoon torbanii ga\'eera: wanta hogganaan qabu lakkaa\'i.',
      AppLanguage.am: 'ሳምንታዊ ቁጥጥር ደርሷል፦ ዋና አጣቢው የያዘውን ይቁጠሩ።',
    },
    'whNothing': {
      AppLanguage.en: 'Nothing given to the head washer yet. Use Issue initial float in Rapid refill.',
      AppLanguage.om: 'Ammaaf hogganaaf homtuu hin kennamne. Rapid refill keessatti Issue initial float fayyadami.',
      AppLanguage.am: 'ለዋና አጣቢው እስካሁን ምንም አልተሰጠም። በፈጣን መሙያ ውስጥ የመነሻ እቃ መስጫን ይጠቀሙ።',
    },
    'whGiven': {
      AppLanguage.en: 'Float given',
      AppLanguage.om: 'Kenname',
      AppLanguage.am: 'የተሰጠበት',
    },
    'whBy': {
      AppLanguage.en: 'by',
      AppLanguage.om: 'kan',
      AppLanguage.am: 'በ',
    },
    'whExchanges': {
      AppLanguage.en: 'Exchanges (90 days)',
      AppLanguage.om: 'Jijjiirraa (guyyaa 90)',
      AppLanguage.am: 'ልውውጦች (90 ቀን)',
    },
    'whLastExchange': {
      AppLanguage.en: 'Last exchange',
      AppLanguage.om: 'Jijjiirraa dhumaa',
      AppLanguage.am: 'የመጨረሻ ልውውጥ',
    },
    'whUsualDays': {
      AppLanguage.en: 'Usual days between',
      AppLanguage.om: 'Guyyoota idilee gidduu',
      AppLanguage.am: 'የተለመደ የቀናት ልዩነት',
    },
    'whLastCheck': {
      AppLanguage.en: 'Last spot check',
      AppLanguage.om: 'To\'annoo dhumaa',
      AppLanguage.am: 'የመጨረሻ ቁጥጥር',
    },
    'whCheckSlow': {
      AppLanguage.en: 'Check: much longer than usual without an exchange.',
      AppLanguage.om: 'To\'adhu: yeroo idilee caalaa jijjiirraa malee turee.',
      AppLanguage.am: 'ይፈትሹ፦ ከተለመደው በላይ ያለ ልውውጥ ቆይቷል።',
    },
    'whCheckFast': {
      AppLanguage.en: 'Check: exchanged much sooner than usual.',
      AppLanguage.om: 'To\'adhu: yeroo idilee dura jijjiirameera.',
      AppLanguage.am: 'ይፈትሹ፦ ከተለመደው ቀድሞ ተለውጧል።',
    },
    'whHistory': {
      AppLanguage.en: 'History',
      AppLanguage.om: 'Seenaa',
      AppLanguage.am: 'ታሪክ',
    },
    'whSpotCheck': {
      AppLanguage.en: 'Spot check',
      AppLanguage.om: 'To\'annoo',
      AppLanguage.am: 'ድንገተኛ ቁጥጥር',
    },
    'whKindFloat': {
      AppLanguage.en: 'Float',
      AppLanguage.om: 'Kennaa',
      AppLanguage.am: 'መነሻ',
    },
    'whKindCheck': {
      AppLanguage.en: 'Spot check',
      AppLanguage.om: 'To\'annoo',
      AppLanguage.am: 'ቁጥጥር',
    },
    'whKindExchange': {
      AppLanguage.en: 'Exchange',
      AppLanguage.om: 'Jijjiirraa',
      AppLanguage.am: 'ልውውጥ',
    },
    'whFloat': {
      AppLanguage.en: 'Float',
      AppLanguage.om: 'Kennaa',
      AppLanguage.am: 'የተሰጠ መጠን',
    },
    'whCountHint': {
      AppLanguage.en: 'Count the full, partly used and empty containers he holds.',
      AppLanguage.om: 'Kuusaa guutuu, walakkaa fi duwwaa inni qabu lakkaa\'i.',
      AppLanguage.am: 'የያዛቸውን ሙሉ፣ በከፊል የተጠቀሙና ባዶ እቃዎች ይቁጠሩ።',
    },
    'whCounted': {
      AppLanguage.en: 'Counted',
      AppLanguage.om: 'Lakkaa\'ame',
      AppLanguage.am: 'የተቆጠረ',
    },
    'whHeadWasher': {
      AppLanguage.en: 'Head washer',
      AppLanguage.om: 'Hogganaa dhiqattootaa',
      AppLanguage.am: 'ዋና አጣቢ',
    },
    'whSaved': {
      AppLanguage.en: 'Spot check saved.',
      AppLanguage.om: 'To\'annoon olkaa\'ameera.',
      AppLanguage.am: 'ቁጥጥሩ ተቀምጧል።',
    },
    'whSave': {
      AppLanguage.en: 'Save',
      AppLanguage.om: 'Olkaa\'i',
      AppLanguage.am: 'አስቀምጥ',
    },
    'spotCheckStoreOnly': {
      AppLanguage.en: 'Only the Storekeeper or the Admin records a spot check.',
      AppLanguage.om: 'Kuusaa ykn Bulchaa qofatu galmeessa.',
      AppLanguage.am: 'ቁጥጥሩን የሚመዘግበው ንብረት ጠባቂው ወይም አስተዳዳሪው ብቻ ነው።',
    },
    'spotCheckNoFloat': {
      AppLanguage.en: 'Nothing of this item was given to the head washer.',
      AppLanguage.om: 'Meeshaan kun hogganaaf hin kennamne.',
      AppLanguage.am: 'ይህ እቃ ለዋና አጣቢው አልተሰጠም።',
    },
    'histMyDeskOnly': {
      AppLanguage.en: 'My desk only',
      AppLanguage.om: 'Kan deeskii koo qofa',
      AppLanguage.am: 'የእኔ ዴስክ ብቻ',
    },
    'histCars': {
      AppLanguage.en: 'Cars',
      AppLanguage.om: 'Konkolaataa',
      AppLanguage.am: 'መኪኖች',
    },
    'histCarpets': {
      AppLanguage.en: 'Carpets',
      AppLanguage.om: 'Kaarpeetii',
      AppLanguage.am: 'ምንጣፎች',
    },
    'histShowers': {
      AppLanguage.en: 'Showers',
      AppLanguage.om: 'Dhiqannaa',
      AppLanguage.am: 'ሻወር',
    },
    'histShop': {
      AppLanguage.en: 'Shop',
      AppLanguage.om: 'Suuqii',
      AppLanguage.am: 'ሱቅ',
    },
    'histTotal': {
      AppLanguage.en: 'Total',
      AppLanguage.om: 'Waliigala',
      AppLanguage.am: 'ጠቅላላ',
    },
    'histShowerList': {
      AppLanguage.en: 'Showers in this period',
      AppLanguage.om: 'Dhiqannaa yeroo kanaa',
      AppLanguage.am: 'በዚህ ጊዜ ያሉ ሻወሮች',
    },
    'histShopList': {
      AppLanguage.en: 'Shop sales in this period',
      AppLanguage.om: 'Gurgurtaa suuqii yeroo kanaa',
      AppLanguage.am: 'በዚህ ጊዜ ያሉ የሱቅ ሽያጮች',
    },
    'histNothing': {
      AppLanguage.en: 'Nothing in this period.',
      AppLanguage.om: 'Yeroo kana keessa homtuu hin jiru.',
      AppLanguage.am: 'በዚህ ጊዜ ምንም የለም።',
    },
    'showerBatchRedCashier': {
      AppLanguage.en: 'Red tickets (Cashier)',
      AppLanguage.om: 'Tikeettii diimaa (Kaashiyeera)',
      AppLanguage.am: 'ቀይ ትኬቶች (ገንዘብ ተቀባይ)',
    },
    'showerBatchBlueManager': {
      AppLanguage.en: 'Blue tickets (Manager)',
      AppLanguage.om: 'Tikeettii cuquliisa (Manaajera)',
      AppLanguage.am: 'ሰማያዊ ትኬቶች (ማኔጀር)',
    },
    'showerBatchSoapsStore': {
      AppLanguage.en: 'Shower soaps (Storekeeper)',
      AppLanguage.om: 'Saamunaa dhiqannaa (Kuusaa)',
      AppLanguage.am: 'የሻወር ሳሙናዎች (ንብረት ጠባቂ)',
    },
    'showerBatchNoTickets': {
      AppLanguage.en: 'No ticket batch. Ask the Admin for tickets.',
      AppLanguage.om: 'Tikeettiin hin jiru. Bulchaa gaafadhu.',
      AppLanguage.am: 'የትኬት ጥቅል የለም። አስተዳዳሪውን ይጠይቁ።',
    },
    'showerBatchNoSoaps': {
      AppLanguage.en: 'No soap batch. Ask the Admin for soaps.',
      AppLanguage.om: 'Saamunni hin jiru. Bulchaa gaafadhu.',
      AppLanguage.am: 'የሳሙና ጥቅል የለም። አስተዳዳሪውን ይጠይቁ።',
    },
    'showerBatchTicketsLeft': {
      AppLanguage.en: 'Tickets left',
      AppLanguage.om: 'Tikeettii hafe',
      AppLanguage.am: 'የቀሩ ትኬቶች',
    },
    'showerBatchSoapsLeft': {
      AppLanguage.en: 'Soaps left',
      AppLanguage.om: 'Saamunaa hafe',
      AppLanguage.am: 'የቀሩ ሳሙናዎች',
    },
    'showerBatchLow': {
      AppLanguage.en: 'Few left. Finish this batch and ask for the next one.',
      AppLanguage.om: 'Muraasatu hafe. Kana xumuriitii kan itti aanu gaafadhu.',
      AppLanguage.am: 'ጥቂት ቀርተዋል። ይህን ጨርሰው ቀጣዩን ይጠይቁ።',
    },
    'showerBatchFinish': {
      AppLanguage.en: 'Finish batch',
      AppLanguage.om: 'Xumuri',
      AppLanguage.am: 'ጥቅሉን ጨርስ',
    },
    'showerBatchReconcileTitle': {
      AppLanguage.en: 'Reconcile the batch',
      AppLanguage.om: 'Walsimsiisa',
      AppLanguage.am: 'ጥቅሉን አስታርቅ',
    },
    'showerBatchGiven': {
      AppLanguage.en: 'Given',
      AppLanguage.om: 'Kenname',
      AppLanguage.am: 'የተሰጠ',
    },
    'showerBatchRecorded': {
      AppLanguage.en: 'Shower persons recorded in the app',
      AppLanguage.om: 'Namoota appii keessatti galmaa\'an',
      AppLanguage.am: 'በመተግበሪያው የተመዘገቡ ሰዎች',
    },
    'showerBatchMoneyRecorded': {
      AppLanguage.en: 'Money recorded in the app',
      AppLanguage.om: 'Maallaqa appii keessatti galmaa\'e',
      AppLanguage.am: 'በመተግበሪያው የተመዘገበ ገንዘብ',
    },
    'showerBatchLeftByApp': {
      AppLanguage.en: 'Should be left',
      AppLanguage.om: 'Hafuu qaba',
      AppLanguage.am: 'መቅረት ያለበት',
    },
    'showerBatchCountTickets': {
      AppLanguage.en: 'Tickets left (count them)',
      AppLanguage.om: 'Tikeettii hafe (lakkaa\'i)',
      AppLanguage.am: 'የቀሩ ትኬቶች (ይቁጠሩ)',
    },
    'showerBatchCountSoaps': {
      AppLanguage.en: 'Soaps left (count them)',
      AppLanguage.om: 'Saamunaa hafe (lakkaa\'i)',
      AppLanguage.am: 'የቀሩ ሳሙናዎች (ይቁጠሩ)',
    },
    'showerBatchMissing': {
      AppLanguage.en: 'Missing',
      AppLanguage.om: 'Kan dhabame',
      AppLanguage.am: 'የጎደለ',
    },
    'showerBatchExtra': {
      AppLanguage.en: 'Extra',
      AppLanguage.om: 'Kan dabalame',
      AppLanguage.am: 'ትርፍ',
    },
    'showerBatchReason': {
      AppLanguage.en: 'Reason for the difference',
      AppLanguage.om: 'Sababa garaagarummaa',
      AppLanguage.am: 'የልዩነቱ ምክንያት',
    },
    'showerBatchConfirm': {
      AppLanguage.en: 'Reconcile',
      AppLanguage.om: 'Walsimsiisi',
      AppLanguage.am: 'አስታርቅ',
    },
    'showerBatchClosedOk': {
      AppLanguage.en: 'Batch reconciled. The Admin can give the next one.',
      AppLanguage.om: 'Walsimsiifameera. Bulchaan kan itti aanu kennuu danda\'a.',
      AppLanguage.am: 'ጥቅሉ ታርቋል። አስተዳዳሪው ቀጣዩን መስጠት ይችላል።',
    },
    'showerBatchesTitle': {
      AppLanguage.en: 'Shower tickets and soaps',
      AppLanguage.om: 'Tikeettii fi saamunaa dhiqannaa',
      AppLanguage.am: 'የሻወር ትኬቶችና ሳሙናዎች',
    },
    'showerBatchesHint': {
      AppLanguage.en: 'Red tickets for the Cashier, blue for the Manager, soaps for the Storekeeper. Each shower person paid uses one ticket and one soap.',
      AppLanguage.om: 'Diimaan Kaashiyeeraaf, cuquliisni Manaajeraaf, saamunni Kuusaaf. Namni kaffale tokko tikeettii tokkoo fi saamunaa tokko fayyadama.',
      AppLanguage.am: 'ቀይ ለገንዘብ ተቀባይ፣ ሰማያዊ ለማኔጀር፣ ሳሙና ለንብረት ጠባቂ። የከፈለ እያንዳንዱ ሰው አንድ ትኬትና አንድ ሳሙና ይጠቀማል።',
    },
    'showerBatchHistory': {
      AppLanguage.en: 'Last reconciliations',
      AppLanguage.om: 'Walsimsiisota dhumaa',
      AppLanguage.am: 'የመጨረሻ ማስታረቆች',
    },
    'showerBatchNoneOpen': {
      AppLanguage.en: 'no batch in use',
      AppLanguage.om: 'kan hojjetu hin jiru',
      AppLanguage.am: 'በሥራ ላይ ያለ ጥቅል የለም',
    },
    'showerBatchGive': {
      AppLanguage.en: 'Give batch',
      AppLanguage.om: 'Kenni',
      AppLanguage.am: 'ጥቅል ስጥ',
    },
    'showerBatchQty': {
      AppLanguage.en: 'How many',
      AppLanguage.om: 'Meeqa',
      AppLanguage.am: 'ስንት',
    },
    'showerBatchAdminOnly': {
      AppLanguage.en: 'Only the Admin gives batches.',
      AppLanguage.om: 'Bulchaa qofatu kenna.',
      AppLanguage.am: 'ጥቅል የሚሰጠው አስተዳዳሪው ብቻ ነው።',
    },
    'showerBatchQtyInvalid': {
      AppLanguage.en: 'Enter a valid number.',
      AppLanguage.om: 'Lakkoofsa sirrii galchi.',
      AppLanguage.am: 'ትክክለኛ ቁጥር ያስገቡ።',
    },
    'showerBatchStillOpen': {
      AppLanguage.en: 'This holder still has a batch in use. It must be reconciled first.',
      AppLanguage.om: 'Kun ammallee kan hojjetu qaba. Dursa walsimsiifamuu qaba.',
      AppLanguage.am: 'ይህ ባለቤት አሁንም በሥራ ላይ ያለ ጥቅል አለው። መጀመሪያ መታረቅ አለበት።',
    },
    'showerBatchSaveError': {
      AppLanguage.en: 'Batch not saved. Check the internet and try again.',
      AppLanguage.om: 'Hin olkaa\'amne. Interneetii ilaaliitii irra deebi\'i.',
      AppLanguage.am: 'ጥቅሉ አልተቀመጠም። ኢንተርኔቱን አይተው እንደገና ይሞክሩ።',
    },
    'showerBatchNotYours': {
      AppLanguage.en: 'This batch belongs to another holder.',
      AppLanguage.om: 'Kun kan nama biraati.',
      AppLanguage.am: 'ይህ ጥቅል የሌላ ባለቤት ነው።',
    },
    'showerBatchNone': {
      AppLanguage.en: 'No batch in use.',
      AppLanguage.om: 'Kan hojjetu hin jiru.',
      AppLanguage.am: 'በሥራ ላይ ያለ ጥቅል የለም።',
    },
    'showerBatchReasonNeeded': {
      AppLanguage.en: 'Write the reason for the difference.',
      AppLanguage.om: 'Sababa garaagarummaa barreessi.',
      AppLanguage.am: 'የልዩነቱን ምክንያት ይጻፉ።',
    },
    'paymentAlreadyRecordedElsewhere': {
      AppLanguage.en: 'This car was already paid on another phone. Nothing was charged twice.',
      AppLanguage.om: 'Konkolaataan kun bilbila biraa irratti duraan kaffalameera. Si\'a lama hin kaffalamne.',
      AppLanguage.am: 'ይህ መኪና በሌላ ስልክ ቀድሞ ተከፍሏል። ሁለት ጊዜ አልተከፈለም።',
    },
    'paymentRecordedOk': {
      AppLanguage.en: 'Payment of {amount} recorded.',
      AppLanguage.om: 'Kaffaltiin {amount} galmaa\'eera.',
      AppLanguage.am: 'የ{amount} ክፍያ ተመዝግቧል።',
    },
    'paymentTipIncluded': {
      AppLanguage.en: 'includes {tip} tip',
      AppLanguage.om: 'tiippii {tip} of keessaa qaba',
      AppLanguage.am: '{tip} ቲፕ ያካትታል',
    },
    'paymentSaveError': {
      AppLanguage.en: 'Payment not saved',
      AppLanguage.om: 'Kaffaltiin hin olkaa\'amne',
      AppLanguage.am: 'ክፍያው አልተቀመጠም',
    },
    'aiScanningReceipt': {
      AppLanguage.en: 'Reading the receipt reference...',
      AppLanguage.om: 'Lakkoofsa nagahee dubbisaa jira...',
      AppLanguage.am: 'የደረሰኙን ቁጥር በማንበብ ላይ...',
    },
    'invalidDepositAmount': {
      AppLanguage.en: 'Enter a valid deposit amount.',
      AppLanguage.om: 'Hanga galchaa sirrii galchi.',
      AppLanguage.am: 'ትክክለኛ የተቀማጭ መጠን ያስገቡ።',
    },
    'depositExceedsCash': {
      AppLanguage.en: 'Deposit is more than the cash you hold ({amount}).',
      AppLanguage.om: 'Galchaan maallaqa harka kee jiru ({amount}) caala.',
      AppLanguage.am: 'ተቀማጩ በእጅዎ ካለው ጥሬ ገንዘብ ({amount}) ይበልጣል።',
    },
    'depositRecordedOk': {
      AppLanguage.en: 'Deposit of {amount} to {account} recorded.',
      AppLanguage.om: 'Galchaan {amount} gara {account} galmaa\'eera.',
      AppLanguage.am: 'የ{amount} ተቀማጭ ወደ {account} ተመዝግቧል።',
    },
    'depositSaveError': {
      AppLanguage.en: 'Deposit not saved',
      AppLanguage.om: 'Galchaan hin olkaa\'amne',
      AppLanguage.am: 'ተቀማጩ አልተቀመጠም',
    },
    'bayAssignError': {
      AppLanguage.en: 'Bay not assigned',
      AppLanguage.om: 'Iddoon dhiqannaa hin ramadamne',
      AppLanguage.am: 'ቤይ አልተመደበም',
    },
    'closingSaveError': {
      AppLanguage.en: 'Closing not saved',
      AppLanguage.om: 'Cufiinsi hin olkaa\'amne',
      AppLanguage.am: 'መዝጊያው አልተቀመጠም',
    },
    'physicalHandoverCash': {
      AppLanguage.en: 'Cash to hand over:',
      AppLanguage.om: 'Maallaqa harkaan kennamu:',
      AppLanguage.am: 'የሚረከብ ጥሬ ገንዘብ:',
    },
    'bookingDeleteError': {
      AppLanguage.en: 'Booking not deleted',
      AppLanguage.om: 'Galmeen hin haqamne',
      AppLanguage.am: 'ምዝገባው አልተሰረዘም',
    },
    'bookingUpdateError': {
      AppLanguage.en: 'Booking not updated',
      AppLanguage.om: 'Galmeen hin haaromne',
      AppLanguage.am: 'ምዝገባው አልተሻሻለም',
    },
    'invalidExpenseAmount': {
      AppLanguage.en: 'Enter a valid expense amount.',
      AppLanguage.om: 'Hanga baasii sirrii galchi.',
      AppLanguage.am: 'ትክክለኛ የወጪ መጠን ያስገቡ።',
    },
    'pettyCashSaveError': {
      AppLanguage.en: 'Petty cash not saved',
      AppLanguage.om: 'Baasiin xiqqaan hin olkaa\'amne',
      AppLanguage.am: 'አነስተኛ ወጪው አልተቀመጠም',
    },
    'weeklyReportError': {
      AppLanguage.en: 'Weekly report not sent',
      AppLanguage.om: 'Gabaasni torbanii hin ergamne',
      AppLanguage.am: 'ሳምንታዊ ሪፖርቱ አልተላከም',
    },
    'queueExportedCsv': {
      AppLanguage.en: 'Queue exported to CSV',
      AppLanguage.om: 'Tarreen gara CSV ergameera',
      AppLanguage.am: 'ወረፋው ወደ CSV ተልኳል',
    },
    'rdReceivedBack': {
      AppLanguage.en: 'Count what comes back',
      AppLanguage.om: 'Kan deebi\'e lakkaa\'i',
      AppLanguage.am: 'የተመለሰውን ቁጠሪ',
    },
    'rdReceivedHint': {
      AppLanguage.en: 'Count the unsold items the desk hands back to you. Your count goes with the code; the desk only confirms it.',
      AppLanguage.om: 'Meeshaalee hin gurguramin kan deeskiin siif deebisu lakkaa\'i. Lakkoofsi kee koodii wajjin deema; deeskiin qofa mirkaneessa.',
      AppLanguage.am: 'ዴስኩ የሚመልስልሽን ያልተሸጡ ዕቃዎች ቁጠሪ። ቆጠራሽ ከኮዱ ጋር ይሄዳል፤ ዴስኩ ያረጋግጣል ብቻ።',
    },
    'rdMakeCode': {
      AppLanguage.en: 'Make the code',
      AppLanguage.om: 'Koodii uumi',
      AppLanguage.am: 'ኮዱን ፍጠሪ',
    },
    'rdCountedByStore': {
      AppLanguage.en: 'counted by the Storekeeper',
      AppLanguage.om: 'kuusaan kan lakkaa\'e',
      AppLanguage.am: 'በዕቃ ግምጃ ቤቱ የተቆጠረ',
    },
    'rdWaitForCount': {
      AppLanguage.en: 'Hand the unsold items to the Storekeeper. She counts them and gives you the code.',
      AppLanguage.om: 'Meeshaalee hin gurguramin kuusaatti kenni. Ishiin lakkoofteeti koodii siif kenniti.',
      AppLanguage.am: 'ያልተሸጡትን ዕቃዎች ለዕቃ ግምጃ ቤቱ ስጪ። ቆጥራ ኮዱን ትሰጥሻለች።',
    },
    'skcTitle': {
      AppLanguage.en: 'Daily closing',
      AppLanguage.om: 'Cufiinsa guyyaa',
      AppLanguage.am: 'የዕለት መዝጊያ',
    },
    'skcHint': {
      AppLanguage.en: 'Codes for the desks, head washer\'s stock card, soap, deliveries',
      AppLanguage.om: 'Koodii deeskii, kaardii kuusaa hogganaa miicaa, saamunaa, meeshaalee galan',
      AppLanguage.am: 'የዴስክ ኮዶች፣ የዋና አጣቢው የዕቃ ካርድ፣ ሳሙና፣ የገቡ ዕቃዎች',
    },
    'skcClosedToday': {
      AppLanguage.en: 'Closed today',
      AppLanguage.om: 'Har\'a cufameera',
      AppLanguage.am: 'ዛሬ ተዘግቷል',
    },
    'skcNotClosed': {
      AppLanguage.en: 'Not closed yet today',
      AppLanguage.om: 'Har\'a hin cufamne',
      AppLanguage.am: 'ዛሬ ገና አልተዘጋም',
    },
    'skcIssueCashier': {
      AppLanguage.en: 'The Cashier\'s desk card is not confirmed with your code',
      AppLanguage.om: 'Kaardiin deeskii Kaashiraa koodii keetiin hin mirkanoofne',
      AppLanguage.am: 'የገንዘብ ተቀባዩ የዴስክ ካርድ በኮድሽ አልተረጋገጠም',
    },
    'skcIssueSheet': {
      AppLanguage.en: 'No photo of the stock card the head washer signed',
      AppLanguage.om: 'Suuraan kaardii kuusaa hogganaan miicaa mallatteesse hin jiru',
      AppLanguage.am: 'ዋና አጣቢው የፈረመበት የዕቃ ካርድ ፎቶ የለም',
    },
    'skcIssueDiff': {
      AppLanguage.en: 'A delivery was signed with a difference',
      AppLanguage.om: 'Meeshaan galan garaagarummaan mallatteeffame',
      AppLanguage.am: 'አንድ የገባ ዕቃ በልዩነት ተፈርሟል',
    },
    'skcIssueWaiting': {
      AppLanguage.en: 'A purchase is still waiting for your count and signature',
      AppLanguage.om: 'Bittaan lakkoofsaa fi mallattoo kee eeggachaa jira',
      AppLanguage.am: 'አንድ ግዢ ቆጠራሽንና ፊርማሽን እየጠበቀ ነው',
    },
    'skcWasherCardTitle': {
      AppLanguage.en: 'Stock card: items taken by the head washer',
      AppLanguage.om: 'Kaardii kuusaa: meeshaalee hogganaan miicaa fudhate',
      AppLanguage.am: 'የዕቃ ካርድ፦ ዋና አጣቢው የወሰዳቸው ዕቃዎች',
    },
    'skcUnit': {
      AppLanguage.en: 'Unit',
      AppLanguage.om: 'Safartuu',
      AppLanguage.am: 'መለኪያ',
    },
    'skcReceiver': {
      AppLanguage.en: 'Received by',
      AppLanguage.om: 'Kan fudhate',
      AppLanguage.am: 'የተቀበለው',
    },
    'skcHeadWasher': {
      AppLanguage.en: 'Head washer',
      AppLanguage.om: 'Hogganaa miicaa',
      AppLanguage.am: 'ዋና አጣቢ',
    },
    'skcStorekeeper': {
      AppLanguage.en: 'Storekeeper',
      AppLanguage.om: 'Kuusaa',
      AppLanguage.am: 'ዕቃ ግምጃ ቤት',
    },
    'skcAlreadyClosed': {
      AppLanguage.en: 'Today is already closed.',
      AppLanguage.om: 'Har\'i dursee cufameera.',
      AppLanguage.am: 'ዛሬ አስቀድሞ ተዘግቷል።',
    },
    'skcClosedOk': {
      AppLanguage.en: 'Day closed. Everything is confirmed.',
      AppLanguage.om: 'Guyyaan cufameera. Hundi mirkanaa\'eera.',
      AppLanguage.am: 'ቀኑ ተዘግቷል። ሁሉም ተረጋግጧል።',
    },
    'skcClosedIssues': {
      AppLanguage.en: 'Day closed. Open items were sent to the Admin.',
      AppLanguage.om: 'Guyyaan cufameera. Wantoonni hin xumuramne Bulchaatti ergamaniiru.',
      AppLanguage.am: 'ቀኑ ተዘግቷል። ያልተጠናቀቁት ለአስተዳዳሪው ተልከዋል።',
    },
    'skcClosedAt': {
      AppLanguage.en: 'Closed',
      AppLanguage.om: 'Cufame',
      AppLanguage.am: 'የተዘጋው',
    },
    'skcCashierCard': {
      AppLanguage.en: 'Cashier\'s desk card',
      AppLanguage.om: 'Kaardii deeskii Kaashiraa',
      AppLanguage.am: 'የገንዘብ ተቀባይ የዴስክ ካርድ',
    },
    'skcLinesToConfirm': {
      AppLanguage.en: 'items to confirm: give the Cashier your code',
      AppLanguage.om: 'meeshaalee mirkanaa\'uu qaban: koodii kee Kaashiraaf kenni',
      AppLanguage.am: 'የሚረጋገጡ ዕቃዎች፦ ኮድሽን ለገንዘብ ተቀባዩ ስጪ',
    },
    'skcConfirmed': {
      AppLanguage.en: 'Confirmed today',
      AppLanguage.om: 'Har\'a mirkanaa\'eera',
      AppLanguage.am: 'ዛሬ ተረጋግጧል',
    },
    'skcManagerCard': {
      AppLanguage.en: 'Manager\'s desk card (night)',
      AppLanguage.om: 'Kaardii deeskii Hoji-gaggeessaa (halkan)',
      AppLanguage.am: 'የሥራ አስኪያጅ የዴስክ ካርድ (ማታ)',
    },
    'skcManagerMorning': {
      AppLanguage.en: 'items open: he confirms them with your code in the morning',
      AppLanguage.om: 'meeshaalee banaa: ganama koodii keetiin ni mirkaneessa',
      AppLanguage.am: 'ክፍት ዕቃዎች፦ ጠዋት በኮድሽ ያረጋግጣቸዋል',
    },
    'skcWasherTitle': {
      AppLanguage.en: 'Head washer: items taken today',
      AppLanguage.om: 'Hogganaa miicaa: meeshaalee har\'a fudhataman',
      AppLanguage.am: 'ዋና አጣቢ፦ ዛሬ የተወሰዱ ዕቃዎች',
    },
    'skcNothingTaken': {
      AppLanguage.en: 'Nothing taken today.',
      AppLanguage.om: 'Har\'a homtuu hin fudhatamne.',
      AppLanguage.am: 'ዛሬ ምንም አልተወሰደም።',
    },
    'skcPrintCard': {
      AppLanguage.en: 'Print stock card to sign',
      AppLanguage.om: 'Kaardii kuusaa mallatteessuuf maxxansi',
      AppLanguage.am: 'ለፊርማ የዕቃ ካርድ አትሚ',
    },
    'skcUploadSheet': {
      AppLanguage.en: 'Upload photo of the signed card',
      AppLanguage.om: 'Suuraa kaardii mallatteeffame olkaa\'i',
      AppLanguage.am: 'የተፈረመውን ካርድ ፎቶ ጫኚ',
    },
    'skcSheetAttached': {
      AppLanguage.en: 'Signed card photo attached',
      AppLanguage.om: 'Suuraan kaardii mallatteeffame maxxanfameera',
      AppLanguage.am: 'የተፈረመው ካርድ ፎቶ ተያይዟል',
    },
    'skcSoapTitle': {
      AppLanguage.en: 'Shower soap',
      AppLanguage.om: 'Saamunaa dhiqannaa',
      AppLanguage.am: 'የሻወር ሳሙና',
    },
    'skcUsedToday': {
      AppLanguage.en: 'Used today',
      AppLanguage.om: 'Har\'a kan fayyadame',
      AppLanguage.am: 'ዛሬ የተጠቀሙበት',
    },
    'skcLeft': {
      AppLanguage.en: 'Left in store',
      AppLanguage.om: 'Kuusaa keessatti kan hafe',
      AppLanguage.am: 'በመጋዘን የቀረ',
    },
    'skcDeliveriesTitle': {
      AppLanguage.en: 'Deliveries signed today',
      AppLanguage.om: 'Meeshaalee har\'a mallatteeffaman',
      AppLanguage.am: 'ዛሬ የተፈረሙ የገቡ ዕቃዎች',
    },
    'skcNoDeliveries': {
      AppLanguage.en: 'No delivery signed today.',
      AppLanguage.om: 'Har\'a meeshaan mallatteeffame hin jiru.',
      AppLanguage.am: 'ዛሬ የተፈረመ የገባ ዕቃ የለም።',
    },
    'skcLowTitle': {
      AppLanguage.en: 'Low and empty items',
      AppLanguage.om: 'Meeshaalee xiqqaatanii fi dhumatan',
      AppLanguage.am: 'ያነሱና ያለቁ ዕቃዎች',
    },
    'skcOpenItems': {
      AppLanguage.en: 'Will be recorded as open and sent to the Admin:',
      AppLanguage.om: 'Akka banaatti galmeeffamee Bulchaatti ni ergama:',
      AppLanguage.am: 'እንደ ክፍት ተመዝግቦ ለአስተዳዳሪው ይላካል፦',
    },
    'skcCloseBtn': {
      AppLanguage.en: 'Close my day',
      AppLanguage.om: 'Guyyaa koo cufi',
      AppLanguage.am: 'ቀኔን ዝጋ',
    },
    'skcListTitle': {
      AppLanguage.en: 'Storekeeper daily closings',
      AppLanguage.om: 'Cufiinsa guyyaa kuusaa',
      AppLanguage.am: 'የዕቃ ግምጃ ቤት የዕለት መዝጊያዎች',
    },
    'skcNone': {
      AppLanguage.en: 'No closing yet.',
      AppLanguage.om: 'Hanga ammaatti cufiinsi hin jiru.',
      AppLanguage.am: 'እስካሁን መዝጊያ የለም።',
    },
    'skcViewSheet': {
      AppLanguage.en: 'Signed stock card',
      AppLanguage.om: 'Kaardii kuusaa mallatteeffame',
      AppLanguage.am: 'የተፈረመ የዕቃ ካርድ',
    },
    'puTitle': {
      AppLanguage.en: 'Purchases',
      AppLanguage.om: 'Bittaawwan',
      AppLanguage.am: 'ግዢዎች',
    },
    'puRecordBtn': {
      AppLanguage.en: 'Record purchase',
      AppLanguage.om: 'Bittaa galmeessi',
      AppLanguage.am: 'ግዢ መዝግብ',
    },
    'puSupplier': {
      AppLanguage.en: 'Supplier',
      AppLanguage.om: 'Dhiyeessaa',
      AppLanguage.am: 'አቅራቢ',
    },
    'puNote': {
      AppLanguage.en: 'Note',
      AppLanguage.om: 'Yaadannoo',
      AppLanguage.am: 'ማስታወሻ',
    },
    'puInvoice': {
      AppLanguage.en: 'Invoice photo',
      AppLanguage.om: 'Suuraa nagahee',
      AppLanguage.am: 'የደረሰኝ ፎቶ',
    },
    'puInvoiceAttached': {
      AppLanguage.en: 'Invoice attached',
      AppLanguage.om: 'Nagaheen maxxanfameera',
      AppLanguage.am: 'ደረሰኝ ተያይዟል',
    },
    'puAddLine': {
      AppLanguage.en: 'Add item',
      AppLanguage.om: 'Meeshaa dabali',
      AppLanguage.am: 'ዕቃ ጨምር',
    },
    'puItem': {
      AppLanguage.en: 'Item',
      AppLanguage.om: 'Meeshaa',
      AppLanguage.am: 'ዕቃ',
    },
    'puQty': {
      AppLanguage.en: 'Quantity',
      AppLanguage.om: 'Baay\'ina',
      AppLanguage.am: 'ብዛት',
    },
    'puUnitCost': {
      AppLanguage.en: 'Unit cost (ETB)',
      AppLanguage.om: 'Gatii tokkoo (ETB)',
      AppLanguage.am: 'የአንዱ ዋጋ (ብር)',
    },
    'puSave': {
      AppLanguage.en: 'Save purchase',
      AppLanguage.om: 'Bittaa olkaa\'i',
      AppLanguage.am: 'ግዢውን አስቀምጥ',
    },
    'puSaved': {
      AppLanguage.en: 'Purchase saved. The Storekeeper will count and sign for it.',
      AppLanguage.om: 'Bittaan olkaa\'ameera. Kuusaan lakkaa\'ee ni mallatteessa.',
      AppLanguage.am: 'ግዢው ተቀምጧል። ዕቃ ግምጃ ቤቱ ቆጥራ ትፈርማለች።',
    },
    'puNoLines': {
      AppLanguage.en: 'Add at least one item with a quantity.',
      AppLanguage.om: 'Yoo xiqqaate meeshaa tokko baay\'ina wajjin dabali.',
      AppLanguage.am: 'ቢያንስ አንድ ዕቃ ከብዛቱ ጋር ጨምር።',
    },
    'puPending': {
      AppLanguage.en: 'Waiting for the Storekeeper',
      AppLanguage.om: 'Kuusaa eeggachaa jira',
      AppLanguage.am: 'ዕቃ ግምጃ ቤቱን በመጠበቅ ላይ',
    },
    'puReceived': {
      AppLanguage.en: 'Signed by',
      AppLanguage.om: 'Kan mallatteesse',
      AppLanguage.am: 'የፈረመው',
    },
    'puDifference': {
      AppLanguage.en: 'with a difference',
      AppLanguage.om: 'garaagarummaa qaba',
      AppLanguage.am: 'ልዩነት ያለው',
    },
    'puOrdered': {
      AppLanguage.en: 'Bought',
      AppLanguage.om: 'Kan bitame',
      AppLanguage.am: 'የተገዛ',
    },
    'puCounted': {
      AppLanguage.en: 'Counted',
      AppLanguage.om: 'Kan lakkaa\'ame',
      AppLanguage.am: 'የተቆጠረ',
    },
    'puNone': {
      AppLanguage.en: 'No purchases yet.',
      AppLanguage.om: 'Hanga ammaatti bittaan hin jiru.',
      AppLanguage.am: 'እስካሁን ግዢ የለም።',
    },
    'puIncomingTitle': {
      AppLanguage.en: 'Incoming deliveries',
      AppLanguage.om: 'Meeshaalee dhufan',
      AppLanguage.am: 'የሚገቡ ዕቃዎች',
    },
    'puNoIncoming': {
      AppLanguage.en: 'No delivery waiting. The Admin records each purchase first.',
      AppLanguage.om: 'Meeshaan eeggatu hin jiru. Bulchaan dura bittaa galmeessa.',
      AppLanguage.am: 'የሚጠበቅ ዕቃ የለም። አስተዳዳሪው መጀመሪያ ግዢውን ይመዘግባል።',
    },
    'puCountSign': {
      AppLanguage.en: 'Count and sign',
      AppLanguage.om: 'Lakkaa\'iitii mallatteessi',
      AppLanguage.am: 'ቆጥረህ ፈርም',
    },
    'puSignName': {
      AppLanguage.en: 'Your name (signature)',
      AppLanguage.om: 'Maqaa kee (mallattoo)',
      AppLanguage.am: 'ስምህ (ፊርማ)',
    },
    'puSignBtn': {
      AppLanguage.en: 'Sign: the items are now in my care',
      AppLanguage.om: 'Mallatteessi: meeshaaleen amma itti gaafatamummaa koo jala jiru',
      AppLanguage.am: 'ፈርም፦ ዕቃዎቹ አሁን በእኔ ኃላፊነት ስር ናቸው',
    },
    'puSigned': {
      AppLanguage.en: 'Delivery signed. The stock is updated.',
      AppLanguage.om: 'Meeshaan mallatteeffameera. Kuusaan haaromfameera.',
      AppLanguage.am: 'ዕቃው ተፈርሟል። ክምችቱ ታድሷል።',
    },
    'puSignNeedName': {
      AppLanguage.en: 'Write your name to sign.',
      AppLanguage.om: 'Mallatteessuuf maqaa kee barreessi.',
      AppLanguage.am: 'ለመፈረም ስምህን ጻፍ።',
    },
    'puViewInvoice': {
      AppLanguage.en: 'Invoice',
      AppLanguage.om: 'Nagahee',
      AppLanguage.am: 'ደረሰኝ',
    },
    'puShop': {
      AppLanguage.en: 'shop',
      AppLanguage.om: 'suuqii',
      AppLanguage.am: 'ሱቅ',
    },
    'woWriteOffBtn': {
      AppLanguage.en: 'Write off',
      AppLanguage.om: 'Haqi',
      AppLanguage.am: 'ሰርዝ (ቀንስ)',
    },
    'woTitle': {
      AppLanguage.en: 'Write-off request',
      AppLanguage.om: 'Gaaffii haquu',
      AppLanguage.am: 'የመቀነስ ጥያቄ',
    },
    'woQty': {
      AppLanguage.en: 'Quantity to write off',
      AppLanguage.om: 'Baay\'ina haqamu',
      AppLanguage.am: 'የሚቀነስ ብዛት',
    },
    'woReason': {
      AppLanguage.en: 'Reason (damaged, expired, lost...)',
      AppLanguage.om: 'Sababa (miidhame, yeroon darbe, bade...)',
      AppLanguage.am: 'ምክንያት (የተበላሸ፣ ጊዜው ያለፈ፣ የጠፋ...)',
    },
    'woOutOfUse': {
      AppLanguage.en: 'Also take the item out of use',
      AppLanguage.om: 'Meeshaa kana fayyadama ala godhi',
      AppLanguage.am: 'ዕቃውን ከአገልግሎትም አውጣ',
    },
    'woOutOfUseShort': {
      AppLanguage.en: 'out of use',
      AppLanguage.om: 'fayyadama ala',
      AppLanguage.am: 'ከአገልግሎት ውጪ',
    },
    'woSend': {
      AppLanguage.en: 'Send to the Super Admin',
      AppLanguage.om: 'Bulchaa Olaanaatti ergi',
      AppLanguage.am: 'ለዋና አስተዳዳሪ ላክ',
    },
    'woSent': {
      AppLanguage.en: 'Request sent. The Super Admin decides.',
      AppLanguage.om: 'Gaaffiin ergameera. Bulchaan Olaanaan ni murteessa.',
      AppLanguage.am: 'ጥያቄው ተልኳል። ዋና አስተዳዳሪው ይወስናል።',
    },
    'woDone': {
      AppLanguage.en: 'Write-off done.',
      AppLanguage.om: 'Haqiinsi raawwatameera.',
      AppLanguage.am: 'መቀነሱ ተከናውኗል።',
    },
    'woNeedReason': {
      AppLanguage.en: 'Write the reason and a quantity (or choose out of use).',
      AppLanguage.om: 'Sababa fi baay\'ina barreessi (ykn fayyadama ala filadhu).',
      AppLanguage.am: 'ምክንያቱንና ብዛቱን ጻፍ (ወይም ከአገልግሎት ውጪን ምረጥ)።',
    },
    'woWaiting': {
      AppLanguage.en: 'Write-off waiting for the Super Admin',
      AppLanguage.om: 'Haqiinsi Bulchaa Olaanaa eeggachaa jira',
      AppLanguage.am: 'መቀነሱ ዋና አስተዳዳሪውን እየጠበቀ ነው',
    },
    'woListTitle': {
      AppLanguage.en: 'Write-off requests',
      AppLanguage.om: 'Gaaffiiwwan haqiinsaa',
      AppLanguage.am: 'የመቀነስ ጥያቄዎች',
    },
    'woApprove': {
      AppLanguage.en: 'Approve',
      AppLanguage.om: 'Raggaasisi',
      AppLanguage.am: 'አጽድቅ',
    },
    'woReject': {
      AppLanguage.en: 'Reject',
      AppLanguage.om: 'Didi',
      AppLanguage.am: 'ውድቅ አድርግ',
    },
    'woApproved': {
      AppLanguage.en: 'Approved',
      AppLanguage.om: 'Raggaafame',
      AppLanguage.am: 'ጸድቋል',
    },
    'woRejected': {
      AppLanguage.en: 'Rejected',
      AppLanguage.om: 'Didame',
      AppLanguage.am: 'ውድቅ ተደርጓል',
    },
    'woOnlySuper': {
      AppLanguage.en: 'Only the Super Admin can decide.',
      AppLanguage.om: 'Bulchaa Olaanaa qofatu murteessuu danda\'a.',
      AppLanguage.am: 'መወሰን የሚችለው ዋና አስተዳዳሪው ብቻ ነው።',
    },
    'woNone': {
      AppLanguage.en: 'No write-off requests.',
      AppLanguage.om: 'Gaaffiin haqiinsaa hin jiru.',
      AppLanguage.am: 'የመቀነስ ጥያቄ የለም።',
    },
    'expenseAddBtn': {
      AppLanguage.en: 'Add',
      AppLanguage.om: 'Dabaluu',
      AppLanguage.am: 'ጨምር',
    },
    'expenseAddCustom': {
      AppLanguage.en: 'Add another expense',
      AppLanguage.om: 'Baasii biraa dabaluu',
      AppLanguage.am: 'ሌላ ወጪ ጨምር',
    },
    'expenseAutoWord': {
      AppLanguage.en: 'Filled in by the app',
      AppLanguage.om: 'Appiin guutame',
      AppLanguage.am: 'በመተግበሪያው የተሞላ',
    },
    'expenseCustomAmount': {
      AppLanguage.en: 'Amount (ETB)',
      AppLanguage.om: 'Hanga (ETB)',
      AppLanguage.am: 'መጠን (ብር)',
    },
    'expenseCustomLabel': {
      AppLanguage.en: 'What is it for?',
      AppLanguage.om: 'Maaliif?',
      AppLanguage.am: 'ለምንድነው?',
    },
    'expenseCustomTitle': {
      AppLanguage.en: 'Other expense',
      AppLanguage.om: 'Baasii biraa',
      AppLanguage.am: 'ሌላ ወጪ',
    },
    'expenseHintChemicals': {
      AppLanguage.en: 'Cost of the empty-for-full exchanges this month (change it to override)',
      AppLanguage.om: 'Gatii jijjiirraa duwwaa-guutuu ji\'a kanaa (jijjiiruun ni dandaa\'ama)',
      AppLanguage.am: 'የዚህ ወር ባዶ በሙሉ ልውውጥ ዋጋ (ለመለወጥ ይችላሉ)',
    },
    'expenseHintMisc': {
      AppLanguage.en: 'Petty cash paid this month (change it to override)',
      AppLanguage.om: 'Maallaqa xixiqqaa ji\'a kana kaffalame (jijjiiruun ni dandaa\'ama)',
      AppLanguage.am: 'በዚህ ወር ከፔቲ ካሽ የተከፈለ (ለመለወጥ ይችላሉ)',
    },
    'expenseHintVat': {
      AppLanguage.en: '15% of the money paid into Brighten\'s accounts (change it to override)',
      AppLanguage.om: 'Maallaqa Brightenitti galeen 15% (jijjiiruun ni dandaa\'ama)',
      AppLanguage.am: 'ወደ ብራይተን ሂሳብ ከገባ ገንዘብ 15% (ለመለወጥ ይችላሉ)',
    },
    'rdCashier': {
      AppLanguage.en: 'Cashier',
      AppLanguage.om: 'Kaashira',
      AppLanguage.am: 'ገንዘብ ተቀባይ',
    },
    'rdManager': {
      AppLanguage.en: 'Manager',
      AppLanguage.om: 'Hoggantuu',
      AppLanguage.am: 'ማናጀር',
    },
    'rdMore': {
      AppLanguage.en: 'More',
      AppLanguage.om: 'Kan biroo',
      AppLanguage.am: 'ተጨማሪ',
    },
    'rdHandOut': {
      AppLanguage.en: 'Hand out',
      AppLanguage.om: 'Kenni',
      AppLanguage.am: 'ስጥ',
    },
    'rdHandOutTitle': {
      AppLanguage.en: 'Hand items to a desk',
      AppLanguage.om: 'Meeshaalee desk tokkoof kenni',
      AppLanguage.am: 'እቃዎችን ለዴስክ ስጥ',
    },
    'rdHandOutDone': {
      AppLanguage.en: 'Handed to the desk. It must sign before selling.',
      AppLanguage.om: 'Deskiif kennameera. Utuu hin gurguriin mallattoo isaa kaa\'uu qaba.',
      AppLanguage.am: 'ለዴስኩ ተሰጥቷል። ከመሸጡ በፊት መፈረም አለበት።',
    },
    'rdNotEnough': {
      AppLanguage.en: 'Not enough in the store',
      AppLanguage.om: 'Kuusaa keessa gahaa hin ta\'u',
      AppLanguage.am: 'በመጋዘን በቂ የለም',
    },
    'rdInStore': {
      AppLanguage.en: 'In store',
      AppLanguage.om: 'Kuusaa keessa',
      AppLanguage.am: 'በመጋዘን',
    },
    'rdQty': {
      AppLanguage.en: 'Quantity',
      AppLanguage.om: 'Baay\'ina',
      AppLanguage.am: 'ብዛት',
    },
    'rdItemWord': {
      AppLanguage.en: 'Item',
      AppLanguage.om: 'Meeshaa',
      AppLanguage.am: 'እቃ',
    },
    'rdDeskCards': {
      AppLanguage.en: 'Desk stock card',
      AppLanguage.om: 'Kaardii kuusaa desk',
      AppLanguage.am: 'የዴስክ የእቃ ካርድ',
    },
    'rdWaitingSign': {
      AppLanguage.en: 'waiting for signature',
      AppLanguage.om: 'mallattoo eegaa jira',
      AppLanguage.am: 'ፊርማ በመጠበቅ ላይ',
    },
    'rdTaken': {
      AppLanguage.en: 'Taken',
      AppLanguage.om: 'Fudhatame',
      AppLanguage.am: 'የተወሰደ',
    },
    'rdSold': {
      AppLanguage.en: 'Sold',
      AppLanguage.om: 'Gurguramee',
      AppLanguage.am: 'የተሸጠ',
    },
    'rdLeft': {
      AppLanguage.en: 'Left',
      AppLanguage.om: 'Hafe',
      AppLanguage.am: 'የቀረ',
    },
    'rdClosingCode': {
      AppLanguage.en: 'Closing code',
      AppLanguage.om: 'Koodii cufaa',
      AppLanguage.am: 'የመዝጊያ ኮድ',
    },
    'rdNoItemsOnCard': {
      AppLanguage.en: 'Nothing on this card',
      AppLanguage.om: 'Kaardii kana irratti homaa hin jiru',
      AppLanguage.am: 'በዚህ ካርድ ላይ ምንም የለም',
    },
    'rdShortages': {
      AppLanguage.en: 'Shortages at closing',
      AppLanguage.om: 'Hir\'ina yeroo cufaa',
      AppLanguage.am: 'በመዝጊያ ጊዜ የተገኘ ጉድለት',
    },
    'rdShortWord': {
      AppLanguage.en: 'short',
      AppLanguage.om: 'hir\'ate',
      AppLanguage.am: 'ጉድለት',
    },
    'rdMyCard': {
      AppLanguage.en: 'My stock card',
      AppLanguage.om: 'Kaardii kuusaa koo',
      AppLanguage.am: 'የእኔ የእቃ ካርድ',
    },
    'rdSign': {
      AppLanguage.en: 'Sign for these items',
      AppLanguage.om: 'Meeshaalee kanaaf mallattoo kaa\'i',
      AppLanguage.am: 'ለእነዚህ እቃዎች ፈርም',
    },
    'rdSignHint': {
      AppLanguage.en: 'Count the items, then sign. You can sell them only after you sign.',
      AppLanguage.om: 'Meeshaalee lakkaa\'i, booda mallattoo kaa\'i. Erga mallattoo kaa\'attee booda qofa gurguruu dandeessa.',
      AppLanguage.am: 'እቃዎቹን ቆጥረው ይፈርሙ። ከፈረሙ በኋላ ብቻ መሸጥ ይችላሉ።',
    },
    'rdSigned': {
      AppLanguage.en: 'Signed',
      AppLanguage.om: 'Mallattoo kaa\'ameera',
      AppLanguage.am: 'ተፈርሟል',
    },
    'rdNotOnCard': {
      AppLanguage.en: 'Not on your card. Ask the Storekeeper for this item.',
      AppLanguage.om: 'Kaardii keessan irra hin jiru. Kuusaa-eegaa kana gaafadhaa.',
      AppLanguage.am: 'በካርድዎ ላይ የለም። እቃ ጠባቂውን ይጠይቁ።',
    },
    'rdOnMyCard': {
      AppLanguage.en: 'On my card',
      AppLanguage.om: 'Kaardii koo irra',
      AppLanguage.am: 'በካርዴ ላይ',
    },
    'rdConfirmTitle': {
      AppLanguage.en: 'Confirm your stock card',
      AppLanguage.om: 'Kaardii kuusaa keessan mirkaneessaa',
      AppLanguage.am: 'የእቃ ካርድዎን ያረጋግጡ',
    },
    'rdConfirmHint': {
      AppLanguage.en: 'Check the list (taken, sold, returned) and enter the code the Storekeeper gives you.',
      AppLanguage.om: 'Tarree (fudhatame, gurgurame, deebi\'e) ilaalaa, koodii kuusaa-eegaan isiniif kennu galchaa.',
      AppLanguage.am: 'ዝርዝሩን (የተወሰደ፣ የተሸጠ፣ የተመለሰ) ይመልከቱ፤ እቃ ጠባቂው የሚሰጥዎትን ኮድ ያስገቡ።',
    },
    'rdReturned': {
      AppLanguage.en: 'Returned',
      AppLanguage.om: 'Kan deebi\'e',
      AppLanguage.am: 'የተመለሰ',
    },
    'rdOtp': {
      AppLanguage.en: 'Storekeeper\'s code',
      AppLanguage.om: 'Koodii kuusaa-eegaa',
      AppLanguage.am: 'የእቃ ጠባቂ ኮድ',
    },
    'rdConfirmBtn': {
      AppLanguage.en: 'Confirm',
      AppLanguage.om: 'Mirkaneessi',
      AppLanguage.am: 'አረጋግጥ',
    },
    'rdWrongCode': {
      AppLanguage.en: 'Wrong code',
      AppLanguage.om: 'Koodiin dogoggora',
      AppLanguage.am: 'ኮዱ ትክክል አይደለም',
    },
    'rdConfirmed': {
      AppLanguage.en: 'Stock card confirmed',
      AppLanguage.om: 'Kaardiin kuusaa mirkanaa\'eera',
      AppLanguage.am: 'የእቃ ካርድ ተረጋግጧል',
    },
    'rdConfirmFirst': {
      AppLanguage.en: 'Confirm the retail items you took from the Storekeeper (with his code) before closing.',
      AppLanguage.om: 'Utuu hin cufiin meeshaalee kuusaa-eegaa irraa fudhattan koodii isaatiin mirkaneessaa.',
      AppLanguage.am: 'ከመዝጋትዎ በፊት ከእቃ ጠባቂው የወሰዷቸውን እቃዎች በኮዱ ያረጋግጡ።',
    },
    'rdOverviewTitle': {
      AppLanguage.en: 'Shop stock',
      AppLanguage.om: 'Kuusaa suuqii',
      AppLanguage.am: 'የሱቅ እቃ',
    },
    'pnlMonthlyExpensesShare': {
      AppLanguage.en: 'Monthly expenses (rent, chemicals, tax, misc)',
      AppLanguage.om: 'Baasii ji\'aa (kiraa, keemikaala, gibira, kan biroo)',
      AppLanguage.am: 'ወርሃዊ ወጪዎች (ኪራይ፣ ኬሚካል፣ ግብር፣ ልዩ ልዩ)',
    },
    'kpiWashersSub': {
      AppLanguage.en: 'Car shares × own rate, before monthly expenses',
      AppLanguage.om: 'Qooda konkolaataa × dhibbentaa, baasii ji\'aa dura',
      AppLanguage.am: 'የመኪና ድርሻ × መቶኛ፣ ከወር ወጪ በፊት',
    },
    'kpiCarsSub': {
      AppLanguage.en: 'Cars paid in this period',
      AppLanguage.om: 'Konkolaattota yeroo kana kaffalaman',
      AppLanguage.am: 'በዚህ ጊዜ የተከፈሉ መኪኖች',
    },
    'kpiCarpetsSub': {
      AppLanguage.en: 'Carpets paid in this period',
      AppLanguage.om: 'Kaarpeetii yeroo kana kaffalaman',
      AppLanguage.am: 'በዚህ ጊዜ የተከፈሉ ምንጣፎች',
    },
    'kpiShowersSub': {
      AppLanguage.en: 'Shower users in this period',
      AppLanguage.om: 'Fayyadamtoota shaawarii yeroo kanaa',
      AppLanguage.am: 'በዚህ ጊዜ ሻወር የወሰዱ',
    },
    'kpiShopSub': {
      AppLanguage.en: 'Shop items sold in this period',
      AppLanguage.om: 'Meeshaalee suuqii yeroo kana gurguraman',
      AppLanguage.am: 'በዚህ ጊዜ የተሸጡ የሱቅ እቃዎች',
    },
    'accountantHubSub': {
      AppLanguage.en: 'Audits, payroll, expenses and statements',
      AppLanguage.om: 'Odiitii, kaffaltii hojjettootaa, baasii fi gabaasa',
      AppLanguage.am: 'ኦዲት፣ ደመወዝ፣ ወጪዎች እና መግለጫዎች',
    },
    'sentinelCardTitle': {
      AppLanguage.en: 'Bank SMS & receipts check',
      AppLanguage.om: 'Mirkaneessa SMS baankii fi nagahee',
      AppLanguage.am: 'የባንክ SMS እና ደረሰኝ ማጣሪያ',
    },
    'sentinelCardSub': {
      AppLanguage.en: 'CBE, Awash & Telebirr SMS matched to payments',
      AppLanguage.om: 'SMS CBE, Awash fi Telebirr kaffaltii waliin walsimsiifame',
      AppLanguage.am: 'CBE፣ አዋሽ እና ቴሌብር SMS ከክፍያዎች ጋር ይመሳከራል',
    },
    'customersAdsCardSub': {
      AppLanguage.en: 'Customer reviews, TikTok reels and the cashier SMS number',
      AppLanguage.om: 'Yaada maamiltootaa, viidiyoo TikTok fi lakkoofsa SMS kaashiraa',
      AppLanguage.am: 'የደንበኞች አስተያየት፣ የቲክቶክ ቪዲዮዎች እና የገንዘብ ተቀባይ SMS ቁጥር',
    },
    'ownerCashierCar': {
      AppLanguage.en: 'Cashier\'s car',
      AppLanguage.om: 'Konkolaataa Kaashiraa',
      AppLanguage.am: 'የገንዘብ ተቀባይዋ መኪና',
    },
    'ownerManagerCar': {
      AppLanguage.en: 'Manager\'s car',
      AppLanguage.om: 'Konkolaataa Manaajeraa',
      AppLanguage.am: 'የማኔጀሩ መኪና',
    },
    'payByCashierOnly': {
      AppLanguage.en: 'Booked by the Cashier: she collects the payment',
      AppLanguage.om: 'Kaashiraan galmaa\'e: kaffaltii ishee sassaabdi',
      AppLanguage.am: 'በገንዘብ ተቀባይዋ የተመዘገበ፤ ክፍያውን እሷ ትቀበላለች',
    },
    'payByManagerOnly': {
      AppLanguage.en: 'Booked by the Manager: he collects the payment',
      AppLanguage.om: 'Manaajeraan galmaa\'e: kaffaltii inni sassaaba',
      AppLanguage.am: 'በማኔጀሩ የተመዘገበ፤ ክፍያውን እሱ ይቀበላል',
    },
    'transferToManager': {
      AppLanguage.en: 'Give to Manager',
      AppLanguage.om: 'Manaajeraaf kenni',
      AppLanguage.am: 'ለማኔጀሩ ስጥ',
    },
    'transferToCashier': {
      AppLanguage.en: 'Give to Cashier',
      AppLanguage.om: 'Kaashiraaf kenni',
      AppLanguage.am: 'ለገንዘብ ተቀባይዋ ስጥ',
    },
    'transferAllToManager': {
      AppLanguage.en: 'Leaving? Give all my unpaid cars to the Manager',
      AppLanguage.om: 'Deemtaa? Konkolaattota koo hin kaffalamne hunda Manaajeraaf kenni',
      AppLanguage.am: 'ልትሄጂ ነው? ያልተከፈሉ መኪኖቼን በሙሉ ለማኔጀሩ ስጥ',
    },
    'transferAllToCashier': {
      AppLanguage.en: 'Leaving? Give all my unpaid cars to the Cashier',
      AppLanguage.om: 'Deemtaa? Konkolaattota koo hin kaffalamne hunda Kaashiraaf kenni',
      AppLanguage.am: 'ልትሄድ ነው? ያልተከፈሉ መኪኖቼን በሙሉ ለገንዘብ ተቀባይዋ ስጥ',
    },
    'transferAllToManagerConfirm': {
      AppLanguage.en: 'Give all your unpaid cars to the Manager? He will collect their payments.',
      AppLanguage.om: 'Konkolaattota kee hin kaffalamne hunda Manaajeraaf kennitaa? Kaffaltii isaanii inni sassaaba.',
      AppLanguage.am: 'ያልተከፈሉ መኪኖችሽን በሙሉ ለማኔጀሩ ትሰጫለሽ? ክፍያቸውን እሱ ይቀበላል።',
    },
    'transferAllToCashierConfirm': {
      AppLanguage.en: 'Give all your unpaid cars to the Cashier? She will collect their payments.',
      AppLanguage.om: 'Konkolaattota kee hin kaffalamne hunda Kaashiraaf kennitaa? Kaffaltii isaanii ishee sassaabdi.',
      AppLanguage.am: 'ያልተከፈሉ መኪኖችህን በሙሉ ለገንዘብ ተቀባይዋ ትሰጣለህ? ክፍያቸውን እሷ ትቀበላለች።',
    },
    'carTransferredToManager': {
      AppLanguage.en: 'given to the Manager',
      AppLanguage.om: 'Manaajeraaf kennameera',
      AppLanguage.am: 'ለማኔጀሩ ተሰጥቷል',
    },
    'carTransferredToCashier': {
      AppLanguage.en: 'given to the Cashier',
      AppLanguage.om: 'Kaashiraaf kennameera',
      AppLanguage.am: 'ለገንዘብ ተቀባይዋ ተሰጥቷል',
    },
    'closingTipsThisShift': {
      AppLanguage.en: 'Tips of this shift',
      AppLanguage.om: 'Tiippii hojii kanaa',
      AppLanguage.am: 'የዚህ ፈረቃ ቲፕ',
    },
    'closingTipsEarlierUnpaid': {
      AppLanguage.en: 'Earlier tips not yet signed for',
      AppLanguage.om: 'Tiippii duraa ammallee hin mallatteeffamne',
      AppLanguage.am: 'ገና ያልተፈረመበት የቀደመ ቲፕ',
    },
    'keepWithMeOption': {
      AppLanguage.en: 'Keep with me (settle later)',
      AppLanguage.om: 'Na bira tursi (booda xumuri)',
      AppLanguage.am: 'ከእኔ ጋር ይቆይ (በኋላ አስረክባለሁ)',
    },
    'keepWithMeSub': {
      AppLanguage.en: 'Take the cash above the float home; deposit it later with a photo, or bring it to your next closing. Overdue at the end of your next day\'s shift.',
      AppLanguage.om: 'Callaa maallaqa jalqabaa ol jiru mana geessi; booda suuraa wajjin galchi, ykn cufiinsa kee itti aanutti fidi. Dhuma hojii guyyaa itti aanuutti yeroon isaa darba.',
      AppLanguage.am: 'ከመነሻ ገንዘቡ በላይ ያለውን ይዘው ይሂዱ፤ በኋላ በፎቶ ያስገቡ ወይም በቀጣዩ መዝጊያ ያምጡ። በቀጣዩ ቀን ፈረቃ መጨረሻ ጊዜው ያልፋል።',
    },
    'heldCashTitle': {
      AppLanguage.en: 'Cash held after closing',
      AppLanguage.om: 'Callaa cufiinsa booda qabame',
      AppLanguage.am: 'ከመዝጊያ በኋላ የተያዘ ገንዘብ',
    },
    'heldCashDeskSub': {
      AppLanguage.en: 'You kept this cash. Deposit it (with a photo) or tick it in your next closing.',
      AppLanguage.om: 'Callaa kana qabatteetta. Galchi (suuraa wajjin) ykn cufiinsa kee itti aanu irratti mallattoo godhi.',
      AppLanguage.am: 'ይህን ገንዘብ ይዘዋል። ያስገቡት (በፎቶ) ወይም በቀጣዩ መዝጊያ ላይ ምልክት ያድርጉ።',
    },
    'heldCashAdminSub': {
      AppLanguage.en: 'Kept by a desk after closing, not yet deposited or handed over. Red = overdue.',
      AppLanguage.om: 'Cufiinsa booda deeskiin qabame, ammallee hin galfamne ykn hin dabarfamne. Diimaa = yeroon darbe.',
      AppLanguage.am: 'ከመዝጊያ በኋላ በዴስክ የተያዘ፣ ገና ያልገባ ወይም ያልተሰጠ። ቀይ = ጊዜው ያለፈ።',
    },
    'heldCashOverdue': {
      AppLanguage.en: 'OVERDUE',
      AppLanguage.om: 'YEROON DARBE',
      AppLanguage.am: 'ጊዜው አልፏል',
    },
    'heldCashSettleDeposit': {
      AppLanguage.en: 'Deposited',
      AppLanguage.om: 'Galfameera',
      AppLanguage.am: 'ገብቷል',
    },
    'heldCashOrNextClosing': {
      AppLanguage.en: 'Or tick "Add held cash" in your next closing and hand it over there.',
      AppLanguage.om: 'Ykn cufiinsa kee itti aanu irratti "Callaa qabame dabali" mallattoo godhii achitti dabarsi.',
      AppLanguage.am: 'ወይም በቀጣዩ መዝጊያ "የተያዘ ገንዘብ ጨምር" ላይ ምልክት አድርገው እዚያ ያስረክቡ።',
    },
    'heldCashSettledTitle': {
      AppLanguage.en: 'Held cash settled',
      AppLanguage.om: 'Callaa qabame xumurame',
      AppLanguage.am: 'የተያዘ ገንዘብ ተጠናቋል',
    },
    'heldCashDeposited': {
      AppLanguage.en: 'deposited to',
      AppLanguage.om: 'itti galfame',
      AppLanguage.am: 'የገባው ወደ',
    },
    'heldCashBroughtToClosing': {
      AppLanguage.en: 'brought to the next closing',
      AppLanguage.om: 'cufiinsa itti aanutti fidame',
      AppLanguage.am: 'ወደ ቀጣዩ መዝጊያ መጥቷል',
    },
    'heldCashDepositTo': {
      AppLanguage.en: 'Deposited to which account?',
      AppLanguage.om: 'Herrega kamitti galfame?',
      AppLanguage.am: 'ወደ የትኛው ሂሳብ ገባ?',
    },
    'heldCashProofRequired': {
      AppLanguage.en: 'Upload the photo of the deposit slip / transfer (required)',
      AppLanguage.om: 'Suuraa waraqaa galchii / dabarsaa fe\'i (dirqama)',
      AppLanguage.am: 'የማስገቢያ ደረሰኝ / የዝውውር ፎቶ ይጫኑ (ግዴታ)',
    },
    'heldCashSettled': {
      AppLanguage.en: 'Held cash recorded as deposited.',
      AppLanguage.om: 'Callaan qabame akka galfameetti galmaa\'eera.',
      AppLanguage.am: 'የተያዘው ገንዘብ እንደገባ ተመዝግቧል።',
    },
    'heldCashSettleFailed': {
      AppLanguage.en: 'Could not record the deposit.',
      AppLanguage.om: 'Galchii galmeessuu hin dandeenye.',
      AppLanguage.am: 'ማስገቢያውን መመዝገብ አልተቻለም።',
    },
    'heldCashRecorded': {
      AppLanguage.en: 'Shift closed. The cash you kept is listed as held until you settle it.',
      AppLanguage.om: 'Hojiin cufameera. Callaan qabatte hamma xumurtutti akka qabametti tarreeffama.',
      AppLanguage.am: 'ፈረቃው ተዘግቷል። የያዙት ገንዘብ እስኪያስረክቡ ድረስ እንደተያዘ ይመዘገባል።',
    },
    'closingIncludeHeld': {
      AppLanguage.en: 'Add the cash I kept after an earlier closing',
      AppLanguage.om: 'Callaa cufiinsa duraa booda qabadhe dabali',
      AppLanguage.am: 'ከቀድሞ መዝጊያ በኋላ የያዝኩትን ገንዘብ ጨምር',
    },
    'closingSalesTitle': {
      AppLanguage.en: 'Sales of this shift',
      AppLanguage.om: 'Gurgurtaa sa\'aatii hojii kanaa',
      AppLanguage.am: 'የዚህ ፈረቃ ሽያጭ',
    },
    'closingSalesCars': {
      AppLanguage.en: 'Cars',
      AppLanguage.om: 'Konkolaattota',
      AppLanguage.am: 'መኪኖች',
    },
    'closingSalesCarpets': {
      AppLanguage.en: 'Carpets',
      AppLanguage.om: 'Kaarpeetii',
      AppLanguage.am: 'ምንጣፎች',
    },
    'closingSalesShowers': {
      AppLanguage.en: 'Showers',
      AppLanguage.om: 'Shaawarii',
      AppLanguage.am: 'ሻወር',
    },
    'closingSalesShop': {
      AppLanguage.en: 'Shop items',
      AppLanguage.om: 'Meeshaalee suuqii',
      AppLanguage.am: 'የሱቅ እቃዎች',
    },
    'closingSalesTotal': {
      AppLanguage.en: 'Total sales',
      AppLanguage.om: 'Waliigala gurgurtaa',
      AppLanguage.am: 'ጠቅላላ ሽያጭ',
    },
    'closingTipsReceived': {
      AppLanguage.en: 'Tips received (for the washers)',
      AppLanguage.om: 'Tiippii galfame (miciirtootaaf)',
      AppLanguage.am: 'የተቀበለ ቲፕ (ለአጣቢዎች)',
    },
    'closingMoneyWhereTitle': {
      AppLanguage.en: 'Where the money went',
      AppLanguage.om: 'Maallaqni eessa akka gale',
      AppLanguage.am: 'ገንዘቡ የገባበት',
    },
    'closingMoneyCash': {
      AppLanguage.en: 'Cash (in the drawer)',
      AppLanguage.om: 'Callaa (kaaffaa keessa)',
      AppLanguage.am: 'ጥሬ ገንዘብ (በካዝና)',
    },
    'closingMoneyNoAccount': {
      AppLanguage.en: 'Digital, no account ticked',
      AppLanguage.om: 'Dijitaalaa, herregni hin filatamne',
      AppLanguage.am: 'ዲጂታል፣ ሂሳብ ያልተመረጠ',
    },
    'closingMoneyTotal': {
      AppLanguage.en: 'Total received',
      AppLanguage.om: 'Waliigala galfame',
      AppLanguage.am: 'ጠቅላላ የተቀበለ',
    },
    'closingCashCheckTitle': {
      AppLanguage.en: 'Cash drawer check',
      AppLanguage.om: 'Mirkaneessa kaaffaa callaa',
      AppLanguage.am: 'የካዝና ቆጠራ',
    },
    'closingOpeningFloat': {
      AppLanguage.en: 'Opening float (kept in the drawer)',
      AppLanguage.om: 'Maallaqa jalqabaa (kaaffaa keessatti hafu)',
      AppLanguage.am: 'መነሻ ገንዘብ (በካዝና የሚቆይ)',
    },
    'closingExpectedCash': {
      AppLanguage.en: 'Expected cash in the drawer',
      AppLanguage.om: 'Callaa kaaffaa keessatti eegamu',
      AppLanguage.am: 'በካዝና መኖር ያለበት ገንዘብ',
    },
    'closingCountedCash': {
      AppLanguage.en: 'Cash counted now (required)',
      AppLanguage.om: 'Callaa amma lakkaawame (dirqama)',
      AppLanguage.am: 'አሁን የተቆጠረ ገንዘብ (ግዴታ)',
    },
    'closingCashMatches': {
      AppLanguage.en: 'Counted cash matches',
      AppLanguage.om: 'Callaan lakkaawame ni wal sima',
      AppLanguage.am: 'የተቆጠረው ገንዘብ ይስማማል',
    },
    'closingCashOver': {
      AppLanguage.en: 'Over',
      AppLanguage.om: 'Dabalataa',
      AppLanguage.am: 'ትርፍ',
    },
    'closingCashShort': {
      AppLanguage.en: 'Short',
      AppLanguage.om: 'Hir\'ina',
      AppLanguage.am: 'ጉድለት',
    },
    'closingVarianceReason': {
      AppLanguage.en: 'Reason for the difference (required)',
      AppLanguage.om: 'Sababa garaagarummaa (dirqama)',
      AppLanguage.am: 'የልዩነቱ ምክንያት (ግዴታ)',
    },
    'closingFloatKept': {
      AppLanguage.en: 'Float kept in the drawer',
      AppLanguage.om: 'Maallaqa kaaffaa keessatti hafe',
      AppLanguage.am: 'በካዝና የቀረ መነሻ ገንዘብ',
    },
    'closingToHandOver': {
      AppLanguage.en: 'To hand over / deposit',
      AppLanguage.om: 'Kan dabarfamu / galfamu',
      AppLanguage.am: 'የሚያስረክቡት / የሚያስገቡት',
    },
    'closingWashersTitle': {
      AppLanguage.en: 'Washers and tips',
      AppLanguage.om: 'Miciirtoota fi tiippii',
      AppLanguage.am: 'አጣቢዎች እና ቲፕ',
    },
    'closingSendAccountReminder': {
      AppLanguage.en: 'Record what you send to the owner or Brighten in the Money tab (Manager\'s account).',
      AppLanguage.om: 'Kan abbaa qabeenyaatti ykn Brightenitti ergitu kutaa Maallaqaa keessatti galmeessi (herrega Manaajeraa).',
      AppLanguage.am: 'ለባለቤቱ ወይም ለብራይተን የሚልኩትን በገንዘብ ገጽ (የማኔጀሩ ሂሳብ) ይመዝግቡ።',
    },
    'closingCountedRequired': {
      AppLanguage.en: 'Count the cash in the drawer and enter it.',
      AppLanguage.om: 'Callaa kaaffaa keessa jiru lakkaawii galchi.',
      AppLanguage.am: 'በካዝና ያለውን ገንዘብ ቆጥረው ያስገቡ።',
    },
    'closingVarianceReasonRequired': {
      AppLanguage.en: 'The counted cash differs from the expected cash: write the reason.',
      AppLanguage.om: 'Callaan lakkaawame kan eegamu irraa adda: sababa barreessi.',
      AppLanguage.am: 'የተቆጠረው ገንዘብ ከሚጠበቀው ይለያል፤ ምክንያቱን ይጻፉ።',
    },
    'calendarSwitchTip': {
      AppLanguage.en: 'Switch calendar: Ethiopian (E.C.) / Gregorian (G.C.)',
      AppLanguage.om: 'Kaaleendara jijjiiri: Itoophiyaa (A.L.I) / Gorgooriyaa (A.L.F)',
      AppLanguage.am: 'የቀን መቁጠሪያ ቀይር: ኢትዮጵያ (ዓ.ም) / ግሪጎሪያን (እ.ኤ.አ)',
    },
    'tipSheetPrintTitle': {
      AppLanguage.en: 'Washers\' tips payroll',
      AppLanguage.om: 'Kaffaltii tiippii miciirtootaa',
      AppLanguage.am: 'የአጣቢዎች የቲፕ ክፍያ ዝርዝር',
    },
    'tipSheetSignature': {
      AppLanguage.en: 'Washer\'s signature',
      AppLanguage.om: 'Mallattoo miciiraa',
      AppLanguage.am: 'የአጣቢ ፊርማ',
    },
    'tipSheetPrint': {
      AppLanguage.en: 'Print tips payroll',
      AppLanguage.om: 'Kaffaltii tiippii maxxansi',
      AppLanguage.am: 'የቲፕ ክፍያ ዝርዝር አትም',
    },
    'tipSheetMarkPaidButton': {
      AppLanguage.en: 'Mark tips paid (upload signed sheet)',
      AppLanguage.om: 'Tiippiin kaffalameera (waraqaa mallatteeffame fe\'i)',
      AppLanguage.am: 'ቲፕ ተከፍሏል (የተፈረመውን ወረቀት ይጫኑ)',
    },
    'tipSheetMarkPaidTitle': {
      AppLanguage.en: 'Tips paid to the washers',
      AppLanguage.om: 'Tiippii miciirtootaaf kaffalame',
      AppLanguage.am: 'ለአጣቢዎች የተከፈለ ቲፕ',
    },
    'tipSheetMarkPaidSub': {
      AppLanguage.en: 'Pay each washer in cash, have them sign the paper payroll, then upload a photo of the signed sheet. Without the photo the tips stay "To pay".',
      AppLanguage.om: 'Miciiraa tokkoon tokkoon callaan kaffali, waraqaa kaffaltii irratti akka mallatteessan godhi, achii suuraa waraqaa mallatteeffame fe\'i. Suuraa malee tiippiin "Kan kaffalamu" ta\'ee hafa.',
      AppLanguage.am: 'ለእያንዳንዱ አጣቢ በጥሬ ይክፈሉ፣ በወረቀቱ ላይ ያስፈርሙ፣ ከዚያ የተፈረመውን ወረቀት ፎቶ ይጫኑ። ያለ ፎቶ ቲፑ "የሚከፈል" ሆኖ ይቆያል።',
    },
    'tipSheetUploadRequired': {
      AppLanguage.en: 'Upload the photo of the signed sheet (required)',
      AppLanguage.om: 'Suuraa waraqaa mallatteeffamee fe\'i (dirqama)',
      AppLanguage.am: 'የተፈረመውን ወረቀት ፎቶ ይጫኑ (ግዴታ)',
    },
    'tipSheetConfirm': {
      AppLanguage.en: 'Confirm paid',
      AppLanguage.om: 'Kaffaluu mirkaneessi',
      AppLanguage.am: 'መከፈሉን አረጋግጥ',
    },
    'tipSheetSaved': {
      AppLanguage.en: 'Tips marked paid with the signed sheet.',
      AppLanguage.om: 'Tiippiin waraqaa mallatteeffameen kaffalameera jedhameera.',
      AppLanguage.am: 'ቲፕ ከተፈረመው ወረቀት ጋር እንደተከፈለ ተመዝግቧል።',
    },
    'tipSheetNothing': {
      AppLanguage.en: 'No unpaid tips to mark.',
      AppLanguage.om: 'Tiippiin hin kaffalamne hin jiru.',
      AppLanguage.am: 'ያልተከፈለ ቲፕ የለም።',
    },
    'tipSheetPhoto': {
      AppLanguage.en: 'Signed tips sheet',
      AppLanguage.om: 'Waraqaa tiippii mallatteeffame',
      AppLanguage.am: 'የተፈረመ የቲፕ ወረቀት',
    },
    'closingTipsSheetSub': {
      AppLanguage.en: 'Print the tips payroll, pay each washer in cash and have them sign. Then upload the signed sheet in Petty cash & emergency (Mark tips paid). Until then the tips stay "To pay".',
      AppLanguage.om: 'Kaffaltii tiippii maxxansi, miciiraa tokkoon tokkoon callaan kaffali, akka mallatteessan godhi. Achii Maallaqa xixiqqaa fi ariifachiisaa keessatti waraqaa mallatteeffame fe\'i. Hamma sanaatti tiippiin "Kan kaffalamu" ta\'ee hafa.',
      AppLanguage.am: 'የቲፕ ክፍያ ዝርዝሩን ያትሙ፣ ለእያንዳንዱ አጣቢ በጥሬ ይክፈሉ እና ያስፈርሙ። ከዚያ በፔቲ ካሽ እና ድንገተኛ ውስጥ የተፈረመውን ወረቀት ይጫኑ። እስከዚያ ቲፑ "የሚከፈል" ሆኖ ይቆያል።',
    },
    'tipPaidAtClosing': {
      AppLanguage.en: 'Paid at closing ✓',
      AppLanguage.om: 'Cufiinsa irratti kaffalame ✓',
      AppLanguage.am: 'በመዝጊያ ተከፍሏል ✓',
    },
    'expensesTitle': {
      AppLanguage.en: 'Monthly expenses',
      AppLanguage.om: 'Baasii ji\'aa',
      AppLanguage.am: 'ወርሃዊ ወጪዎች',
    },
    'expensesSub': {
      AppLanguage.en: 'Entered by the Admin; VAT is worked out from Brighten\'s accounts. The washers carry 25% of the total, shared equally, taken off their car shares before their rate.',
      AppLanguage.om: 'Bulchaan galcha; VAT herrega Brighten irraa herregama. Miciirtoonni waliigala irraa 25% qixxee qooddatu, qooda konkolaataa isaanii irraa dhibbentaa dura hir\'ifama.',
      AppLanguage.am: 'በአስተዳዳሪው ይገባል፤ ቫት ከብራይተን ሂሳብ ይሰላል። አጣቢዎች ከድምሩ 25% በእኩል ይጋራሉ፣ ከመኪና ድርሻቸው መቶኛ ከመተግበሩ በፊት ይቀነሳል።',
    },
    'expense_rent': {
      AppLanguage.en: 'House rent',
      AppLanguage.om: 'Kiraa manaa',
      AppLanguage.am: 'የቤት ኪራይ',
    },
    'expense_chemicals': {
      AppLanguage.en: 'Chemicals',
      AppLanguage.om: 'Keemikaalota',
      AppLanguage.am: 'ኬሚካሎች',
    },
    'expense_gov_tax': {
      AppLanguage.en: 'Government tax',
      AppLanguage.om: 'Gibira mootummaa',
      AppLanguage.am: 'የመንግሥት ግብር',
    },
    'expense_misc': {
      AppLanguage.en: 'Miscellaneous',
      AppLanguage.om: 'Baasii adda addaa',
      AppLanguage.am: 'ልዩ ልዩ',
    },
    'expenseVatAuto': {
      AppLanguage.en: 'VAT (15%, from Brighten\'s accounts)',
      AppLanguage.om: 'VAT (15%, herrega Brighten irraa)',
      AppLanguage.am: 'ቫት (15%፣ ከብራይተን ሂሳብ)',
    },
    'expensesTotal': {
      AppLanguage.en: 'Total expenses',
      AppLanguage.om: 'Waliigala baasii',
      AppLanguage.am: 'ጠቅላላ ወጪ',
    },
    'expensesWashersPart': {
      AppLanguage.en: 'Washers\' part (25%)',
      AppLanguage.om: 'Qooda miciirtootaa (25%)',
      AppLanguage.am: 'የአጣቢዎች ድርሻ (25%)',
    },
    'expensesPerWasher': {
      AppLanguage.en: 'Per washer',
      AppLanguage.om: 'Miciiraa tokkoof',
      AppLanguage.am: 'ለአንድ አጣቢ',
    },
    'expensesSave': {
      AppLanguage.en: 'Save expenses',
      AppLanguage.om: 'Baasii olkaa\'i',
      AppLanguage.am: 'ወጪዎችን አስቀምጥ',
    },
    'expensesSaved': {
      AppLanguage.en: 'Expenses saved. Washers\' pay updated.',
      AppLanguage.om: 'Baasiin olkaa\'ameera. Kaffaltiin miciirtootaa haaromfameera.',
      AppLanguage.am: 'ወጪዎች ተቀምጠዋል። የአጣቢዎች ክፍያ ተዘምኗል።',
    },
    'expensesSentForApproval': {
      AppLanguage.en: 'Sent to the Super Admin for approval.',
      AppLanguage.om: 'Raggaasisuuf Bulchaa Olaanaatti ergameera.',
      AppLanguage.am: 'ለማጽደቅ ወደ ዋና አስተዳዳሪ ተልኳል።',
    },
    'expensesSaveFailed': {
      AppLanguage.en: 'Could not save the expenses',
      AppLanguage.om: 'Baasii olkaa\'uu hin dandeenye',
      AppLanguage.am: 'ወጪዎችን ማስቀመጥ አልተቻለም',
    },
    'expensesPickOneMonth': {
      AppLanguage.en: 'Pick a single month to enter its expenses.',
      AppLanguage.om: 'Baasii galchuuf ji\'a tokko filadhu.',
      AppLanguage.am: 'ወጪዎችን ለማስገባት አንድ ወር ይምረጡ።',
    },
    'apprMonthlyExpense': {
      AppLanguage.en: 'Monthly expense',
      AppLanguage.om: 'Baasii ji\'aa',
      AppLanguage.am: 'ወርሃዊ ወጪ',
    },
    'acctManagerAccountTitle': {
      AppLanguage.en: 'Manager\'s account (CBE / Telebirr)',
      AppLanguage.om: 'Herrega Manaajeraa (CBE / Telebirr)',
      AppLanguage.am: 'የማኔጀሩ ሂሳብ (CBE / ቴሌብር)',
    },
    'acctManagerAccountSub': {
      AppLanguage.en: 'Money customers paid into the Manager\'s account this month, and what he sent on: to the owner\'s personal account (no VAT) or to Brighten\'s account (15% VAT).',
      AppLanguage.om: 'Maallaqa maamiltoonni ji\'a kana herrega Manaajeraatti kaffalan, fi kan inni dabarse: herrega dhuunfaa abbaa qabeenyaatti (VAT malee) ykn herrega Brightenitti (VAT 15%).',
      AppLanguage.am: 'ደንበኞች በዚህ ወር ወደ ማኔጀሩ ሂሳብ የከፈሉት ገንዘብ እና እሱ ያስተላለፈው: ወደ ባለቤቱ የግል ሂሳብ (ያለ ቫት) ወይም ወደ ብራይተን ሂሳብ (15% ቫት)።',
    },
    'acctReceivedFromCustomers': {
      AppLanguage.en: 'Received from customers',
      AppLanguage.om: 'Maamiltoota irraa kan galfame',
      AppLanguage.am: 'ከደንበኞች የተቀበለው',
    },
    'acctTipsInAccount': {
      AppLanguage.en: 'Washers\' tips in it (already paid in cash)',
      AppLanguage.om: 'Tiippii miciirtootaa keessa jiru (callaan kaffalameera)',
      AppLanguage.am: 'በውስጡ ያለ የአጣቢዎች ቲፕ (በጥሬ ተከፍሏል)',
    },
    'acctSentToOwner': {
      AppLanguage.en: 'Sent to the owner\'s account',
      AppLanguage.om: 'Herrega abbaa qabeenyaatti kan ergame',
      AppLanguage.am: 'ወደ ባለቤቱ ሂሳብ የተላከ',
    },
    'acctSentToBrighten': {
      AppLanguage.en: 'Sent to Brighten\'s account',
      AppLanguage.om: 'Herrega Brightenitti kan ergame',
      AppLanguage.am: 'ወደ ብራይተን ሂሳብ የተላከ',
    },
    'acctNotYetSent': {
      AppLanguage.en: 'Not yet sent',
      AppLanguage.om: 'Ammallee hin ergamne',
      AppLanguage.am: 'ገና ያልተላከ',
    },
    'acctRecordTransfer': {
      AppLanguage.en: 'Record money I sent',
      AppLanguage.om: 'Maallaqa erge galmeessi',
      AppLanguage.am: 'የላክሁትን ገንዘብ መዝግብ',
    },
    'acctToOwner': {
      AppLanguage.en: 'To the owner',
      AppLanguage.om: 'Abbaa qabeenyaatti',
      AppLanguage.am: 'ወደ ባለቤቱ',
    },
    'acctToBrighten': {
      AppLanguage.en: 'To Brighten',
      AppLanguage.om: 'Brightenitti',
      AppLanguage.am: 'ወደ ብራይተን',
    },
    'acctTransferRef': {
      AppLanguage.en: 'Reference (optional)',
      AppLanguage.om: 'Lakkoofsa wabii (dirqama miti)',
      AppLanguage.am: 'ማጣቀሻ (አማራጭ)',
    },
    'acctTransferSave': {
      AppLanguage.en: 'Save',
      AppLanguage.om: 'Olkaa\'i',
      AppLanguage.am: 'አስቀምጥ',
    },
    'acctTransferSaved': {
      AppLanguage.en: 'Transfer saved.',
      AppLanguage.om: 'Dabarsi olkaa\'ameera.',
      AppLanguage.am: 'ዝውውሩ ተቀምጧል።',
    },
    'acctTransferFailed': {
      AppLanguage.en: 'Could not save the transfer',
      AppLanguage.om: 'Dabarsi olkaa\'uu hin dandeenye',
      AppLanguage.am: 'ዝውውሩን ማስቀመጥ አልተቻለም',
    },
    'acctTransferNeedAmount': {
      AppLanguage.en: 'Enter an amount for the owner or for Brighten.',
      AppLanguage.om: 'Abbaa qabeenyaaf ykn Brighteniif hanga galchi.',
      AppLanguage.am: 'ለባለቤቱ ወይም ለብራይተን መጠን ያስገቡ።',
    },
    'acctTransfersThisMonth': {
      AppLanguage.en: 'Transfers in this period',
      AppLanguage.om: 'Dabarsoota yeroo kanaa',
      AppLanguage.am: 'በዚህ ጊዜ የተደረጉ ዝውውሮች',
    },
    'acctTransfersNone': {
      AppLanguage.en: 'No transfers recorded yet.',
      AppLanguage.om: 'Dabarsi galmaa\'e hin jiru.',
      AppLanguage.am: 'እስካሁን የተመዘገበ ዝውውር የለም።',
    },
    'acctAccountsVatTitle': {
      AppLanguage.en: 'Accounts & VAT',
      AppLanguage.om: 'Herregoota fi VAT',
      AppLanguage.am: 'ሂሳቦች እና ቫት',
    },
    'acctBrightenSection': {
      AppLanguage.en: 'Brighten\'s account (CBE / Telebirr)',
      AppLanguage.om: 'Herrega Brighten (CBE / Telebirr)',
      AppLanguage.am: 'የብራይተን ሂሳብ (CBE / ቴሌብር)',
    },
    'acctBrightenFromCustomers': {
      AppLanguage.en: 'Paid by customers (cars, carpets, showers, shop)',
      AppLanguage.om: 'Maamiltootaan kan kaffalame (konkolaataa, kaarpeetii, shaawarii, suuqii)',
      AppLanguage.am: 'በደንበኞች የተከፈለ (መኪና፣ ምንጣፍ፣ ሻወር፣ ሱቅ)',
    },
    'acctVatBase': {
      AppLanguage.en: 'Station money into Brighten',
      AppLanguage.om: 'Maallaqa buufataa Brightenitti gale',
      AppLanguage.am: 'ወደ ብራይተን የገባ የጣቢያ ገንዘብ',
    },
    'acctVat15': {
      AppLanguage.en: 'VAT (15%)',
      AppLanguage.om: 'VAT (15%)',
      AppLanguage.am: 'ቫት (15%)',
    },
    'acctTipsNotVat': {
      AppLanguage.en: 'Washers\' tips paid into Brighten (no VAT)',
      AppLanguage.om: 'Tiippii miciirtootaa Brightenitti kaffalame (VAT hin qabu)',
      AppLanguage.am: 'ወደ ብራይተን የተከፈለ የአጣቢዎች ቲፕ (ቫት የለውም)',
    },
    'washerTeamCardSub': {
      AppLanguage.en: 'Today\'s washer pool: cars, shares and tips',
      AppLanguage.om: 'Kuusaa miciirtootaa har\'aa: konkolaattota, qooda fi tiippii',
      AppLanguage.am: 'የዛሬ የአጣቢዎች ድርሻ: መኪኖች፣ ድርሻ እና ቲፕ',
    },
    'washerSharesMonthTitle': {
      AppLanguage.en: 'Washer shares of the month',
      AppLanguage.om: 'Qooda miciirtootaa ji\'aa',
      AppLanguage.am: 'የወሩ የአጣቢዎች ድርሻ',
    },
    'washerSharesMonthSub': {
      AppLanguage.en: 'Car shares (each car\'s price ÷ its washers). At month end: base = shares − part of the expenses (25% of the month\'s expenses ÷ washers); washer\'s pay = base × rate. Tap a washer for their cars.',
      AppLanguage.om: 'Qooda konkolaataa (gatii konkolaataa ÷ miciirtoota isaa). Dhuma ji\'aa: bu\'uura = qooda − qooda baasii (baasii ji\'aa 25% ÷ miciirtoota); kaffaltii miciiraa = bu\'uura × dhibbentaa. Konkolaattota isaa ilaaluuf miciiraa tuqi.',
      AppLanguage.am: 'የመኪና ድርሻ (የመኪናው ዋጋ ÷ አጣቢዎቹ)። በወሩ መጨረሻ: መሠረት = ድርሻ − የወጪ ድርሻ (የወሩ ወጪ 25% ÷ አጣቢዎች)፤ የአጣቢ ክፍያ = መሠረት × መቶኛ። መኪኖቹን ለማየት አጣቢውን ይንኩ።',
    },
    'washerPayCol': {
      AppLanguage.en: 'Washer\'s pay',
      AppLanguage.om: 'Kaffaltii miciiraa',
      AppLanguage.am: 'የአጣቢ ክፍያ',
    },
    'washerExpensePartCol': {
      AppLanguage.en: 'Part of expenses',
      AppLanguage.om: 'Qooda baasii',
      AppLanguage.am: 'የወጪ ድርሻ',
    },
    'washerBaseCol': {
      AppLanguage.en: 'Base',
      AppLanguage.om: 'Bu\'uura',
      AppLanguage.am: 'መሠረት',
    },
    'washerRateCol': {
      AppLanguage.en: 'Rate',
      AppLanguage.om: 'Dhibbentaa',
      AppLanguage.am: 'መቶኛ',
    },
    'closingNoticeDay': {
      AppLanguage.en: 'Day shift closed',
      AppLanguage.om: 'Hojiin guyyaa cufame',
      AppLanguage.am: 'የቀን ፈረቃ ተዘግቷል',
    },
    'closingNoticeNight': {
      AppLanguage.en: 'Night shift closed',
      AppLanguage.om: 'Hojiin halkanii cufame',
      AppLanguage.am: 'የሌሊት ፈረቃ ተዘግቷል',
    },
    'payrollPickRange': {
      AppLanguage.en: 'Pick dates',
      AppLanguage.om: 'Guyyaa filadhu',
      AppLanguage.am: 'ቀን ይምረጡ',
    },
    'tipPayoutsTitle': {
      AppLanguage.en: 'Washers\' tips from digital payments',
      AppLanguage.om: 'Tiippii miciirtootaa kaffaltii dijitaalaa irraa',
      AppLanguage.am: 'ከዲጂታል ክፍያ የአጣቢዎች ቲፕ',
    },
    'tipPayoutsSub': {
      AppLanguage.en: 'Paid to each washer in cash by the desk that took the payment. Not a station expense: the owner of the account that received the tip owes it back to the drawer.',
      AppLanguage.om: 'Deeskii kaffaltii fudhateen miciiraa tokkoon tokkoon maallaqa callaan kaffalama. Baasii buufataa miti: abbaan herrega tiippii fudhate kaaffaa deebisa.',
      AppLanguage.am: 'ክፍያውን በተቀበለው ዴስክ ለእያንዳንዱ አጣቢ በጥሬ ገንዘብ ይከፈላል። የጣቢያ ወጪ አይደለም፤ ቲፑን የተቀበለው ሂሳብ ባለቤት ለካዝናው ይመልሳል።',
    },
    'tipToPay': {
      AppLanguage.en: 'To pay',
      AppLanguage.om: 'Kan kaffalamu',
      AppLanguage.am: 'የሚከፈል',
    },
    'tipMarkPaid': {
      AppLanguage.en: 'Paid',
      AppLanguage.om: 'Kaffalameera',
      AppLanguage.am: 'ተከፍሏል',
    },
    'tipPaidDone': {
      AppLanguage.en: 'Paid ✓',
      AppLanguage.om: 'Kaffalame ✓',
      AppLanguage.am: 'ተከፍሏል ✓',
    },
    'tipStatus': {
      AppLanguage.en: 'Status',
      AppLanguage.om: 'Haala',
      AppLanguage.am: 'ሁኔታ',
    },
    'tipOwedBy': {
      AppLanguage.en: 'Received in (owes it back)',
      AppLanguage.om: 'Kan itti galfame (deebisa)',
      AppLanguage.am: 'የገባበት (የሚመልሰው)',
    },
    'tipOwedBack': {
      AppLanguage.en: 'Owed back to the drawers',
      AppLanguage.om: 'Kaaffaatti kan deebi\'u',
      AppLanguage.am: 'ለካዝናው የሚመለስ',
    },
    'tipFromManagerAccount': {
      AppLanguage.en: 'Manager\'s account',
      AppLanguage.om: 'Herrega Manaajeraa',
      AppLanguage.am: 'የማኔጀሩ ሂሳብ',
    },
    'tipFromBrightenAccount': {
      AppLanguage.en: 'Brighten\'s account',
      AppLanguage.om: 'Herrega Brighten',
      AppLanguage.am: 'የብራይተን ሂሳብ',
    },
    'tipFromOwnerAccount': {
      AppLanguage.en: 'Owner\'s account',
      AppLanguage.om: 'Herrega abbaa qabeenyaa',
      AppLanguage.am: 'የባለቤቱ ሂሳብ',
    },
    'tipFromStationAccount': {
      AppLanguage.en: 'Station account',
      AppLanguage.om: 'Herrega buufataa',
      AppLanguage.am: 'የጣቢያ ሂሳብ',
    },
    'paymentCustomerPaid': {
      AppLanguage.en: 'Customer paid',
      AppLanguage.om: 'Maamilli kaffale',
      AppLanguage.am: 'ደንበኛው የከፈለው',
    },
    'paymentWashersShareTitle': {
      AppLanguage.en: 'Washers\' share of this car',
      AppLanguage.om: 'Qooda miciirtootaa konkolaataa kanaa',
      AppLanguage.am: 'የዚህ መኪና የአጣቢዎች ድርሻ',
    },
    'paymentShareLegend': {
      AppLanguage.en: 'Share of the price + tip = total (gross pay is worked out from the share).',
      AppLanguage.om: 'Qooda gatii + tiippii = waliigala (kaffaltiin waliigalaa qooda irraa herregama).',
      AppLanguage.am: 'የዋጋ ድርሻ + ቲፕ = ድምር (ጠቅላላ ክፍያው ከድርሻው ይሰላል)።',
    },
    'washerPoolTableTitle': {
      AppLanguage.en: 'Daily washer pool',
      AppLanguage.om: 'Kuusaa miciirtootaa guyyaa',
      AppLanguage.am: 'የዕለቱ የአጣቢዎች ድርሻ',
    },
    'washerPoolTableSub': {
      AppLanguage.en: 'Each paid car: price paid, each washer\'s share (before expenses and rate), tip and total.',
      AppLanguage.om: 'Konkolaataa kaffalame tokkoon tokkoon: gatii kaffalame, qooda miciiraa (baasii fi dhibbentaa dura), tiippii fi waliigala.',
      AppLanguage.am: 'ለእያንዳንዱ የተከፈለ መኪና: የተከፈለ ዋጋ፣ የእያንዳንዱ አጣቢ ድርሻ (ከወጪና ከመቶኛ በፊት)፣ ቲፕ እና ድምር።',
    },
    'washerPoolEmpty': {
      AppLanguage.en: 'No paid cars yet today.',
      AppLanguage.om: 'Har\'a konkolaataan kaffalame hin jiru.',
      AppLanguage.am: 'ዛሬ እስካሁን የተከፈለ መኪና የለም።',
    },
    'poolColTime': {
      AppLanguage.en: 'Date',
      AppLanguage.om: 'Guyyaa',
      AppLanguage.am: 'ቀን',
    },
    'poolColWasher': {
      AppLanguage.en: 'Washer',
      AppLanguage.om: 'Miciiraa',
      AppLanguage.am: 'አጣቢ',
    },
    'poolColPlate': {
      AppLanguage.en: 'Plate',
      AppLanguage.om: 'Lakk. gabatee',
      AppLanguage.am: 'ታርጋ',
    },
    'poolColPrice': {
      AppLanguage.en: 'Price paid',
      AppLanguage.om: 'Gatii kaffalame',
      AppLanguage.am: 'የተከፈለ ዋጋ',
    },
    'poolColShare': {
      AppLanguage.en: 'Share (pre-commission)',
      AppLanguage.om: 'Qooda (komishinii dura)',
      AppLanguage.am: 'ድርሻ (ከኮሚሽን በፊት)',
    },
    'poolColTip': {
      AppLanguage.en: 'Tip',
      AppLanguage.om: 'Tiippii',
      AppLanguage.am: 'ቲፕ',
    },
    'poolColTotal': {
      AppLanguage.en: 'Total',
      AppLanguage.om: 'Waliigala',
      AppLanguage.am: 'ድምር',
    },
    'poolColCars': {
      AppLanguage.en: 'Cars',
      AppLanguage.om: 'Konkolaattota',
      AppLanguage.am: 'መኪኖች',
    },
    'poolTotalsRow': {
      AppLanguage.en: 'Total',
      AppLanguage.om: 'Waliigala',
      AppLanguage.am: 'ድምር',
    },
    'priceToPayLabel': {
      AppLanguage.en: 'Price to pay (read only)',
      AppLanguage.om: 'Gatii kaffalamu (jijjiiramuu hin danda\'u)',
      AppLanguage.am: 'የሚከፈለው ዋጋ (አይቀየርም)',
    },
    'washerShareToday': {
      AppLanguage.en: 'Car share today',
      AppLanguage.om: 'Qooda konkolaataa har\'aa',
      AppLanguage.am: 'የዛሬ የመኪና ድርሻ',
    },
    'washerTipsToday': {
      AppLanguage.en: 'Tips',
      AppLanguage.om: 'Tiippii',
      AppLanguage.am: 'ጉርሻ',
    },
    'washerSharesTodayTitle': {
      AppLanguage.en: 'Washers today: car shares and tips',
      AppLanguage.om: 'Dhiqxoota har\'aa: qooda konkolaataa fi tiippii',
      AppLanguage.am: 'የዛሬ አጣቢዎች፡ የመኪና ድርሻ እና ጉርሻ',
    },
    'washerPickerHintV2': {
      AppLanguage.en: 'Tick the washers for this car: they share its price equally. You can change them until payment; the tip\'s washers are ticked at payment.',
      AppLanguage.om: 'Dhiqxoota konkolaataa kanaa mallatteessi: gatii isaa walqixa qooddatu. Hanga kaffaltiitti jijjiiruu dandeessa; dhiqxoonni tiippii yeroo kaffaltii mallatteeffamu.',
      AppLanguage.am: 'የዚህን መኪና አጣቢዎች ምልክት ያድርጉ፡ ዋጋውን እኩል ይከፋፈላሉ። እስከ ክፍያ ድረስ መቀየር ይችላሉ፤ የጉርሻው አጣቢዎች በክፍያ ጊዜ ይመረጣሉ።',
    },
    'amountReceivedLabel': {
      AppLanguage.en: 'Amount received from the customer (ETB)',
      AppLanguage.om: 'Maallaqa maamila irraa fudhatame (ETB)',
      AppLanguage.am: 'ከደንበኛው የተቀበለው መጠን (ብር)',
    },
    'tipWashersPrompt': {
      AppLanguage.en: 'Tick the washers who get the tip (shared equally):',
      AppLanguage.om: 'Dhiqxoota tiippii argatan mallatteessi (walqixa qoodama):',
      AppLanguage.am: 'ጉርሻውን የሚያገኙትን አጣቢዎች ምልክት ያድርጉ (እኩል ይከፋፈላል):',
    },
    'tipNeedsWasher': {
      AppLanguage.en: 'Tick at least one washer for the tip.',
      AppLanguage.om: 'Tiippiidhaaf yoo xiqqaate dhiqaa tokko mallatteessi.',
      AppLanguage.am: 'ለጉርሻው ቢያንስ አንድ አጣቢ ምልክት ያድርጉ።',
    },
    'payrollColCarShares': {
      AppLanguage.en: 'Car shares',
      AppLanguage.om: 'Qooda konkolaataa',
      AppLanguage.am: 'የመኪና ድርሻ',
    },
    'washerCommissionRate': {
      AppLanguage.en: 'Commission rate',
      AppLanguage.om: 'Sadarkaa komishinii',
      AppLanguage.am: 'የኮሚሽን መጠን',
    },
    'payrollColTipsCash': {
      AppLanguage.en: 'Tips paid (cash)',
      AppLanguage.om: 'Tiippii kaffalame (maallaqa)',
      AppLanguage.am: 'የተከፈለ ጉርሻ (ጥሬ)',
    },
    'closingLessTipsPaid': {
      AppLanguage.en: 'Less tips paid to washers (cash):',
      AppLanguage.om: 'Tiippii dhiqxootaaf kaffalame hir\'isi (maallaqa):',
      AppLanguage.am: 'ለአጣቢዎች የተከፈለ ጉርሻ ቀንስ (ጥሬ):',
    },
    'closingTipsToPayTitle': {
      AppLanguage.en: 'Tips to pay the washers now (cash from the drawer)',
      AppLanguage.om: 'Tiippii dhiqxootaaf amma kaffalamu (maallaqa saanduqa irraa)',
      AppLanguage.am: 'አሁን ለአጣቢዎች የሚከፈል ጉርሻ (ከመሳቢያው ጥሬ ገንዘብ)',
    },
    'closingTipsToPaySub': {
      AppLanguage.en: 'Paid above the negotiated price, shared equally by each car\'s assigned washers.',
      AppLanguage.om: 'Gatii waliigalamee ol kan kaffalame, dhiqxoota konkolaataa sanaaf ramadamaniif walqixa qoodama.',
      AppLanguage.am: 'ከተስማማው ዋጋ በላይ የተከፈለ፣ ለመኪናው ለተመደቡ አጣቢዎች እኩል ይከፋፈላል።',
    },
    'closingDayWasherPay': {
      AppLanguage.en: 'Day washers\' gross pay (before monthly expenses, paid monthly):',
      AppLanguage.om: 'Kaffaltii waliigalaa miciirtootaa guyyaa (baasii ji\'aa dura, ji\'aan kaffalama):',
      AppLanguage.am: 'የቀን አጣቢዎች ጠቅላላ ክፍያ (ከወር ወጪ በፊት፣ በወር ይከፈላል):',
    },
    'closingNightWasherPay': {
      AppLanguage.en: 'Night washers\' gross pay (before monthly expenses, paid monthly):',
      AppLanguage.om: 'Kaffaltii waliigalaa miciirtootaa halkanii (baasii ji\'aa dura, ji\'aan kaffalama):',
      AppLanguage.am: 'የሌሊት አጣቢዎች ጠቅላላ ክፍያ (ከወር ወጪ በፊት፣ በወር ይከፈላል):',
    },
    'paymentNeedsWasher': {
      AppLanguage.en: 'Assign at least one washer to this car before taking payment (the commission and tip go to the assigned washers).',
      AppLanguage.om: 'Kaffaltii fudhachuu dura konkolaataa kanaaf yoo xiqqaate dhiqaa tokko ramadi (komishiniin fi tiippiin dhiqxoota ramadamaniif ta\'a).',
      AppLanguage.am: 'ክፍያ ከመቀበልዎ በፊት ለዚህ መኪና ቢያንስ አንድ አጣቢ ይመድቡ (ኮሚሽኑና ጉርሻው ለተመደቡት አጣቢዎች ነው)።',
    },
    'payrollLastMonth': {
      AppLanguage.en: 'Last month',
      AppLanguage.om: 'Ji\'a darbe',
      AppLanguage.am: 'ያለፈው ወር',
    },
    'payrollRangeNote': {
      AppLanguage.en: 'Several months or part of a month: salary is counted once per month. Payments are recorded with one calendar month picked.',
      AppLanguage.om: 'Ji\'oota hedduu ykn walakkaa ji\'aa: mindaan ji\'atti al tokko lakkaa\'ama. Kaffaltiin yeroo ji\'i guutuun tokko filatame galmeeffama.',
      AppLanguage.am: 'ብዙ ወራት ወይም የወር ከፊል፡ ደመወዝ በወር አንድ ጊዜ ይቆጠራል። ክፍያ የሚመዘገበው አንድ ሙሉ ወር ሲመረጥ ነው።',
    },
    'payrollMonthsWord': {
      AppLanguage.en: 'months',
      AppLanguage.om: 'ji\'oota',
      AppLanguage.am: 'ወራት',
    },
    'payrollPickOneMonth': {
      AppLanguage.en: 'Pick one calendar month to record a payment.',
      AppLanguage.om: 'Kaffaltii galmeessuuf ji\'a guutuu tokko filadhu.',
      AppLanguage.am: 'ክፍያ ለመመዝገብ አንድ ሙሉ ወር ይምረጡ።',
    },
    'glanceRecordsHeading': {
      AppLanguage.en: 'Lists & records',
      AppLanguage.om: 'Tarreewwan fi galmeewwan',
      AppLanguage.am: 'ዝርዝሮች እና መዝገቦች',
    },
    'glanceEntries': {
      AppLanguage.en: 'Entries',
      AppLanguage.om: 'Galmeewwan',
      AppLanguage.am: 'መዝገቦች',
    },
    'payrollSalariesPerMonth': {
      AppLanguage.en: 'Salaries / month',
      AppLanguage.om: 'Mindaa / ji\'a',
      AppLanguage.am: 'ደመወዝ / በወር',
    },
    'glanceTotalWord': {
      AppLanguage.en: 'Total',
      AppLanguage.om: 'Waliigala',
      AppLanguage.am: 'ድምር',
    },
    'apprTeamRate': {
      AppLanguage.en: 'Washer commission pool rate',
      AppLanguage.om: 'Sadarkaa komishinii dhiqxootaa',
      AppLanguage.am: 'የአጣቢዎች የኮሚሽን ድርሻ መጠን',
    },
    'apprShowerPrice': {
      AppLanguage.en: 'Shower price per person',
      AppLanguage.om: 'Gatii shaawarii nama tokkoof',
      AppLanguage.am: 'የሻወር ዋጋ በሰው',
    },
    'apprRetailSave': {
      AppLanguage.en: 'Shop item: save',
      AppLanguage.om: 'Meeshaa suuqii: olkaa\'i',
      AppLanguage.am: 'የሱቅ ዕቃ፡ አስቀምጥ',
    },
    'apprRetailDelete': {
      AppLanguage.en: 'Shop item: delete',
      AppLanguage.om: 'Meeshaa suuqii: haqi',
      AppLanguage.am: 'የሱቅ ዕቃ፡ ሰርዝ',
    },
    'apprServiceAdd': {
      AppLanguage.en: 'Price list: add service',
      AppLanguage.om: 'Tarree gatii: tajaajila ida\'i',
      AppLanguage.am: 'የዋጋ ዝርዝር፡ አገልግሎት ጨምር',
    },
    'apprServiceUpdate': {
      AppLanguage.en: 'Price list: edit service',
      AppLanguage.om: 'Tarree gatii: tajaajila gulaali',
      AppLanguage.am: 'የዋጋ ዝርዝር፡ አገልግሎት አስተካክል',
    },
    'apprServiceDelete': {
      AppLanguage.en: 'Price list: delete service',
      AppLanguage.om: 'Tarree gatii: tajaajila haqi',
      AppLanguage.am: 'የዋጋ ዝርዝር፡ አገልግሎት ሰርዝ',
    },
    'apprServiceToggle': {
      AppLanguage.en: 'Price list: switch service on/off',
      AppLanguage.om: 'Tarree gatii: tajaajila bani/cufi',
      AppLanguage.am: 'የዋጋ ዝርዝር፡ አገልግሎት አብራ/አጥፋ',
    },
    'apprCarpetAdd': {
      AppLanguage.en: 'Carpet add-on: add',
      AppLanguage.om: 'Tajaajila dabalataa kaarpeetii: ida\'i',
      AppLanguage.am: 'የምንጣፍ ተጨማሪ አገልግሎት፡ ጨምር',
    },
    'apprCarpetUpdate': {
      AppLanguage.en: 'Carpet add-on: edit',
      AppLanguage.om: 'Tajaajila dabalataa kaarpeetii: gulaali',
      AppLanguage.am: 'የምንጣፍ ተጨማሪ አገልግሎት፡ አስተካክል',
    },
    'apprCarpetDelete': {
      AppLanguage.en: 'Carpet add-on: delete',
      AppLanguage.om: 'Tajaajila dabalataa kaarpeetii: haqi',
      AppLanguage.am: 'የምንጣፍ ተጨማሪ አገልግሎት፡ ሰርዝ',
    },
    'apprMissedApprove': {
      AppLanguage.en: 'Missed car: approve',
      AppLanguage.om: 'Konkolaataa hafe: mirkaneessi',
      AppLanguage.am: 'ያመለጠ መኪና፡ አጽድቅ',
    },
    'apprMissedReject': {
      AppLanguage.en: 'Missed car: reject',
      AppLanguage.om: 'Konkolaataa hafe: didi',
      AppLanguage.am: 'ያመለጠ መኪና፡ ውድቅ አድርግ',
    },
    'apprRecipes': {
      AppLanguage.en: 'Supplies recipes: save',
      AppLanguage.om: 'Qajeelfama meeshaalee: olkaa\'i',
      AppLanguage.am: 'የአቅርቦት መጠኖች፡ አስቀምጥ',
    },
    'apprFeedbackDelete': {
      AppLanguage.en: 'Customer review: delete',
      AppLanguage.om: 'Yaada maamilaa: haqi',
      AppLanguage.am: 'የደንበኛ አስተያየት፡ ሰርዝ',
    },
    'apprBankSmsDelete': {
      AppLanguage.en: 'Bank SMS: delete',
      AppLanguage.om: 'SMS baankii: haqi',
      AppLanguage.am: 'የባንክ መልዕክት፡ ሰርዝ',
    },
    'apprReceiptDelete': {
      AppLanguage.en: 'Station receipt: delete',
      AppLanguage.om: 'Nagahee buufataa: haqi',
      AppLanguage.am: 'የጣቢያ ደረሰኝ፡ ሰርዝ',
    },
    'apprReceiptsClear': {
      AppLanguage.en: 'Station receipts: clear all',
      AppLanguage.om: 'Nagahee buufataa: hunda haqi',
      AppLanguage.am: 'የጣቢያ ደረሰኞች፡ ሁሉንም አጽዳ',
    },
    'apprSentinelMode': {
      AppLanguage.en: 'Sentinel security mode',
      AppLanguage.om: 'Haala eegumsa Sentinel',
      AppLanguage.am: 'የሴንቲነል ጥበቃ ሁነታ',
    },
    'apprCashierSmsPhone': {
      AppLanguage.en: 'Cashier SMS phone',
      AppLanguage.om: 'Bilbila SMS kaashiyaraa',
      AppLanguage.am: 'የገንዘብ ያዥ የመልዕክት ስልክ',
    },
    'apprBookingPhone': {
      AppLanguage.en: 'Phone booking number',
      AppLanguage.om: 'Lakkoofsa bilbilaan qabachuu',
      AppLanguage.am: 'የስልክ ቀጠሮ ቁጥር',
    },
    'superAdminOnlyAction': {
      AppLanguage.en: 'Only the Super Admin can do this.',
      AppLanguage.om: 'Kana Bulchaa Olaanaa qofatu hojjechuu danda\'a.',
      AppLanguage.am: 'ይህን ማድረግ የሚችለው ዋና አስተዳዳሪው ብቻ ነው።',
    },
    'secondaryAdminStaffNotice': {
      AppLanguage.en: 'You are a Secondary Admin: staff changes you make are sent to the Super Admin for approval.',
      AppLanguage.om: 'Bulchaa Lammaffaa dha: jijjiiramni hojjettootaa ati gootu mirkaneessaaf Bulchaa Olaanaatti ergama.',
      AppLanguage.am: 'ሁለተኛ አስተዳዳሪ ነዎት፡ የሚያደርጉት የሰራተኞች ለውጥ ለማጽደቅ ወደ ዋና አስተዳዳሪው ይላካል።',
    },
    'apprYes': {
      AppLanguage.en: 'Yes',
      AppLanguage.om: 'Eeyyee',
      AppLanguage.am: 'አዎ',
    },
    'apprNo': {
      AppLanguage.en: 'No',
      AppLanguage.om: 'Lakki',
      AppLanguage.am: 'አይ',
    },
    'apprLogin': {
      AppLanguage.en: 'Login',
      AppLanguage.om: 'Seensa',
      AppLanguage.am: 'መግቢያ',
    },
    'apprWhat': {
      AppLanguage.en: 'Request',
      AppLanguage.om: 'Gaaffii',
      AppLanguage.am: 'ጥያቄ',
    },
    'apprLoginOff': {
      AppLanguage.en: 'Turn this login off',
      AppLanguage.om: 'Seensa kana dhaabi',
      AppLanguage.am: 'ይህን መግቢያ አጥፋ',
    },
    'apprPinChange': {
      AppLanguage.en: 'Change PIN / name (the PIN is not shown)',
      AppLanguage.om: 'PIN / maqaa jijjiiri (PIN-n hin mul\'atu)',
      AppLanguage.am: 'ፒን / ስም ቀይር (ፒኑ አይታይም)',
    },
    'apprName': {
      AppLanguage.en: 'Name',
      AppLanguage.om: 'Maqaa',
      AppLanguage.am: 'ስም',
    },
    'apprRole': {
      AppLanguage.en: 'Role',
      AppLanguage.om: 'Gahee',
      AppLanguage.am: 'የስራ መደብ',
    },
    'apprPhone': {
      AppLanguage.en: 'Phone',
      AppLanguage.om: 'Bilbila',
      AppLanguage.am: 'ስልክ',
    },
    'apprSalary': {
      AppLanguage.en: 'Monthly salary',
      AppLanguage.om: 'Mindaa ji\'aa',
      AppLanguage.am: 'ወርሃዊ ደመወዝ',
    },
    'apprCommissionShare': {
      AppLanguage.en: 'Commission share',
      AppLanguage.om: 'Qooda komishinii',
      AppLanguage.am: 'የኮሚሽን ድርሻ',
    },
    'apprPackage': {
      AppLanguage.en: 'Package',
      AppLanguage.om: 'Paakeejii',
      AppLanguage.am: 'ፓኬጅ',
    },
    'apprCarType': {
      AppLanguage.en: 'Car type',
      AppLanguage.om: 'Gosa konkolaataa',
      AppLanguage.am: 'የመኪና አይነት',
    },
    'apprPrice': {
      AppLanguage.en: 'Price',
      AppLanguage.om: 'Gatii',
      AppLanguage.am: 'ዋጋ',
    },
    'apprTier': {
      AppLanguage.en: 'Seniority level',
      AppLanguage.om: 'Sadarkaa muuxannoo',
      AppLanguage.am: 'የልምድ ደረጃ',
    },
    'apprCost': {
      AppLanguage.en: 'Cost',
      AppLanguage.om: 'Baasii',
      AppLanguage.am: 'ወጪ',
    },
    'apprStock': {
      AppLanguage.en: 'Stock',
      AppLanguage.om: 'Kuusaa',
      AppLanguage.am: 'ክምችት',
    },
    'apprMinStock': {
      AppLanguage.en: 'Low-stock alert at',
      AppLanguage.om: 'Akeekkachiisa kuusaa xiqqaa',
      AppLanguage.am: 'የዝቅተኛ ክምችት ማስጠንቀቂያ',
    },
    'apprActive': {
      AppLanguage.en: 'On sale / active',
      AppLanguage.om: 'Hojii irra jira',
      AppLanguage.am: 'በስራ ላይ',
    },
    'apprNewItem': {
      AppLanguage.en: 'New item',
      AppLanguage.om: 'Meeshaa haaraa',
      AppLanguage.am: 'አዲስ ዕቃ',
    },
    'apprRemoved': {
      AppLanguage.en: 'Removed',
      AppLanguage.om: 'Haqame',
      AppLanguage.am: 'ይሰረዛል',
    },
    'apprDescription': {
      AppLanguage.en: 'Description',
      AppLanguage.om: 'Ibsa',
      AppLanguage.am: 'መግለጫ',
    },
    'apprPlate': {
      AppLanguage.en: 'Plate',
      AppLanguage.om: 'Lakkoofsa gabatee',
      AppLanguage.am: 'ሰሌዳ',
    },
    'apprPayment': {
      AppLanguage.en: 'Payment',
      AppLanguage.om: 'Kaffaltii',
      AppLanguage.am: 'ክፍያ',
    },
    'apprWashedAt': {
      AppLanguage.en: 'Washed at',
      AppLanguage.om: 'Yeroo dhiqame',
      AppLanguage.am: 'የታጠበበት ጊዜ',
    },
    'apprReportedBy': {
      AppLanguage.en: 'Reported by',
      AppLanguage.om: 'Kan gabaase',
      AppLanguage.am: 'ሪፖርት ያደረገው',
    },
    'apprReason': {
      AppLanguage.en: 'Reason',
      AppLanguage.om: 'Sababa',
      AppLanguage.am: 'ምክንያት',
    },
    'apprNote': {
      AppLanguage.en: 'Note',
      AppLanguage.om: 'Yaadannoo',
      AppLanguage.am: 'ማስታወሻ',
    },
    'apprMinibusFactor': {
      AppLanguage.en: 'Minibus factor',
      AppLanguage.om: 'Safartuu miniibasii',
      AppLanguage.am: 'የሚኒባስ መጠን',
    },
    'apprTruckFactor': {
      AppLanguage.en: 'Truck factor',
      AppLanguage.om: 'Safartuu konkolaataa fe\'iisaa',
      AppLanguage.am: 'የጭነት መኪና መጠን',
    },
    'apprMoreChanges': {
      AppLanguage.en: 'More changes',
      AppLanguage.om: 'Jijjiirama dabalataa',
      AppLanguage.am: 'ተጨማሪ ለውጦች',
    },
    'apprNoChange': {
      AppLanguage.en: 'Nothing changes',
      AppLanguage.om: 'Homtuu hin jijjiiramu',
      AppLanguage.am: 'ምንም ለውጥ የለም',
    },
    'apprStars': {
      AppLanguage.en: 'Stars',
      AppLanguage.om: 'Urjii',
      AppLanguage.am: 'ኮከብ',
    },
    'apprComment': {
      AppLanguage.en: 'Comment',
      AppLanguage.om: 'Yaada',
      AppLanguage.am: 'አስተያየት',
    },
    'apprRef': {
      AppLanguage.en: 'Reference',
      AppLanguage.om: 'Lakkoofsa ragaa',
      AppLanguage.am: 'ማጣቀሻ ቁጥር',
    },
    'apprPayer': {
      AppLanguage.en: 'Payer',
      AppLanguage.om: 'Kan kaffale',
      AppLanguage.am: 'ከፋይ',
    },
    'apprWhen': {
      AppLanguage.en: 'When',
      AppLanguage.om: 'Yoom',
      AppLanguage.am: 'መቼ',
    },
    'apprRequestedBy': {
      AppLanguage.en: 'Requested by',
      AppLanguage.om: 'Kan gaafate',
      AppLanguage.am: 'የጠየቀው',
    },
    'apprNowLabel': {
      AppLanguage.en: 'Now',
      AppLanguage.om: 'Amma',
      AppLanguage.am: 'አሁን',
    },
    'apprRequestedLabel': {
      AppLanguage.en: 'Requested',
      AppLanguage.om: 'Kan gaafatame',
      AppLanguage.am: 'የተጠየቀው',
    },
    'apprShowDetails': {
      AppLanguage.en: 'Details',
      AppLanguage.om: 'Bal\'ina',
      AppLanguage.am: 'ዝርዝር',
    },
    'pnlStaffSalaries': {
      AppLanguage.en: 'Staff salaries (payroll list)',
      AppLanguage.om: 'Mindaa hojjettootaa (tarree kaffaltii)',
      AppLanguage.am: 'የሰራተኞች ደመወዝ (የክፍያ ዝርዝር)',
    },

    // Cashier Screen
    'cashierTitle': {
      AppLanguage.en: 'Cashier Station Operations',
      AppLanguage.om: 'Hojii Kaashiyara',
      AppLanguage.am: 'የገንዘብ ያዥ የሥራ ሰሌዳ',
    },
    'newWalkIn': {
      AppLanguage.en: 'New Vehicle Booking',
      AppLanguage.om: 'Ajaja Konkolaataa Haaraa',
      AppLanguage.am: 'አዲስ የመኪና እጥበት ይመዝግቡ',
    },
    'todayRevenue': {
      AppLanguage.en: 'Today Revenue',
      AppLanguage.om: 'Galii Har\'aa',
      AppLanguage.am: 'የዛሬ ገቢ',
    },
    'carsWashed': {
      AppLanguage.en: 'cars washed',
      AppLanguage.om: 'konkolaataa dhiqaman',
      AppLanguage.am: 'የታጠቡ መኪኖች',
    },
    'digitalPay': {
      AppLanguage.en: 'Telebirr / CBE',
      AppLanguage.om: 'Kaffaltii Dijitaalaa (Telebirr / CBE)',
      AppLanguage.am: 'ዲጂታል ክፍያ (ቴሌብር / ሲቢኢ ብር)',
    },
    'cashCollected': {
      AppLanguage.en: 'Cash Collected',
      AppLanguage.om: 'Qarshii Harkaa',
      AppLanguage.am: 'በካሽ የተሰበሰበ',
    },
    'activeWashingBays': {
      AppLanguage.en: 'Active Washing Bays',
      AppLanguage.om: 'Kutaalee Dhiqannaa',
      AppLanguage.am: 'የመኪና ማጠቢያ ክፍሎች',
    },
    'assignVehicle': {
      AppLanguage.en: 'Assign Vehicle',
      AppLanguage.om: 'Makiinaa Ramadi',
      AppLanguage.am: 'መኪና መድብ',
    },
    'startWashing': {
      AppLanguage.en: 'Start Washing',
      AppLanguage.om: 'Dhiqannaa Jalqabi',
      AppLanguage.am: 'ማጠብ ጀምር',
    },
    'setToDrying': {
      AppLanguage.en: 'Set to Drying',
      AppLanguage.om: 'Gogsutti Jijjiiri',
      AppLanguage.am: 'ወደ ማድረቅ ቀይር',
    },
    'markReady': {
      AppLanguage.en: 'Mark Ready for Pickup',
      AppLanguage.om: 'Fudhachuuf Qophii',
      AppLanguage.am: 'ለመረከብ ዝግጁ አድርግ',
    },
    'completeArchive': {
      AppLanguage.en: 'Complete & Archive',
      AppLanguage.om: 'Xumuri',
      AppLanguage.am: 'አጠናቅቅ',
    },
    'queueAndVehicles': {
      AppLanguage.en: 'Queue & Vehicles',
      AppLanguage.om: 'Dabareefi Konkolaattota',
      AppLanguage.am: 'የመኪኖች ተራ ዝርዝር',
    },
    'filterAll': {
      AppLanguage.en: 'All',
      AppLanguage.om: 'Hunda',
      AppLanguage.am: 'ሁሉም',
    },
    'filterPending': {
      AppLanguage.en: 'Pending Bay',
      AppLanguage.om: 'Kutaa Eegaa',
      AppLanguage.am: 'ክፍል የሚጠብቁ',
    },
    'filterInService': {
      AppLanguage.en: 'In Service',
      AppLanguage.om: 'Dhiqamaa Jira',
      AppLanguage.am: 'በእጥበት ላይ',
    },
    'filterUnpaid': {
      AppLanguage.en: 'Unpaid Only',
      AppLanguage.om: 'Kaffaltii Qofa',
      AppLanguage.am: 'ያልተከፈሉ ብቻ',
    },
    'payButton': {
      AppLanguage.en: 'Pay',
      AppLanguage.om: 'Kaffali',
      AppLanguage.am: 'ክፈል',
    },

    // Admin Screen
    'adminTitle': {
      AppLanguage.en: 'Executive Administration Hub',
      AppLanguage.om: 'Wiirtuu Bulchiinsaa',
      AppLanguage.am: 'የአስተዳዳሪ መቆጣጠሪያ ማዕከል',
    },
    'totalRevenueAdmin': {
      AppLanguage.en: 'Total Revenue',
      AppLanguage.om: 'Galii Waliigalaa',
      AppLanguage.am: 'አጠቃላይ ገቢ',
    },
    'totalRevenue': {
      AppLanguage.en: 'Total Revenue',
      AppLanguage.om: 'Galii Waliigalaa',
      AppLanguage.am: 'ጠቅላላ ገቢ',
    },
    'washAndVehicleHistory': {
      AppLanguage.en: 'Wash & Vehicle History',
      AppLanguage.om: 'Seenaa Dhiqannaa & Konkolaataa',
      AppLanguage.am: 'የመኪና እጥበት እና ተሽከርካሪ ታሪክ',
    },
    'commissionsPaid': {
      AppLanguage.en: 'Commissions',
      AppLanguage.om: 'Komishiinii',
      AppLanguage.am: 'ኮሚሽን',
    },
    'netStationProfit': {
      AppLanguage.en: 'Net Station Profit',
      AppLanguage.om: 'Bu\'aa Qulqulluu',
      AppLanguage.am: 'የተጣራ ትርፍ',
    },
    'activeWashers': {
      AppLanguage.en: 'Active Washers',
      AppLanguage.om: 'Hojjettoota Hojirra Jiran',
      AppLanguage.am: 'ንቁ አጣቢዎች',
    },
    'managementOperations': {
      AppLanguage.en: 'Management Operations',
      AppLanguage.om: 'Hojiiwwan Bulchiinsaa',
      AppLanguage.am: 'የአስተዳደር ስራዎች',
    },
    'clearAllBookings': {
      AppLanguage.en: 'Clear All Bookings',
      AppLanguage.om: 'Galmee Hundumaa Haqi',
      AppLanguage.am: 'ሁሉንም መዝገቦች አጽዳ',
    },
    'clearAllBookingsSubtitle': {
      AppLanguage.en: 'Reset active queue, history & relative data across the database',
      AppLanguage.om: 'Galmeewwan, seenaa fi database qulqulleessi',
      AppLanguage.am: 'የነቃ ወረፋ፣ ታሪክ እና መረጃዎችን ከዳታቤዝ አጽዳ',
    },
    'clearAllBookingsConfirm': {
      AppLanguage.en: 'Clear All Bookings & History?',
      AppLanguage.om: 'Galmeewwan fi Seenaa Hundumaa Haquu Barbaadduu?',
      AppLanguage.am: 'ሁሉንም መዝገቦች እና ታሪክ ማጽዳት ይፈልጋሉ?',
    },
    'clearAllBookingsDesc': {
      AppLanguage.en: 'This will permanently delete all active and historical bookings, commission logs, bank deposits, expenses, and handovers from the SQL database and reset washing bays to vacant for fresh testing. Master fixtures (tariffs, staff, inventory catalog) will NOT be affected.\n\nAre you sure you want to proceed?',
      AppLanguage.om: 'Kun galmeewwan dhiqannaa, komishiinii, baankii, baasii fi dabarsaa meeshaalee database SQL keessaa guutummaatti haqa. Tajaajilootaa fi miseensota hojii hin tuqu.\n\nDhuguma itti fufuu barbaadduu?',
      AppLanguage.am: 'ይህ ሁሉንም የቦታ ማስያዣዎች፣ የኮሚሽን መዝገቦች፣ የባንክ ገቢዎች፣ ወጪዎች እና የዕቃ ርክክቦችን ከ SQL ዳታቤዝ ሙሉ በሙሉ ያጠፋል፤ ማጠቢያ ክፍሎችንም ባዶ ያደርጋል። ዋና መረጃዎች (የአገልግሎት ዋጋ፣ ሠራተኞች፣ ዕቃዎች) አይነኩም።\n\nበእርግጥ መቀጠል ይፈልጋሉ?',
    },
    'clearAllBookingsSuccess': {
      AppLanguage.en: 'All bookings and operational history have been purged from the database and app screens!',
      AppLanguage.om: 'Galmeewwan dhiqannaa fi seenaan hundi database fi iskiriinii hunda irraa haqamaniiru!',
      AppLanguage.am: 'ሁሉም የቦታ ማስያዣዎች እና የሥራ ታሪኮች ከዳታቤዝ እና ከሁሉም ስክሪኖች ሙሉ በሙሉ ጸድተዋል!',
    },
    'pricingMatrix': {
      AppLanguage.en: 'Pricing Matrix',
      AppLanguage.om: 'Gatii Tajaajilaa',
      AppLanguage.am: 'የዋጋ ማስተካከያ',
    },
    'pricingSubtitle': {
      AppLanguage.en: 'Edit ETB tariffs for Type A, B, and C',
      AppLanguage.om: 'Gatii konkolaataa jijjiiraa',
      AppLanguage.am: 'ዋጋዎችን እንደ መኪናው ዓይነት ያስተካክሉ',
    },
    'staffPayroll': {
      AppLanguage.en: 'Staff Payroll',
      AppLanguage.om: 'Kaffaltii Hojjettootaa',
      AppLanguage.am: 'የሰራተኞች ደመወዝ',
    },
    'staffPayrollSub': {
      AppLanguage.en: 'Base wages & washers\' rates',
      AppLanguage.om: 'Miindaa fi dhibbentaa miciirtootaa',
      AppLanguage.am: 'ደመወዝና የአጣቢዎች መቶኛ',
    },
    'recentCommissions': {
      AppLanguage.en: 'Recent Washer Commission Splits',
      AppLanguage.om: 'Komishiinii Dhiheenyaa',
      AppLanguage.am: 'የቅርብ ጊዜ የአጣቢዎች ኮሚሽን',
    },
    'viewAll': {
      AppLanguage.en: 'View All',
      AppLanguage.om: 'Hunda Ilaali',
      AppLanguage.am: 'ሁሉንም እይ',
    },
    'digitalReceiptsTitle': {
      AppLanguage.en: 'Digital Receipts & Verification',
      AppLanguage.om: 'Nagahee Dijitaalaafi Qorannoo',
      AppLanguage.am: 'የዲጂታል ደረሰኞችና ማረጋገጫ',
    },
    'noDigitalReceipts': {
      AppLanguage.en: 'No digital payments recorded yet today.',
      AppLanguage.om: 'Kaffaltiin dijitaalaa har\'aa hin jiru.',
      AppLanguage.am: 'ዛሬ የተመዘገበ የዲጂታል ክፍያ የለም።',
    },
    'viewReceipt': {
      AppLanguage.en: 'View Receipt',
      AppLanguage.om: 'Nagahee Ilaali',
      AppLanguage.am: 'ደረሰኝ እይ',
    },
    'noReceipt': {
      AppLanguage.en: 'No Receipt',
      AppLanguage.om: 'Nagahee Hin Qabu',
      AppLanguage.am: 'ደረሰኝ የለም',
    },
    'noReceiptImageAvailable': {
      AppLanguage.en: 'No Receipt Image Available',
      AppLanguage.om: 'Suurri Nagahee Hin Jiru',
      AppLanguage.am: 'የደረሰኝ ምስል አይገኝም',
    },
    'openWebReceipt': {
      AppLanguage.en: 'Open Web Receipt',
      AppLanguage.om: 'Nagahee Weebii Bani',
      AppLanguage.am: 'የድር ደረሰኝ ክፈት',
    },
    'verifiedDigitalReceipt': {
      AppLanguage.en: 'Verified Digital Receipt Proof',
      AppLanguage.om: 'Mirkaneessa Nagahee Dijitaalaa',
      AppLanguage.am: 'የተረጋገጠ የዲጂታል ደረሰኝ ማረጋገጫ',
    },
    'print': {
      AppLanguage.en: 'Print',
      AppLanguage.om: 'Maxxansi',
      AppLanguage.am: 'አትም',
    },
    'export': {
      AppLanguage.en: 'Export',
      AppLanguage.om: 'Gadhisiisi',
      AppLanguage.am: 'ላክ (Export)',
    },
    'exportCsv': {
      AppLanguage.en: 'Export CSV',
      AppLanguage.om: 'CSV Gadhisiisi',
      AppLanguage.am: 'CSV ላክ',
    },
    'printReceipt': {
      AppLanguage.en: 'Print Receipt',
      AppLanguage.om: 'Nagahee Maxxansi',
      AppLanguage.am: 'ደረሰኝ አትም',
    },
    'printReport': {
      AppLanguage.en: 'Print Report',
      AppLanguage.om: 'Gabaasa Maxxansi',
      AppLanguage.am: 'ሪፖርት አትም',
    },
    'printStatement': {
      AppLanguage.en: 'Print Statement',
      AppLanguage.om: 'Ibsa Maxxansi',
      AppLanguage.am: 'መግለጫ አትም',
    },
    'exportStatement': {
      AppLanguage.en: 'Export Statement',
      AppLanguage.om: 'Ibsa Gadhisiisi',
      AppLanguage.am: 'መግለጫ ላክ',
    },
    'printPayroll': {
      AppLanguage.en: 'Print Payroll',
      AppLanguage.om: 'Mindaa Maxxansi',
      AppLanguage.am: 'ደመወዝ አትም',
    },
    'exportPayroll': {
      AppLanguage.en: 'Export Payroll',
      AppLanguage.om: 'Mindaa Gadhisiisi',
      AppLanguage.am: 'ደመወዝ ላክ',
    },
    'deleteItem': {
      AppLanguage.en: 'Delete',
      AppLanguage.om: 'Haqi',
      AppLanguage.am: 'ሰርዝ',
    },
    'clearAll': {
      AppLanguage.en: 'Clear All',
      AppLanguage.om: 'Hunda Haqi',
      AppLanguage.am: 'ሁሉንም አጽዳ',
    },
    'confirmClearAll': {
      AppLanguage.en: 'Confirm Clear All',
      AppLanguage.om: 'Hunda Haqamuu Mirkaneessi',
      AppLanguage.am: 'ሁሉንም ማጽዳት አረጋግጥ',
    },
    'deleteSmsConfirm': {
      AppLanguage.en: 'Are you sure you want to delete this bank SMS?',
      AppLanguage.om: 'SMS baankii kana haquu barbaaddaa?',
      AppLanguage.am: 'ይህን የባንክ SMS መሰረዝ እርግጠኛ ኖት?',
    },
    'clearAllSmsConfirm': {
      AppLanguage.en: 'Are you sure you want to clear all incoming bank SMS records?',
      AppLanguage.om: 'Galmee SMS baankii hunda haquu mirkaneessaa?',
      AppLanguage.am: 'ሁሉንም የገቢ ባንክ SMS መዝገቦች ማጽዳት እርግጠኛ ኖት?',
    },
    'clearAllReceiptsConfirm': {
      AppLanguage.en: 'Are you sure you want to clear all station receipts?',
      AppLanguage.om: 'Nagahee buufataa hunda haquu mirkaneessaa?',
      AppLanguage.am: 'ሁሉንም የጣቢያ ደረሰኞች ማጽዳት እርግጠኛ ኖት?',
    },
    'receiptTitle': {
      AppLanguage.en: 'Customer Receipt',
      AppLanguage.om: 'Nagahee Maamilaa',
      AppLanguage.am: 'የደንበኛ ደረሰኝ',
    },
    'deleteReceiptConfirm': {
      AppLanguage.en: 'Are you sure you want to delete this station receipt?',
      AppLanguage.om: 'Nagahee buufataa kana haquu barbaaddaa?',
      AppLanguage.am: 'ይህን የጣቢያ ደረሰኝ መሰረዝ እርግጠኛ ኖት?',
    },
    'receiptDeletedSuccess': {
      AppLanguage.en: 'Station receipt deleted successfully',
      AppLanguage.om: 'Nagaheen buufataa milkaa\'inaan haqameera',
      AppLanguage.am: 'የጣቢያው ደረሰኝ በተሳካ ሁኔታ ተሰርዟል',
    },
    'allReceiptsClearedSuccess': {
      AppLanguage.en: 'All station receipts cleared successfully',
      AppLanguage.om: 'Nagaheen buufataa hundi milkaa\'inaan haqamaniiru',
      AppLanguage.am: 'ሁሉም የጣቢያ ደረሰኞች በተሳካ ሁኔታ ጸድተዋል',
    },
    'smsDeletedSuccess': {
      AppLanguage.en: 'Bank SMS record deleted successfully',
      AppLanguage.om: 'Galmeen SMS baankii milkaa\'inaan haqameera',
      AppLanguage.am: 'የባንክ SMS መዝገብ በተሳካ ሁኔታ ተሰርዟል',
    },
    'allSmsClearedSuccess': {
      AppLanguage.en: 'All incoming bank SMS records cleared successfully',
      AppLanguage.om: 'Galmeen SMS baankii hundi milkaa\'inaan haqamaniiru',
      AppLanguage.am: 'ሁሉም የባንክ SMS መዝገቦች በተሳካ ሁኔታ ጸድተዋል',
    },
    'pricingManagementTitle': {
      AppLanguage.en: 'Service Pricing & Master Inventory',
      AppLanguage.om: 'Gatii Tajaajilaa fi Qabeenyaa Waliigalaa',
      AppLanguage.am: 'የእጥበት ዋጋ እና አጠቃላይ የንብረት መቆጣጠሪያ',
    },
    'masterPricingAndInventory': {
      AppLanguage.en: 'Pricing & Master Inventory Editor',
      AppLanguage.om: 'Gulaalaa Gatii fi Qabeenyaa Waliigalaa',
      AppLanguage.am: 'የዋጋ ማስተካከያ እና አጠቃላይ የንብረት መቆጣጠሪያ',
    },
    'carWashTariffs': {
      AppLanguage.en: 'Car Wash Detailing',
      AppLanguage.om: 'Dhiqannaa Konkolaataa',
      AppLanguage.am: 'የመኪና ማጠቢያ ዋጋዎች',
    },
    'carpetTariffs': {
      AppLanguage.en: 'Carpet Services',
      AppLanguage.om: 'Tajaajila Karpeetii',
      AppLanguage.am: 'የምንጣፍ አገልግሎቶች',
    },
    'consumablesPricing': {
      AppLanguage.en: 'Storekeeper Consumables',
      AppLanguage.om: 'Meeshaalee Dhumatoo Bakka Kuusaa',
      AppLanguage.am: 'የመጋዘን አላቂ እቃዎች',
    },
    'fixedAssetsValuation': {
      AppLanguage.en: 'Storekeeper Fixed Assets',
      AppLanguage.om: 'Qabeenya Dhaabbataa Bakka Kuusaa',
      AppLanguage.am: 'የመጋዘን ቋሚ ንብረቶች',
    },
    'monthlyOverheadsTab': {
      AppLanguage.en: 'Monthly Overheads & Utilities',
      AppLanguage.om: 'Baasiiwwan Ji\'aa fi Tajaajiloota',
      AppLanguage.am: 'ወርሃዊ ወጪዎችና መገልገያዎች',
    },
    'dailyAccrualRate': {
      AppLanguage.en: 'Daily Accrual (÷ 30)',
      AppLanguage.om: 'Herrega Guyyaa (÷ 30)',
      AppLanguage.am: 'ዕለታዊ ወጪ (÷ 30)',
    },
    'monthlyBudget': {
      AppLanguage.en: 'Monthly Budget',
      AppLanguage.om: 'Bajata Ji\'aa',
      AppLanguage.am: 'ወርሃዊ በጀት',
    },
    'addCustomOverhead': {
      AppLanguage.en: 'Add Overhead Expense',
      AppLanguage.om: 'Baasii Haaraa Dabali',
      AppLanguage.am: 'አዲስ ወጪ ያክሉ',
    },
    'editOverhead': {
      AppLanguage.en: 'Edit Overhead Amount',
      AppLanguage.om: 'Hanga Baasii Gulaali',
      AppLanguage.am: 'የወጪውን መጠን ያስተካክሉ',
    },
    'deleteOverheadConfirm': {
      AppLanguage.en: 'Are you sure you want to delete this custom overhead expense?',
      AppLanguage.om: 'Baasii kana haquu barbaadduu?',
      AppLanguage.am: 'እርግጠኛ ነዎት ይህን ወጪ መሰረዝ ይፈልጋሉ?',
    },
    'pnlDailyView': {
      AppLanguage.en: 'Today Live P&L',
      AppLanguage.om: 'Bu\'aa/Kisaaraa Har\'aa',
      AppLanguage.am: 'የዛሬ የቀጥታ ትርፍና ኪሳራ',
    },
    'pnlMonthlyView': {
      AppLanguage.en: 'Monthly Statement',
      AppLanguage.om: 'Gabaasa Ji\'aa',
      AppLanguage.am: 'ወርሃዊ የሂሳብ መግለጫ',
    },
    'dailyRentAccrual': {
      AppLanguage.en: 'Station Land / House Rent (1/30th)',
      AppLanguage.om: 'Kiraa Lafaa/Bakka Buufataa (1/30)',
      AppLanguage.am: 'የጣቢያው መሬት / የቦታ ኪራይ (1/30)',
    },
    'dailyWaterAccrual': {
      AppLanguage.en: 'Municipal Water Supply (1/30th)',
      AppLanguage.om: 'Tajaajila Bishaanii (1/30)',
      AppLanguage.am: 'የውሃ አገልግሎት ፍጆታ (1/30)',
    },
    'dailyElectricityAccrual': {
      AppLanguage.en: 'Electricity Utility - EEU (1/30th)',
      AppLanguage.om: 'Humna Elektiriikii - EEU (1/30)',
      AppLanguage.am: 'የኤሌክትሪክ አገልግሎት - ኢኢዩ (1/30)',
    },
    'dailyInternetAccrual': {
      AppLanguage.en: 'Wi-Fi & Digital Connectivity (1/30th)',
      AppLanguage.om: 'Interneetii fi Wi-Fi (1/30)',
      AppLanguage.am: 'ኢንተርኔት እና ዋይፋይ (1/30)',
    },
    'dailySanitationAccrual': {
      AppLanguage.en: 'Municipal Sanitation & Environment (1/30th)',
      AppLanguage.om: 'Gibira Qulqullina Magaalaa (1/30)',
      AppLanguage.am: 'የከተማ ጽዳትና አካባቢ ጥበቃ ግብር (1/30)',
    },
    'dailyFuelAccrual': {
      AppLanguage.en: 'Generator Fuel & Maintenance Buffer (1/30th)',
      AppLanguage.om: 'Bobaa Jenereetaraa fi Suphaa (1/30)',
      AppLanguage.am: 'የጄኔሬተር ነዳጅ እና ጥገና (1/30)',
    },
    'dailyStaffSalaryAccrual': {
      AppLanguage.en: 'Management & Office Staff Salaries (1/30th)',
      AppLanguage.om: 'Miindaa Hojjettoota Waajjiraa (1/30)',
      AppLanguage.am: 'የአስተዳደርና የቢሮ ሰራተኞች ደመወዝ (1/30)',
    },
    'dailyWasherBaseAccrual': {
      AppLanguage.en: 'Washer Guaranteed Base Payroll Reserve (1/30th)',
      AppLanguage.om: 'Qophii Miindaa Bu\'uuraa Dhiqxootaa (1/30)',
      AppLanguage.am: 'የአጣቢዎች ዝቅተኛ ዋስትና ደመወዝ (1/30)',
    },
    'dailyMachineryDepreciation': {
      AppLanguage.en: 'Machinery & Equipment Depreciation (1/30th)',
      AppLanguage.om: 'Moofina Maashinootaa fi Qabeenyaa (1/30)',
      AppLanguage.am: 'የማሽኖችና ቋሚ ዕቃዎች እርጅና/ዲፕሪሴሽን (1/30)',
    },
    'addNewService': {
      AppLanguage.en: 'Add New Service',
      AppLanguage.om: 'Tajaajila Haaraa Dabali',
      AppLanguage.am: 'አዲስ አገልግሎት ያክሉ',
    },
    'edit': {
      AppLanguage.en: 'Edit',
      AppLanguage.om: 'Gulaali',
      AppLanguage.am: 'አስተካክል',
    },
    'editService': {
      AppLanguage.en: 'Edit Service',
      AppLanguage.om: 'Tajaajila Gulaali',
      AppLanguage.am: 'አገልግሎቱን ያርትዑ',
    },
    'deleteService': {
      AppLanguage.en: 'Delete Service',
      AppLanguage.om: 'Tajaajila Haqi',
      AppLanguage.am: 'አገልግሎቱን ይሰርዙ',
    },
    'confirmDeleteService': {
      AppLanguage.en: 'Are you sure you want to permanently delete this service?',
      AppLanguage.om: 'Tajaajila kana dhaabbataan haquu barbaadduu?',
      AppLanguage.am: 'እርግጠኛ ነዎት ይህን አገልግሎት እስከመጨረሻው መሰረዝ ይፈልጋሉ?',
    },
    'addNewConsumable': {
      AppLanguage.en: 'Add Consumable Item',
      AppLanguage.om: 'Meeshaa Dhumataa Haaraa Dabali',
      AppLanguage.am: 'አዲስ አላቂ እቃ ያክሉ',
    },
    'editConsumable': {
      AppLanguage.en: 'Edit Consumable Item',
      AppLanguage.om: 'Meeshaa Dhumataa Gulaali',
      AppLanguage.am: 'አላቂ እቃውን ያርትዑ',
    },
    'deleteConsumableConfirm': {
      AppLanguage.en: 'Are you sure you want to delete this consumable item from inventory?',
      AppLanguage.om: 'Meeshaa dhumataa kana kuusaa keessaa haquu barbaadduu?',
      AppLanguage.am: 'እርግጠኛ ነዎት ይህን አላቂ እቃ ከመጋዘን ዝርዝር መሰረዝ ይፈልጋሉ?',
    },
    'addNewFixedAsset': {
      AppLanguage.en: 'Add Fixed Asset',
      AppLanguage.om: 'Qabeenya Dhaabbataa Haaraa Dabali',
      AppLanguage.am: 'አዲስ ቋሚ ንብረት ያክሉ',
    },
    'editFixedAsset': {
      AppLanguage.en: 'Edit Fixed Asset',
      AppLanguage.om: 'Qabeenya Dhaabbataa Gulaali',
      AppLanguage.am: 'ቋሚ ንብረቱን ያርትዑ',
    },
    'deleteFixedAssetConfirm': {
      AppLanguage.en: 'Are you sure you want to permanently delete this fixed asset?',
      AppLanguage.om: 'Qabeenya dhaabbataa kana dhaabbataan haquu barbaadduu?',
      AppLanguage.am: 'እርግጠኛ ነዎት ይህን ቋሚ ንብረት እስከመጨረሻው መሰረዝ ይፈልጋሉ?',
    },
    'assetValueEtb': {
      AppLanguage.en: 'Asset Valuation (ETB)',
      AppLanguage.om: 'Gatii Qabeenyaa (ETB)',
      AppLanguage.am: 'የንብረቱ ዋጋ (ብር)',
    },
    'unitCostEtb': {
      AppLanguage.en: 'Unit Cost / Price (ETB)',
      AppLanguage.om: 'Gatii Tokkoo (ETB)',
      AppLanguage.am: 'የአንዱ ዋጋ (ብር)',
    },
    'addNewCarpetService': {
      AppLanguage.en: 'Add Carpet Service',
      AppLanguage.om: 'Tajaajila Karpeetii Dabali',
      AppLanguage.am: 'የምንጣፍ አገልግሎት ያክሉ',
    },
    'editCarpetService': {
      AppLanguage.en: 'Edit Carpet Service',
      AppLanguage.om: 'Tajaajila Karpeetii Gulaali',
      AppLanguage.am: 'የምንጣፍ አገልግሎት ያርትዑ',
    },
    'deleteCarpetServiceConfirm': {
      AppLanguage.en: 'Are you sure you want to delete this carpet service?',
      AppLanguage.om: 'Tajaajila karpeetii kana haquu barbaadduu?',
      AppLanguage.am: 'እርግጠኛ ነዎት ይህን የምንጣፍ አገልግሎት መሰረዝ ይፈልጋሉ?',
    },
    'superAdminOnlyNotice': {
      AppLanguage.en: 'Super Admin Access: Direct live changes to system tariffs & inventory',
      AppLanguage.om: 'Eeyyama Super Admin: Gatiiwwan sirnaa fi kuusaa kallattiin gulaaluuf',
      AppLanguage.am: 'የሱፐር አድሚን ፈቃድ፡ የሲስተም ዋጋዎችንና የመጋዘን እቃዎችን በቀጥታ የማስተካከል ስልጣን',
    },

    // ================= UPDATED FULL MASTER TABLE LOCALIZATION =================
    // Categories
    'cat_exterior': {
      AppLanguage.en: 'Exterior & Hand Wash',
      AppLanguage.om: 'Dhiqannaa Qaama Alaa fi Harka',
      AppLanguage.am: 'የውጭ አካል እና የእጅ እጥበት',
    },
    'cat_polish': {
      AppLanguage.en: 'Body Polish & Paint Correction',
      AppLanguage.om: 'Poolishii Qaama Konkolaataa fi Bakkoltee Halluu Sirreessuu',
      AppLanguage.am: 'የመኪና አካል ፖሊሽ እና የቀለም ጭረት ጥገና',
    },
    'cat_interior': {
      AppLanguage.en: 'Interior Restoration & Detailing',
      AppLanguage.om: 'Qulqullina Keessaa fi Miidhagina Guutuu',
      AppLanguage.am: 'የውስጥ ክፍል ፅዳት እና ዲቴይሊንግ',
    },
    'cat_engine': {
      AppLanguage.en: 'Engine & Specialty Detailing',
      AppLanguage.om: 'Qulqullina Gadi-fageenyaa Mootoraa fi Kutaa Addaa',
      AppLanguage.am: 'የሞተር እና የሞተር የተለያዩ ክፍሎች ጥልቅ ፅዳት',
    },
    'cat_specialty': {
      AppLanguage.en: 'Engine & Specialty Detailing',
      AppLanguage.om: 'Qulqullina Gadi-fageenyaa Mootoraa fi Kutaa Addaa',
      AppLanguage.am: 'የሞተር እና የሞተር የተለያዩ ክፍሎች ጥልቅ ፅዳት',
    },

    // 1. Exterior & Hand Wash Items
    'srv_body_wash': {
      AppLanguage.en: 'Body Hand Wash with Shampoo & Fiber Towel',
      AppLanguage.om: 'Dhiqannaa qaama konkolaataa shaamപ്പോ fi fooxaa faayiberiitiin',
      AppLanguage.am: 'የመኪና አካል በሻምፖ እና በፋይበር ፎጣ እጥበት',
    },
    'srv_tire_clean': {
      AppLanguage.en: 'Tire Cleaning & Tire Black Finish',
      AppLanguage.om: 'Qulqullina gommaa fi kuula guraachessituu gommaa',
      AppLanguage.am: 'የጎማ እጥበት እና ማጥቆሪያ ቅባት',
    },
    'srv_window_polish': {
      AppLanguage.en: 'Window Polish & Cleaning',
      AppLanguage.om: 'Daawwitii foddaa konkolaataa qulqulleessuu',
      AppLanguage.am: 'የመስኮት መስታወት ማጽዳት',
    },

    // 2. Body Polish & Paint Correction Items
    'srv_machine_polish': {
      AppLanguage.en: 'Machine Body Polish',
      AppLanguage.om: 'Poolishii qaamaa maashiniin hojjetamu',
      AppLanguage.am: 'በማሽን የሚደረግ የሰውነት ፖሊሽ',
    },
    'srv_scratch_removal': {
      AppLanguage.en: 'Scratch / Minor Scratch Removal',
      AppLanguage.om: 'Ciccitaa fi madaa xixiqqoo halluu balleessuu',
      AppLanguage.am: 'የጭረት እና ጥቃቅን ስንጥቆች ማስለቀቅ',
    },
    'srv_water_spot': {
      AppLanguage.en: 'Water Spot Chemical Removal',
      AppLanguage.om: 'Mallattoo bishaanii fi ashaboo goge qorichaan balleessuu',
      AppLanguage.am: 'የውሃ እና የጨው ድርቀት ምልክቶችን ማስለቀቅ',
    },

    // 3. Interior Restoration & Detailing Items
    'srv_int_vacuum': {
      AppLanguage.en: 'Interior Vacuum: Floor & Seat Cleaning',
      AppLanguage.om: 'Vaakiyuumii keessaa (dhukkee lafaa fi teessumaa qulqulleessuu)',
      AppLanguage.am: 'የውስጥ ክፍል ቫኪዩም (የወለል እና የወንበር አቧራ ማጽዳት)',
    },
    'srv_seats_out': {
      AppLanguage.en: 'Seat & Floor Carpet Removed & Washed',
      AppLanguage.om: 'Teessumootaa fi afata lafaa baasanii dhiquu',
      AppLanguage.am: 'ወንበሮችና የወለል ምንጣፎች ወጥተው የሚታጠቡበት',
    },
    'srv_roof_cleaning': {
      AppLanguage.en: 'Roof Headliner Deep Cleaning',
      AppLanguage.om: 'Huccuu korniisa/baaxii keessaa gadi-fageenyaan dhiquu',
      AppLanguage.am: 'የኮርኒስ/የጣራ ጨርቅ ጥልቅ እጥበት',
    },
    'srv_dashboard_detailing': {
      AppLanguage.en: 'Dashboard Detailing: Cream & Airfresh',
      AppLanguage.om: 'Daashboordii miidheksuu (kiriimii fi shittoo sirreessuu)',
      AppLanguage.am: 'የዳሽቦርድ ማስዋብ (ክሬም እና ሽቶ ማስተካከል)',
    },
    'srv_door_panel': {
      AppLanguage.en: 'Door Panel Deep Cleaning',
      AppLanguage.om: 'Qaama keessoo balbalaa gadi-fageenyaan qulqulleessuu fi miidheksuu',
      AppLanguage.am: 'የበር ውስጣዊ ገጽታዎች ጥልቅ ጽዳት እና ማስዋብ',
    },

    // 4. Engine & Specialty Detailing Items
    'srv_engine_shampoo': {
      AppLanguage.en: 'Engine Cleaning: Shampoo',
      AppLanguage.om: 'Mootora shaamപ്പോdhaan dhiquu',
      AppLanguage.am: 'የሞተር እጥበት (በሻምፖ)',
    },
    'srv_engine_chemical': {
      AppLanguage.en: 'Engine Bay Chemical Degreasing: Deep Clean, Rinse & Dry',
      AppLanguage.om: 'Moora mootoraa kemikaalaan cooma qulqulleessuu (dhiquu, dhiqachuu fi gogsuu)',
      AppLanguage.am: 'የሞተር ክፍል በኬሚካል ቅባት ማስለቀቅ (ጥልቅ ጽዳት፣ ማጠብ እና ማድረቅ)',
    },
    'srv_headlight_restoration': {
      AppLanguage.en: 'Headlight Restoration',
      AppLanguage.om: 'Daawwitii ifaa fuulduraa kan dhiitama/bifa gate gara oriijinaalaatti deebisuu',
      AppLanguage.am: 'የደበዘዘ (የወየበ) የግንባር መብራት መስታወት ወደ ኦሪጂናል መመለስ',
    },
    'srv_plastic_trim': {
      AppLanguage.en: 'Plastic Trim Restoration',
      AppLanguage.om: 'Pilaastikii fi Gommaa Haaromsuu',
      AppLanguage.am: 'የፕላስቲክ እና የጎማ ማደስ',
    },
    'srv_diamond_detailing': {
      AppLanguage.en: 'Diamond - Interior & Exterior Detailing (1 Day)',
      AppLanguage.om: 'Daayimandii - Miidhagina Keessaa fi Alaa Guutuu (Guyyaa 1)',
      AppLanguage.am: 'ዳይመንድ - የውስጥ እና የውጭ ሙሉ ዲቴይሊንግ (1 ቀን)',
    },
    'staffManagementTitle': {
      AppLanguage.en: 'Staff & Salaries Management',
      AppLanguage.om: 'Bulchiinsa Hojjettootaafi Miindaa',
      AppLanguage.am: 'የሰራተኞችና ደመወዝ አስተዳደር',
    },
    'commissionLogsTitle': {
      AppLanguage.en: 'Washer Commission Logs',
      AppLanguage.om: 'Galmee Komishiinii Dhiqaa',
      AppLanguage.am: 'የአጣቢዎች ኮሚሽን ዝርዝር መዝገብ',
    },
    'addStaff': {
      AppLanguage.en: 'Add Staff',
      AppLanguage.om: 'Hojjetaa Dabali',
      AppLanguage.am: 'ሰራተኛ መዝግብ',
    },
    'liveTrackingTitle': {
      AppLanguage.en: 'Live Wash Tracking',
      AppLanguage.om: 'Hordoffii Dhiqannaa Kallattii',
      AppLanguage.am: 'የቀጥታ እጥበት ሁኔታ መከታተያ',
    },
    'bookWashTitle': {
      AppLanguage.en: 'Book Car Wash',
      AppLanguage.om: 'Dhiqannaa Qabadhaa',
      AppLanguage.am: 'መኪና እጥበት ይዘዙ',
    },
    'walkInTitle': {
      AppLanguage.en: 'Gate Walk-In Registration',
      AppLanguage.om: 'Galmee Balbala Duraa',
      AppLanguage.am: 'የበር ላይ መኪና ምዝገባ',
    },
    'paymentDialogTitle': {
      AppLanguage.en: 'Process Payment',
      AppLanguage.om: 'Kaffaltii Raawwadhu',
      AppLanguage.am: 'ክፍያ ተቀበል',
    },
    'historyTitle': {
      AppLanguage.en: 'My Wash History',
      AppLanguage.om: 'Seenaa Dhiqannaa Koo',
      AppLanguage.am: 'የቀደመ እጥበት ታሪኬ',
    },
    'noRecords': {
      AppLanguage.en: 'No booking records available',
      AppLanguage.om: 'Galmeen dhiqannaa hin jiru',
      AppLanguage.am: 'ምንም የተመዘገበ ታሪክ የለም',
    },
    'total': {
      AppLanguage.en: 'Total',
      AppLanguage.om: 'Waliigala',
      AppLanguage.am: 'ጠቅላላ',
    },
    'licensePlate': {
      AppLanguage.en: 'License Plate',
      AppLanguage.om: 'Gabatee Makiinaa',
      AppLanguage.am: 'የሰሌዳ ቁጥር',
    },
    'customerName': {
      AppLanguage.en: 'Customer Name',
      AppLanguage.om: 'Maqaa Maamilaa',
      AppLanguage.am: 'የደንበኛው ስም',
    },
    'customerPhone': {
      AppLanguage.en: 'Phone Number',
      AppLanguage.om: 'Lakkoofsa Bilbilaa',
      AppLanguage.am: 'ስልክ ቁጥር',
    },
    'locationArea': {
      AppLanguage.en: 'Delivery Location / Bishoftu Area',
      AppLanguage.om: 'Iddoo Geessisaa / Bishoftuu',
      AppLanguage.am: 'የሚታጠብበት አድራሻ (ቢሾፍቱ)',
    },
    'paymentMethod': {
      AppLanguage.en: 'Payment Method',
      AppLanguage.om: 'Mala Kaffaltii',
      AppLanguage.am: 'የክፍያ ዘዴ',
    },
    'transactionRef': {
      AppLanguage.en: 'Transfer Reference (Optional)',
      AppLanguage.om: 'Koodii Dabarsaa (Dirqama Miti)',
      AppLanguage.am: 'የክፍያ ማረጋገጫ ቁጥር (አስፈላጊ ከሆነ)',
    },
    'uploadReceipt': {
      AppLanguage.en: 'Upload Payment Screenshot',
      AppLanguage.om: 'Suuraa Nagahee Galchaa',
      AppLanguage.am: 'የደረሰኝ ፎቶ / ስክሪንሽት ጫን',
    },
    'receiptUploaded': {
      AppLanguage.en: 'Receipt screenshot attached',
      AppLanguage.om: 'Suuraan nagahee qabsiifameera',
      AppLanguage.am: 'የደረሰኙ ፎቶ በተሳካ ሁኔታ ተያይዟል',
    },
    'scanningReceipt': {
      AppLanguage.en: 'Scanning receipt for transaction reference...',
      AppLanguage.om: 'Nagahee irraa koodii dabarsaa barbaadaa jira...',
      AppLanguage.am: 'ከደረሰኙ ላይ የክፍያ ማረጋገጫ ቁጥር በመቃኘት ላይ...',
    },
    'autoDetectedRef': {
      AppLanguage.en: 'Auto-scanned reference: ',
      AppLanguage.om: 'Koodii nagahee irraa argame: ',
      AppLanguage.am: 'ከደረሰኙ የተገኘ የክፍያ ቁጥር: ',
    },
    'detectedRecentBankSms': {
      AppLanguage.en: 'Recent Bank SMS Detected',
      AppLanguage.om: 'Ergaan Baankii Dhiyoo Argameera',
      AppLanguage.am: 'የቅርብ ጊዜ የባንክ ኤስኤምኤስ ተገኝቷል',
    },
    'tapToUseRef': {
      AppLanguage.en: 'Tap to Auto-Fill',
      AppLanguage.om: 'Guutuuf Tuqi',
      AppLanguage.am: 'ለመሙላት ይንኩ',
    },
    'confirmAndPay': {
      AppLanguage.en: 'Confirm & Complete Payment',
      AppLanguage.om: 'Mirkaneessiitii Kaffali',
      AppLanguage.am: 'አረጋግጥና ክፍያ ፈፅም',
    },
    'paymentAlreadyCollected': {
      AppLanguage.en: 'Payment Already Collected & Confirmed',
      AppLanguage.om: 'Kaffaltiin kanaan dura walitti qabamee mirkanaa\'eera',
      AppLanguage.am: 'ክፍያው አስቀድሞ ተሰብስቦ ተረጋግጧል',
    },
    'doubleCollectionDisabled': {
      AppLanguage.en: 'Double payment collection is strictly disabled.',
      AppLanguage.om: 'Kaffaltii dachaa walitti qabuun guutummaatti cufameera.',
      AppLanguage.am: 'ድርብ ክፍያ መሰብሰብ ሙሉ በሙሉ ታግዷል።',
    },
    'assignBayWasher': {
      AppLanguage.en: 'Assign Bay / Washer',
      AppLanguage.om: 'Kutaa / Dhiqaa Ramadi',
      AppLanguage.am: 'ክፍልና አጣቢ መድብ',
    },
    'baseMonthlySalary': {
      AppLanguage.en: 'BASE MONTHLY SALARY',
      AppLanguage.om: 'MIINDAA JIOOTAA BU\'UURAA',
      AppLanguage.am: 'ወርሃዊ ቋሚ ደመወዝ',
    },
    'commissionRate': {
      AppLanguage.en: 'COMMISSION RATE',
      AppLanguage.om: 'HAMMA KOMISHIINII',
      AppLanguage.am: 'የኮሚሽን ምጣኔ',
    },
    // Queue & Real-Time Capacity
    'liveQueue': {
      AppLanguage.en: 'Live Queue',
      AppLanguage.om: 'Dabaree Kallattii',
      AppLanguage.am: 'የቀጥታ ተራ',
    },
    'stationBaysTitle': {
      AppLanguage.en: 'Station (2 Bays)',
      AppLanguage.om: 'Dhaabbata (Kutaa 2)',
      AppLanguage.am: 'ዋና ጣቢያ (2 ክፍሎች)',
    },
    'mobileVanTitle': {
      AppLanguage.en: 'Mobile Van (1 Van)',
      AppLanguage.om: 'Makiinaa Sochooftuu (1)',
      AppLanguage.am: 'ተንቀሳቃሽ ቫን (1)',
    },
    'readyNow': {
      AppLanguage.en: 'Ready Now',
      AppLanguage.om: 'Amma Qophiidha',
      AppLanguage.am: 'አሁን ዝግጁ ነው',
    },
    'vanReady': {
      AppLanguage.en: 'Van Ready',
      AppLanguage.om: 'Vaanichi Qophiidha',
      AppLanguage.am: 'ቫኑ ዝግጁ ነው',
    },
    'doorstepService': {
      AppLanguage.en: 'Doorstep service',
      AppLanguage.om: 'Tajaajila mana dhufaa',
      AppLanguage.am: 'እስከ ደጅ ድረስ አገልግሎት',
    },
    'carsAhead': {
      AppLanguage.en: 'ahead',
      AppLanguage.om: 'dura jiru',
      AppLanguage.am: 'ከፊት ያሉ',
    },
    'baysOpen': {
      AppLanguage.en: 'bays open',
      AppLanguage.om: 'kutaaleen banaadha',
      AppLanguage.am: 'ክፍሎች ክፍት ናቸው',
    },
    'minWait': {
      AppLanguage.en: 'min wait',
      AppLanguage.om: 'daqiiqaa eeggannaa',
      AppLanguage.am: 'ደቂቃ ጥበቃ',
    },
    'bay1': {
      AppLanguage.en: 'Bay 1',
      AppLanguage.om: 'Kutaa 1',
      AppLanguage.am: 'ክፍል 1',
    },
    'bay2': {
      AppLanguage.en: 'Bay 2',
      AppLanguage.om: 'Kutaa 2',
      AppLanguage.am: 'ክፍል 2',
    },
    'mobileVan': {
      AppLanguage.en: 'Mobile Van',
      AppLanguage.om: 'Makiinaa Sochooftuu',
      AppLanguage.am: 'ተንቀሳቃሽ ቫን',
    },
    'washer': {
      AppLanguage.en: 'Washer',
      AppLanguage.om: 'Dhiqaa',
      AppLanguage.am: 'አጣቢ',
    },
    'assignedTeam': {
      AppLanguage.en: 'Assigned Team',
      AppLanguage.om: 'Garee Ramadame',
      AppLanguage.am: 'የተመደበ ቡድን',
    },
    'pending': {
      AppLanguage.en: 'Pending',
      AppLanguage.om: 'Eeggachaa jira',
      AppLanguage.am: 'በመጠባበቅ ላይ',
    },
    'paid': {
      AppLanguage.en: 'PAID',
      AppLanguage.om: 'KAFFALAMEERA',
      AppLanguage.am: 'ተከፍሏል',
    },
    // Form Validations & Prompts
    'enterName': {
      AppLanguage.en: 'Please enter your name',
      AppLanguage.om: 'Maaloo maqaa keessan galchaa',
      AppLanguage.am: 'እባክዎ ስምዎን ያስገቡ',
    },
    'enterValidPhone': {
      AppLanguage.en: 'Please enter a valid phone number',
      AppLanguage.om: 'Maaloo lakkoofsa bilbilaa sirrii galchaa',
      AppLanguage.am: 'እባክዎ ትክክለኛ ስልክ ቁጥር ያስገቡ',
    },
    'enterPlate': {
      AppLanguage.en: 'Please enter license plate',
      AppLanguage.om: 'Maaloo gabatee makiinaa galchaa',
      AppLanguage.am: 'እባክዎ የሰሌዳ ቁጥር ያስገቡ',
    },
    'bookingSuccess': {
      AppLanguage.en: 'Booking created successfully!',
      AppLanguage.om: 'Dhiqannaan milkaa\'inaan qabameera!',
      AppLanguage.am: 'እጥበቱ በተሳካ ሁኔታ ተመዝግቧል!',
    },
    'bookingFailed': {
      AppLanguage.en: 'Failed to create booking',
      AppLanguage.om: 'Dhiqannaa qabachuun hin danda\'amne',
      AppLanguage.am: 'እጥበት መመዝገብ አልተሳካም',
    },
    // Admin & Security Staff PINs
    'staffPins': {
      AppLanguage.en: 'Staff PINs',
      AppLanguage.om: 'Koodii Hojjettootaa',
      AppLanguage.am: 'የሰራተኞች ሚስጥር ቁጥር',
    },
    'staffPinsSub': {
      AppLanguage.en: 'Admin & Cashier logins',
      AppLanguage.om: 'Galtee Bulchiinsaafi Kaffaltii',
      AppLanguage.am: 'የአስተዳዳሪና ገንዘብ ያዥ መግቢያ',
    },
    'staffPinsTitle': {
      AppLanguage.en: 'Staff Access & PIN Credentials',
      AppLanguage.om: 'Koodii Eenyummeessaafi Mirga Galtee',
      AppLanguage.am: 'የሰራተኞች መግቢያና የሚስጥር ቁጥሮች',
    },
    'staffPinsDesc': {
      AppLanguage.en: 'Configure security PINs for the Cashier desk and Admin dashboard. Only users with the designated PIN can enter these views.',
      AppLanguage.om: 'Koodii icciitii qabaa qarshiifi bulchiinsaa qindeessaa. Namni koodii qabu qofti seenuu danda\'a.',
      AppLanguage.am: 'ለገንዘብ ያዥና ለአስተዳዳሪ ክፍሎች የሚስጥር ቁጥር እዚህ ያዘጋጁ። ትክክለኛ ቁጥር ያለው ብቻ መግባት ይችላል።',
    },
    'editPin': {
      AppLanguage.en: 'Edit PIN',
      AppLanguage.om: 'Koodii Jijjiiri',
      AppLanguage.am: 'ሚስጥር ቁጥር ቀይር',
    },
    'changePin': {
      AppLanguage.en: 'Change PIN',
      AppLanguage.om: 'Koodii Jijjiiri',
      AppLanguage.am: 'ሚስጥር ቁጥር ቀይር',
    },
    'savePin': {
      AppLanguage.en: 'Save PIN',
      AppLanguage.om: 'Koodii Oolchi',
      AppLanguage.am: 'ሚስጥር ቁጥር አስቀምጥ',
    },
    'securityPin': {
      AppLanguage.en: 'Security PIN (Numeric)',
      AppLanguage.om: 'Koodii Icciitii (Lakkoofsa)',
      AppLanguage.am: 'የሚስጥር ቁጥር (በአሃዝ)',
    },
    'staffDisplayName': {
      AppLanguage.en: 'Staff Name / Display Name',
      AppLanguage.om: 'Maqaa Hojjetaa',
      AppLanguage.am: 'የሰራተኛው ሙሉ ስም',
    },
    'enterPinPrompt': {
      AppLanguage.en: 'Enter PIN',
      AppLanguage.om: 'Koodii galchaa',
      AppLanguage.am: 'ሚስጥር ቁጥር ያስገቡ',
    },
    'incorrectPin': {
      AppLanguage.en: 'Incorrect PIN code',
      AppLanguage.om: 'Koodiin dogoggora',
      AppLanguage.am: 'የተሳሳተ ሚስጥር ቁጥር',
    },
    'unlock': {
      AppLanguage.en: 'Unlock',
      AppLanguage.om: 'Bani',
      AppLanguage.am: 'ክፈት',
    },
    'digitalPayments': {
      AppLanguage.en: 'Digital payments',
      AppLanguage.om: 'Kaffaltii dijitaalaa',
      AppLanguage.am: 'የዲጂታል ክፍያዎች',
    },
    'atFrontDesk': {
      AppLanguage.en: 'At front desk',
      AppLanguage.om: 'Balbala duraatti',
      AppLanguage.am: 'በቀጥታ ፊት ለፊት',
    },
    'advanceStatus': {
      AppLanguage.en: 'Advance Status',
      AppLanguage.om: 'Sadarkaa Fuulduraa',
      AppLanguage.am: 'ደረጃውን አሻግር',
    },
    'afterPayrollCuts': {
      AppLanguage.en: 'After payroll cuts',
      AppLanguage.om: 'Kaffaltii komishiinii booda',
      AppLanguage.am: 'የሰራተኛ ኮሚሽን ከተቀነሰ በኋላ',
    },
    'washesToday': {
      AppLanguage.en: 'WASHES TODAY',
      AppLanguage.om: 'DHIQANNAA HAR\'AA',
      AppLanguage.am: 'የዛሬ እጥበቶች',
    },
    'priceInEtb': {
      AppLanguage.en: 'Price in ETB',
      AppLanguage.om: 'Gatii Qarshiin',
      AppLanguage.am: 'ዋጋ በብር',
    },
    'fullName': {
      AppLanguage.en: 'Full Name or Car Type',
      AppLanguage.om: 'Maqaa Guutuu ykn Gosa Konkolaataa',
      AppLanguage.am: 'ሙሉ ስም ወይም የመኪና ዓይነት',
    },
    'fullNameOrCarType': {
      AppLanguage.en: 'Full Name or Car Type',
      AppLanguage.om: 'Maqaa Guutuu ykn Gosa Konkolaataa',
      AppLanguage.am: 'ሙሉ ስም ወይም የመኪና ዓይነት',
    },
    'enterNameOrCarType': {
      AppLanguage.en: 'Please enter full name or car type',
      AppLanguage.om: 'Maaloo maqaa guutuu ykn gosa konkolaataa galchaa',
      AppLanguage.am: 'እባክዎ ሙሉ ስም ወይም የመኪና ዓይነት ያስገቡ',
    },
    'receiptImageError': {
      AppLanguage.en: 'Unable to load receipt image',
      AppLanguage.om: 'Suuraa nagahee fiduun hin danda\'amne',
      AppLanguage.am: 'የደረሰኙን ፎቶ ማሳየት አልተቻለም',
    },
    'trackMyCar': {
      AppLanguage.en: 'Track My Vehicle',
      AppLanguage.om: 'Dhiqannaa Konkolaataa Koo Hordofi',
      AppLanguage.am: 'የመኪናዬን እጥበት ሁኔታ ተከታተል',
    },
    'trackVehiclePrompt': {
      AppLanguage.en: 'Enter your plate number or phone to see your vehicle\'s live progress',
      AppLanguage.om: 'Haala dhiqannaa ilaaluuf gabatee makiinaa ykn bilbila keessan galchaa',
      AppLanguage.am: 'የመኪናዎን የቀጥታ ሁኔታ ለማየት የሰሌዳ ወይም የስልክ ቁጥር ያስገቡ',
    },
    'trackNow': {
      AppLanguage.en: 'Track Wash',
      AppLanguage.om: 'Hordofi',
      AppLanguage.am: 'ተከታተል',
    },
    'noActiveWashFound': {
      AppLanguage.en: 'No active wash found for this vehicle. Please verify your details or book a wash.',
      AppLanguage.om: 'Dhiqannaan adeemsarra jiru hin argamne. Odeeffannoo keessan mirkaneeffadhaa.',
      AppLanguage.am: 'ለዚህ መኪና ምንም በመከናወን ላይ ያለ እጥበት አልተገኘም። እባክዎ መረጃዎን ያረጋግጡ።',
    },
    'trackingClosedCompleted': {
      AppLanguage.en: 'this wash is completed, so live tracking is closed. Thank you for choosing BISHE!',
      AppLanguage.om: 'dhiqannaan kun xumurameera, kanaaf hordoffiin kallattii cufameera. BISHE filattanii galatoomaa!',
      AppLanguage.am: 'ይህ እጥበት ተጠናቋል፤ ስለዚህ የቀጥታ ክትትሉ ተዘግቷል። BISHEን ስለመረጡ እናመሰግናለን!',
    },
    'bookedArrivedStep': {
      AppLanguage.en: 'Booked & Arrived',
      AppLanguage.om: 'Galmeeffamee fi Gaheera',
      AppLanguage.am: 'ተመዝግቦ ደርሷል',
    },
    'completedReadyStep': {
      AppLanguage.en: 'Completed & Ready to Pick Up',
      AppLanguage.om: 'Xumurame, Fudhachuuf Qophaa\'e',
      AppLanguage.am: 'ተጠናቋል፣ ለመውሰድ ዝግጁ',
    },
    'trackCodeLabel': {
      AppLanguage.en: 'Track code',
      AppLanguage.om: 'Koodii hordoffii',
      AppLanguage.am: 'የክትትል ኮድ',
    },
    'trackCodeResend': {
      AppLanguage.en: 'Resend',
      AppLanguage.om: 'Irra deebi\'ii ergi',
      AppLanguage.am: 'እንደገና ላክ',
    },
    'trackCodeSmsReady': {
      AppLanguage.en: 'tracking code SMS opened to send (also copied)',
      AppLanguage.om: 'SMS koodii hordoffii erguuf banameera (akkasumas garagalfameera)',
      AppLanguage.am: 'የክትትል ኮድ መልዕክት ለመላክ ተከፍቷል (ተቀድቷልም)',
    },
    'trackCodeRequired': {
      AppLanguage.en: 'Enter the 4-digit code from your SMS.',
      AppLanguage.om: 'Koodii lakkoofsa 4 SMS keessan irraa galchaa.',
      AppLanguage.am: 'ከመልዕክትዎ የደረሰውን ባለ 4 አሃዝ ኮድ ያስገቡ።',
    },
    'trackCodeNotFound': {
      AppLanguage.en: 'No car in progress with this code (and plate). Check the code in your SMS.',
      AppLanguage.om: 'Konkolaataan koodii (fi gabatee) kanaan dhiqamaa jiru hin jiru. Koodii SMS keessanii ilaalaa.',
      AppLanguage.am: 'በዚህ ኮድ (እና ሰሌዳ) እየታጠበ ያለ መኪና የለም። በመልዕክትዎ ያለውን ኮድ ያረጋግጡ።',
    },
    'trackCodePrompt': {
      AppLanguage.en: 'Enter the 4-digit code we sent by SMS when your wash started. Plate number is optional.',
      AppLanguage.om: 'Koodii lakkoofsa 4 yeroo dhiqaan jalqabe SMS-n isinii ergine galchaa. Lakkoofsi gabatee dirqama miti.',
      AppLanguage.am: 'እጥበቱ ሲጀመር በመልዕክት የላክንልዎትን ባለ 4 አሃዝ ኮድ ያስገቡ። የሰሌዳ ቁጥር አማራጭ ነው።',
    },
    'trackCodeHint': {
      AppLanguage.en: '4-digit code',
      AppLanguage.om: 'Koodii lakkoofsa 4',
      AppLanguage.am: 'ባለ 4 አሃዝ ኮድ',
    },
    'trackPlateOptionalHint': {
      AppLanguage.en: 'Plate number (optional)',
      AppLanguage.om: 'Lakkoofsa gabatee (dirqama miti)',
      AppLanguage.am: 'የሰሌዳ ቁጥር (አማራጭ)',
    },
    'trackAnother': {
      AppLanguage.en: 'Track another vehicle',
      AppLanguage.om: 'Konkolaataa biraa hordofi',
      AppLanguage.am: 'ሌላ መኪና ፈልግ',
    },
    'plateOrPhoneHint': {
      AppLanguage.en: 'e.g. ET-3-B98124 or 0911...',
      AppLanguage.om: 'Fkn. ET-3-B98124 ykn 0911...',
      AppLanguage.am: 'ምሳሌ: ET-3-B98124 ወይም 0911...',
    },
    'noQueueImmediate': {
      AppLanguage.en: 'No queue • Immediate service available',
      AppLanguage.om: 'Dabareen hin jiru • Tajaajila battalaa',
      AppLanguage.am: 'ተራ የለም • ፈጣን አገልግሎት ዝግጁ ነው',
    },
    'vehiclesAhead': {
      AppLanguage.en: 'vehicle(s) currently ahead of you',
      AppLanguage.om: 'konkolaataan dura keessan jiru',
      AppLanguage.am: 'ተሽከርካሪ(ዎች) ከእርስዎ ፊት አሉ',
    },
    'bookByPhone': {
      AppLanguage.en: 'Call Station Gate',
      AppLanguage.om: 'Balbala Dhiqannaatti Bilbilaa',
      AppLanguage.am: 'ለጣቢያው በስልክ ይደውሉ',
    },
    'bookByPhoneSub': {
      AppLanguage.en: 'Call hotline to book your wash instantly by phone',
      AppLanguage.om: 'Dhiqannaa battalatti qabachuuf sarara bilbilaa fayyadamaa',
      AppLanguage.am: 'በስልክ ፈጣን ቀጠሮ ለመያዝ ወደ ሆትላይን ቁጥር ይደውሉ',
    },
    'phoneCallBooking': {
      AppLanguage.en: 'Phone Call Booking',
      AppLanguage.om: 'Galmee Bilbilaan',
      AppLanguage.am: 'በስልክ የተያዘ ቀጠሮ',
    },
    'useGpsLocation': {
      AppLanguage.en: 'Use Current GPS Location',
      AppLanguage.om: 'Bakka GPS Ammaa Fayyadami',
      AppLanguage.am: 'የአሁኑን የጂፒኤስ መገኛ ተጠቀም',
    },
    'gpsLocationPinned': {
      AppLanguage.en: 'GPS Pinned',
      AppLanguage.om: 'GPS Qabameera',
      AppLanguage.am: 'ጂፒኤስ ተቀምጧል',
    },
    'openInMaps': {
      AppLanguage.en: 'Open in Maps',
      AppLanguage.om: 'Kaartaadhaan Bani',
      AppLanguage.am: 'በካርታ ክፈት',
    },
    'teamCommissionPool': {
      AppLanguage.en: 'Team Commission Pool (15%)',
      AppLanguage.om: 'Kuusaa Komishiinii Garee (15%)',
      AppLanguage.am: 'የቡድን አጣቢዎች ኮሚሽን ገንዳ (15%)',
    },
    'dividendBySeniority': {
      AppLanguage.en: 'Dividend by Seniority & Skill',
      AppLanguage.om: 'Qoodama Muuxannoo fi Ogummaan',
      AppLanguage.am: 'በልምድና ክህሎት የተከፋፈለ ድርሻ',
    },
    'teamRateLabel': {
      AppLanguage.en: 'Team Commission Rate (%)',
      AppLanguage.om: 'Hamma Komishiinii Garee (%)',
      AppLanguage.am: 'የቡድን ኮሚሽን ምጣኔ (%)',
    },
    'updateRate': {
      AppLanguage.en: 'Update Rate',
      AppLanguage.om: 'Hamma Jijjiiri',
      AppLanguage.am: 'ምጣኔ ቀይር',
    },
    'includedServices': {
      AppLanguage.en: 'Included Services:',
      AppLanguage.om: 'Tajaajiloota Dabalatan:',
      AppLanguage.am: 'የተካተቱ አገልግሎቶች፡',
    },

    // Financial Reports & Closing
    'financialReportsTitle': {
      AppLanguage.en: 'Financial Transactions & Closing Reports',
      AppLanguage.om: 'Gabaasa Faayinaansii fi Cufiinsa Herregaa',
      AppLanguage.am: 'የፋይናንስ ዝውውርና የሂሳብ መዝጊያ ሪፖርቶች',
    },
    'dailyFinancialClosing': {
      AppLanguage.en: 'Daily Financial Closing',
      AppLanguage.om: 'Cufiinsa Faayinaansii Guyyaa',
      AppLanguage.am: 'ዕለታዊ የፋይናንስ ሂሳብ መዝጊያ',
    },
    'confirmDailyClosing': {
      AppLanguage.en: 'Confirm Daily Closing',
      AppLanguage.om: 'Cufiinsa Guyyaa Mirkaneessi',
      AppLanguage.am: 'ዕለታዊ ሂሳብ መዝጊያን አረጋግጥ',
    },
    'dailyClosingConfirmed': {
      AppLanguage.en: 'Daily Closing Confirmed',
      AppLanguage.om: 'Cufiinsi Guyyaa Mirkanaa\'eera',
      AppLanguage.am: 'ዕለታዊ ሂሳብ ተዘግቷል',
    },
    'grossRevenue': {
      AppLanguage.en: 'Daily Gross Revenue',
      AppLanguage.om: 'Galii Dimshaashaa Guyyaa',
      AppLanguage.am: 'ዕለታዊ ጠቅላላ ገቢ',
    },
    'washerCommissionDeducted': {
      AppLanguage.en: 'Washers\' gross pay deducted',
      AppLanguage.om: 'Kaffaltii waliigalaa miciirtootaa hir\'ifame',
      AppLanguage.am: 'የተቀነሰ የአጣቢዎች ጠቅላላ ክፍያ',
    },
    'cashAtGate': {
      AppLanguage.en: 'Cash Handover at Gate',
      AppLanguage.om: 'Qarshii Harkaa Balbalaa',
      AppLanguage.am: 'በር ላይ የተሰበሰበ ካሽ',
    },
    'digitalChannels': {
      AppLanguage.en: 'Digital Channels Total',
      AppLanguage.om: 'Waliigala Karaalee Dijitaalaa',
      AppLanguage.am: 'ጠቅላላ የዲጂታል ክፍያዎች',
    },
    'digitalMoneyTransfer': {
      AppLanguage.en: 'Digital Money Transfer',
      AppLanguage.om: 'Dabarsa Qarshii Dijitaalaa',
      AppLanguage.am: 'የዲጂታል ገንዘብ ዝውውር',
    },
    'shiftLocked': {
      AppLanguage.en: 'Shift Locked',
      AppLanguage.om: 'Hojiin Cufameera',
      AppLanguage.am: 'ተዘግቷል',
    },
    'smsSentSuccess': {
      AppLanguage.en: 'Completion SMS dispatched to customer',
      AppLanguage.om: 'Ergaan xumuramu maamiilaaf ergameera',
      AppLanguage.am: 'የማጠናቀቂያ አጭር የጽሑፍ መልዕክት (SMS) ለደንበኛው ተልኳል',
    },
    'smsGatewayPhone': {
      AppLanguage.en: 'Cashier SMS Gateway Phone',
      AppLanguage.om: 'Lakk. Bilbilaa Ergaa SMS Kaashiyara',
      AppLanguage.am: 'የገንዘብ ያዥ የኤስኤምኤስ (SMS) መላኪያ ስልክ',
    },
    'cashInDrawer': {
      AppLanguage.en: 'Cash in Register Drawer',
      AppLanguage.om: 'Qarshii Saanduqa Keessaa',
      AppLanguage.am: 'በካዝና ውስጥ ያለ ጥሬ ገንዘብ',
    },
    'awaitingDeposit': {
      AppLanguage.en: 'Awaiting Bank Deposit',
      AppLanguage.om: 'Baankiitti Galchuuf Kan Eegu',
      AppLanguage.am: 'ወደ ባንክ ለመግባት የሚጠብቅ',
    },
    'closingRemarks': {
      AppLanguage.en: 'Closing Remarks / Notes',
      AppLanguage.om: 'Yaada Cufiinsaa / Qabxii',
      AppLanguage.am: 'የመዝጊያ አስተያየት / ማስታወሻ',
    },
    'closingCashierName': {
      AppLanguage.en: 'Closing Cashier Name',
      AppLanguage.om: 'Maqaa Kaashiyara Cufuu',
      AppLanguage.am: 'ሂሳብ የዘጋችው ገንዘብ ያዥ ስም',
    },

    // Cash Bank Deposits
    'depositCashToBank': {
      AppLanguage.en: 'Deposit Cash to Owner Bank',
      AppLanguage.om: 'Qarshii Baankii Abbaa Qabeenyaatti Galchi',
      AppLanguage.am: 'ጥሬ ገንዘብ ለባለቤቱ ባንክ ገቢ አድርግ',
    },
    'ownerAccountA': {
      AppLanguage.en: 'Account A - Commercial Bank of Ethiopia (CBE)',
      AppLanguage.om: 'Herrega A - Baankii Daldala Itoophiyaa (CBE)',
      AppLanguage.am: 'አካውንት ኤ - የኢትዮጵያ ንግድ ባንክ (CBE)',
    },
    'ownerAccountB': {
      AppLanguage.en: 'Account B - Awash Bank',
      AppLanguage.om: 'Herrega B - Baankii Hawaash',
      AppLanguage.am: 'አካውንት ቢ - አዋሽ ባንክ',
    },
    'depositAmount': {
      AppLanguage.en: 'Deposit Amount (ETB)',
      AppLanguage.om: 'Hamma Qarshii Galfamu (ETB)',
      AppLanguage.am: 'የገቢ ገንዘብ መጠን (ብር)',
    },
    'depositAllCash': {
      AppLanguage.en: 'Deposit All Cash',
      AppLanguage.om: 'Qarshii Hunda Galchi',
      AppLanguage.am: 'ሁሉንም ካሽ ገቢ አድርግ',
    },
    'bankSlipNumber': {
      AppLanguage.en: 'Bank Deposit Slip / Ref Number',
      AppLanguage.om: 'Lakkoofsa Nagahee Baankii',
      AppLanguage.am: 'የባንክ ደረሰኝ / ማረጋገጫ ቁጥር',
    },
    'uploadDepositSlip': {
      AppLanguage.en: 'Bank Receipt Photo / Screenshot',
      AppLanguage.om: 'Suuraa Nagahee Baankii Qabsiisi',
      AppLanguage.am: 'የባንክ ደረሰኝ ፎቶ / ስክሪንሽት ጫን',
    },
    'confirmBankDeposit': {
      AppLanguage.en: 'Confirm & Record Bank Deposit',
      AppLanguage.om: 'Galii Baankii Mirkaneessi',
      AppLanguage.am: 'የባንክ ገቢውን አረጋግጥ',
    },
    'bankDepositsLog': {
      AppLanguage.en: 'Cash Bank Deposits (Owner Accounts A & B)',
      AppLanguage.om: 'Galmee Kaffaltii Baankii (Herrega A & B)',
      AppLanguage.am: 'የባንክ ገቢዎች መዝገብ (የባለቤቱ አካውንት ኤ እና ቢ)',
    },
    'viewDepositReceipt': {
      AppLanguage.en: 'View Receipt Slip',
      AppLanguage.om: 'Nagahee Ilaali',
      AppLanguage.am: 'ደረሰኝ ተመልከት',
    },

    // Weekly Commission & Washer Payroll
    'weeklyCommissionReportTitle': {
      AppLanguage.en: 'Weekly Washer Commission Report',
      AppLanguage.om: 'Gabaasa Komishiinii Torbanii Dhiqxootaa',
      AppLanguage.am: 'ሳምንታዊ የአጣቢዎች ኮሚሽን ሪፖርት',
    },
    'reportWeeklyCommissionToAdmin': {
      AppLanguage.en: 'Submit Weekly Commission Report to Admin',
      AppLanguage.om: 'Gabaasa Torbanii Bulchaatti Ergi',
      AppLanguage.am: 'ሳምንታዊ የኮሚሽን ሪፖርት ለአስተዳዳሪ ላክ',
    },
    'weeklyCommissionAccrual': {
      AppLanguage.en: 'Current Week Commission Accrual',
      AppLanguage.om: 'Kuusaa Komishiinii Torban Kanaa',
      AppLanguage.am: 'በዚህ ሳምንት የተጠራቀመ ኮሚሽን',
    },
    'monthlyBaseSalaryPool': {
      AppLanguage.en: 'Total Monthly Base Salary Pool',
      AppLanguage.om: 'Miindaa Bu\'uuraa Ji\'a Guutuu',
      AppLanguage.am: 'ጠቅላላ ወርሃዊ ቋሚ ደመወዝ',
    },
    'reportedByCashier': {
      AppLanguage.en: 'Reported by Cashier',
      AppLanguage.om: 'Kaashiyaraan Kan Gabaafame',
      AppLanguage.am: 'በገንዘብ ያዥ የቀረበ',
    },
    'disburseWeeklyCommission': {
      AppLanguage.en: 'Disburse & Report Weekly Commission',
      AppLanguage.om: 'Komishiinii Torbanii Kaffaliifi Gabaasi',
      AppLanguage.am: 'ሳምንታዊ ኮሚሽን ክፈልና ሪፖርት አድርግ',
    },
    'weeklyReportSuccess': {
      AppLanguage.en: 'Weekly washer commission report submitted successfully!',
      AppLanguage.om: 'Gabaasni komishiinii torbanii milkaa\'inaan ergameera!',
      AppLanguage.am: 'ሳምንታዊ የአጣቢዎች ኮሚሽን ሪፖርት በተሳካ ሁኔታ ተልኳል!',
    },
    'cashierCommissionNotice': {
      AppLanguage.en: 'Daily commission pool disbursement and cash reconciliation are managed directly from the Cashier Dashboard. Weekly amounts are verified and reported here for executive oversight.',
      AppLanguage.om: 'Kaffaltiin komishiinii guyyaa fi qorannoon qarshii kallattiin gabatee kaffaltii irraa gaggeeffama. Hammi torbanii to\'annoof asitti dhiyaata.',
      AppLanguage.am: 'ዕለታዊ የኮሚሽን ክፍፍልና የጥሬ ገንዘብ ቁጥጥር በቀጥታ በገንዘብ ያዥ ሰሌዳ ላይ ይከናወናል። ሳምንታዊ መጠኖች ለክትትል እዚህ ይቀርባሉ።',
    },

    // Petty Cash & Emergency
    'pettyCashExpense': {
      AppLanguage.en: 'Petty Cash & Emergency Spend',
      AppLanguage.om: 'Baasii Ariifachiisaa & Qusannaa',
      AppLanguage.am: 'አነስተኛ ወጪ እና ድንገተኛ ወጪዎች',
    },
    'logPettyCash': {
      AppLanguage.en: 'Log Petty Cash / Emergency',
      AppLanguage.om: 'Baasii Ariifachiisaa Galmeessi',
      AppLanguage.am: 'አነስተኛ ወጪ መዝግብ',
    },
    'pettyCashToday': {
      AppLanguage.en: 'Today Petty Cash Expenses',
      AppLanguage.om: 'Baasii Ariifachiisaa Har\'aa',
      AppLanguage.am: 'የዛሬ አነስተኛ ወጪዎች',
    },
    'pettyCashReason': {
      AppLanguage.en: 'Reason / Item Description',
      AppLanguage.om: 'Sababa / Ibsa Meeshaa',
      AppLanguage.am: 'ምክንያት / የዕቃው ማብራሪያ',
    },
    'pettyCategory': {
      AppLanguage.en: 'Expense Category',
      AppLanguage.om: 'Kutaalee Baasii',
      AppLanguage.am: 'የወጪ ዓይነት',
    },
    'pettyCategoryFuel': {
      AppLanguage.en: 'Fuel / Generator',
      AppLanguage.om: 'Bobaa / Jenereetara',
      AppLanguage.am: 'ነዳጅ / ጄኔሬተር',
    },
    'pettyCategoryPlumbing': {
      AppLanguage.en: 'Plumbing & Hardware Repair',
      AppLanguage.om: 'Ujummoo & Suphaa',
      AppLanguage.am: 'ቧንቧ እና ጥገና',
    },
    'pettyCategorySupplies': {
      AppLanguage.en: 'Urgent Consumables',
      AppLanguage.om: 'Meeshaalee Ariifachiisaa',
      AppLanguage.am: 'አስቸኳይ መገልገያ ዕቃዎች',
    },
    'pettyCategoryStaffLunch': {
      AppLanguage.en: 'Staff Welfare / Meals',
      AppLanguage.om: 'Nyaata Hojjattootaa',
      AppLanguage.am: 'የሰራተኞች ምግብ',
    },
    'pettyCategoryOther': {
      AppLanguage.en: 'Other Operational Emergency',
      AppLanguage.om: 'Baasii Biroo',
      AppLanguage.am: 'ሌሎች ድንገተኛ ወጪዎች',
    },
    'pettyCashSuccess': {
      AppLanguage.en: 'Petty cash expense recorded successfully!',
      AppLanguage.om: 'Baasiin ariifachiisaan galmaa\'eera!',
      AppLanguage.am: 'አነስተኛ ወጪ በተሳካ ሁኔታ ተመዝግቧል!',
    },
    'pettyCashScreenshotRequired': {
      AppLanguage.en: 'Physical receipt / voucher photo is required!',
      AppLanguage.om: 'Suuraan nagahee dirqama!',
      AppLanguage.am: 'የወጪ ደረሰኝ ፎቶ ግዴታ ነው!',
    },

    // Mandatory Proof
    'proofMandatoryNotice': {
      AppLanguage.en: 'Payment screenshot & reference number are mandatory for digital payments.',
      AppLanguage.om: 'Kaffaltii dijitaalaaf suuraan nagahee fi lakkoofsi mirkaneessaa dirqama.',
      AppLanguage.am: 'ለዲጂታል ክፍያዎች የደረሰኝ ስክሪንሾት እና የማረጋገጫ ቁጥር ግዴታ ነው።',
    },
    'splitPayment': {
      AppLanguage.en: 'Split Payment (Cash + Digital)',
      AppLanguage.om: 'Kaffaltii Qoodamaa (Qarshii + Dijitaala)',
      AppLanguage.am: 'የተከፈለ ክፍያ (ጥሬ ገንዘብ + ዲጂታል)',
    },
    'cashPortion': {
      AppLanguage.en: 'Cash Portion (ETB)',
      AppLanguage.om: 'Qooda Qarshii (ETB)',
      AppLanguage.am: 'የጥሬ ገንዘብ መጠን (ETB)',
    },
    'digitalPortion': {
      AppLanguage.en: 'Digital Portion (ETB)',
      AppLanguage.om: 'Qooda Dijitaalaa (ETB)',
      AppLanguage.am: 'የዲጂታል ክፍያ መጠን (ETB)',
    },
    'splitTotalMismatch': {
      AppLanguage.en: 'Cash + Digital must equal the total amount due.',
      AppLanguage.om: 'Qarshiin fi Dijitaalli walitti qabamee gatii guutuu wajjin walqixa ta\'uu qaba.',
      AppLanguage.am: 'ጥሬ ገንዘብ እና ዲጂታል ድምር ከሚፈለገው ጠቅላላ ክፍያ ጋር እኩል መሆን አለበት።',
    },
    'bankVerifiedBadge': {
      AppLanguage.en: 'Bank Verified',
      AppLanguage.om: 'Baankin Mirkanaa\'e',
      AppLanguage.am: 'በባንክ የተረጋገጠ',
    },
    'bankPendingSmsBadge': {
      AppLanguage.en: 'Pending Bank SMS',
      AppLanguage.om: 'SMS Baankii Eegaa Jira',
      AppLanguage.am: 'የባንክ SMS በመጠበቅ ላይ',
    },
    'bankDiscrepancyBadge': {
      AppLanguage.en: 'Payment Discrepancy',
      AppLanguage.om: 'Garaagarummaa Kaffaltii',
      AppLanguage.am: 'የክፍያ ልዩነት',
    },
    'overpaymentDetected': {
      AppLanguage.en: 'Overpayment Detected',
      AppLanguage.om: 'Kaffaltii Dabalataa Argame',
      AppLanguage.am: 'ተጨማሪ ክፍያ ተገኝቷል',
    },
    'refundCashDrawer': {
      AppLanguage.en: 'Refund Difference in Cash',
      AppLanguage.om: 'Garaagarummaa Qarshiin Deebisi',
      AppLanguage.am: 'ልዩነቱን በጥሬ ገንዘብ መልስ',
    },
    'addAsWasherTip': {
      AppLanguage.en: 'Add Difference to Washer Tip',
      AppLanguage.om: 'Garaagarummaa Badhaasa Miiccootaatti Dabali',
      AppLanguage.am: 'ልዩነቱን ለአጣቢዎች ጉርሻ ጨምር',
    },
    'targetAccountNotice': {
      AppLanguage.en: 'Send payment to',
      AppLanguage.om: 'Kaffaltii asitti ergaa',
      AppLanguage.am: 'ክፍያውን ወደዚህ ይላኩ',
    },
    'sentinelStatusOnline': {
      AppLanguage.en: 'Sentinel Online',
      AppLanguage.om: 'Seentineelii Hojirra Jira',
      AppLanguage.am: 'ሴንቲኔል ዝግጁ ነው',
    },
    'sentinelStatusOffline': {
      AppLanguage.en: 'Sentinel Offline',
      AppLanguage.om: 'Seentineeliin Dhaabbateera',
      AppLanguage.am: 'ሴንቲኔል መስመር ላይ አይደለም',
    },
    'policyFlexibleMode': {
      AppLanguage.en: 'Flexible Mode (Photo + Delayed SMS)',
      AppLanguage.om: 'Haala Salphaa (Suuraa + SMS Booda)',
      AppLanguage.am: 'ተለዋዋጭ ሁነታ (ፎቶ + የዘገየ SMS)',
    },
    'policyStrictMode': {
      AppLanguage.en: 'Strict Lockdown (Bank SMS Required)',
      AppLanguage.om: 'Haala Cimaa (SMS Baankii Dirqama)',
      AppLanguage.am: 'ጥብቅ ሁነታ (የባንክ SMS ግዴታ)',
    },
    'sentinelTitle': {
      AppLanguage.en: 'Bishe PayGuard Sentinel',
      AppLanguage.om: 'Tiksaa Kaffaltii Seentineelii',
      AppLanguage.am: 'ቢሼ ፔይጋርድ ሴንቲነል',
    },
    'incomingBankSmsTab': {
      AppLanguage.en: 'Incoming Bank SMS',
      AppLanguage.om: 'Ergaa Baankii Galte',
      AppLanguage.am: 'ገቢ የባንክ SMS',
    },
    'stationReceiptsTab': {
      AppLanguage.en: 'Station Receipts',
      AppLanguage.om: 'Nagahee Buufataa',
      AppLanguage.am: 'የጣቢያ ደረሰኞች',
    },
    'unmatchedCredits': {
      AppLanguage.en: 'Unmatched Bank Credits',
      AppLanguage.om: 'Kaffaltii Baankii Hin Walsimne',
      AppLanguage.am: 'ያልተመሳሰሉ የባንክ ገቢዎች',
    },
    'matchedBooking': {
      AppLanguage.en: 'Matched Vehicle',
      AppLanguage.om: 'Konkolaataa Walsime',
      AppLanguage.am: 'የተመሳሰለ መኪና',
    },
    'payerInfo': {
      AppLanguage.en: 'Payer',
      AppLanguage.om: 'Kaffalaa',
      AppLanguage.am: 'ከፋይ',
    },
    'copyRef': {
      AppLanguage.en: 'Copy Reference',
      AppLanguage.om: 'Lakkoofsa Waraabi',
      AppLanguage.am: 'የማረጋገጫ ቁጥር ኮፒ',
    },
    'batteryLevel': {
      AppLanguage.en: 'Battery',
      AppLanguage.om: 'Baatrii',
      AppLanguage.am: 'ባትሪ',
    },
    'lastHeartbeat': {
      AppLanguage.en: 'Last Heartbeat',
      AppLanguage.om: 'Yeroo Dhumaa Argamuu',
      AppLanguage.am: 'የመጨረሻ ግንኙነት',
    },
    'payGuardPaidTo': {
      AppLanguage.en: 'Paid to',
      AppLanguage.om: 'Kan itti kaffalame',
      AppLanguage.am: 'የተከፈለበት ስልክ',
    },
    'payGuardTickAccountRequired': {
      AppLanguage.en: 'Tick the account the customer paid to (Manager, Brighten or Owner).',
      AppLanguage.om: 'Herrega maamilli itti kaffale mallattoo godhi (Manager, Brighten ykn Owner).',
      AppLanguage.am: 'ደንበኛው የከፈለበትን መለያ ምልክት ያድርጉ (Manager፣ Brighten ወይም Owner)።',
    },
    'payGuardNoAccountTicked': {
      AppLanguage.en: 'Account not ticked',
      AppLanguage.om: 'Herregni hin filatamne',
      AppLanguage.am: 'መለያ አልተመረጠም',
    },
    'sectionDigitalPayments': {
      AppLanguage.en: 'Digital payments',
      AppLanguage.om: 'Kaffaltii dijitaalaa',
      AppLanguage.am: 'ዲጂታል ክፍያዎች',
    },
    'dpTitleManager': {
      AppLanguage.en: 'Digital payments to check',
      AppLanguage.om: 'Kaffaltii dijitaalaa mirkaneessuu qabdu',
      AppLanguage.am: 'ማረጋገጥ ያለብዎት ዲጂታል ክፍያዎች',
    },
    'dpTitleAdmin': {
      AppLanguage.en: 'All digital payments',
      AppLanguage.om: 'Kaffaltii dijitaalaa hunda',
      AppLanguage.am: 'ሁሉም ዲጂታል ክፍያዎች',
    },
    'dpSubtitleManager': {
      AppLanguage.en: 'Check your phone, then mark each payment sent to your account as received or not received. Payments you collected into Brighten or Owner are checked by the Owner.',
      AppLanguage.om: 'Bilbila kee ilaali, kaffaltii herrega keetti ergame tokkoon tokkoon isaa akka argame ykn hin argamne mallattoo godhi. Kaffaltii ati Brighten ykn Owner keessatti fudhatte Abbaan qabeenyaa ni mirkaneessa.',
      AppLanguage.am: 'ስልክዎን ይመልከቱ፣ ከዚያ ወደ መለያዎ የተላከ እያንዳንዱን ክፍያ እንደደረሰ ወይም እንዳልደረሰ ምልክት ያድርጉ። እርስዎ ወደ Brighten ወይም Owner የተቀበሏቸውን ክፍያዎች ባለቤቱ ያረጋግጣል።',
    },
    'dpSubtitleAdmin': {
      AppLanguage.en: 'Every digital payment from the Cashier and the Manager. You confirm the ones sent to Brighten and Owner; the Manager confirms his own account.',
      AppLanguage.om: 'Kaffaltii dijitaalaa Kaashiraa fi Maneejaraa irraa dhufe hunda. Ati kanneen Brighten fi Owner tti ergaman ni mirkaneessita; Maneejarri herrega isaa ni mirkaneessa.',
      AppLanguage.am: 'ከገንዘብ ተቀባዩ እና ከሥራ አስኪያጁ የተገኙ ሁሉም ዲጂታል ክፍያዎች። ወደ Brighten እና Owner የተላኩትን እርስዎ ያረጋግጣሉ፤ ሥራ አስኪያጁ የራሱን መለያ ያረጋግጣል።',
    },
    'dpWaiting': {
      AppLanguage.en: 'Waiting',
      AppLanguage.om: 'Eegaa jira',
      AppLanguage.am: 'በመጠባበቅ ላይ',
    },
    'dpAll': {
      AppLanguage.en: 'All',
      AppLanguage.om: 'Hunda',
      AppLanguage.am: 'ሁሉም',
    },
    'dpNoneWaiting': {
      AppLanguage.en: 'Nothing waiting for you.',
      AppLanguage.om: 'Wanti si eegu hin jiru.',
      AppLanguage.am: 'እርስዎን የሚጠብቅ ነገር የለም።',
    },
    'dpNone': {
      AppLanguage.en: 'No digital payments yet.',
      AppLanguage.om: 'Ammaaf kaffaltiin dijitaalaa hin jiru.',
      AppLanguage.am: 'እስካሁን ዲጂታል ክፍያ የለም።',
    },
    'dpShowMore': {
      AppLanguage.en: 'Show more',
      AppLanguage.om: 'Dabalataan agarsiisi',
      AppLanguage.am: 'ተጨማሪ አሳይ',
    },
    'dpStatusPending': {
      AppLanguage.en: 'Waiting for check',
      AppLanguage.om: 'Mirkaneessa eegaa jira',
      AppLanguage.am: 'ማረጋገጫ በመጠባበቅ ላይ',
    },
    'dpStatusConfirmed': {
      AppLanguage.en: 'Confirmed',
      AppLanguage.om: 'Mirkanaa\'e',
      AppLanguage.am: 'ተረጋግጧል',
    },
    'dpStatusNotReceived': {
      AppLanguage.en: 'NOT received',
      AppLanguage.om: 'Hin argamne',
      AppLanguage.am: 'አልደረሰም',
    },
    'dpSplit': {
      AppLanguage.en: 'split, digital part',
      AppLanguage.om: 'qoodame, kutaa dijitaalaa',
      AppLanguage.am: 'የተከፋፈለ፣ ዲጂታል ክፍል',
    },
    'dpCollectedBy': {
      AppLanguage.en: 'Collected by',
      AppLanguage.om: 'Kan fudhate',
      AppLanguage.am: 'የተቀበለው',
    },
    'dpManagerChecks': {
      AppLanguage.en: 'Manager checks',
      AppLanguage.om: 'Maneejarri ni mirkaneessa',
      AppLanguage.am: 'ሥራ አስኪያጁ ያረጋግጣል',
    },
    'dpOwnerChecks': {
      AppLanguage.en: 'Owner checks',
      AppLanguage.om: 'Abbaan qabeenyaa ni mirkaneessa',
      AppLanguage.am: 'ባለቤቱ ያረጋግጣል',
    },
    'dpPhoto': {
      AppLanguage.en: 'Customer photo',
      AppLanguage.om: 'Suuraa maamilaa',
      AppLanguage.am: 'የደንበኛ ፎቶ',
    },
    'dpReceived': {
      AppLanguage.en: 'Received',
      AppLanguage.om: 'Argameera',
      AppLanguage.am: 'ደርሷል',
    },
    'dpNotReceived': {
      AppLanguage.en: 'Not received',
      AppLanguage.om: 'Hin argamne',
      AppLanguage.am: 'አልደረሰም',
    },
    'dpUndo': {
      AppLanguage.en: 'Undo',
      AppLanguage.om: 'Deebisi',
      AppLanguage.am: 'ቀልብስ',
    },
    'dpNotAllowed': {
      AppLanguage.en: 'Only the owner of that account can check this payment.',
      AppLanguage.om: 'Kaffaltii kana abbaa herrega sanaa qofatu mirkaneessuu danda\'a.',
      AppLanguage.am: 'ይህንን ክፍያ ማረጋገጥ የሚችለው የዚያ መለያ ባለቤት ብቻ ነው።',
    },
    'dpNotReceivedConfirmTitle': {
      AppLanguage.en: 'Mark as NOT received?',
      AppLanguage.om: 'Akka hin argamnetti mallattoo godhuu?',
      AppLanguage.am: 'እንዳልደረሰ ምልክት ይደረግ?',
    },
    'dpNotReceivedConfirmBody': {
      AppLanguage.en: 'Only do this after checking your phone. The Owner will be alerted.',
      AppLanguage.om: 'Erga bilbila kee ilaaltee booda qofa raawwadhu. Abbaan qabeenyaa ni beeksifama.',
      AppLanguage.am: 'ስልክዎን ካረጋገጡ በኋላ ብቻ ይህን ያድርጉ። ባለቤቱ ይነገረዋል።',
    },
    'dpAdminToConfirm': {
      AppLanguage.en: 'Digital payments to confirm',
      AppLanguage.om: 'Kaffaltii dijitaalaa mirkaneessuu',
      AppLanguage.am: 'የሚረጋገጡ ዲጂታል ክፍያዎች',
    },
    'dpAdminNotReceived': {
      AppLanguage.en: 'Payments marked NOT received',
      AppLanguage.om: 'Kaffaltii akka hin argamnetti mallattoo godhame',
      AppLanguage.am: 'እንዳልደረሱ የተመዘገቡ ክፍያዎች',
    },
    'dpAdminClosingWarnings': {
      AppLanguage.en: 'Closings with digital payments not balanced',
      AppLanguage.om: 'Cufiinsa kaffaltiin dijitaalaa hin wal simne',
      AppLanguage.am: 'ዲጂታል ክፍያዎች ያልተመጣጠኑባቸው መዝጊያዎች',
    },
    'moneyKindRetail': {
      AppLanguage.en: 'Retail sale',
      AppLanguage.om: 'Gurgurtaa meeshaa',
      AppLanguage.am: 'የእቃ ሽያጭ',
    },
    'moneyKindShower': {
      AppLanguage.en: 'Shower',
      AppLanguage.om: 'Shaawara',
      AppLanguage.am: 'ሻወር',
    },
    'cashFromCashierOtp': {
      AppLanguage.en: 'Cash from Cashier (OTP handover)',
      AppLanguage.om: 'Maallaqa Kaashiirii irraa (dabarsa OTP)',
      AppLanguage.am: 'ከገንዘብ ተቀባይ የተረከበ ጥሬ ገንዘብ (OTP)',
    },
    'moneyTableEmpty': {
      AppLanguage.en: 'No payments yet today.',
      AppLanguage.om: 'Har\'a kaffaltiin hin jiru.',
      AppLanguage.am: 'ዛሬ እስካሁን ክፍያ የለም።',
    },
    'moneyColTime': {
      AppLanguage.en: 'Time',
      AppLanguage.om: 'Sa\'aatii',
      AppLanguage.am: 'ሰዓት',
    },
    'moneyColPlate': {
      AppLanguage.en: 'Plate / item',
      AppLanguage.om: 'Lakk. gabatee / meeshaa',
      AppLanguage.am: 'ሰሌዳ / እቃ',
    },
    'moneyColService': {
      AppLanguage.en: 'Service',
      AppLanguage.om: 'Tajaajila',
      AppLanguage.am: 'አገልግሎት',
    },
    'moneyColAmount': {
      AppLanguage.en: 'Amount',
      AppLanguage.om: 'Hanga',
      AppLanguage.am: 'መጠን',
    },
    'moneyColMethod': {
      AppLanguage.en: 'Method',
      AppLanguage.om: 'Mala kaffaltii',
      AppLanguage.am: 'የክፍያ ዘዴ',
    },
    'moneyColPaidTo': {
      AppLanguage.en: 'Paid to',
      AppLanguage.om: 'Kan itti kaffalame',
      AppLanguage.am: 'የተከፈለበት',
    },
    'moneyColStatus': {
      AppLanguage.en: 'Status',
      AppLanguage.om: 'Haala',
      AppLanguage.am: 'ሁኔታ',
    },
    'moneySubtotal': {
      AppLanguage.en: 'Subtotal',
      AppLanguage.om: 'Ida\'ama xiqqaa',
      AppLanguage.am: 'ንዑስ ድምር',
    },
    'moneyGrandTotal': {
      AppLanguage.en: 'Total',
      AppLanguage.om: 'Waliigala',
      AppLanguage.am: 'ጠቅላላ ድምር',
    },
    'byDeskTitle': {
      AppLanguage.en: 'Collected by desk',
      AppLanguage.om: 'Kan mana hojii tokkoon walitti qabame',
      AppLanguage.am: 'በዴስክ የተሰበሰበ ገንዘብ',
    },
    'byDeskColDesk': {
      AppLanguage.en: 'Collected by',
      AppLanguage.om: 'Kan walitti qabe',
      AppLanguage.am: 'የሰበሰበው',
    },
    'moneyColRevenue': {
      AppLanguage.en: 'Revenue',
      AppLanguage.om: 'Galii',
      AppLanguage.am: 'ገቢ',
    },
    'byDeskCashier': {
      AppLanguage.en: 'Cashier',
      AppLanguage.om: 'Kaashiirii',
      AppLanguage.am: 'ገንዘብ ተቀባይ',
    },
    'byDeskManager': {
      AppLanguage.en: 'Operational Manager',
      AppLanguage.om: 'Hoji-gaggeessaa',
      AppLanguage.am: 'ኦፕሬሽን ማኔጀር',
    },
    'byDeskStationTotal': {
      AppLanguage.en: 'Station total',
      AppLanguage.om: 'Waliigala buufataa',
      AppLanguage.am: 'የጣቢያው ጠቅላላ',
    },
    'cashierCollectionsTitle': {
      AppLanguage.en: 'Cashier\'s collections today',
      AppLanguage.om: 'Kan Kaashiiriin har\'a walitti qabde',
      AppLanguage.am: 'ገንዘብ ተቀባይዋ ዛሬ የሰበሰበችው',
    },
    'pettyListTitle': {
      AppLanguage.en: 'Petty cash expenses',
      AppLanguage.om: 'Baasii maallaqa xiqqaa',
      AppLanguage.am: 'የጥቃቅን ወጪዎች',
    },
    'pettyColCategory': {
      AppLanguage.en: 'Category',
      AppLanguage.om: 'Gosa',
      AppLanguage.am: 'ምድብ',
    },
    'pettyColReason': {
      AppLanguage.en: 'Reason',
      AppLanguage.om: 'Sababa',
      AppLanguage.am: 'ምክንያት',
    },
    'pettyColBy': {
      AppLanguage.en: 'Paid by',
      AppLanguage.om: 'Kan kaffale',
      AppLanguage.am: 'የከፈለው',
    },
    'pettyNone': {
      AppLanguage.en: 'No petty cash expenses in this period.',
      AppLanguage.om: 'Yeroo kana keessa baasiin maallaqa xiqqaa hin jiru.',
      AppLanguage.am: 'በዚህ ጊዜ ውስጥ የጥቃቅን ወጪ የለም።',
    },
    'auditBothDesks': {
      AppLanguage.en: 'Both desks',
      AppLanguage.om: 'Mana hojii lamaanuu',
      AppLanguage.am: 'ሁለቱም ዴስኮች',
    },
    'recordingInProgress': {
      AppLanguage.en: 'Recording…',
      AppLanguage.om: 'Galmeessaa jira…',
      AppLanguage.am: 'በመመዝገብ ላይ…',
    },
    'deleteSuperAdminOnly': {
      AppLanguage.en: 'Only the Super Admin can delete records.',
      AppLanguage.om: 'Galmee haquu kan danda\'u Super Admin qofa.',
      AppLanguage.am: 'መዝገብ መሰረዝ የሚችለው ሱፐር አድሚን ብቻ ነው።',
    },
    'deleteReasonRequired': {
      AppLanguage.en: 'Please type why this record is deleted.',
      AppLanguage.om: 'Maaloo galmeen kun maaliif akka haqamu barreessi.',
      AppLanguage.am: 'እባክዎ ይህ መዝገብ ለምን እንደሚሰረዝ ይጻፉ።',
    },
    'deleteNotFound': {
      AppLanguage.en: 'This record was not found (it may already be deleted).',
      AppLanguage.om: 'Galmeen kun hin argamne (duraan haqamee ta\'uu danda\'a).',
      AppLanguage.am: 'ይህ መዝገብ አልተገኘም (ቀድሞ ተሰርዞ ሊሆን ይችላል)።',
    },
    'deleteFailed': {
      AppLanguage.en: 'The record could not be deleted on the server. Check the connection and try again.',
      AppLanguage.om: 'Galmeen sarvarii irratti hin haqamne. Walqunnamtii mirkaneessiitii irra deebi\'i yaali.',
      AppLanguage.am: 'መዝገቡ በሰርቨሩ ላይ ሊሰረዝ አልቻለም። ግንኙነቱን አረጋግጠው እንደገና ይሞክሩ።',
    },
    'deleteUndoneClosing': {
      AppLanguage.en: 'closed shift marked corrected after closing',
      AppLanguage.om: 'sagantaan cufame booda sirreeffame jedhamee mallattaa\'e',
      AppLanguage.am: 'የተዘጋው ፈረቃ ከመዝጊያ በኋላ እንደተስተካከለ ምልክት ተደርጓል',
    },
    'deleteUndoneCommissionToday': {
      AppLanguage.en: 'today\'s washer commission reduced by',
      AppLanguage.om: 'komishiniin dhiqattootaa har\'aa hir\'ate:',
      AppLanguage.am: 'የዛሬው የአጣቢዎች ኮሚሽን ቀንሷል፦',
    },
    'deleteUndoneCommissionNoted': {
      AppLanguage.en: 'commission of an earlier day noted (not deducted):',
      AppLanguage.om: 'komishiniin guyyaa darbe galmaa\'e (hin hir\'anne):',
      AppLanguage.am: 'ያለፈ ቀን ኮሚሽን ተመዝግቧል (አልተቀነሰም)፦',
    },
    'deleteClosingLine': {
      AppLanguage.en: 'Super Admin deleted',
      AppLanguage.om: 'Super Admin haqe',
      AppLanguage.am: 'ሱፐር አድሚን ሰረዘ',
    },
    'deleteUndoneBankSms': {
      AppLanguage.en: 'matched bank SMS set back to unmatched',
      AppLanguage.om: 'SMS baankii walsimate gara hin walsimneetti deebi\'e',
      AppLanguage.am: 'የተዛመደው የባንክ SMS ወደ ያልተዛመደ ተመልሷል',
    },
    'deleteUndoneMissedCar': {
      AppLanguage.en: 'came from an approved missed-car report (report kept)',
      AppLanguage.om: 'gabaasa konkolaataa irraanfatame mirkanaa\'e irraa dhufe (gabaasni ni turaa)',
      AppLanguage.am: 'ከጸደቀ የተረሳ መኪና ሪፖርት የመጣ ነው (ሪፖርቱ ተይዟል)',
    },
    'deleteUndoneBay': {
      AppLanguage.en: 'wash bay freed',
      AppLanguage.om: 'iddoon dhiqannaa bilisa ta\'e',
      AppLanguage.am: 'የማጠቢያ ቦታው ተለቋል',
    },
    'deleteUndoneStock': {
      AppLanguage.en: 'quantity returned to stock',
      AppLanguage.om: 'baay\'inni gara kuusaatti deebi\'e',
      AppLanguage.am: 'ብዛቱ ወደ ክምችት ተመልሷል',
    },
    'deleteWhatHappens': {
      AppLanguage.en: 'The record is removed from the app and from every total (desk, closing check, Admin and Accountant reports, Sentinel). Related entries are undone. A note with your reason is kept for the Admin and the Accountant.',
      AppLanguage.om: 'Galmeen appii fi ida\'ama hunda keessaa ni haqama (mana hojii, mirkaneessa cufaa, gabaasa Admin fi Herregaa, Sentinel). Galmeewwan walqabatan ni deebi\'u. Yaadannoon sababa kee qabu Admin fi Herregaaf ni hafa.',
      AppLanguage.am: 'መዝገቡ ከመተግበሪያው እና ከሁሉም ድምሮች (ዴስክ፣ የመዝጊያ ማረጋገጫ፣ የአድሚን እና የሂሳብ ሹም ሪፖርቶች፣ ሴንቲነል) ይወገዳል። ተያያዥ መዝገቦች ይመለሳሉ። ምክንያትዎን የያዘ ማስታወሻ ለአድሚን እና ለሂሳብ ሹም ይቀመጣል።',
    },
    'deleteReasonLabel': {
      AppLanguage.en: 'Reason',
      AppLanguage.om: 'Sababa',
      AppLanguage.am: 'ምክንያት',
    },
    'deleteReasonHint': {
      AppLanguage.en: 'e.g. recorded twice by mistake',
      AppLanguage.om: 'fkn. dogoggoraan si\'a lama galmaa\'e',
      AppLanguage.am: 'ለምሳሌ፦ በስህተት ሁለት ጊዜ ተመዝግቧል',
    },
    'deletePermanently': {
      AppLanguage.en: 'Delete permanently',
      AppLanguage.om: 'Guutummaatti haqi',
      AppLanguage.am: 'በቋሚነት ሰርዝ',
    },
    'deleteCarTitle': {
      AppLanguage.en: 'Delete this car wash?',
      AppLanguage.om: 'Dhiqannaa konkolaataa kana haquu?',
      AppLanguage.am: 'ይህን የመኪና እጥበት ይሰርዙ?',
    },
    'deleteCarpetTitle': {
      AppLanguage.en: 'Delete this carpet order?',
      AppLanguage.om: 'Ajaja kaarpeetii kana haquu?',
      AppLanguage.am: 'ይህን የምንጣፍ ትዕዛዝ ይሰርዙ?',
    },
    'deleteRetailTitle': {
      AppLanguage.en: 'Delete this retail sale?',
      AppLanguage.om: 'Gurgurtaa meeshaa kana haquu?',
      AppLanguage.am: 'ይህን የእቃ ሽያጭ ይሰርዙ?',
    },
    'deleteShowerTitle': {
      AppLanguage.en: 'Delete this shower entry?',
      AppLanguage.om: 'Galmee shaawaraa kana haquu?',
      AppLanguage.am: 'ይህን የሻወር መዝገብ ይሰርዙ?',
    },
    'deleteRetailStockNote': {
      AppLanguage.en: 'The quantity goes back into stock.',
      AppLanguage.om: 'Baay\'inni gara kuusaatti deebi\'a.',
      AppLanguage.am: 'ብዛቱ ወደ ክምችት ይመለሳል።',
    },
    'deleteDoneToast': {
      AppLanguage.en: 'Record deleted and all totals updated. A note was kept.',
      AppLanguage.om: 'Galmeen haqame, ida\'amni hundi haaromfame. Yaadannoon kaa\'ame.',
      AppLanguage.am: 'መዝገቡ ተሰርዟል፣ ሁሉም ድምሮች ተዘምነዋል። ማስታወሻ ተቀምጧል።',
    },
    'showerRetailHistoryTitle': {
      AppLanguage.en: 'Shower & retail history',
      AppLanguage.om: 'Seenaa shaawaraa fi gurgurtaa meeshaa',
      AppLanguage.am: 'የሻወር እና የእቃ ሽያጭ ታሪክ',
    },
    'deletedRecordsTitle': {
      AppLanguage.en: 'Deleted records',
      AppLanguage.om: 'Galmeewwan haqaman',
      AppLanguage.am: 'የተሰረዙ መዝገቦች',
    },
    'deletedRecordsSub': {
      AppLanguage.en: 'removed by the Super Admin, with the reason',
      AppLanguage.om: 'Super Admin\'n kan haqaman, sababa waliin',
      AppLanguage.am: 'በሱፐር አድሚን የተሰረዙ፣ ከምክንያቱ ጋር',
    },
    'deletedRecordsNone': {
      AppLanguage.en: 'Nothing was deleted in this period.',
      AppLanguage.om: 'Yeroo kana keessa wanti haqame hin jiru.',
      AppLanguage.am: 'በዚህ ጊዜ ውስጥ የተሰረዘ ነገር የለም።',
    },
    'deletedOn': {
      AppLanguage.en: 'Deleted',
      AppLanguage.om: 'Kan haqame',
      AppLanguage.am: 'የተሰረዘው',
    },
    'deletedRecordedOn': {
      AppLanguage.en: 'recorded',
      AppLanguage.om: 'kan galmaa\'e',
      AppLanguage.am: 'የተመዘገበው',
    },
    'deletedUndone': {
      AppLanguage.en: 'Undone',
      AppLanguage.om: 'Kan deebi\'e',
      AppLanguage.am: 'የተመለሰው',
    },
    'deletedKindCar': {
      AppLanguage.en: 'Car wash',
      AppLanguage.om: 'Dhiqannaa konkolaataa',
      AppLanguage.am: 'የመኪና እጥበት',
    },
    'deletedKindCarpet': {
      AppLanguage.en: 'Carpet',
      AppLanguage.om: 'Kaarpeetii',
      AppLanguage.am: 'ምንጣፍ',
    },
    'closingCorrectedTitle': {
      AppLanguage.en: 'Corrected after closing',
      AppLanguage.om: 'Cufamee booda sirreeffame',
      AppLanguage.am: 'ከመዝጊያ በኋላ ተስተካክሏል',
    },
    'dcTitle': {
      AppLanguage.en: 'Digital payments check',
      AppLanguage.om: 'Sakatta\'iinsa kaffaltii dijitaalaa',
      AppLanguage.am: 'የዲጂታል ክፍያዎች ማረጋገጫ',
    },
    'dcConfirmed': {
      AppLanguage.en: 'Confirmed by account owner',
      AppLanguage.om: 'Abbaa herregaatiin mirkanaa\'e',
      AppLanguage.am: 'በመለያው ባለቤት ተረጋግጧል',
    },
    'dcWaiting': {
      AppLanguage.en: 'Not yet confirmed',
      AppLanguage.om: 'Ammaaf hin mirkanoofne',
      AppLanguage.am: 'ገና አልተረጋገጠም',
    },
    'dcNotReceived': {
      AppLanguage.en: 'Marked NOT received',
      AppLanguage.om: 'Akka hin argamnetti mallattoo godhame',
      AppLanguage.am: 'እንዳልደረሰ ምልክት ተደርጓል',
    },
    'dcNoAccount': {
      AppLanguage.en: 'No account ticked',
      AppLanguage.om: 'Herregni hin filatamne',
      AppLanguage.am: 'መለያ አልተመረጠም',
    },
    'dcBalanced': {
      AppLanguage.en: 'All digital payments are confirmed.',
      AppLanguage.om: 'Kaffaltiin dijitaalaa hundi mirkanaa\'eera.',
      AppLanguage.am: 'ሁሉም ዲጂታል ክፍያዎች ተረጋግጠዋል።',
    },
    'dcMismatchWarn': {
      AppLanguage.en: 'Not all digital payments are confirmed. You can still close, but the Owner will be alerted.',
      AppLanguage.om: 'Kaffaltiin dijitaalaa hundi hin mirkanoofne. Amma illee cufuu dandeessa, garuu Abbaan qabeenyaa ni beeksifama.',
      AppLanguage.am: 'ሁሉም ዲጂታል ክፍያዎች አልተረጋገጡም። አሁንም መዝጋት ይችላሉ፣ ነገር ግን ባለቤቱ ይነገረዋል።',
    },
    'dcReasonLabel': {
      AppLanguage.en: 'Reason for the difference',
      AppLanguage.om: 'Sababa garaagarummaa',
      AppLanguage.am: 'የልዩነቱ ምክንያት',
    },
    'dcReasonHint': {
      AppLanguage.en: 'e.g. customer will show the SMS tomorrow',
      AppLanguage.om: 'fkn. maamilli SMS boru ni agarsiisa',
      AppLanguage.am: 'ለምሳሌ ደንበኛው ነገ ኤስኤምኤሱን ያሳያል',
    },
    'payGuardPayTo': {
      AppLanguage.en: 'Customer pays to',
      AppLanguage.om: 'Maamilli kan kaffaluu',
      AppLanguage.am: 'ደንበኛው የሚከፍለው ወደ',
    },
    'payGuardNoNumbers': {
      AppLanguage.en: 'No account number set. Ask the Admin to add it in the PayGuard card.',
      AppLanguage.om: 'Lakkoofsi herregaa hin kaa\'amne. Admin kaardii PayGuard keessatti akka itti dabalu gaafadhu.',
      AppLanguage.am: 'የመለያ ቁጥር አልተቀመጠም። አድሚኑ በPayGuard ካርድ ውስጥ እንዲያስገባው ይጠይቁ።',
    },
    'payGuardCopyNumber': {
      AppLanguage.en: 'Copy number',
      AppLanguage.om: 'Lakkoofsa kopii godhi',
      AppLanguage.am: 'ቁጥሩን ቅዳ',
    },
    'payGuardCopied': {
      AppLanguage.en: 'copied',
      AppLanguage.om: 'kopii ta\'e',
      AppLanguage.am: 'ተቀድቷል',
    },
    'payGuardPhonesTitle': {
      AppLanguage.en: 'PayGuard phones',
      AppLanguage.om: 'Bilbilota PayGuard',
      AppLanguage.am: 'የPayGuard ስልኮች',
    },
    'payGuardOnlineSuffix': {
      AppLanguage.en: 'online',
      AppLanguage.om: 'hojirra',
      AppLanguage.am: 'መስመር ላይ',
    },
    'payGuardOnline': {
      AppLanguage.en: 'Online',
      AppLanguage.om: 'Hojirra jira',
      AppLanguage.am: 'መስመር ላይ ነው',
    },
    'payGuardOffline': {
      AppLanguage.en: 'Offline',
      AppLanguage.om: 'Hojirra hin jiru',
      AppLanguage.am: 'መስመር ላይ የለም',
    },
    'payGuardNeverReported': {
      AppLanguage.en: 'Never reported',
      AppLanguage.om: 'Takkaa hin gabaasne',
      AppLanguage.am: 'ሪፖርት ልኮ አያውቅም',
    },
    'payGuardNoPhones': {
      AppLanguage.en: 'No PayGuard phones set up yet.',
      AppLanguage.om: 'Ammaaf bilbilli PayGuard hin qindoofne.',
      AppLanguage.am: 'እስካሁን የPayGuard ስልክ አልተዘጋጀም።',
    },
    'payGuardLastReport': {
      AppLanguage.en: 'Last report',
      AppLanguage.om: 'Gabaasa dhumaa',
      AppLanguage.am: 'የመጨረሻ ሪፖርት',
    },
    'payGuardLastSms': {
      AppLanguage.en: 'Last SMS',
      AppLanguage.om: 'SMS dhumaa',
      AppLanguage.am: 'የመጨረሻ ኤስኤምኤስ',
    },
    'payGuardPhoneName': {
      AppLanguage.en: 'Phone name',
      AppLanguage.om: 'Maqaa bilbilaa',
      AppLanguage.am: 'የስልክ ስም',
    },
    'payGuardNoToken': {
      AppLanguage.en: 'No token set',
      AppLanguage.om: 'Tookanii hin qindoofne',
      AppLanguage.am: 'ቶከን አልተሰጠም',
    },
    'payGuardTokenEnds': {
      AppLanguage.en: 'Token ends',
      AppLanguage.om: 'Tookaniin kan xumuramu',
      AppLanguage.am: 'ቶከኑ የሚያልቀው በ',
    },
    'payGuardSetToken': {
      AppLanguage.en: 'Set token',
      AppLanguage.om: 'Tookanii qindeessi',
      AppLanguage.am: 'ቶከን አስገባ',
    },
    'payGuardGenerate': {
      AppLanguage.en: 'Generate',
      AppLanguage.om: 'Uumi',
      AppLanguage.am: 'ፍጠር',
    },
    'payGuardTokenHelp': {
      AppLanguage.en: 'Type the same token in the PayGuard app on this phone (at least 12 characters).',
      AppLanguage.om: 'Tookanii kana appii PayGuard bilbila kanaa irratti barreessi (yoo xiqqaate qubee 12).',
      AppLanguage.am: 'ይህንኑ ቶከን በዚህ ስልክ ላይ ባለው PayGuard መተግበሪያ ውስጥ ያስገቡ (ቢያንስ 12 ፊደላት)።',
    },
    'payGuardTokenSaved': {
      AppLanguage.en: 'Token saved. Enter it in the phone\'s PayGuard settings.',
      AppLanguage.om: 'Tookaniin olkaa\'ameera. Qindaa\'ina PayGuard bilbilaa keessatti galchi.',
      AppLanguage.am: 'ቶከኑ ተቀምጧል። በስልኩ PayGuard ቅንብሮች ውስጥ ያስገቡት።',
    },
    'payGuardTokenTooShort': {
      AppLanguage.en: 'Token must be at least 12 characters.',
      AppLanguage.om: 'Tookaniin yoo xiqqaate qubee 12 qabaachuu qaba.',
      AppLanguage.am: 'ቶከኑ ቢያንስ 12 ፊደላት መሆን አለበት።',
    },
    'payGuardTokenInUse': {
      AppLanguage.en: 'Another phone already uses this token.',
      AppLanguage.om: 'Bilbilli biraa tookanii kana fayyadamaa jira.',
      AppLanguage.am: 'ሌላ ስልክ ይህን ቶከን እየተጠቀመ ነው።',
    },
    'payGuardTokenFailed': {
      AppLanguage.en: 'Could not save the token. Check the internet and try again.',
      AppLanguage.om: 'Tookaniin hin olkaa\'amne. Interneetii mirkaneessiitii irra deebi\'ii yaali.',
      AppLanguage.am: 'ቶከኑን ማስቀመጥ አልተቻለም። ኢንተርኔቱን አረጋግጠው እንደገና ይሞክሩ።',
    },
    'payGuardReceivedOn': {
      AppLanguage.en: 'Received on',
      AppLanguage.om: 'Kan itti fudhatame',
      AppLanguage.am: 'የደረሰበት ስልክ',
    },
    'payGuardPhoneNotRecorded': {
      AppLanguage.en: 'phone not recorded',
      AppLanguage.om: 'bilbilli hin galmoofne',
      AppLanguage.am: 'ስልኩ አልተመዘገበም',
    },
    'payGuardRefresh': {
      AppLanguage.en: 'Refresh',
      AppLanguage.om: 'Haaromsi',
      AppLanguage.am: 'አድስ',
    },
    'switchSecurityMode': {
      AppLanguage.en: 'Security Mode',
      AppLanguage.om: 'Haala Nageenyaa',
      AppLanguage.am: 'የደህንነት ሁነታ',
    },
    'rawSms': {
      AppLanguage.en: 'Raw Bank SMS',
      AppLanguage.om: 'Ergaa Guutuu',
      AppLanguage.am: 'ሙሉ የSMS መልዕክት',
    },
    'depositSlipMandatoryNotice': {
      AppLanguage.en: 'Stamped bank deposit teller slip photo and reference number are strictly mandatory.',
      AppLanguage.om: 'Suuraan nagahee baankii mallatteeffamee fi lakkoofsi nagahee dirqama.',
      AppLanguage.am: 'የማህተም ያለበት የባንክ ደረሰኝ ፎቶና ቁጥር ግዴታ ነው።',
    },
    'pleaseUploadProof': {
      AppLanguage.en: 'Please attach receipt screenshot before proceeding',
      AppLanguage.om: 'Mee dura suuraa nagahee galchaa',
      AppLanguage.am: 'እባክዎ ከመቀጠልዎ በፊት የደረሰኝ ስክሪንሾት ያያይዙ',
    },
    'pleaseUploadDepositSlip': {
      AppLanguage.en: 'Please upload stamped bank deposit slip photo',
      AppLanguage.om: 'Mee suuraa nagahee baankii asitti fe\'aa',
      AppLanguage.am: 'እባክዎ የማህተም ያለበትን የባንክ ደረሰኝ ፎቶ ያያይዙ',
    },

    // Units of Measurement
    'unitOfMeasurement': {
      AppLanguage.en: 'Unit of Measurement',
      AppLanguage.om: 'Safartuu Meeshaa',
      AppLanguage.am: 'የመለኪያ አሃድ',
    },
    'totalCalculatedCost': {
      AppLanguage.en: 'Total Calculated Cost',
      AppLanguage.om: 'Waliigala Gatii Shallagame',
      AppLanguage.am: 'ጠቅላላ የተሰላ ዋጋ',
    },
    'unitLiters': {
      AppLanguage.en: 'Liters (L)',
      AppLanguage.om: 'Liitira (L)',
      AppLanguage.am: 'ሊትር (L)',
    },
    'unitPieces': {
      AppLanguage.en: 'Pieces (Pcs)',
      AppLanguage.om: 'Qodaa (Pcs)',
      AppLanguage.am: 'ፍሬ (Pcs)',
    },
    'unitCans': {
      AppLanguage.en: 'Cans / Tins',
      AppLanguage.om: 'Qorqoorroo',
      AppLanguage.am: 'ቆርቆሮ / ጣሳ',
    },
    'unitBottles': {
      AppLanguage.en: 'Bottles',
      AppLanguage.om: 'Qaruuraa',
      AppLanguage.am: 'ጠርሙስ',
    },
    'unitKg': {
      AppLanguage.en: 'Kilograms (Kg)',
      AppLanguage.om: 'Kiiloo (Kg)',
      AppLanguage.am: 'ኪሎግራም (Kg)',
    },
    'unitPacks': {
      AppLanguage.en: 'Packs / Boxes',
      AppLanguage.om: 'Saanduqa',
      AppLanguage.am: 'ፓኮ / ካርቶን',
    },
    'unitBars': {
      AppLanguage.en: 'Bars',
      AppLanguage.om: 'Kutaalee',
      AppLanguage.am: 'ሙልጭ / አሞሌ',
    },
    'categoryExchangeNote': {
      AppLanguage.en: 'Category A (Sealed Sprays): Empty-can exchange required',
      AppLanguage.om: 'Kutaa A (Farra Folii): Qorqoorroo duwwaa deebisuun dirqama',
      AppLanguage.am: 'ክፍል ሀ (ስፕሬዮች)፡ ባዶ ቆርቆሮ ሲመለስ ብቻ የሚተካ',
    },
    'categoryCountNote': {
      AppLanguage.en: 'Category B (Reusable Tools): Exact piece count in & out',
      AppLanguage.om: 'Kutaa B (Meeshaalee Hojii): Lakkoofsa qoodamee fi deebi\'e to\'adhu',
      AppLanguage.am: 'ክፍል ለ (የሚደገሙ ዕቃዎች)፡ የገቡና የወጡ ፍሬዎችን በትክክል መቁጠር',
    },
    'categoryLiquidNote': {
      AppLanguage.en: 'Category C (Bulk Liquids): 1L dispensers with car usage check',
      AppLanguage.om: 'Kutaa C (Dhangala\'aa): Qodaa 1L konkolaataa dhiqame wajjin madaali',
      AppLanguage.am: 'ክፍል ሐ (ፈሳሾች)፡ 1 ሊትር ዲስፔንሰር ከመኪኖች ብዛት ጋር ማነጻጸር',
    },

    // Tabular Mon-Sun Payroll Matrix
    'weeklyPayrollMatrix': {
      AppLanguage.en: 'Weekly Payroll & Attendance Matrix',
      AppLanguage.om: 'Gabatee Hojii fi Miindaa Torbanii',
      AppLanguage.am: 'ሳምንታዊ የደመወዝ እና የቅጥር ሰንጠረዥ',
    },
    'monShort': {
      AppLanguage.en: 'Mon',
      AppLanguage.om: 'Wix',
      AppLanguage.am: 'ሰኞ',
    },
    'tueShort': {
      AppLanguage.en: 'Tue',
      AppLanguage.om: 'Kib',
      AppLanguage.am: 'ማክ',
    },
    'wedShort': {
      AppLanguage.en: 'Wed',
      AppLanguage.om: 'Rob',
      AppLanguage.am: 'ረቡዕ',
    },
    'thuShort': {
      AppLanguage.en: 'Thu',
      AppLanguage.om: 'Kam',
      AppLanguage.am: 'ሐሙስ',
    },
    'friShort': {
      AppLanguage.en: 'Fri',
      AppLanguage.om: 'Jim',
      AppLanguage.am: 'አርብ',
    },
    'satShort': {
      AppLanguage.en: 'Sat',
      AppLanguage.om: 'San',
      AppLanguage.am: 'ቅዳሜ',
    },
    'sunShort': {
      AppLanguage.en: 'Sun',
      AppLanguage.om: 'Dil',
      AppLanguage.am: 'እሑድ',
    },
    'presentShort': {
      AppLanguage.en: 'P',
      AppLanguage.om: 'H',
      AppLanguage.am: 'ተገኝቷል',
    },
    'absentShort': {
      AppLanguage.en: 'A',
      AppLanguage.om: 'D',
      AppLanguage.am: 'ቀሪ',
    },
    'weeklyCommEarned': {
      AppLanguage.en: 'Weekly Commission',
      AppLanguage.om: 'Komishiinii Torbanii',
      AppLanguage.am: 'ሳምንታዊ ኮሚሽን',
    },
    'monthlySalary': {
      AppLanguage.en: 'Monthly Base Salary',
      AppLanguage.om: 'Miindaa Ji\'aa',
      AppLanguage.am: 'ወርሃዊ ቋሚ ደመወዝ',
    },
    'disburseWeeklyAction': {
      AppLanguage.en: 'Disburse Commission',
      AppLanguage.om: 'Komishiinii Kaffali',
      AppLanguage.am: 'ኮሚሽን ክፈል',
    },
    'disbursedStatus': {
      AppLanguage.en: 'Paid / Disbursed',
      AppLanguage.om: 'Kaffalameera',
      AppLanguage.am: 'ተከፍሏል',
    },
    'pendingDisbursal': {
      AppLanguage.en: 'Ready for Disbursal',
      AppLanguage.om: 'Kaffaltii Eegaa Jira',
      AppLanguage.am: 'ክፍያ ዝግጁ ነው',
    },

    // Tabs & Filters
    'attendanceAndCommission': {
      AppLanguage.en: 'Attendance & Commission Desk',
      AppLanguage.om: 'Galmee Hojii fi Komishiinii',
      AppLanguage.am: 'የሰራተኞች ገጽና የኮሚሽን ዴስክ',
    },
    'washHistory': {
      AppLanguage.en: 'Vehicle Wash History',
      AppLanguage.om: 'Seenaa Dhiqannaa Konkolaattotaa',
      AppLanguage.am: 'የታጠቡ መኪኖች ታሪክ',
    },
    'closingAndFinancialReports': {
      AppLanguage.en: 'Closing & Financial Reports',
      AppLanguage.om: 'Cufiinsa Faayinaansiifi Gabaasa',
      AppLanguage.am: 'የሂሳብ መዝጊያና የፋይናንስ ሪፖርቶች',
    },
    'searchPlateOrPhone': {
      AppLanguage.en: 'Search plate, customer name, or phone...',
      AppLanguage.om: 'Gabatee, maqaa maamilaa, ykn bilbila barbaadi...',
      AppLanguage.am: 'በሰሌዳ፣ በደንበኛ ስም ወይም በስልክ ቁጥር ፈልግ...',
    },
    'noVehiclesFound': {
      AppLanguage.en: 'No washed vehicles found for this period.',
      AppLanguage.om: 'Konkolaataan dhiqame yeroo kana keessatti hin argamne.',
      AppLanguage.am: 'በዚህ የጊዜ ክልል ውስጥ የታጠበ መኪና አልተገኘም።',
    },
    'markAllPresent': {
      AppLanguage.en: 'Mark All Present',
      AppLanguage.om: 'Hunda Hojirra Jedhi',
      AppLanguage.am: 'ሁሉንም አሉ በል',
    },
    'assignedCommissionShare': {
      AppLanguage.en: 'Assigned Commission Share',
      AppLanguage.om: 'Qooda Komishiinii Ramadame',
      AppLanguage.am: 'የተመደበ የኮሚሽን ድርሻ',
    },
    'totalCommissionAllocation': {
      AppLanguage.en: 'Total Commission Allocation',
      AppLanguage.om: 'Qooda Komishiinii Waliigalaa',
      AppLanguage.am: 'ጠቅላላ የኮሚሽን ድልድል',
    },
    'moneyReceivedBreakdown': {
      AppLanguage.en: 'Money Received Breakdown by Provider',
      AppLanguage.om: 'Gabaasa Qarshii Karaalee Kaffaltiitiin',
      AppLanguage.am: 'የገቢ ገንዘብ ዝርዝር በከፋይ ድርጅቶች',
    },
    'payBankOfAbyssinia': {
      AppLanguage.en: 'Bank of Abyssinia (BoA)',
      AppLanguage.om: 'Baankii Habashaa (BoA)',
      AppLanguage.am: 'አቢሲኒያ ባንክ (ቦአ)',
    },
    'payAwashBank': {
      AppLanguage.en: 'Awash Bank',
      AppLanguage.om: 'Baankii Hawaash',
      AppLanguage.am: 'አዋሽ ባንክ',
    },
    'payDashenBank': {
      AppLanguage.en: 'Dashen Bank (Amole)',
      AppLanguage.om: 'Baankii Daashen (Amoolee)',
      AppLanguage.am: 'ዳሽን ባንክ (አሞሌ)',
    },
    'weeklyCommissionReport': {
      AppLanguage.en: 'Weekly Washer Commission Report',
      AppLanguage.om: 'Gabaasa Komishiinii Hojjettoota Dhiqaa Torbaanii',
      AppLanguage.am: 'ሳምንታዊ የአጣቢዎች ኮሚሽን ሪፖርት',
    },
    'weeklyCommissionReportSub': {
      AppLanguage.en: 'Disbursed and reported weekly by cashier',
      AppLanguage.om: 'Qophaa\'ee fi kan gabaafame kaashiyariin torbaaniin',
      AppLanguage.am: 'በካሽየር የተዘጋጀ እና በየሳምንቱ የተላከ',
    },
    'noWeeklyCommissionReports': {
      AppLanguage.en: 'No weekly commission reports filed yet by cashier.',
      AppLanguage.om: 'Gabaasni komishiinii torbaanii kaashiyariin hin dhiyaanne.',
      AppLanguage.am: 'እስካሁን በገንዘብ ያዥ የቀረበ ሳምንታዊ የኮሚሽን ሪፖርት የለም።',
    },
    'totalCommissionDisbursed': {
      AppLanguage.en: 'Total Disbursed',
      AppLanguage.om: 'Waliigala Kan Kaffalame',
      AppLanguage.am: 'ጠቅላላ የተከፈለ',
    },
    'daysPresent': {
      AppLanguage.en: 'Days Present',
      AppLanguage.om: 'Guyyoota Argaman',
      AppLanguage.am: 'የተገኙባቸው ቀናት',
    },
    'staffAndSalaries': {
      AppLanguage.en: 'Staff & Salaries',
      AppLanguage.om: 'Hojjettoota & Miindaa',
      AppLanguage.am: 'ሰራተኞች እና ደመወዝ',
    },
    'dailyWasherCommissionPool': {
      AppLanguage.en: 'Washers\' gross pay today',
      AppLanguage.om: 'Kaffaltii waliigalaa miciirtootaa har\'aa',
      AppLanguage.am: 'የዛሬ የአጣቢዎች ጠቅላላ ክፍያ',
    },
    'reportWeeklyCommission': {
      AppLanguage.en: 'Report Weekly Commission',
      AppLanguage.om: 'Komishiinii Torbanii Gabaasi',
      AppLanguage.am: 'ሳምንታዊ ኮሚሽን ሪፖርት አድርግ',
    },
    'attendanceDesk': {
      AppLanguage.en: 'Attendance & Commission',
      AppLanguage.om: 'Argama & Komishiinii',
      AppLanguage.am: 'የመገኘትና ኮሚሽን መዝገብ',
    },
    'expandRoster': {
      AppLanguage.en: 'Expand Washer Roster',
      AppLanguage.om: 'Tarree Dhiqxootaa Bal\'isi',
      AppLanguage.am: 'የአጣቢዎች ዝርዝር ዘርጋ',
    },
    'collapseRoster': {
      AppLanguage.en: 'Collapse Washer Roster',
      AppLanguage.om: 'Tarree Dhiqxootaa Dhiphisi',
      AppLanguage.am: 'የአጣቢዎች ዝርዝር አሳንስ',
    },
    'onDutyBadge': {
      AppLanguage.en: 'ON DUTY',
      AppLanguage.om: 'HOJIRRA',
      AppLanguage.am: 'በስራ ላይ',
    },
    'absentBadge': {
      AppLanguage.en: 'ABSENT',
      AppLanguage.om: 'HIN JIRRE',
      AppLanguage.am: 'ቀሪ',
    },
    'absentWashersProtection': {
      AppLanguage.en: "Each car's commission is shared by the washers on duty when its wash started. A washer marked absent gets nothing from cars started while away.",
      AppLanguage.om: 'Komishiniin konkolaataa tokkoo hojjettoota yeroo dhiqaan jalqabe hojirra turan qofaaf qoodama. Dhiqaan hin jirre jedhame konkolaattota yeroo inni hin jirre jalqaban irraa homaa hin argatu.',
      AppLanguage.am: 'የእያንዳንዱ መኪና ኮሚሽን እጥበቱ ሲጀመር በስራ ላይ ለነበሩ አጣቢዎች ይከፋፈላል። ቀሪ የተባለ አጣቢ በሌለበት ጊዜ ከተጀመሩ መኪኖች ምንም አያገኝም።',
    },
    'disbursedToday': {
      AppLanguage.en: 'Disbursed Today',
      AppLanguage.om: 'Har\'a Kaffalameera',
      AppLanguage.am: 'ዛሬ ተከፍሏል',
    },
    'disburseAndReportDailyCommission': {
      AppLanguage.en: 'Disburse & Report Daily Commission',
      AppLanguage.om: 'Komishiinii Guyyaa Raabsii Gabaasi',
      AppLanguage.am: 'ዕለታዊ ኮሚሽን አከፋፍለህ ሪፖርት አድርግ',
    },
    'confirmWeeklyCommissionPaid': {
      AppLanguage.en: 'Confirm & Mark Weekly Commission Paid',
      AppLanguage.om: 'Komishiinii Torbanii Kaffalame Mirkaneessi',
      AppLanguage.am: 'ሳምንታዊ ኮሚሽን መከፈሉን አረጋግጥ',
    },
    'weeklyCommissionPaidAndConfirmed': {
      AppLanguage.en: 'Weekly Commission Paid & Confirmed',
      AppLanguage.om: 'Komishiiniin Torbanii Kaffalamee Mirkanaa\'eera',
      AppLanguage.am: 'ሳምንታዊ ኮሚሽን ተከፍሎ ተረጋግጧል',
    },
    'dailyCommissionDisbursedReported': {
      AppLanguage.en: 'Daily commission pool disbursed and reported to Accountant & Admin!',
      AppLanguage.om: 'Kuusaan komishiinii guyyaa raabsamee Herregaafi Bulchaaf gabaafameera!',
      AppLanguage.am: 'ዕለታዊ የኮሚሽን ገቢ ተከፋፍሎ ለሂሳብ ሹምና ለአስተዳዳሪ ሪፖርት ተደርጓል!',
    },
    'weeklyCommissionPaidSuccess': {
      AppLanguage.en: 'Weekly commission successfully marked as paid and confirmed!',
      AppLanguage.om: 'Komishiiniin torbanii milkaa\'inaan kaffalamee mirkanaa\'eera!',
      AppLanguage.am: 'ሳምንታዊ ኮሚሽን በተሳካ ሁኔታ ተከፍሎ ተረጋግጧል!',
    },
    'monthlyCommissionPayout': {
      AppLanguage.en: 'Monthly Commission Payout',
      AppLanguage.om: 'Kafaltii Komishinii Ji\'aa',
      AppLanguage.am: 'ወርሃዊ የኮሚሽን ክፍያ',
    },
    'thisMonth': {
      AppLanguage.en: 'This Month',
      AppLanguage.om: 'Ji\'a Ammaa',
      AppLanguage.am: 'የአሁኑ ወር',
    },
    'lastMonth': {
      AppLanguage.en: 'Last Month',
      AppLanguage.om: 'Ji\'a Darbe',
      AppLanguage.am: 'ያለፈው ወር',
    },
    'disburseMonthlyCommission': {
      AppLanguage.en: 'Pay Monthly Commission',
      AppLanguage.om: 'Komishinii Ji\'aa Kaffali',
      AppLanguage.am: 'ወርሃዊ ኮሚሽን ክፈል',
    },
    'monthlyCommissionPaidSuccess': {
      AppLanguage.en: 'Monthly commission payout confirmed and recorded successfully!',
      AppLanguage.om: 'Kafaltiin komishinii ji\'aa milkaa\'inaan mirkanaa\'ee galmaa\'eera!',
      AppLanguage.am: 'ወርሃዊ የኮሚሽን ክፍያ በተሳካ ሁኔታ ተረጋግጦ ተመዝግቧል!',
    },
    'monthlyCommissionAlreadyPaid': {
      AppLanguage.en: 'Commission Paid & Confirmed for Period',
      AppLanguage.om: 'Komishiiniin yeroo kanaa kaffalamee mirkanaa\'eera',
      AppLanguage.am: 'ለዚህ ጊዜ ኮሚሽን ተከፍሎ ተረጋግጧል',
    },
    'confirmMonthlyCommissionDialog': {
      AppLanguage.en: 'Confirm Monthly Commission Payout',
      AppLanguage.om: 'Kafaltii Komishinii Ji\'aa Mirkaneessi',
      AppLanguage.am: 'ወርሃዊ የኮሚሽን ክፍያን ያረጋግጡ',
    },
    'payoutPeriodLabel': {
      AppLanguage.en: 'Payout Period',
      AppLanguage.om: 'Yeroo Kafaltii',
      AppLanguage.am: 'የክፍያ ጊዜ',
    },
    'liveStaffTelemetry': {
      AppLanguage.en: 'Live Staff Telemetry',
      AppLanguage.om: 'Hordoffii Hojii Hojjattootaa Kallattiin',
      AppLanguage.am: 'የቀጥታ ሰራተኞች ስራ እና ክስተቶች',
    },
    'aiExecutiveChat': {
      AppLanguage.en: 'AI Operations Assistant',
      AppLanguage.om: 'Gargaaraa AI Hojii',
      AppLanguage.am: 'የ AI ስራ አስፈፃሚ ረዳት',
    },
    'fixStaffError': {
      AppLanguage.en: 'Fix / Quick Edit',
      AppLanguage.om: 'Sirreessi / Gabaabaatti',
      AppLanguage.am: 'ስህተት አስተካክል',
    },
    'staffActionStreamActive': {
      AppLanguage.en: 'Live Staff Stream Active',
      AppLanguage.om: 'Hordoffiin Hojii Hojjattootaa Hojiirra Jira',
      AppLanguage.am: 'የቀጥታ ሰራተኞች ክትትል ክፍት ነው',
    },
    'auditStaffOperations': {
      AppLanguage.en: 'Ask AI to Audit Staff Mistakes',
      AppLanguage.om: 'Dogoggora Hojjattootaa AI Gaafadhu',
      AppLanguage.am: 'ሰራተኞች የሰሩትን ስህተት በ AI አስመርምር',
    },
    'noStaffActionsRecorded': {
      AppLanguage.en: 'No staff actions recorded yet in this active session.',
      AppLanguage.om: 'Gochi hojjattootaa ammatti hin galmoofne.',
      AppLanguage.am: 'እስካሁን በዚህ ክፍለ ጊዜ የተመዘገበ የሰራተኛ ስራ የለም።',
    },
    'filterAllEvents': {
      AppLanguage.en: 'All Events',
      AppLanguage.om: 'Hunda',
      AppLanguage.am: 'ሁሉም ክስተቶች',
    },
    'filterBookings': {
      AppLanguage.en: 'Bookings',
      AppLanguage.om: 'Galmeewwan',
      AppLanguage.am: 'ምዝገባዎች',
    },
    'filterPayments': {
      AppLanguage.en: 'Payments',
      AppLanguage.om: 'Kafaltiiwwan',
      AppLanguage.am: 'ክፍያዎች',
    },
    'filterRetailAndShowers': {
      AppLanguage.en: 'Retail & Showers',
      AppLanguage.om: 'Gurgurtaafi Dhiqannaa',
      AppLanguage.am: 'ሽያጭ እና ሻወር',
    },
    'filterMistakesOnly': {
      AppLanguage.en: 'Mistakes / Alerts',
      AppLanguage.om: 'Dogoggora / Akeekkachiisa',
      AppLanguage.am: 'ስህተቶች / ማስጠንቀቂያዎች',
    },
    'stationVitalsRevenue': {
      AppLanguage.en: "Today's Revenue",
      AppLanguage.om: "Galii Har'aa",
      AppLanguage.am: "የዛሬ ገቢ",
    },
    'stationVitalsTurnaround': {
      AppLanguage.en: 'Avg Turnaround',
      AppLanguage.om: 'Giddu-galeessa Yeroo',
      AppLanguage.am: 'አማካይ የማጠቢያ ጊዜ',
    },
    'stationVitalsCompliance': {
      AppLanguage.en: 'Audit Compliance',
      AppLanguage.om: 'Qulqullina Hordoffii',
      AppLanguage.am: 'የኦዲት ትክክለኛነት',
    },
    'stationVitalsActiveBays': {
      AppLanguage.en: 'Active Bays',
      AppLanguage.om: 'Bakka Hojii Qophii',
      AppLanguage.am: 'ክፍት/የተያዙ ቤዮች',
    },
    'aiMentorTitle': {
      AppLanguage.en: 'AI Operational Mentor',
      AppLanguage.om: 'Gorsa AI Hojii',
      AppLanguage.am: 'የ AI የስራ እና የአሰራር አማካሪ',
    },
    'copyCoachingScript': {
      AppLanguage.en: 'Copy Staff Coaching Script',
      AppLanguage.om: 'Gorsa Hojjattootaa Garagalchi',
      AppLanguage.am: 'የሰራተኛ ማስተካከያ ምክር ኮፒ አድርግ',
    },
    'coachingScriptCopied': {
      AppLanguage.en: 'Coaching script copied to clipboard!',
      AppLanguage.om: 'Gorsi hojjattootaa garagalfameera!',
      AppLanguage.am: 'የማስተካከያ ምክሩ ኮፒ ተደርጓል!',
    },
    'deepAuditInspector': {
      AppLanguage.en: 'Deep Audit Inspector',
      AppLanguage.om: "Sakatta'aa Bal'aa Hordoffii",
      AppLanguage.am: 'ዝርዝር የኦዲት መርማሪ',
    },
    'auditOverviewTab': {
      AppLanguage.en: 'Comprehensive Audit',
      AppLanguage.om: "Sakatta'a Waliigalaa",
      AppLanguage.am: 'ሙሉ የኦዲት ዝርዝር',
    },
    'aiMentorTab': {
      AppLanguage.en: 'AI Mentor & Coaching',
      AppLanguage.om: 'Gorsa AI & Leenjii',
      AppLanguage.am: 'የ AI ምክር እና ስልጠና',
    },
    'devStateDiffTab': {
      AppLanguage.en: 'Developer State Diff',
      AppLanguage.om: 'Ijaarsa Developer',
      AppLanguage.am: 'የዴቨሎፐር ሲስተም ዳታ',
    },
    'catalogStandardPrice': {
      AppLanguage.en: 'Catalog Standard Price',
      AppLanguage.om: 'Gatii Kaatalaagii Idilee',
      AppLanguage.am: 'መደበኛ የካታሎግ ዋጋ',
    },
    'actualCollectedPrice': {
      AppLanguage.en: 'Actual Collected',
      AppLanguage.om: 'Gatii Fudhatame',
      AppLanguage.am: 'ትክክለኛ የተሰበሰበ',
    },
    'discountVariance': {
      AppLanguage.en: 'Variance / Discount',
      AppLanguage.om: "Garaagarummaa / Hir'isa",
      AppLanguage.am: 'ቅናሽ / ልዩነት',
    },
    'askAiAuditAction': {
      AppLanguage.en: 'Ask AI to Audit This',
      AppLanguage.om: "AI akka Sakatta'u Gaafadhu",
      AppLanguage.am: 'ይህን በ AI አስመርምር',
    },
    'tapToInspectAudit': {
      AppLanguage.en: 'Tap to inspect full audit trail →',
      AppLanguage.om: 'Bal\'ina hordoffii ilaaluuf tuqi →',
      AppLanguage.am: 'ዝርዝር የኦዲት መረጃ ለማየት ይጫኑ →',
    },
    'filterCarWash': {
      AppLanguage.en: 'Car Wash',
      AppLanguage.om: 'Dhiqannaa Konkolaataa',
      AppLanguage.am: 'የመኪና እጥበት',
    },
    'filterCarpet': {
      AppLanguage.en: 'Carpet',
      AppLanguage.om: 'Dhiqannaa Firashii',
      AppLanguage.am: 'የምንጣፍ እጥበት',
    },
    'filterRetail': {
      AppLanguage.en: 'Retail',
      AppLanguage.om: 'Gurgurtaa',
      AppLanguage.am: 'የዕቃዎች ሽያጭ',
    },
    'filterShower': {
      AppLanguage.en: 'Shower',
      AppLanguage.om: 'Dhiqannaa Qaamaa',
      AppLanguage.am: 'ሻወር',
    },
    'filterAdminGov': {
      AppLanguage.en: 'Admin & Pricing',
      AppLanguage.om: 'Bulchiinsa & Gatii',
      AppLanguage.am: 'አስተዳደር እና ዋጋ',
    },
    'adminWasherHubTitle': {
      AppLanguage.en: 'Washer Team Operations & 7-Day Matrix',
      AppLanguage.om: 'Hojii Garee Dhiqxootaa fi Maatriksii Guyyaa 7',
      AppLanguage.am: 'የአጣቢዎች ቡድን ስራዎች እና የ7 ቀን ማትሪክስ',
    },
    'sevenDayMatrix': {
      AppLanguage.en: '7-Day Payroll Matrix',
      AppLanguage.om: 'Maatriksii Mindaa Guyyaa 7',
      AppLanguage.am: 'የ7 ቀን የደመወዝ ማትሪክስ',
    },
    'liveRosterAndSwitches': {
      AppLanguage.en: 'Live Shift Attendance Roster',
      AppLanguage.om: 'Galmee Hojii Dhiqxootaa Ammee',
      AppLanguage.am: 'የቀጥታ የአጣቢዎች የስራ ምዝገባ',
    },
    'emptyRefillExchangeTitle': {
      AppLanguage.en: 'Empty Return & Refill Desk (ዕቃ በዕቃ)',
      AppLanguage.om: 'Iddoo Meeshaa Qullaa Deebisanii Guutuu (ዕቃ በዕቃ)',
      AppLanguage.am: 'የባዶ እቃ መልሶ መሙያ ጠረጴዛ (ዕቃ በዕቃ)',
    },
    'emptyRefillExchangeSub': {
      AppLanguage.en: 'Issue chemicals & soaps strictly upon returning empty bottles',
      AppLanguage.om: 'Qorichaa fi saamunaa qullaa deebisuun qofa kenni',
      AppLanguage.am: 'ኬሚካሎችና ሳሙናዎችን ባዶ እቃ ሲመለስ ብቻ ይስጡ',
    },
    'dailyClosingTitle': {
      AppLanguage.en: 'Daily Closing & Financial Reconciliations',
      AppLanguage.om: 'Cufiinsa Guyyaa & Madaallii Faayinaansii',
      AppLanguage.am: 'የዕለት ሂሳብ መዝጊያ እና የፋይናንስ ማጠቃለያ',
    },
    'liveStationCapacity': {
      AppLanguage.en: 'Live Station & Van Capacity',
      AppLanguage.om: 'Dandeettii Buufataafi Vaan Dhiqannaa',
      AppLanguage.am: 'የቀጥታ ጣቢያ እና የሞባይል ቫን አቅም',
    },
    'statusPaid': {
      AppLanguage.en: 'Paid',
      AppLanguage.om: 'Kaffalameera',
      AppLanguage.am: 'ተከፍሏል',
    },
    'financialReports': {
      AppLanguage.en: 'Financial Reports',
      AppLanguage.om: 'Gabaasaalee Faayinaansii',
      AppLanguage.am: 'የፋይናንስ ሪፖርቶች',
    },
    'depositToOwnerAccounts': {
      AppLanguage.en: 'Deposit Cash to Owner Accounts',
      AppLanguage.om: 'Qarshii Herrega Abbaa Qabeenyaatti Galchi',
      AppLanguage.am: 'ጥሬ ገንዘብ ለባለቤቱ አካውንት ገቢ አድርግ',
    },
    'cashAwaitingDeposit': {
      AppLanguage.en: 'Cash Awaiting Deposit',
      AppLanguage.om: 'Qarshii Baankii Galuu Eegu',
      AppLanguage.am: 'ባንክ ሊገባ የሚጠብቅ ጥሬ ገንዘብ',
    },
    'selectTargetBankAccount': {
      AppLanguage.en: 'Select Target Bank Account',
      AppLanguage.om: 'Herrega Baankii Filadhu',
      AppLanguage.am: 'የባንክ አካውንት ይምረጡ',
    },
    'dailyClosing': {
      AppLanguage.en: 'Daily Closing',
      AppLanguage.om: 'Cufiinsa Guyyaa',
      AppLanguage.am: 'የዕለት መዝጊያ',
    },
    'bay': {
      AppLanguage.en: 'Bay',
      AppLanguage.om: 'Kutaa',
      AppLanguage.am: 'ክፍል',
    },
    'recentRefillLogs': {
      AppLanguage.en: 'Recent Refill Logs',
      AppLanguage.om: 'Galmee Guutinsa Dhiyoo',
      AppLanguage.am: 'የቅርብ ጊዜ የመሙያ መዝገቦች',
    },
    'shiftHandoverDesk': {
      AppLanguage.en: 'Shift Handover Desk',
      AppLanguage.om: 'Kutaa Wal-Harkaa Fuudhiinsa Shiftii',
      AppLanguage.am: 'የፈረቃ ርክክብ ማዕከል',
    },
    'shiftHandoverLogs': {
      AppLanguage.en: 'Shift Handover Logs',
      AppLanguage.om: 'Galmee Wal-Harkaa Fuudhiinsa Shiftii',
      AppLanguage.am: 'የፈረቃ ርክክብ መዝገብ',
    },
    'handoverOtpCode': {
      AppLanguage.en: 'ACTIVE SHIFT OTP CODE:',
      AppLanguage.om: 'KOODII OTP CUFINSAA:',
      AppLanguage.am: 'ንቁ የመዝጊያ OTP ኮድ:',
    },
    'waitingForManager': {
      AppLanguage.en: 'WAITING FOR MANAGER',
      AppLanguage.om: 'Maneejara Eeggachaa Jira',
      AppLanguage.am: 'ስራ አስኪያጁን በመጠባበቅ ላይ',
    },
    'enterOtp': {
      AppLanguage.en: 'Enter OTP',
      AppLanguage.om: 'OTP Galchaa',
      AppLanguage.am: 'OTP ያስገቡ',
    },
    'adminNightHandoverCode': {
      AppLanguage.en: 'NIGHT CLOSING ADMIN OTP CODE:',
      AppLanguage.om: 'KOODII OTP BULCHAA HALKAN:',
      AppLanguage.am: 'የምሽት መዝጊያ አስተዳዳሪ OTP ኮድ:',
    },
    'pendingAdminReceipt': {
      AppLanguage.en: 'PENDING ADMIN RECEIPT',
      AppLanguage.om: 'Wal-harkaa Fuudhiinsa Bulchaa Eeggachaa Jira',
      AppLanguage.am: 'የአስተዳዳሪ ርክክብ በመጠባበቅ ላይ',
    },
    'threePartyCustody': {
      AppLanguage.en: '3-PARTY CUSTODY',
      AppLanguage.om: 'Eegumsa Qabeenyaa Qaama Sadii (3)',
      AppLanguage.am: 'የ 3 ወገን ጥምር የገንዘብ ቁጥጥር',
    },
    'dayShiftCustody': {
      AppLanguage.en: 'Day Shift (Cashier → Op Manager)',
      AppLanguage.om: 'Shiftii Guyyaa (Kaashiyara → Maneejara Hojii)',
      AppLanguage.am: 'የቀን ፈረቃ (ገንዘብ ያዥ → ስራ አስኪያጅ)',
    },
    'nightShiftCustody': {
      AppLanguage.en: 'Night Shift (Op Manager → Admin Vault)',
      AppLanguage.om: 'Shiftii Halkan (Maneejara Hojii → Kaazinaa Bulchaa)',
      AppLanguage.am: 'የሌሊት ፈረቃ (ስራ አስኪያጅ → የአስተዳዳሪ ካዝና)',
    },
    'verifiedBadge': {
      AppLanguage.en: 'VERIFIED',
      AppLanguage.om: 'MIRKANAA\'EERA',
      AppLanguage.am: 'የተረጋገጠ',
    },
    'inVaultBadge': {
      AppLanguage.en: 'IN VAULT',
      AppLanguage.om: 'KAAZINAA KEESSA',
      AppLanguage.am: 'ካዝና ገብቷል',
    },
    'activeShiftBadge': {
      AppLanguage.en: 'ACTIVE',
      AppLanguage.om: 'HOJII IRRA',
      AppLanguage.am: 'በስራ ላይ',
    },
    'otpReconciliationPending': {
      AppLanguage.en: 'PENDING OTP RECONCILIATION',
      AppLanguage.om: 'WAL-SIMSIISA OTP EEGA',
      AppLanguage.am: 'የ OTP ማስታረቅ በመጠባበቅ ላይ',
    },
    'physicalCash': {
      AppLanguage.en: 'physical cash',
      AppLanguage.om: 'qarshii harkaa',
      AppLanguage.am: 'ጥሬ ገንዘብ',
    },
    'confirmDailyClosingOtp': {
      AppLanguage.en: 'Confirm Daily Closing (OTP)',
      AppLanguage.om: 'Cufiinsa Guyyaa Mirkaneessi (OTP)',
      AppLanguage.am: 'ዕለታዊ ሂሳብ መዝጊያን አረጋግጥ (OTP)',
    },
    'shiftHandoverMethodTitle': {
      AppLanguage.en: 'Shift Handover: Operational Manager (4-Digit OTP)',
      AppLanguage.om: 'Wal-Harkaa Fuudhiinsa Shiftii: Maneejara Hojii (OTP Dijitii 4)',
      AppLanguage.am: 'የፈረቃ ርክክብ፡ ስራ አስኪያጅ (ባለ 4 አሃዝ OTP)',
    },
    'shiftHandoverMethodDesc': {
      AppLanguage.en: 'Closing the register calculates washer dividends and generates a 4-digit OTP for the Operational Manager to count and accept physical cash.',
      AppLanguage.om: 'Kaazinaa cufuun komishiinii dhiqxootaa shallagee koodii OTP dijitii 4 maneejaraaf uuma.',
      AppLanguage.am: 'ካዝናውን መዝጋት የአጣቢዎችን ኮሚሽን በማስላት ስራ አስኪያጁ ጥሬ ገንዘቡን እንዲያረጋግጥ ባለ 4 አሃዝ OTP ያመነጫል።',
    },
    'viewClosingVoucher': {
      AppLanguage.en: 'View Closing Voucher',
      AppLanguage.om: 'Nagahee Cufiinsaa Ilaali',
      AppLanguage.am: 'የሂሳብ መዝጊያ ደረሰኝ እይ',
    },
    'waitingForManagerOtpDesc': {
      AppLanguage.en: 'Give this 4-digit code to the Operational Manager after counting physical cash.',
      AppLanguage.om: 'Qarshii harkaa erga lakkooftanii booda koodii OTP kana hojii geggeessaaf kennaa.',
      AppLanguage.am: 'ጥሬ ገንዘቡን ቆጥረው ካስረከቡ በኋላ ይህንን የ OTP ኮድ ለስራ አስኪያጁ ይስጡ።',
    },
    'handoverVerifiedTitle': {
      AppLanguage.en: 'Handover Verified & Accepted',
      AppLanguage.om: 'Dabarsoon Mirkanaa\'ee Fudhatameera',
      AppLanguage.am: 'ርክክቡ ተረጋግጦ ተጠናቋል',
    },
    'reconcileAndGenerateOtp': {
      AppLanguage.en: 'Reconcile register & generate OTP',
      AppLanguage.om: 'Herrega kaazinaafi koodii OTP uumi',
      AppLanguage.am: 'የካዝና ሂሳብ አስታርቅ እና OTP አመንጭ',
    },
    'washerCommissionReportNote': {
      AppLanguage.en: 'Reported for Weekly Admin Payroll • Not deducted from daily cash drawer',
      AppLanguage.om: 'Kaffaltii torbaniitiif gabaafame • Kaazinaa guyyaarraa hin hir\'ifamu',
      AppLanguage.am: 'ለሳምንታዊ ክፍያ ሪፖርት የተደረገ • ከዕለታዊ ካዝና የማይቀነስ',
    },
    'confirmCashierHandover': {
      AppLanguage.en: 'Verify Cashier Closing OTP',
      AppLanguage.om: 'OTP Kaasharii Mirkaneessi',
      AppLanguage.am: 'የገንዘብ ተቀባይ OTP አረጋግጥ',
    },
    'confirmManagerNightCash': {
      AppLanguage.en: 'Confirm & Seal in Vault',
      AppLanguage.om: 'Mirkaneessi & Kaazinatti Galchi',
      AppLanguage.am: 'አረጋግጥ እና ካዝና አስገባ',
    },
    'enterHandoverOtpInline': {
      AppLanguage.en: 'Enter 4-Digit Handover OTP',
      AppLanguage.om: 'Koodii OTP Dijitii 4 Galchaa',
      AppLanguage.am: 'ባለ 4 አሃዝ የርክክብ OTP ያስገቡ',
    },
    'unlockAndResumeShift': {
      AppLanguage.en: 'Unlock & Resume Day Shift',
      AppLanguage.om: 'Garee Guyyaa Bani & Itti Fufi',
      AppLanguage.am: 'የቀን ፈረቃን ክፈት እና ቀጥል',
    },
    'cancelHandoverAndAddCars': {
      AppLanguage.en: 'Cancel OTP Request & Add Cars',
      AppLanguage.om: 'Gaaffii OTP Haqii Konkolaataa Dabali',
      AppLanguage.am: 'የOTP ጥያቄን ሰርዝ እና መኪና ጨምር',
    },
    'unlockWithManagerPin': {
      AppLanguage.en: 'Unlock Shift (Manager / Admin PIN)',
      AppLanguage.om: 'Garee Bani (PIN Hoggansaa / Bulchaa)',
      AppLanguage.am: 'ፈረቃን ክፈት (የስራ አስኪያጅ / አስተዳዳሪ ፒን)',
    },
    'confirmUnlockShiftTitle': {
      AppLanguage.en: 'Unlock Day Shift Closing?',
      AppLanguage.om: 'Cuffaa Guyyaa Banuu Barbaaddaa?',
      AppLanguage.am: 'የቀን ፈረቃ መዝጊያን መክፈት ይፈልጋሉ?',
    },
    'confirmUnlockShiftDesc': {
      AppLanguage.en: 'This will cancel the pending closing and allow you to record and wash new vehicles. You can close again when done.',
      AppLanguage.om: 'Kun cufiinsa eeggataa haqa, konkolaattota haaraa galmeessuuf carraa kenna. Erga xumurte booda deebitee cufuu dandeessa.',
      AppLanguage.am: 'ይህ በመጠባበቅ ላይ ያለውን መዝጊያ ይሰርዛል፤ አዳዲስ መኪኖችን መዝግበው እንዲያጥቡ ያስችላል። ሲጨርሱ እንደገና መዝጋት ይችላሉ።',
    },
    'shiftUnlockedSuccess': {
      AppLanguage.en: 'Day shift unlocked! You can now record new cars and close again.',
      AppLanguage.om: 'Gareen guyyaa banameera! Konkolaattota haaraa galmeessitee deebitee cufuu dandeessa.',
      AppLanguage.am: 'የቀን ፈረቃ ተከፍቷል! አሁን አዳዲስ መኪኖችን መዝግበው እንደገና መዝጋት ይችላሉ።',
    },
    'managerOrAdminPinRequired': {
      AppLanguage.en: 'Manager or Admin PIN required to unlock verified closing',
      AppLanguage.om: 'Cufiinsa mirkanaa\'e banuuf PIN Hoggansaa ykn Bulchaa barbaachisa',
      AppLanguage.am: 'የተረጋገጠ መዝጊያን ለመክፈት የስራ አስኪያጅ ወይም አስተዳዳሪ ፒን ያስፈልጋል',
    },
    'enterManagerOrAdminPin': {
      AppLanguage.en: 'Enter Operational Manager or Admin PIN',
      AppLanguage.om: 'PIN Hoggansa Hojii ykn Bulchaa galchaa',
      AppLanguage.am: 'የስራ አስኪያጅ ወይም የአስተዳዳሪ ፒን ያስገቡ',
    },
    'invalidManagerOrAdminPin': {
      AppLanguage.en: 'Invalid Manager or Admin PIN. Access denied.',
      AppLanguage.om: 'PIN Hoggansaa ykn Bulchaa dogoggora. Hayyamni dhowwameera.',
      AppLanguage.am: 'ልክ ያልሆነ የስራ አስኪያጅ ወይም አስተዳዳሪ ፒን። አልተፈቀደም።',
    },
    'confirmUnlockAction': {
      AppLanguage.en: 'Yes, Unlock Shift',
      AppLanguage.om: 'Eeyyee, Garee Bani',
      AppLanguage.am: 'አዎ፣ ፈረቃውን ክፈት',
    },
    'cashierHandoverVerification': {
      AppLanguage.en: '1. Cashier Day Closing Verification (OTP)',
      AppLanguage.om: '1. Mirkaneessa Cufiinsa Kaasharii (OTP)',
      AppLanguage.am: '1. የገንዘብ ተቀባይ የቀን መዝጊያ ማረጋገጫ (OTP)',
    },
    'managerHandoverVerification': {
      AppLanguage.en: '2. Night Shift Closing Verification (OTP)',
      AppLanguage.om: '2. Mirkaneessa Cufiinsa Shiftii Halkanii (OTP)',
      AppLanguage.am: '2. የምሽት ፈረቃ መዝጊያ ማረጋገጫ (OTP)',
    },
    'noPendingClosingToVerify': {
      AppLanguage.en: 'No pending closing found. The staff must submit daily closing first.',
      AppLanguage.om: 'Gabaasni cufiinsa eeggatu hin jiru. Jalqaba gabaasa cufaa dhiyeessuu qabu.',
      AppLanguage.am: 'በመጠባበቅ ላይ ያለ መዝጊያ አልተገኘም። መጀመሪያ የዕለት መዝጊያውን ማስገባት አለባቸው።',
    },
    'alreadyVerifiedClosing': {
      AppLanguage.en: 'This shift closing is already verified and reconciled.',
      AppLanguage.om: 'Cufiinsi garee kanaa duraan mirkanaa\'ee qulqullaa\'eera.',
      AppLanguage.am: 'ይህ የፈረቃ መዝጊያ ቀደም ሲል ተረጋግጦ ተጠናቋል።',
    },

    // Carpet Cleaning Service
    'carpetCleaning': {
      AppLanguage.en: 'Carpet Cleaning',
      AppLanguage.om: 'Qulqulleessaa Karpeetii',
      AppLanguage.am: 'የምንጣፍ እጥበት',
    },
    'carpetCleaningSubtitle': {
      AppLanguage.en: 'Professional residential & commercial carpet deep wash & sanitize',
      AppLanguage.om: 'Tajaajila qulqulleessa karpeetii qulqullina olaanaa fi ammayyaa',
      AppLanguage.am: 'ሙያዊ የመኖሪያ እና የንግድ ምንጣፍ ጥልቅ እጥበት እና ማጽዳት',
    },
    'carpetTypeA': {
      AppLanguage.en: 'Type A (Normal Clean)',
      AppLanguage.om: 'Akaakuu A (Idilee)',
      AppLanguage.am: 'አይነት ሀ (መደበኛ እጥበት)',
    },
    'carpetTypeB': {
      AppLanguage.en: 'Type B (Heavy Duty / Deep Clean)',
      AppLanguage.om: 'Akaakuu B (Xurii Cimaa)',
      AppLanguage.am: 'አይነት ለ (ከባድ ቆሻሻ/ጥልቅ እጥበት)',
    },
    'carpetTypeADesc': {
      AppLanguage.en: 'Standard clean: snow foam, dirt lift & air dry.',
      AppLanguage.om: 'Dhiqannaa idilee: soofii dhoqqee kaasuu fi gogsuu.',
      AppLanguage.am: 'መደበኛ እጥበት፡ አረፋ፣ ቆሻሻ ማንሳት እና ማድረቅ።',
    },
    'carpetTypeBDesc': {
      AppLanguage.en: 'Deep extraction: stain treatment, brush agitation & sanitization.',
      AppLanguage.om: 'Qulqulleessa gadi fageenyaa: bブラシ fi keemikaala xurii balleessu.',
      AppLanguage.am: 'ጥልቅ እጥበት፡ የቆሻሻ ማስለቀቂያ፣ ፍቅፋቂ እና ማጽዳት።',
    },
    'carpetDimensions': {
      AppLanguage.en: 'Dimensions (Length × Width)',
      AppLanguage.om: 'Safartuu (Dheerina × Bal\'ina)',
      AppLanguage.am: 'ልኬት (ርዝመት × ወርድ)',
    },
    'carpetAreaSqM': {
      AppLanguage.en: 'Area (m²)',
      AppLanguage.om: 'Bal\'ina (m²)',
      AppLanguage.am: 'ስፋት (በካሬ ሜትር)',
    },
    'pricePerSqM': {
      AppLanguage.en: 'Rate per m²',
      AppLanguage.om: 'Gatii m² Tokkoo',
      AppLanguage.am: 'ዋጋ በካሬ ሜትር',
    },
    'carpetDropOff': {
      AppLanguage.en: 'Station Drop-off',
      AppLanguage.om: 'Buufataatti Fiduu',
      AppLanguage.am: 'ጣቢያው ድረስ አምጥቶ ማስረከብ',
    },
    'carpetPickUpValet': {
      AppLanguage.en: 'Staff Pickup & Return',
      AppLanguage.om: 'Hojjattootaan Fudhatamee Deebifamu',
      AppLanguage.am: 'በሰራተኞች ተወስዶ የሚመለስ',
    },
    'carpetTag': {
      AppLanguage.en: 'Carpet Tag / ID',
      AppLanguage.om: 'Koodii Karpeetii',
      AppLanguage.am: 'የምንጣፍ መለያ ቁጥር',
    },
    'bookCarpet': {
      AppLanguage.en: 'Book Carpet Cleaning',
      AppLanguage.om: 'Qulqulleessaa Karpeetii Qabadhaa',
      AppLanguage.am: 'የምንጣፍ እጥበት ያስይዙ',
    },
    'carpetServicesTab': {
      AppLanguage.en: 'Carpet Cleaning',
      AppLanguage.om: 'Qulqullina Karpeetii',
      AppLanguage.am: 'የምንጣፍ እጥበት',
    },
    'vehicleServicesTab': {
      AppLanguage.en: 'Car Wash Packages',
      AppLanguage.om: 'Paakeejii Makiinaa',
      AppLanguage.am: 'የመኪና እጥበት ጥቅሎች',
    },
    // Shower Service
    'showerServiceTitle': {
      AppLanguage.en: 'Station Public Shower',
      AppLanguage.om: 'Shawaaraa Buufataa',
      AppLanguage.am: 'የጣቢያው የህዝብ ሻወር',
    },
    'showerServiceSubtitle': {
      AppLanguage.en: 'Fast counter logger for shower users & payments',
      AppLanguage.om: 'Galmeessaa kaffaltii fi fayyadamtoota shawaaraa',
      AppLanguage.am: 'የሻወር ተጠቃሚዎች እና ክፍያ ፈጣን መዝገብ',
    },
    'showerUsers': {
      AppLanguage.en: 'Shower Users',
      AppLanguage.om: 'Fayyadamtoota Shawaaraa',
      AppLanguage.am: 'የሻወር ተጠቃሚዎች',
    },
    'showerTariff': {
      AppLanguage.en: 'Shower Tariff (per person)',
      AppLanguage.om: 'Gatii Shawaaraa (Nama 1)',
      AppLanguage.am: 'የአንድ ሰው የሻወር ዋጋ',
    },
    'recordShower': {
      AppLanguage.en: 'Record Shower Entry',
      AppLanguage.om: 'Seensa Shawaaraa Galmeessi',
      AppLanguage.am: 'የሻወር ተጠቃሚ መዝግብ',
    },
    'todayShowerRevenue': {
      AppLanguage.en: 'Shower Revenue',
      AppLanguage.om: 'Galii Shawaaraa',
      AppLanguage.am: 'የሻወር ገቢ',
    },
    'stationShowerService': {
      AppLanguage.en: 'Station Public Shower',
      AppLanguage.om: 'Shawaaraa Buufataa',
      AppLanguage.am: 'የጣቢያው የህዝብ ሻወር',
    },
    'perPerson': {
      AppLanguage.en: 'per person',
      AppLanguage.om: 'nama tokkoof',
      AppLanguage.am: 'በአንድ ሰው',
    },
    'showerCommissionNotice': {
      AppLanguage.en: '100% Station Net Revenue • 0% Washer Commission',
      AppLanguage.om: 'Galii Buufataa %100 • Dhiqxootaaf %0',
      AppLanguage.am: '100% የጣቢያው ገቢ • ለአጣቢዎች 0% ኮሚሽን',
    },
    'numberOfPersons': {
      AppLanguage.en: 'Number of Persons',
      AppLanguage.om: 'Baay\'ina Namootaa',
      AppLanguage.am: 'የሰዎች ብዛት',
    },
    'recordShowerEntry': {
      AppLanguage.en: 'Record Shower Entry',
      AppLanguage.om: 'Seensa Shawaaraa Galmeessi',
      AppLanguage.am: 'የሻወር ተጠቃሚ መዝግብ',
    },
    'showerTotalRevenue': {
      AppLanguage.en: 'Total Shower Revenue',
      AppLanguage.om: 'Ida\'ama Galii Shawaaraa',
      AppLanguage.am: 'አጠቃላይ የሻወር ገቢ',
    },
    'additionalServicesTariffs': {
      AppLanguage.en: 'Additional Services Tariffs',
      AppLanguage.om: 'Madaallii Gatii Tajaajiloota Biroo',
      AppLanguage.am: 'ተጨማሪ የአገልግሎት ዋጋዎች',
    },
    'carpetPricingTitle': {
      AppLanguage.en: 'Carpet Cleaning Pricing (ETB/m²)',
      AppLanguage.om: 'Gatii Qulqullina Karpeetii (ETB/m²)',
      AppLanguage.am: 'የምንጣፍ እጥበት ዋጋ (ብር/ካሬ)',
    },
    'carpetPricingSubtitle': {
      AppLanguage.en: 'Estimated dynamically by area square meters',
      AppLanguage.om: 'Bal\'ina kaaree meetiraatiin kan shallagamu',
      AppLanguage.am: 'በካሬ ሜትር ስፋት የሚሰላ ዋጋ',
    },
    'showerTariffTitle': {
      AppLanguage.en: 'Station Public Shower Fee',
      AppLanguage.om: 'Gatii Shawaaraa Buufataa',
      AppLanguage.am: 'የጣቢያው የህዝብ ሻወር ክፍያ',
    },
    'showerFeePerPerson': {
      AppLanguage.en: 'Shower Fee per Person',
      AppLanguage.om: 'Kaffaltii Shawaaraa Nama Tokkoo',
      AppLanguage.am: 'የአንድ ሰው የሻወር ክፍያ',
    },
    'publicShowerAtStation': {
      AppLanguage.en: 'On-site hot & cold shower facility',
      AppLanguage.om: 'Tajaajila shawaaraa buufata keessatti argamu',
      AppLanguage.am: 'በጣቢያው የሚገኝ የሻወር አገልግሎት',
    },
    'carpetDimensionsTitle': {
      AppLanguage.en: 'Carpet Dimensions (Length × Width)',
      AppLanguage.om: 'Safartuu Karpeetii (Dheerina × Bal\'ina)',
      AppLanguage.am: 'የምንጣፍ ልኬት (ርዝመት × ወርድ)',
    },
    'carpetLength': {
      AppLanguage.en: 'Length',
      AppLanguage.om: 'Dheerina',
      AppLanguage.am: 'ርዝመት',
    },
    'carpetWidth': {
      AppLanguage.en: 'Width',
      AppLanguage.om: 'Bal\'ina',
      AppLanguage.am: 'ወርድ',
    },
    'carpetTotalArea': {
      AppLanguage.en: 'Total Area',
      AppLanguage.om: 'Bal\'ina Waliigalaa',
      AppLanguage.am: 'አጠቃላይ ስፋት',
    },
    'bookCarpetCleaning': {
      AppLanguage.en: 'Book Carpet Cleaning',
      AppLanguage.om: 'Qulqullina Karpeetii Qabadhaa',
      AppLanguage.am: 'የምንጣፍ እጥበት ያስይዙ',
    },
    'carpetService': {
      AppLanguage.en: 'Carpet Cleaning',
      AppLanguage.om: 'Qulqullina Karpeetii',
      AppLanguage.am: 'የምንጣፍ እጥበት',
    },
    'carpetCleaningOptions': {
      AppLanguage.en: 'Carpet Cleaning Options',
      AppLanguage.om: 'Filannoowwan Qulqullina Karpeetii',
      AppLanguage.am: 'የምንጣፍ እጥበት አማራጮች',
    },
    'serviceProvisionMode': {
      AppLanguage.en: 'Service Delivery Provision',
      AppLanguage.om: 'Haala Tajaajilli Itti Kennamu',
      AppLanguage.am: 'የአገልግሎት አሰጣጥ ዘዴ',
    },
    'carpetTrackingTag': {
      AppLanguage.en: 'Carpet Tracking Tag / ID',
      AppLanguage.om: 'Koodii Karpeetii',
      AppLanguage.am: 'የምንጣፍ መለያ ቁጥር',
    },
    'vehicleRegistration': {
      AppLanguage.en: 'Vehicle Registration',
      AppLanguage.om: 'Galmee Makiinaa',
      AppLanguage.am: 'የመኪና ምዝገባ',
    },
    'atStationService': {
      AppLanguage.en: 'At Station',
      AppLanguage.om: 'Buufata Keessatti',
      AppLanguage.am: 'ጣቢያው ድረስ',
    },
    'carpetStationService': {
      AppLanguage.en: 'At-Station Carpet Cleaning',
      AppLanguage.om: 'Dhiqa Karpeetii Buufatatti',
      AppLanguage.am: 'የጣቢያ ውስጥ የምንጣፍ እጥበት',
    },
    'carpetStationSub': {
      AppLanguage.en: 'Bring your carpet directly to our station wash floor & drying racks.',
      AppLanguage.om: 'Karpeetii keessan kallattiin gara buufata keenyaafi iddoo gogsiisaatti fidaa.',
      AppLanguage.am: 'ምንጣፍዎን በቀጥታ ወደ ማጠቢያ ጣቢያችንና ማድረቂያ ቦታ ያምጡ።',
    },
    'carpetValetTitle': {
      AppLanguage.en: 'Carpet Pick-up & Return',
      AppLanguage.om: 'Karpeetii Fudhatanii Deebisuu',
      AppLanguage.am: 'ምንጣፍን መውሰድና ማድረስ',
    },
    'carpetValetSub': {
      AppLanguage.en: 'Staff picks up your carpet from your door, deep-cleans at station, and returns it safely.',
      AppLanguage.om: 'Hojjettoonni keenya balbala keessanirraa fuudhanii, dhiqanii, deebisanii isiniif fidu.',
      AppLanguage.am: 'ሰራተኞቻችን ደጃፍዎ ድረስ መጥተው ምንጣፍዎን ወስደው፣ አጥበውና አድርቀው ይመልሱልዎታል።',
    },
    'carpetValetAvailable': {
      AppLanguage.en: 'Carpet Pick-up Available',
      AppLanguage.om: 'Karpeetii Fuudhuun Qophiidha',
      AppLanguage.am: 'የምንጣፍ ማድረስና መውሰድ ዝግጁ ነው',
    },
    'carpetHomeTitle': {
      AppLanguage.en: 'At-Home Carpet Cleaning',
      AppLanguage.om: 'Dhiqa Karpeetii Mana Keessanitti',
      AppLanguage.am: 'የቤት ውስጥ የምንጣፍ እጥበት',
    },
    'carpetHomeSub': {
      AppLanguage.en: 'Mobile crew comes to your home equipped with carpet extraction machines & shampoo.',
      AppLanguage.om: 'Gareen keenya maashina cuunfaafi saamuunaan mana keessan dhufee dhiqa.',
      AppLanguage.am: 'ተንቀሳቃሽ ቡድናችን ከነማሽኑና ሳሙናው ቤትዎ ድረስ መጥቶ ያጥባልዎታል።',
    },
    'atHomeService': {
      AppLanguage.en: 'At Customer Home',
      AppLanguage.om: 'Mana Maamilaatti',
      AppLanguage.am: 'ደንበኛ መኖሪያ ቤት',
    },
    'valetPickupReturn': {
      AppLanguage.en: 'Valet Pickup & Return',
      AppLanguage.om: 'Fuudhanii Deebisuu',
      AppLanguage.am: 'ተወስዶ የሚመለስ',
    },
    'carpetPickUpLocation': {
      AppLanguage.en: 'Carpet Pick-up & Return Address',
      AppLanguage.om: 'Teessoo Karpeetii Fudhatanii Deebisan',
      AppLanguage.am: 'ምንጣፍ የሚወሰድበትና የሚመለስበት አድራሻ',
    },
    'carpetPaymentAtGateNote': {
      AppLanguage.en: 'No advance payment needed. Payment is settled at delivery or pickup once your carpet is cleaned & dried.',
      AppLanguage.om: 'Kaffaltii duroo hin barbaachisu. Kaffaltiin kan kaffalamu erga karpeetiin dhiqamee gogee booda.',
      AppLanguage.am: 'ቅድመ ክፍያ አያስፈልግም። ክፍያ የሚፈጸመው ምንጣፍዎ ታጥቦና ደርቆ ሲረከቡ ነው።',
    },
    'trackMyCarpet': {
      AppLanguage.en: 'Track My Carpet Cleaning',
      AppLanguage.om: 'Qulqullina Karpeetii Koo Hordofaa',
      AppLanguage.am: 'የምንጣፍ እጥበትን ይከታተሉ',
    },
    'trackCarpetPrompt': {
      AppLanguage.en: 'Enter your carpet tracking tag (e.g. CPT-8941) or phone number to see real-time progress',
      AppLanguage.om: 'Koodii karpeetii keessanii yookiin lakkoofsa bilbilaa galchuun haala dhiqannaa hordofaa',
      AppLanguage.am: 'የምንጣፍ መለያ ቁጥር ወይም ስልክ ቁጥር በማስገባት የእጥበቱን ሂደት በቀጥታ ይከታተሉ',
    },
    'carpetTagOrPhoneHint': {
      AppLanguage.en: 'Carpet Tag (CPT-...) or Phone Number',
      AppLanguage.om: 'Koodii Karpeetii ykn Bilbila',
      AppLanguage.am: 'የምንጣፍ መለያ ወይም ስልክ ቁጥር',
    },
    'carpetTrackingTitle': {
      AppLanguage.en: 'Carpet Live Tracking',
      AppLanguage.om: 'Hordoffii Dhiqa Karpeetii',
      AppLanguage.am: 'የምንጣፍ እጥበት የቀጥታ ክትትል',
    },
    'enterCarpetTag': {
      AppLanguage.en: 'Please enter carpet tracking tag',
      AppLanguage.om: 'Koodii karpeetii galchaa',
      AppLanguage.am: 'እባክዎ የምንጣፍ መለያ ቁጥር ያስገቡ',
    },
    'customTip': {
      AppLanguage.en: 'Custom Tip',
      AppLanguage.om: 'Tipii Kan Biroo',
      AppLanguage.am: 'ሌላ የቲፕ መጠን',
    },
    // Tips
    'washersTip': {
      AppLanguage.en: 'Washer Team Tip (ETB)',
      AppLanguage.om: 'Gumaata Dhiqxootaa (ETB)',
      AppLanguage.am: 'የአጣቢዎች ቲፕ (ብር)',
    },
    'addTipPrompt': {
      AppLanguage.en: 'Add Tip for Washers (Optional)',
      AppLanguage.om: 'Dhiqxootaaf tipii dabali (filannoo)',
      AppLanguage.am: 'ለአጣቢዎች ቲፕ ጨምር (አማራጭ)',
    },
    'tipPassThroughNotice': {
      AppLanguage.en: '100% of customer tips are passed directly to the washing crew.',
      AppLanguage.om: 'Tipiin maamilaa %100 kallattiin garee dhiqdootaatiif kennama.',
      AppLanguage.am: '100% የደንበኛ ቲፕ በቀጥታ ለአጣቢዎች ይተላለፋል።',
    },
    'customerTipsPool': {
      AppLanguage.en: 'Customer Tips Pool',
      AppLanguage.om: 'Kuusaa Tipii Maamiltootaa',
      AppLanguage.am: 'የደንበኞች ቲፕ ድምር',
    },
    'carWashingService': {
      AppLanguage.en: 'Car Washing Service',
      AppLanguage.om: 'Tajaajila Dhiqa Konkolaataa',
      AppLanguage.am: 'የመኪና እጥበት አገልግሎት',
    },
    'carpetWashingService': {
      AppLanguage.en: 'Carpet Washing Service',
      AppLanguage.om: 'Tajaajila Dhiqa Karpeetii',
      AppLanguage.am: 'የምንጣፍ እጥበት አገልግሎት',
    },
    'carpetMatrixTitle': {
      AppLanguage.en: 'Carpet Service Package Pricing Matrix',
      AppLanguage.om: 'Madaallii Gatii Paakeejii Karpeetii',
      AppLanguage.am: 'የምንጣፍ እጥበት ፓኬጆች ዋጋ ዝርዝር',
    },
    'carpetMatrixSubtitle': {
      AppLanguage.en: 'Set ETB per m² for Type A & Type B across all 3 delivery modes',
      AppLanguage.om: 'Gatii m² akaakuu A fi B tajaajiloota 3f murteessaa',
      AppLanguage.am: 'ለአይነት ሀ እና አይነት ለ በሦስቱም የአገልግሎት መንገዶች የካሬ ሜትር ዋጋ ይወስኑ',
    },
    'carpetTypeAStation': {
      AppLanguage.en: 'Type A - At Station',
      AppLanguage.om: 'Akaakuu A - Buufatatti',
      AppLanguage.am: 'አይነት ሀ - ጣቢያ ውስጥ',
    },
    'carpetTypeAHome': {
      AppLanguage.en: 'Type A - At Owner\'s Home',
      AppLanguage.om: 'Akaakuu A - Mana Abbaatti',
      AppLanguage.am: 'አይነት ሀ - ባለቤቱ ቤት',
    },
    'carpetTypeAValet': {
      AppLanguage.en: 'Type A - Pick-up & Return',
      AppLanguage.om: 'Akaakuu A - Fudhatamee Deebifamu',
      AppLanguage.am: 'አይነት ሀ - ተወስዶ የሚመለስ',
    },
    'carpetTypeBStation': {
      AppLanguage.en: 'Type B - At Station',
      AppLanguage.om: 'Akaakuu B - Buufatatti',
      AppLanguage.am: 'አይነት ለ - ጣቢያ ውስጥ',
    },
    'carpetTypeBHome': {
      AppLanguage.en: 'Type B - At Owner\'s Home',
      AppLanguage.om: 'Akaakuu B - Mana Abbaatti',
      AppLanguage.am: 'አይነት ለ - ባለቤቱ ቤት',
    },
    'carpetTypeBValet': {
      AppLanguage.en: 'Type B - Pick-up & Return',
      AppLanguage.om: 'Akaakuu B - Fudhatamee Deebifamu',
      AppLanguage.am: 'አይነት ለ - ተወስዶ የሚመለስ',
    },
    'carpetStations': {
      AppLanguage.en: 'Carpet Cleaning Stations',
      AppLanguage.om: 'Buufataalee Dhiqa Karpeetii',
      AppLanguage.am: 'የምንጣፍ ማጠቢያ ክፍሎች',
    },
    'carpetWashFloor': {
      AppLanguage.en: 'Wash & Extraction Floor',
      AppLanguage.om: 'Lafa Dhiqaafi Cuunfaa',
      AppLanguage.am: 'ማጠቢያና ማድረቂያ ወለል',
    },
    'carpetDryingRacks': {
      AppLanguage.en: 'Ventilated Drying Racks',
      AppLanguage.om: 'Bakka Karpeetii Gogsuu',
      AppLanguage.am: 'አየር የሚዘዋወርበት ማድረቂያ ራክ',
    },
    'carpetHomeMobileCrew': {
      AppLanguage.en: 'Home Cleaning Mobile Crew',
      AppLanguage.om: 'Garee Moobaayilaa Manaa',
      AppLanguage.am: 'የቤት ውስጥ ተንቀሳቃሽ አጣቢ ቡድን',
    },
    'carpetValetDriver': {
      AppLanguage.en: 'Valet Pick-up & Delivery',
      AppLanguage.om: 'Geejjiba Karpeetii',
      AppLanguage.am: 'የምንጣፍ ትራንስፖርትና ርክክብ',
    },
    'carpetQueueTitle': {
      AppLanguage.en: 'Carpet Cleaning Queue',
      AppLanguage.om: 'Tarree Dhiqa Karpeetii',
      AppLanguage.am: 'የምንጣፍ እጥበት ተራ',
    },
    'carpetIntakeRegister': {
      AppLanguage.en: 'New Carpet Booking',
      AppLanguage.om: 'Ajaja Karpeetii Haaraa',
      AppLanguage.am: 'አዲስ የምንጣፍ እጥበት ይመዝግቡ',
    },
    'carpetTagNumber': {
      AppLanguage.en: 'Tag Number',
      AppLanguage.om: 'Lakkoofsa Karpeetii',
      AppLanguage.am: 'የምንጣፍ መለያ ቁጥር',
    },
    'editCarpetTariff': {
      AppLanguage.en: 'Edit Carpet Tariff (ETB/m²)',
      AppLanguage.om: 'Gatii Karpeetii Jijjiiri (ETB/m²)',
      AppLanguage.am: 'የምንጣፍ ካሬ ሜትር ዋጋ ቀይር (ብር/ካሬ)',
    },
    'servicePricingSettings': {
      AppLanguage.en: 'Service Pricing & Tariffs',
      AppLanguage.om: 'Madaallii Gatii Tajaajilootaa',
      AppLanguage.am: 'የአገልግሎት ዋጋዎች ማስተካከያ',
    },
    'carWashHistoryTitle': {
      AppLanguage.en: 'Wash History',
      AppLanguage.om: 'Seenaa Dhiqannaa',
      AppLanguage.am: 'የእጥበት ታሪክ',
    },
    'carpetWashHistoryTitle': {
      AppLanguage.en: 'Carpet Cleaning History',
      AppLanguage.om: 'Seenaa Dhiqa Karpeetii',
      AppLanguage.am: 'የምንጣፍ እጥበት ታሪክ',
    },
    'myCarWashes': {
      AppLanguage.en: 'My Car Washes',
      AppLanguage.om: 'Dhiqa Konkolaataa Koo',
      AppLanguage.am: 'የመኪና እጥበቶቼ',
    },
    'myCarpetCleanings': {
      AppLanguage.en: 'My Carpet Cleanings',
      AppLanguage.om: 'Dhiqa Karpeetii Koo',
      AppLanguage.am: 'የምንጣፍ እጥበቶቼ',
    },
    'consolidatedStationClosing': {
      AppLanguage.en: 'Consolidated Daily Financial Report',
      AppLanguage.om: 'Gabaasa Maallaqaa Guyyaa Waliigalaa',
      AppLanguage.am: 'የጣቢያው ጠቅላላ ዕለታዊ የፋይናንስ ሪፖርት',
    },
    'carWashSubtotal': {
      AppLanguage.en: 'Car Wash Division',
      AppLanguage.om: 'Kutaa Dhiqa Konkolaataa',
      AppLanguage.am: 'የመኪና እጥበት ዘርፍ',
    },
    'carpetWashSubtotal': {
      AppLanguage.en: 'Carpet Cleaning Division',
      AppLanguage.om: 'Kutaa Dhiqa Karpeetii',
      AppLanguage.am: 'የምንጣፍ እጥበት ዘርፍ',
    },
    'showerSubtotal': {
      AppLanguage.en: 'Station Public Shower',
      AppLanguage.om: 'Dhaaba Dhiqannaa Buufataa',
      AppLanguage.am: 'የጣቢያው የህዝብ ሻወር',
    },
    'washerTipsSubtotal': {
      AppLanguage.en: 'Customer Digital Tips',
      AppLanguage.om: 'Gumaata Maamiltootaa (Tip)',
      AppLanguage.am: 'የደንበኞች ዲጂታል ጉርሻ (ቲፕ)',
    },
    'carpetsCleanedSqM': {
      AppLanguage.en: 'Area Cleaned (m²)',
      AppLanguage.om: 'Bal\'ina Dhiqame (m²)',
      AppLanguage.am: 'የታጠበው ስፋት (ካሬ ሜትር)',
    },
    'noCarpetsFound': {
      AppLanguage.en: 'No carpet cleaning records found',
      AppLanguage.om: 'Galmeen dhiqa karpeetii hin jiru',
      AppLanguage.am: 'ምንም የምንጣፍ እጥበት መረጃ አልተገኘም',
    },
    'noVehiclesInQueue': {
      AppLanguage.en: 'No vehicles currently in queue',
      AppLanguage.om: 'Konkolaataan tarree keessa jiru hin jiru',
      AppLanguage.am: 'በተራው ላይ ያለ መኪና የለም',
    },
    'noCarpetsInQueue': {
      AppLanguage.en: 'No carpets currently in queue',
      AppLanguage.om: 'Karpeetiin tarree keessa jiru hin jiru',
      AppLanguage.am: 'በተራው ላይ ያለ ምንጣፍ የለም',
    },
    'washFloorAndDryingRacks': {
      AppLanguage.en: 'Wash Floor & Drying Racks',
      AppLanguage.om: 'Lafa Dhiqaafi Bakka Gogsuu',
      AppLanguage.am: 'ማጠቢያ ወለልና ማድረቂያዎች',
    },
    'storekeeperCombinedHeader': {
      AppLanguage.en: 'Car Wash & Carpet Consumables & Assets Desk',
      AppLanguage.om: 'Kutaa Qabeenyaa Dhiqa Konkolaataafi Karpeetii',
      AppLanguage.am: 'የመኪና እና የምንጣፍ እጥበት እቃዎችና ንብረት ማዕከል',
    },
    'storekeeperCombinedSub': {
      AppLanguage.en: 'Central warehouse inventory for vehicle chemicals and carpet detergents',
      AppLanguage.om: 'Kuusaa qorichootaafi meeshaalee dhiqa konkolaataafi karpeetii',
      AppLanguage.am: 'የመኪና ኬሚካሎች እና የምንጣፍ ሳሙናዎች ማዕከላዊ መጋዘን',
    },
    'carpetIntakeSmsSent': {
      AppLanguage.en: 'Carpet registration tag SMS sent to customer!',
      AppLanguage.om: 'Ergaan koodii galmee karpeetii maamilaaf ergameera!',
      AppLanguage.am: 'የምንጣፍ ምዝገባ መለያ ቁጥር ኤስኤምኤስ ለደንበኛው ተልኳል!',
    },
    'carpetCompletionSmsSent': {
      AppLanguage.en: 'Carpet completion SMS sent to customer!',
      AppLanguage.om: 'Ergaan xumura dhiqa karpeetii maamilaaf ergameera!',
      AppLanguage.am: 'የምንጣፍ እጥበት መጠናቀቅ ኤስኤምኤስ ለደንበኛው ተልኳል!',
    },
    'sendCarpetCompletionSms': {
      AppLanguage.en: 'Send Completion SMS',
      AppLanguage.om: 'Ergaa Xumuraa Ergi',
      AppLanguage.am: 'የመጠናቀቂያ ኤስኤምኤስ ላክ',
    },
    'startWashFloorAction': {
      AppLanguage.en: 'Start Wash Floor',
      AppLanguage.om: 'Dhiqa Lafa Jalqabi',
      AppLanguage.am: 'ወለል ላይ ማጠብ ጀምር',
    },
    'moveToDryingRacksAction': {
      AppLanguage.en: 'Move to Drying Racks',
      AppLanguage.om: 'Bakka Gogsuutti Dabarri',
      AppLanguage.am: 'ወደ ማድረቂያ ራክ አዛውር',
    },
    'markCarpetReadyAction': {
      AppLanguage.en: 'Mark Cleaned & Dried',
      AppLanguage.om: 'Dhiqamee Goge Jedhi',
      AppLanguage.am: 'ታጥቦ ደርቋል በል',
    },
    'accountantCombinedHeader': {
      AppLanguage.en: 'Car Wash & Carpet Consolidated Financial Hub',
      AppLanguage.om: 'Wiirtuu Maallaqa Dhiqa Konkolaataafi Karpeetii',
      AppLanguage.am: 'የመኪና እና የምንጣፍ እጥበት የጋራ ፋይናንስ ማዕከል',
    },
    'accountantCombinedSub': {
      AppLanguage.en: 'Audits, daily closings, bank accounts A & B, and consolidated P&L',
      AppLanguage.om: 'Oodiitii, cufiinsa guyyaa, herrega baankii A fi B, gabaasa bu\'aafi kisaaraa',
      AppLanguage.am: 'ኦዲት፣ ዕለታዊ ሂሳብ መዝጊያ፣ የባንክ ሂሳብ ሀ እና ለ፣ እና ጠቅላላ ትርፍና ኪሳራ',
    },
    'adminCombinedHeader': {
      AppLanguage.en: 'Car Wash & Carpet Administration Desk',
      AppLanguage.om: 'Wiirtuu Bulchiinsa Dhiqa Konkolaataafi Karpeetii',
      AppLanguage.am: 'የመኪና እና የምንጣፍ እጥበት ዋና አስተዳደር ማዕከል',
    },
    'adminCombinedSub': {
      AppLanguage.en: 'System configuration, pricing tariffs, bays & staff credentials',
      AppLanguage.om: 'Qindaa\'ina sirnaa, madaallii gatii, iddoowwan dhiqaafi eeyyama hojjettootaa',
      AppLanguage.am: 'የስርዓት ቅንብር፣ የዋጋ ተመኖች፣ ማጠቢያ ክፍሎች እና የሰራተኞች መለያዎች',
    },
    'unifiedDesk': {
      AppLanguage.en: 'Unified Desk',
      AppLanguage.om: 'Kutaa Qindaa\'e',
      AppLanguage.am: 'የተቀናጀ ማዕከል',
    },
    'carWashAndCarpetFacilities': {
      AppLanguage.en: 'Car Bays & Carpet Facilities',
      AppLanguage.om: 'Bakka Dhiqa Konkolaataafi Karpeetii',
      AppLanguage.am: 'የመኪና ማጠቢያና የምንጣፍ ክፍሎች',
    },
    'carWashAndCarpetFacilitiesSub': {
      AppLanguage.en: 'Bay 1, Bay 2, Mobile Van & Carpet Drying Racks',
      AppLanguage.om: 'Kutaa 1, Kutaa 2, Vaan Moobaayilaafi Raakii Karpeetii',
      AppLanguage.am: 'ክፍል 1፣ ክፍል 2፣ ተንቀሳቃሽ ቫን እና የምንጣፍ ማድረቂያ ራኮች',
    },
    'serviceSelectionMode': {
      AppLanguage.en: 'Service Mode',
      AppLanguage.om: 'Haala Tajaajilaa',
      AppLanguage.am: 'የአገልግሎት ምርጫ',
    },
    'customServicesChecklist': {
      AppLanguage.en: 'Detailing Services Checklist',
      AppLanguage.om: 'Tarree Tajaajiloota Filataman',
      AppLanguage.am: 'የዝርዝር አገልግሎቶች አመራረጥ',
    },
    'presetPackages': {
      AppLanguage.en: 'Preset Packages',
      AppLanguage.om: 'Paakeejiiwwan Qophaa\'an',
      AppLanguage.am: 'ዝግጁ ፓኬጆች',
    },
    'negotiatedTotalPrice': {
      AppLanguage.en: 'Negotiated Total Price (ETB)',
      AppLanguage.om: 'Gatii Waliigaltee Waliigalaa (ETB)',
      AppLanguage.am: 'የተደራደሩበት ጠቅላላ ዋጋ (ብር)',
    },
    'suggestedTariffTotal': {
      AppLanguage.en: 'Suggested Tariff Total',
      AppLanguage.om: 'Ida\'ama Gatii Dhaabbataa',
      AppLanguage.am: 'መደበኛ የተሰላ ድምር ዋጋ',
    },
    'staffTariff': {
      AppLanguage.en: 'Staff Tariff Total',
      AppLanguage.om: 'Ida\'ama Gatii Hojjattootaa',
      AppLanguage.am: 'የሰራተኞች መደበኛ ታሪፍ',
    },
    'agreedTariff': {
      AppLanguage.en: 'Agreed Tariff (ETB)',
      AppLanguage.om: 'Gatii Waliigaltee (ETB)',
      AppLanguage.am: 'የተስማሙበት ዋጋ (ብር)',
    },
    'useSuggestedPrice': {
      AppLanguage.en: 'Use Tariff',
      AppLanguage.om: 'Gatii Dhaabbataa Fudhadhu',
      AppLanguage.am: 'መደበኛ ዋጋ ተጠቀም',
    },
    'manageDetailServices': {
      AppLanguage.en: 'Manage Detailing Services',
      AppLanguage.om: 'Tajaajiloota Bal\'aa Bulchi',
      AppLanguage.am: 'ዝርዝር አገልግሎቶችን አስተዳድር',
    },
    'addNewDetailService': {
      AppLanguage.en: 'Add Detailing Service',
      AppLanguage.om: 'Tajaajila Haaraa Dabaladhu',
      AppLanguage.am: 'አዲስ ዝርዝር አገልግሎት አክል',
    },
    'serviceCategory': {
      AppLanguage.en: 'Service Category',
      AppLanguage.om: 'Ramaddii Tajaajilaa',
      AppLanguage.am: 'የአገልግሎት ምድብ',
    },
    'categoryExterior': {
      AppLanguage.en: 'Exterior & Wash',
      AppLanguage.om: 'Dhiqannaa Alaa',
      AppLanguage.am: 'የውጭ እጥበት',
    },
    'categoryPolish': {
      AppLanguage.en: 'Body Polish & Restoration',
      AppLanguage.om: 'Pooliishii fi Bareechuu',
      AppLanguage.am: 'የመኪና ፖሊሽ እና ማብራት',
    },
    'categoryInterior': {
      AppLanguage.en: 'Interior Detailing',
      AppLanguage.om: 'Qulqullina Keessoo',
      AppLanguage.am: 'የውስጥ ዲቴይሊንግ',
    },
    'categoryEngine': {
      AppLanguage.en: 'Engine Detailing',
      AppLanguage.om: 'Qulqullina Motooraa',
      AppLanguage.am: 'የሞተር ጽዳት',
    },
    'categorySpecialty': {
      AppLanguage.en: 'Specialty Add-ons',
      AppLanguage.om: 'Tajaajiloota Dabalataa',
      AppLanguage.am: 'ልዩ ተጨማሪ አገልግሎቶች',
    },
    'selectAtLeastOneService': {
      AppLanguage.en: 'Please select at least one detailing service',
      AppLanguage.om: 'Maaloo yoo xiqqaate tajaajila tokko filadhaa',
      AppLanguage.am: 'እባክዎ ቢያንስ አንድ ዝርዝር አገልግሎት ይምረጡ',
    },
    'enterAgreedPrice': {
      AppLanguage.en: 'Enter agreed price',
      AppLanguage.om: 'Gatii waliigaltee galchaa',
      AppLanguage.am: 'የተስማሙበትን ዋጋ ያስገቡ',
    },
    'customNegotiatedWash': {
      AppLanguage.en: 'Custom Detailing Wash',
      AppLanguage.om: 'Dhiqannaa Addaa Filatame',
      AppLanguage.am: 'ልዩ የተመረጠ ዲቴይሊንግ እጥበት',
    },
    'customWashServices': {
      AppLanguage.en: 'Custom Wash Services',
      AppLanguage.om: 'Tajaajiloota Dhiqannaa Filataman',
      AppLanguage.am: 'የተመረጡ የእጥበት አገልግሎቶች',
    },
    'cashierTabQueue': {
      AppLanguage.en: 'Queue',
      AppLanguage.om: 'Tartiiba',
      AppLanguage.am: 'ወረፋ',
    },
    'cashierTabMoney': {
      AppLanguage.en: 'Money',
      AppLanguage.om: 'Maallaqa',
      AppLanguage.am: 'ገንዘብ',
    },
    'cashierTabTeamShower': {
      AppLanguage.en: 'Team & Shower',
      AppLanguage.om: 'Garee & Shaaworii',
      AppLanguage.am: 'ቡድን እና ሻወር',
    },
    'bottomTabPool': {
      AppLanguage.en: 'Daily Washer Pool',
      AppLanguage.om: 'Kuusaa Guyyaa',
      AppLanguage.am: 'ዕለታዊ ኮሚሽን',
    },
    'bottomTabShower': {
      AppLanguage.en: 'Shower',
      AppLanguage.om: 'Shaaworii',
      AppLanguage.am: 'ሻወር',
    },
    'cashierTabHistory': {
      AppLanguage.en: 'Wash History',
      AppLanguage.om: 'Seenaa Dhiqannaa',
      AppLanguage.am: 'የእጥበት ታሪክ',
    },
    'cashierFilterAll': {
      AppLanguage.en: 'All',
      AppLanguage.om: 'Hunda',
      AppLanguage.am: 'ሁሉም',
    },
    'cashierFilterWaiting': {
      AppLanguage.en: 'Waiting',
      AppLanguage.om: 'Eegamaa',
      AppLanguage.am: 'በመጠባበቅ ላይ',
    },
    'cashierFilterInProgress': {
      AppLanguage.en: 'In Progress',
      AppLanguage.om: 'Hojii Irra',
      AppLanguage.am: 'በሂደት ላይ',
    },
    'cashierFilterPayReady': {
      AppLanguage.en: 'Ready to Pay',
      AppLanguage.om: 'Kaffaltiif Qophii',
      AppLanguage.am: 'ለክፍያ ዝግጁ',
    },
    'searchQueueHint': {
      AppLanguage.en: 'Search plate, tag, customer or phone...',
      AppLanguage.om: 'Lakkoofsa gabatee, taagii, maqaa ykn bilbila barbaadi...',
      AppLanguage.am: 'ሰሌዳ፣ ታግ፣ ስም ወይም ስልክ ይፈልጉ...',
    },
    'waitingForAdminOtp': {
      AppLanguage.en: 'WAITING FOR ADMIN',
      AppLanguage.om: 'ADMIN EEGAMAA JIRA',
      AppLanguage.am: 'አስተዳዳሪን በመጠባበቅ ላይ',
    },
    'physicalCashInDrawer': {
      AppLanguage.en: 'Physical Cash in Drawer (Awaiting Deposit)',
      AppLanguage.om: 'Maallaqa Kaashii Harkaa (Baankiitti Hin Galin)',
      AppLanguage.am: 'በመሳቢያ ያለ ጥሬ ገንዘብ (ወደ ባንክ ያልገባ)',
    },
    'managerPhysicalCashInCustody': {
      AppLanguage.en: 'Manager Physical Cash in Custody',
      AppLanguage.om: 'Maallaqa Kaashii Harkaa Hojii Geggeessaa',
      AppLanguage.am: 'በስራ አስኪያጁ እጅ ያለ ጥሬ ገንዘብ',
    },
    'pendingCashierHandoverOtp': {
      AppLanguage.en: 'Pending Cashier Handover (OTP Required)',
      AppLanguage.om: 'Wal-harkaa Fuudhinsa Kaasharii Eegamaa (OTP)',
      AppLanguage.am: 'የገንዘብ ተቀባይ ርክክብ በመጠባበቅ ላይ (OTP ያስፈልጋል)',
    },
    'cashWithDayCashier': {
      AppLanguage.en: 'Cash with Day Cashier (Shift Active)',
      AppLanguage.om: 'Maallaqni Kaasharii Guyyaa Harka Jira',
      AppLanguage.am: 'ገንዘብ በቀን ገንዘብ ተቀባይ እጅ ነው (ፈረቃው ክፍት ነው)',
    },
    'noCustodyCashToDeposit': {
      AppLanguage.en: 'No Custody Cash (0.00 ETB)',
      AppLanguage.om: 'Maallaqa Harkaa Hin Jiru (0.00 ETB)',
      AppLanguage.am: 'በእጅ ያለ ጥሬ ገንዘብ የለም (0.00 ብር)',
    },
    'noStaffPinConfigured': {
      AppLanguage.en: 'No active PIN configured for this role. Only the Super Admin can create staff PINs.',
      AppLanguage.om: 'Koodiin PIN kanaaf hin qophoofne. Bulchaa Olaanaa qofatu PIN uumuu danda\'a.',
      AppLanguage.am: 'ለዚህ የስራ ድርሻ ገና PIN አልተፈጠረም። ሱፐር አስተዳዳሪ ብቻ የሰራተኛ PIN መፍጠር ይችላል።',
    },
    'superAdminOnlyPinsNotice': {
      AppLanguage.en: 'Restricted Access: Only the Super Admin has permission to create, edit, or delete staff PINs.',
      AppLanguage.om: 'Daangaa Eegumsaa: Bulchaa Olaanaa qofatu koodii PIN qindeessuu ykn jijjiiruu danda\'a.',
      AppLanguage.am: 'የተገደበ መብት፡ ሱፐር አስተዳዳሪ ብቻ የሰራተኛ PIN የመፍጠር፣ የመቀየር ወይም የመሰረዝ ፈቃድ አለው።',
    },
    'superAdminOnlyStaffNotice': {
      AppLanguage.en: 'Roster Notice: Only the Super Admin has permission to add, edit salaries, or delete staff personnel.',
      AppLanguage.om: 'Beeksisa Garee: Bulchaa Olaanaa qofatu hojjettoota galmeessuu, mindaa jijjiiruu ykn haquu danda\'a.',
      AppLanguage.am: 'የሰራተኞች ማስታወቂያ፡ ሱፐር አስተዳዳሪ ብቻ ሰራተኞችን የመጨመር፣ ደመወዝ የማስተካከል ወይም የመሰረዝ ፈቃድ አለው።',
    },
    'superAdminManagedBadge': {
      AppLanguage.en: 'Super Admin Protected',
      AppLanguage.om: 'Bulchaa Olaanaan Kan Eegame',
      AppLanguage.am: 'በሱፐር አስተዳዳሪ የተጠበቀ',
    },
    'logout': {
      AppLanguage.en: 'Log Out',
      AppLanguage.om: 'Ba\'i',
      AppLanguage.am: 'ውጣ',
    },
    'confirmLogout': {
      AppLanguage.en: 'Confirm Log Out',
      AppLanguage.om: 'Bahuu Mirkaneessi',
      AppLanguage.am: 'መውጣትዎን ያረጋግጡ',
    },
    'confirmLogoutMessage': {
      AppLanguage.en: 'Are you sure you want to log out and return to the Welcome screen?',
      AppLanguage.om: 'Dhuguma ba\'uudhaan gara fuula simannaatti deebi\'uu barbaadduu?',
      AppLanguage.am: 'እርግጠኛ ነዎት መውጣት እና ወደ መግቢያ ገጽ መመለስ ይፈልጋሉ?',
    },
    'vatOutput': {
      AppLanguage.en: 'VAT (15%)',
      AppLanguage.om: 'VAT (15%)',
      AppLanguage.am: 'ቫት (15%)',
    },
    'vatRateNotice': {
      AppLanguage.en: '15% VAT (Car Wash)',
      AppLanguage.om: 'VAT 15% (Dhiqannaa Konkolaataa)',
      AppLanguage.am: '15% ቫት (የመኪና እጥበት)',
    },
    'vatExempt': {
      AppLanguage.en: 'VAT Exempt (0%)',
      AppLanguage.om: 'VAT Irraa Bilisoomte (0%)',
      AppLanguage.am: 'ከቫት ነፃ (0%)',
    },
    'netRevenue': {
      AppLanguage.en: 'Net Operating Revenue',
      AppLanguage.om: 'Galii Hojii Qulqulluu',
      AppLanguage.am: 'የተጣራ የሥራ ገቢ',
    },
    'carWashVat': {
      AppLanguage.en: 'Car Wash VAT (15%)',
      AppLanguage.om: 'VAT Dhiqannaa Konkolaataa (15%)',
      AppLanguage.am: 'የመኪና እጥበት ቫት (15%)',
    },
    'facilityRent': {
      AppLanguage.en: 'Facility & House Rent',
      AppLanguage.om: 'Kiraa Buufataafi Manaa',
      AppLanguage.am: 'የጣቢያው እና የቤት ኪራይ',
    },
    'facilityRentDesc': {
      AppLanguage.en: 'Station yard, wash bays & office lease',
      AppLanguage.om: 'Kiraa lafa buufataa fi waajjiraa',
      AppLanguage.am: 'የጣቢያው ቦታ፣ የመታጠቢያ ክፍል እና የቢሮ ኪራይ',
    },
    'vatAuditCard': {
      AppLanguage.en: 'Statutory Tax & VAT Audit',
      AppLanguage.om: 'Oodiitii Taaksii & VAT',
      AppLanguage.am: 'ህጋዊ የታክስ እና ቫት ኦዲት',
    },
    'vatSummaryNotice': {
      AppLanguage.en: 'Car wash services are vatable (15%). Carpet, shower, and retail sales are VAT exempted (0%).',
      AppLanguage.om: 'Tajaajilli dhiqannaa konkolaataa VAT (15%) qaba. Afata, dhiqannaa qaamaafi meeshaaleen gurguraa VAT irraa bilisa (0%).',
      AppLanguage.am: 'የመኪና እጥበት አገልግሎቶች 15% ቫት የሚከፈልባቸው ሲሆን፣ ምንጣፍ፣ ሻወር እና ሸቀጦች ሽያጭ ከቫት ነፃ (0%) ናቸው።',
    },
    'exportVatReport': {
      AppLanguage.en: 'Export VAT Declaration',
      AppLanguage.om: 'Waraqaa VAT Baasi',
      AppLanguage.am: 'የቫት ማስታወቂያ አውርድ',
    },
    'taxLiability': {
      AppLanguage.en: 'Tax Liability (Fiduciary)',
      AppLanguage.om: 'Itti Gaafatamummaa Gibiraa',
      AppLanguage.am: 'የታክስ ዕዳ (ለመንግስት የሚከፈል)',
    },
    'departmentalPnl': {
      AppLanguage.en: 'Departmental P&L Breakdown',
      AppLanguage.om: 'Tarree Bu\'aafi Kisaaraa Dameedhaan',
      AppLanguage.am: 'የትርፍና ኪሳራ ዝርዝር በዘርፍ',
    },
    'drawerEmptyHandedOver': {
      AppLanguage.en: 'Drawer 0 ETB • Handed Over',
      AppLanguage.om: 'Saanduqa 0 ETB • Dabarfameera',
      AppLanguage.am: 'ሳጥን 0 ብር • ተላልፏል',
    },
    'cashHandedOverDisabledNotice': {
      AppLanguage.en: 'Cash already handed over. Drawer is empty.',
      AppLanguage.om: 'Qarshiin duraan dabarfameera. Saanduqni duwwaadha.',
      AppLanguage.am: 'ጥሬ ገንዘብ አስቀድሞ ተላልፏል። ሳጥኑ ባዶ ነው።',
    },
    'handedOverViaOtpPrefix': {
      AppLanguage.en: 'Handed Over',
      AppLanguage.om: 'Dabarfameera',
      AppLanguage.am: 'ተላልፏል',
    },
    'expenseAmount': {
      AppLanguage.en: 'Expense Amount (ETB)',
      AppLanguage.om: 'Hamma Baasii (ETB)',
      AppLanguage.am: 'የወጪ መጠን (ብር)',
    },
    'copySms': {
      AppLanguage.en: 'Copy SMS',
      AppLanguage.om: 'SMS Garagalchi',
      AppLanguage.am: 'SMS ቅዳ',
    },
    'smsCopiedClipboard': {
      AppLanguage.en: 'Customer SMS copied to clipboard!',
      AppLanguage.om: 'Ergaan maamilaa gara clipboard garagalfameera!',
      AppLanguage.am: 'የደንበኛ SMS ወደ ክሊፕቦርድ ተቀድቷል!',
    },
    'settledPaidBadge': {
      AppLanguage.en: 'PAID',
      AppLanguage.om: 'KAFFALAMEERA',
      AppLanguage.am: 'ተከፍሏል',
    },
    'phoneOrderBadge': {
      AppLanguage.en: 'Phone',
      AppLanguage.om: 'Bilbila',
      AppLanguage.am: 'ስልክ',
    },
    'carpetTypeBadgeA': {
      AppLanguage.en: 'CARPET A',
      AppLanguage.om: 'KARPEETII A',
      AppLanguage.am: 'ምንጣፍ A',
    },
    'carpetTypeBadgeB': {
      AppLanguage.en: 'CARPET B',
      AppLanguage.om: 'KARPEETII B',
      AppLanguage.am: 'ምንጣፍ B',
    },
    'tipBadgePrefix': {
      AppLanguage.en: 'Tip',
      AppLanguage.om: 'Gumaata',
      AppLanguage.am: 'ቲፕ',
    },
    'bayAndWasherLabel': {
      AppLanguage.en: 'Bay / Washer',
      AppLanguage.om: 'Bakka / Dhiqaa',
      AppLanguage.am: 'ቦታ / አጣቢ',
    },
    'unassignedBay': {
      AppLanguage.en: 'Assign Bay',
      AppLanguage.om: 'Bakka Ramadi',
      AppLanguage.am: 'ቦታ መድብ',
    },
    'busyLabel': {
      AppLanguage.en: 'Busy',
      AppLanguage.om: 'Qabameera',
      AppLanguage.am: 'ተይዟል',
    },
    'activeLabel': {
      AppLanguage.en: 'Active',
      AppLanguage.om: 'Hojii Irra',
      AppLanguage.am: 'በስራ ላይ',
    },
    'commissionShort': {
      AppLanguage.en: 'Washers\' gross pay',
      AppLanguage.om: 'Kaffaltii waliigalaa miciirtootaa',
      AppLanguage.am: 'የአጣቢዎች ጠቅላላ ክፍያ',
    },
    'dutyWorkers': {
      AppLanguage.en: 'Duty',
      AppLanguage.om: 'Hojii Irra',
      AppLanguage.am: 'በስራ ላይ',
    },
    'dailyFinancialReportsTab': {
      AppLanguage.en: 'Shift Logs & Deposits',
      AppLanguage.om: 'Galmee Cufiinsaafi Baankii',
      AppLanguage.am: 'የፈረቃ መዝገብ እና ተቀማጭ',
    },
    'safeCashierModeNotice': {
      AppLanguage.en: 'Safe Mode: Bulk delete disabled for Cashier',
      AppLanguage.om: 'Eegumsa: Haqumsii waliigalaa dhorkameera',
      AppLanguage.am: 'ደህንነት፡ የጅምላ ማጥፊያ ተሰናክሏል',
    },
    'showerRecordedToast': {
      AppLanguage.en: 'Recorded shower entry',
      AppLanguage.om: 'Tajaajilli shaaworii galmaa\'eera',
      AppLanguage.am: 'የሻወር አገልግሎት ተመዝግቧል',
    },
    'viewVoucher': {
      AppLanguage.en: 'View Voucher',
      AppLanguage.om: 'Ragaalee Ilaali',
      AppLanguage.am: 'ደረሰኝ እይ',
    },
    'shiftLockedLabel': {
      AppLanguage.en: 'Shift Locked',
      AppLanguage.om: 'Shiffitiin Cufameera',
      AppLanguage.am: 'ፈረቃ ተቆልፏል',
    },
    'managerTabHandoverClose': {
      AppLanguage.en: 'Money & Closing',
      AppLanguage.om: 'Maallaqa & Cufiinsa',
      AppLanguage.am: 'ገንዘብ እና መዝጊያ',
    },
    'managerTabTeam': {
      AppLanguage.en: 'Team',
      AppLanguage.om: 'Garee',
      AppLanguage.am: 'ቡድን',
    },
    'cashierOtpSubmitPrompt': {
      AppLanguage.en: 'submitted physical cash. Count drawer cash and enter the 4-digit Cashier OTP below:',
      AppLanguage.om: 'maallaqa kaashii dhiheesseera. Maallaqa lakkaa\'iitii koodii OTP lakkoofsa 4 gadi galchi:',
      AppLanguage.am: 'ጥሬ ገንዘብ አስገብቷል። ገንዘቡን ቆጥረው ባለ 4 አሃዝ የOTP ኮድ ከታች ያስገቡ:',
    },
    'enterFourDigitOtpError': {
      AppLanguage.en: 'Please enter the 4-digit Cashier OTP code.',
      AppLanguage.om: 'Maaloo koodii OTP kaasharii lakkoofsa 4 galchaa.',
      AppLanguage.am: 'እባክዎ ባለ 4 አሃዝ የገንዘብ ተቀባይ OTP ኮድ ያስገቡ።',
    },
    'dayShiftHandoverCashLabel': {
      AppLanguage.en: 'Day Shift Carried Cash:',
      AppLanguage.om: 'Maallaqa Shiftii Guyyaa Wal-harkaa:',
      AppLanguage.am: 'ከቀን ፈረቃ የተረከቡት ገንዘብ:',
    },
    'nightShiftNetCashLabel': {
      AppLanguage.en: 'Night Shift Cash Collected:',
      AppLanguage.om: 'Maallaqa Shiftii Halkanii Sassaabame:',
      AppLanguage.am: 'በምሽት ፈረቃ የተሰበሰበ ገንዘብ:',
    },
    'totalCashToAdminLabel': {
      AppLanguage.en: 'Total Physical Cash to Admin:',
      AppLanguage.om: 'Maallaqa Kaashii Waliigalaa Adminiif:',
      AppLanguage.am: 'ለአስተዳዳሪ የሚረከብ ጠቅላላ ጥሬ ገንዘብ:',
    },
    'initiateNightShiftClosing': {
      AppLanguage.en: 'Initiate Night Shift Closing',
      AppLanguage.om: 'Cufiinsa Shiftii Halkanii Jalqabi',
      AppLanguage.am: 'የምሽት ፈረቃ መዝጊያ ጀምር',
    },
    'nightClosingConfirmed': {
      AppLanguage.en: 'Night Closing Confirmed',
      AppLanguage.om: 'Cufiinsi Halkanii Mirkanaa\'eera',
      AppLanguage.am: 'የምሽት ፈረቃ መዝጊያ ተረጋግጧል',
    },
    'nightClosingSubDesc': {
      AppLanguage.en: 'Reconciles night shift cash & washer pool before closing.',
      AppLanguage.om: 'Cufiinsa dura maallaqaafi komishinii shiftii halkanii walitti qaba.',
      AppLanguage.am: 'ከመዝጋቱ በፊት የምሽት ፈረቃ ገንዘብን እና የአጣቢዎችን ኮሚሽን ያስላል።',
    },
    'cashToAdminSuffix': {
      AppLanguage.en: 'cash to Admin',
      AppLanguage.om: 'Adminiif',
      AppLanguage.am: 'ለአስተዳዳሪ',
    },
    'awaitingHandoverLabel': {
      AppLanguage.en: 'No Day Handover Yet',
      AppLanguage.om: 'Wal-Harkaan Guyyaa Hin Jiru',
      AppLanguage.am: 'እስካሁን የቀን ርክክብ አልተደረገም',
    },
    'awaitingHandoverDesc': {
      AppLanguage.en: 'When Cashier submits Day closing via Manager OTP, verification appears above.',
      AppLanguage.om: 'Yeroo kaashariin cufiinsa guyyaa OTP Maanaajaraatiin ergu asirratti mul\'ata.',
      AppLanguage.am: 'ገንዘብ ተቀባዩ የቀን ፈረቃን በስራ አስኪያጅ OTP ሲዘጋ ማረጋገጫው ከላይ ይታያል።',
    },
    'commissionDisburseRequiredTitle': {
      AppLanguage.en: 'Disburse Daily Commissions First',
      AppLanguage.om: 'Koomishinii Guyyaa Dura Kaffali',
      AppLanguage.am: 'በመጀመሪያ የቀን ኮሚሽን ይክፈሉ',
    },
    'commissionDisburseRequiredDesc': {
      AppLanguage.en: 'You must disburse today\'s daily washer commission pool before closing or handing over this shift.',
      AppLanguage.om: 'Shiftii kana cufuun ykn maallaqa wal-harkaa fuuchuun dura koomishinii dhiqxootaa har\'aa kaffaluun dirqama.',
      AppLanguage.am: 'ይህንን ፈረቃ ከመዝጋትዎ ወይም ከማስረከብዎ በፊት የዛሬውን የአጣቢዎች የቀን ኮሚሽን መክፈል የግድ ነው።',
    },
    'goToTeamAndDisburse': {
      AppLanguage.en: 'Go to Team & Disburse',
      AppLanguage.om: 'Gara Garee Deemiitii Kaffali',
      AppLanguage.am: 'ወደ ቡድን ሄደው ይክፈሉ',
    },
    'disburseNowAndUnlockClosing': {
      AppLanguage.en: 'Disburse Pool Now & Unlock Closing',
      AppLanguage.om: 'Amma Kaffaliitii Cufiinsa Bani',
      AppLanguage.am: 'አሁን ከፍለው መዝጊያውን ይክፈቱ',
    },
    'remainingCommissionPool': {
      AppLanguage.en: 'Undisbursed Pool',
      AppLanguage.om: 'Koomishinii Hin Kaffalamin',
      AppLanguage.am: 'ያልተከፈለ ኮሚሽን',
    },
    'enterFourDigitManagerOtpError': {
      AppLanguage.en: 'Please enter the 4-digit Operational Manager OTP code.',
      AppLanguage.om: 'Maaloo koodii OTP Hojii Geggeessaa lakkoofsa 4 galchaa.',
      AppLanguage.am: 'እባክዎ ባለ 4 አሃዝ የኦፕሬሽን ስራ አስኪያጅ OTP ኮድ ያስገቡ።',
    },
    'otpMissingOrCorruptError': {
      AppLanguage.en: 'Handover OTP could not be verified. Ask the sender to regenerate a fresh OTP.',
      AppLanguage.om: 'Koodiin OTP mirkanaa\'uu hin dandeenye. Ergaan koodii haaraa akka uumu gaafadhu.',
      AppLanguage.am: 'የOTP ኮዱን ማረጋገጥ አልተቻለም። ላኪው አዲስ ኮድ እንዲያወጣ ይጠይቁ።',
    },
    'adminTabOverviewCash': {
      AppLanguage.en: 'Overview & Cash',
      AppLanguage.om: 'Cuunfaa & Maallaqa',
      AppLanguage.am: 'አጠቃላይ እና ገንዘብ',
    },
    'adminTabPricingTeam': {
      AppLanguage.en: 'Pricing & Team',
      AppLanguage.om: 'Gatii & Garee',
      AppLanguage.am: 'ዋጋ እና ቡድን',
    },
    'adminTabCustomersAds': {
      AppLanguage.en: 'Customers & Ads',
      AppLanguage.om: 'Maamila & Beeksisa',
      AppLanguage.am: 'ደንበኞች እና ማስታወቂያ',
    },
    'superAdminRoleBadge': {
      AppLanguage.en: 'SUPER ADMIN',
      AppLanguage.om: 'SUPPER ADMINII',
      AppLanguage.am: 'ዋና አስተዳዳሪ',
    },
    'secondaryAdminRoleBadge': {
      AppLanguage.en: 'SECONDARY ADMIN',
      AppLanguage.om: 'ADMINII LAMAFFAA',
      AppLanguage.am: 'ሁለተኛ አስተዳዳሪ',
    },
    'filterByDate': {
      AppLanguage.en: 'Filter by Date',
      AppLanguage.om: 'Guyyaadhaan Filadhu',
      AppLanguage.am: 'በቀን ይምረጡ',
    },
    'executiveMetricsTitle': {
      AppLanguage.en: 'Executive Real-Time Metrics',
      AppLanguage.om: 'Raawwii Hojii Kallattii',
      AppLanguage.am: 'ቀጥታ የስራ አፈጻጸም',
    },
    'netMarginLabel': {
      AppLanguage.en: 'Net Margin',
      AppLanguage.om: 'Bu\'aa Qulqulluu',
      AppLanguage.am: 'የተጣራ ትርፍ %',
    },
    'digitalVsCashLabel': {
      AppLanguage.en: 'Digital Transfers vs Cash',
      AppLanguage.om: 'Dijitaala vs Kaashii',
      AppLanguage.am: 'ዲጂታል እና ጥሬ ገንዘብ',
    },
    'washerCrewAttendanceLabel': {
      AppLanguage.en: 'Washer Crew Attendance',
      AppLanguage.om: 'Hirmaannaa Dhiqxootaa',
      AppLanguage.am: 'የአጣቢዎች መገኘት',
    },
    'onDutyCountLabel': {
      AppLanguage.en: 'On Duty',
      AppLanguage.om: 'Hojii Irra',
      AppLanguage.am: 'በስራ ላይ',
    },
    'totalWashersLabel': {
      AppLanguage.en: 'total washers',
      AppLanguage.om: 'dhiqxoota waliigalaa',
      AppLanguage.am: 'ጠቅላላ አጣቢዎች',
    },
    'teamPoolLabel': {
      AppLanguage.en: 'team pool',
      AppLanguage.om: 'kuufama garee',
      AppLanguage.am: 'የቡድን ኮሚሽን',
    },
    'pnlStatementTitle': {
      AppLanguage.en: 'Financial Statement (P&L)',
      AppLanguage.om: 'Gabaasa Bu\'aa fi Kasaaraa (P&L)',
      AppLanguage.am: 'የትርፍ እና ኪሳራ መግለጫ (P&L)',
    },
    'pnlStatementSub': {
      AppLanguage.en: 'Gross revenue, commission COGS, supplies & petty cash OpEx',
      AppLanguage.om: 'Galii waliigalaa, koomishinii, meeshaalee fi baasii xixiqqaa',
      AppLanguage.am: 'ጠቅላላ ገቢ፣ ኮሚሽን፣ የፍጆታ እቃዎች እና ጥቃቅን ወጪ',
    },
    'profitableBadge': {
      AppLanguage.en: 'PROFITABLE',
      AppLanguage.om: 'BU\'AA QABA',
      AppLanguage.am: 'ትርፋማ',
    },
    'deficitBadge': {
      AppLanguage.en: 'DEFICIT',
      AppLanguage.om: 'HIR\'INA',
      AppLanguage.am: 'ጉድለት',
    },
    'grossRevenueRow': {
      AppLanguage.en: 'I. Gross Station Revenue',
      AppLanguage.om: 'I. Galii Buufataa Waliigalaa',
      AppLanguage.am: 'I. ጠቅላላ የጣቢያው ገቢ',
    },
    'cogsRow': {
      AppLanguage.en: 'II. Cost of Goods Sold (COGS)',
      AppLanguage.om: 'II. Baasii Tajaajilaa (COGS)',
      AppLanguage.am: 'II. የአገልግሎት ወጪ (COGS)',
    },
    'washerCommissionSub': {
      AppLanguage.en: 'Washers\' gross pay',
      AppLanguage.om: 'Kaffaltii waliigalaa miciirtootaa',
      AppLanguage.am: 'የአጣቢዎች ጠቅላላ ክፍያ',
    },
    'consumablesSub': {
      AppLanguage.en: 'Consumables Used & Soap Restocks',
      AppLanguage.om: 'Saamunaa fi Meeshaalee Fayyadaman',
      AppLanguage.am: 'የተጠቀሙ ፍጆታ ዕቃዎች እና ሳሙና',
    },
    'grossOperatingProfitRow': {
      AppLanguage.en: 'Gross Operating Profit',
      AppLanguage.om: 'Bu\'aa Hojii Waliigalaa',
      AppLanguage.am: 'ጠቅላላ የስራ ትርፍ',
    },
    'opexRow': {
      AppLanguage.en: 'III. Operating Expenses (OpEx)',
      AppLanguage.om: 'III. Baasii Hojii Guyyaa (OpEx)',
      AppLanguage.am: 'III. የስራ ማስኬጃ ወጪ (OpEx)',
    },
    'pettyCashOpexSub': {
      AppLanguage.en: 'Petty Cash Emergency Spends',
      AppLanguage.om: 'Baasii Kaashii Hatattamaa',
      AppLanguage.am: 'ጥቃቅን የአስቸኳይ ወጪዎች',
    },
    'netOperatingProfitRow': {
      AppLanguage.en: 'Net Operating Profit (EBITDA)',
      AppLanguage.om: 'Bu\'aa Qulqulluu (EBITDA)',
      AppLanguage.am: 'የተጣራ የስራ ትርፍ (EBITDA)',
    },
    'salaryReserveRow': {
      AppLanguage.en: 'IV. Guaranteed Base Salaries Reserve',
      AppLanguage.om: 'IV. Mindaa Bu\'uuraa Ji\'aa',
      AppLanguage.am: 'IV. የወር መሰረታዊ ደሞዝ መጠባበቂያ',
    },
    'netRetainedProfitRow': {
      AppLanguage.en: 'Net Retained Cash Profit',
      AppLanguage.om: 'Bu\'aa Kaashii Qulqulluu Hafe',
      AppLanguage.am: 'የተጣራ የተረፈ ትርፍ',
    },
    'statementPnlTab': {
      AppLanguage.en: 'P&L Statement',
      AppLanguage.om: 'Bu\'aa fi Kasaaraa',
      AppLanguage.am: 'የትርፍ እና ኪሳራ',
    },
    'statementBalanceSheetTab': {
      AppLanguage.en: 'Balance Sheet',
      AppLanguage.om: 'Qabeenya fi Idhaa',
      AppLanguage.am: 'የሃብት እና እዳ',
    },
    'statementCashFlowTab': {
      AppLanguage.en: 'Cash Flow',
      AppLanguage.om: 'Yaatuu Maallaqaa',
      AppLanguage.am: 'የጥሬ ገንዘብ ፍሰት',
    },
    'statementReconciliationTab': {
      AppLanguage.en: 'Chemical Audit',
      AppLanguage.om: 'Walsimsiisa Saamunaa',
      AppLanguage.am: 'የሳሙና ኦዲት',
    },
    'balanceSheetTitle': {
      AppLanguage.en: 'Balance Sheet (Statement of Financial Position)',
      AppLanguage.om: 'Gabaasa Qabeenyaa fi Idhaa (Balance Sheet)',
      AppLanguage.am: 'የሃብት እና ዕዳ መግለጫ (ሚዛን ሉህ)',
    },
    'balanceSheetSub': {
      AppLanguage.en: 'Current & Fixed Assets, Liabilities and Retained Equity',
      AppLanguage.om: 'Qabeenya, Idhaa fi Kaappitaala',
      AppLanguage.am: 'ወቅታዊ እና ቋሚ ሃብቶች፣ እዳዎች እና የተጣራ ካፒታል',
    },
    'assetsHeader': {
      AppLanguage.en: '1. TOTAL ASSETS',
      AppLanguage.om: '1. QABEENYA WALIIGALAA',
      AppLanguage.am: '1. ጠቅላላ ሃብት',
    },
    'currentAssets': {
      AppLanguage.en: 'Current Assets (Liquid)',
      AppLanguage.om: 'Qabeenya Socho\'aa',
      AppLanguage.am: 'ወቅታዊ (ፈሳሽ) ሃብቶች',
    },
    'cashInRegister': {
      AppLanguage.en: 'Cash on Hand (Drawer & Safe)',
      AppLanguage.om: 'Kaashii Harka Irraa',
      AppLanguage.am: 'በእጅ ያለ ጥሬ ገንዘብ',
    },
    'bankAndDigital': {
      AppLanguage.en: 'Bank & Mobile Money (Telebirr/CBE)',
      AppLanguage.om: 'Baankii fi Moobaayilii',
      AppLanguage.am: 'የባንክ እና የቴሌብር ሂሳብ',
    },
    'inventoryAsset': {
      AppLanguage.en: 'Consumables & Soap Inventory',
      AppLanguage.om: 'Kuusa Saamunaa fi Meeshaalee',
      AppLanguage.am: 'የሳሙና እና ኬሚካል ክምችት',
    },
    'nonCurrentAssets': {
      AppLanguage.en: 'Fixed Assets (Machinery & Gear)',
      AppLanguage.om: 'Qabeenya Dhaabbataa (Maashinoota)',
      AppLanguage.am: 'ቋሚ ሃብቶች (ማሽኖች እና መሳሪያዎች)',
    },
    'grossFixedAssets': {
      AppLanguage.en: 'Gross Machinery & Station Equipment',
      AppLanguage.om: 'Gatii Maashinootaa Waliigalaa',
      AppLanguage.am: 'ጠቅላላ የማሽነሪ እና የጣቢያ ዋጋ',
    },
    'accumulatedDepr': {
      AppLanguage.en: 'Less: Accumulated Depreciation',
      AppLanguage.om: 'Hir\'ifama: Dulloma Maashinaa',
      AppLanguage.am: 'ሲቀነስ፡ የተጠራቀመ እርጅና (ዴፕሪሴሽን)',
    },
    'netFixedAssets': {
      AppLanguage.en: 'Net Plant & Equipment',
      AppLanguage.om: 'Qabeenya Dhaabbataa Qulqulluu',
      AppLanguage.am: 'የተጣራ ቋሚ ሃብት',
    },
    'liabilitiesHeader': {
      AppLanguage.en: '2. LIABILITIES (OBLIGATIONS)',
      AppLanguage.om: '2. IDHAA WALIIGALAA',
      AppLanguage.am: '2. እዳዎች እና ግዴታዎች',
    },
    'currentLiabilities': {
      AppLanguage.en: 'Current Operating Liabilities',
      AppLanguage.om: 'Idhaa Yeroo Gabaabaa',
      AppLanguage.am: 'የአጭር ጊዜ እዳዎች',
    },
    'commissionsPayable': {
      AppLanguage.en: 'Washer Commissions Payable',
      AppLanguage.om: 'Koomishinii Dhiqxootaa Kan Kaffalamu',
      AppLanguage.am: 'የሚከፈል የአጣቢዎች ኮሚሽን',
    },
    'facilityRentPayable': {
      AppLanguage.en: 'Accrued Facility Rent Payable',
      AppLanguage.om: 'Kiraa Gamoo Kan Kaffalamu',
      AppLanguage.am: 'የጣቢያው የቤት ኪራይ እዳ',
    },
    'vatPayable': {
      AppLanguage.en: 'VAT Payable (15% Car Wash Tax)',
      AppLanguage.om: 'Taaksii VAT (15% Kan Mootummaa)',
      AppLanguage.am: 'የሚከፈል የተጨማሪ እሴት ታክስ (15% ቫት)',
    },
    'salariesPayable': {
      AppLanguage.en: 'Accrued Staff Wages Payable',
      AppLanguage.om: 'Mindaa Hojjattootaa Kan Kaffalamu',
      AppLanguage.am: 'የሚከፈል የሰራተኞች ደሞዝ',
    },
    'equityHeader': {
      AppLanguage.en: '3. OWNER\'S EQUITY',
      AppLanguage.om: '3. KAAPPITAALA ABBAA QABEENYAA',
      AppLanguage.am: '3. የባለቤቱ የተጣራ ካፒታል',
    },
    'initialCapital': {
      AppLanguage.en: 'Station Startup Capital',
      AppLanguage.om: 'Kaappitaala Jalqabaa',
      AppLanguage.am: 'የመጀመሪያ መነሻ ካፒታል',
    },
    'retainedEarnings': {
      AppLanguage.en: 'Retained Earnings (Cumulative Net Profit)',
      AppLanguage.om: 'Bu\'aa Kuufame (Retained Earnings)',
      AppLanguage.am: 'የተጠራቀመ የተጣራ ትርፍ',
    },
    'totalEquity': {
      AppLanguage.en: 'Total Owner Equity',
      AppLanguage.om: 'Kaappitaala Waliigalaa',
      AppLanguage.am: 'ጠቅላላ የባለቤቱ ካፒታል',
    },
    'balancedAccountingEquation': {
      AppLanguage.en: 'BALANCED: Assets = Liabilities + Equity',
      AppLanguage.om: 'MIZANAWA: Qabeenya = Idhaa + Kaappitaala',
      AppLanguage.am: 'የተመጣጠነ፡ ሃብት = እዳ + ካፒታል',
    },
    'cashFlowTitle': {
      AppLanguage.en: 'Cash Flow Statement',
      AppLanguage.om: 'Gabaasa Yaatuu Maallaqaa (Cash Flow)',
      AppLanguage.am: 'የጥሬ ገንዘብ ፍሰት መግለጫ (ካሽ ፍሎው)',
    },
    'cashFlowSub': {
      AppLanguage.en: 'Inflows & outflows: Operations, Investing & Financing',
      AppLanguage.om: 'Seensa fi Baasii Maallaqaa',
      AppLanguage.am: 'የገቢ እና ወጪ ጥሬ ገንዘብ እንቅስቃሴ',
    },
    'cfoHeader': {
      AppLanguage.en: 'Operating Activities (CFO)',
      AppLanguage.om: 'Hojiiwwan Bu\'uuraa (CFO)',
      AppLanguage.am: 'የስራ ማስኬጃ እንቅስቃሴዎች (CFO)',
    },
    'cashFromCarWash': {
      AppLanguage.en: 'Cash Receipts from Car Washes',
      AppLanguage.om: 'Galii Kaashii Dhiqa Konkolaataa',
      AppLanguage.am: 'ከመኪና እጥበት የተሰበሰበ ጥሬ ገንዘብ',
    },
    'cashFromCarpet': {
      AppLanguage.en: 'Cash Receipts from Carpet Cleanings',
      AppLanguage.om: 'Galii Kaashii Dhiqa Afataa',
      AppLanguage.am: 'ከምንጣፍ እጥበት የተሰበሰበ ጥሬ ገንዘብ',
    },
    'cashFromShower': {
      AppLanguage.en: 'Cash Receipts from Shower Services',
      AppLanguage.om: 'Galii Kaashii Shaworii',
      AppLanguage.am: 'ከሻወር አገልግሎት የተሰበሰበ ጥሬ ገንዘብ',
    },
    'digitalCollections': {
      AppLanguage.en: 'Digital Inflows (Telebirr & CBE)',
      AppLanguage.om: 'Galii Moobaayilii (Telebirr/CBE)',
      AppLanguage.am: 'የዲጂታል ገቢዎች (ቴሌብር እና ንግድ ባንክ)',
    },
    'outflowSupplies': {
      AppLanguage.en: 'Cash Paid for Soaps & Restocks',
      AppLanguage.om: 'Kaffaltii Saamunaa fi Bittaa',
      AppLanguage.am: 'ለሳሙና እና ኬሚካል ግዢ የተከፈለ',
    },
    'outflowCommissions': {
      AppLanguage.en: 'Cash Paid for Washer Commissions',
      AppLanguage.om: 'Kaffaltii Koomishinii Dhiqxootaa',
      AppLanguage.am: 'ለአጣቢዎች ኮሚሽን የተከፈለ',
    },
    'outflowPettyCash': {
      AppLanguage.en: 'Cash Paid for Station Petty Expenses',
      AppLanguage.om: 'Kaffaltii Baasii Xixiqqaa Buufataa',
      AppLanguage.am: 'ለጣቢያው ጥቃቅን ወጪዎች የተከፈለ',
    },
    'outflowRent': {
      AppLanguage.en: 'Cash Paid for Facility Rent',
      AppLanguage.om: 'Kaffaltii Kiraa Gamoo',
      AppLanguage.am: 'ለጣቢያው የቤት ኪራይ የተከፈለ',
    },
    'netCfo': {
      AppLanguage.en: 'Net Cash from Operating Activities',
      AppLanguage.om: 'Yaatuu Maallaqa Hojii Qulqulluu',
      AppLanguage.am: 'የተጣራ የስራ እንቅስቃሴ የገንዘብ ፍሰት',
    },
    'cfiHeader': {
      AppLanguage.en: 'Investing Activities (CFI)',
      AppLanguage.om: 'Sochii Invastimantii (CFI)',
      AppLanguage.am: 'የኢንቨስትመንት እንቅስቃሴዎች (CFI)',
    },
    'capexEquipment': {
      AppLanguage.en: 'Machinery & Equipment Capital Outlay',
      AppLanguage.om: 'Bittaa fi Haaromsa Maashinaa',
      AppLanguage.am: 'ለማሽኖች እና መሳሪያዎች ግዢ የወጣ',
    },
    'netCfi': {
      AppLanguage.en: 'Net Cash Used in Investing Activities',
      AppLanguage.om: 'Maallaqa Invastimantiif Oole',
      AppLanguage.am: 'ለኢንቨስትመንት የዋለ የተጣራ ገንዘብ',
    },
    'cffHeader': {
      AppLanguage.en: 'Financing Activities (CFF)',
      AppLanguage.om: 'Sochii Faayinaansii (CFF)',
      AppLanguage.am: 'የፋይናንስ እንቅስቃሴዎች (CFF)',
    },
    'ownerDrawings': {
      AppLanguage.en: 'Owner Capital Drawings / Distributions',
      AppLanguage.om: 'Baasii Abbaa Qabeenyaa',
      AppLanguage.am: 'የባለቤቱ የትርፍ ድርሻ ወጪ',
    },
    'netCff': {
      AppLanguage.en: 'Net Cash from Financing Activities',
      AppLanguage.om: 'Maallaqa Faayinaansii Qulqulluu',
      AppLanguage.am: 'የተጣራ የፋይናንስ እንቅስቃሴ ገንዘብ',
    },
    'netChangeInCash': {
      AppLanguage.en: 'Net Change in Cash',
      AppLanguage.om: 'Jijjiirama Maallaqaa Qulqulluu',
      AppLanguage.am: 'የተጣራ የገንዘብ ለውጥ',
    },
    'openingCash': {
      AppLanguage.en: 'Cash at Beginning of Period',
      AppLanguage.om: 'Maallaqa Jalqaba Yeroo',
      AppLanguage.am: 'የመጀመሪያ የጥሬ ገንዘብ መነሻ',
    },
    'closingCash': {
      AppLanguage.en: 'Cash & Cash Equivalents at End of Period',
      AppLanguage.om: 'Maallaqa Dhuma Yeroo',
      AppLanguage.am: 'የመጨረሻ የጥሬ ገንዘብ መጠን',
    },
    'reconciliationTitle': {
      AppLanguage.en: 'Storekeeper vs Cashier Reconciliation',
      AppLanguage.om: 'Walsimsiisa Kuusaa fi Dhiqxootaa',
      AppLanguage.am: 'የእቃ ግምጃ ቤት እና የካሸር እጥበት ማስታረቂያ',
    },
    'reconciliationSub': {
      AppLanguage.en: 'Chemical issue logs compared to cars washed',
      AppLanguage.om: 'Saamunaa bahe fi konkolaataa dhiqame',
      AppLanguage.am: 'የወጣው ሳሙና እና የታጠበው መኪና ብዛት ንጽጽር',
    },
    'carsWashedCount': {
      AppLanguage.en: 'Cars Washed Count',
      AppLanguage.om: 'Baay\'ina Konkolaataa Dhiqame',
      AppLanguage.am: 'የታጠቡ መኪኖች ብዛት',
    },
    'carpetsWashedCount': {
      AppLanguage.en: 'Carpets Cleaned Count',
      AppLanguage.om: 'Baay\'ina Afata Dhiqame',
      AppLanguage.am: 'የታጠቡ ምንጣፎች ብዛት',
    },
    'expectedChemical': {
      AppLanguage.en: 'Theoretical Expected Usage',
      AppLanguage.om: 'Hamma Fayyadama Tilmaamame',
      AppLanguage.am: 'የሚጠበቅ የኬሚካል ፍጆታ',
    },
    'actualIssued': {
      AppLanguage.en: 'Actual Storekeeper Issues',
      AppLanguage.om: 'Hamma Kuusaa Irraa Bahe',
      AppLanguage.am: 'በእርግጥ ከግምጃ ቤት የወጣ',
    },
    'varianceLabel': {
      AppLanguage.en: 'Variance (Discrepancy)',
      AppLanguage.om: 'Garaagarummaa (Hir\'ina/Dabalata)',
      AppLanguage.am: 'ልዩነት (ብክነት/ጉድለት)',
    },
    'optimalUsage': {
      AppLanguage.en: 'Optimal Usage (Efficient)',
      AppLanguage.om: 'Fayyadama Qusatamaa',
      AppLanguage.am: 'ተገቢ እና ቆጣቢ አጠቃቀም',
    },
    'moderateWaste': {
      AppLanguage.en: 'Moderate Waste / Overfoaming',
      AppLanguage.om: 'Qisaasama Giddu-galeessaa',
      AppLanguage.am: 'መጠነኛ ብክነት / ከመጠን ያለፈ ሳሙና',
    },
    'highLeakage': {
      AppLanguage.en: 'High Discrepancy / Audit Required',
      AppLanguage.om: 'Garaagarummaa Guddaa / Qorannoo',
      AppLanguage.am: 'ከፍተኛ ልዩነት / ኦዲት ያስፈልገዋል',
    },
    'dilutedUsage': {
      AppLanguage.en: 'Diluted Usage / Under-foaming',
      AppLanguage.om: 'Fayyadama Bishaaniin Xiqqaate',
      AppLanguage.am: 'የቀጠነ ውህድ / ዝቅተኛ ሳሙና',
    },
    'washHistoryAuditDesc': {
      AppLanguage.en: 'Audit paid washes & receipts by date',
      AppLanguage.om: 'Seenaa dhiqannaa kaffalamee sakatta\'i',
      AppLanguage.am: 'የተከፈሉ እጥበቶችን እና ደረሰኞችን ይመልከቱ',
    },
    'financialReportsAuditDesc': {
      AppLanguage.en: 'Shift closings, bank deposits & cash drawer',
      AppLanguage.om: 'Cufiinsa shiftii, baankii fi kaashii',
      AppLanguage.am: 'የፈረቃ መዝጊያ፣ የባንክ ገቢ እና የገንዘብ ሪፖርት',
    },
    'editTariffsInventorySub': {
      AppLanguage.en: 'Car & carpet tariffs, consumables & equipment',
      AppLanguage.om: 'Gatii konkolaataa fi kaarpeetii, meeshaalee',
      AppLanguage.am: 'የመኪና እና ምንጣፍ ዋጋ፣ ዕቃዎች እና መሳሪያ',
    },
    'dailyTodayFilter': {
      AppLanguage.en: 'Daily Today',
      AppLanguage.om: 'Har\'a',
      AppLanguage.am: 'የዛሬ ቀን',
    },
    'weeklyReportFilter': {
      AppLanguage.en: 'Weekly Report',
      AppLanguage.om: 'Torbanii',
      AppLanguage.am: 'ሳምንታዊ ሪፖርት',
    },
    'periodReportFilter': {
      AppLanguage.en: 'Selected Period',
      AppLanguage.om: 'Yeroo Filatame',
      AppLanguage.am: 'የተመረጠ ጊዜ',
    },
    'pendingDayOtpBadge': {
      AppLanguage.en: 'PENDING CASHIER OTP',
      AppLanguage.om: 'OTP KAASHARII EEGAA JIRA',
      AppLanguage.am: 'የገንዘብ ተቀባይ OTP በመጠባበቅ ላይ',
    },
    'reconciledBadge': {
      AppLanguage.en: 'RECONCILED',
      AppLanguage.om: 'MIRKANAA\'EERA',
      AppLanguage.am: 'ተረጋግጧል',
    },
    'dayShiftActiveBadge': {
      AppLanguage.en: 'DAY SHIFT ACTIVE',
      AppLanguage.om: 'SHIFTIIN GUYYAA HOJII IRRA',
      AppLanguage.am: 'የቀን ፈረቃ ንቁ ነው',
    },
    'pendingVaultSealBadge': {
      AppLanguage.en: 'PENDING VAULT SEAL',
      AppLanguage.om: 'KAAZINAAN EEGAMA',
      AppLanguage.am: 'ካዝና ማረጋገጫ በመጠባበቅ ላይ',
    },
    'sealedInVaultBadge': {
      AppLanguage.en: 'SEALED IN VAULT',
      AppLanguage.om: 'KAAZINATTI MIRKANAA\'E',
      AppLanguage.am: 'በካዝና ተዘግቷል',
    },
    'nightShiftActiveBadge': {
      AppLanguage.en: 'NIGHT SHIFT ACTIVE',
      AppLanguage.om: 'SHIFTIIN HALKANII HOJII IRRA',
      AppLanguage.am: 'የምሽት ፈረቃ ንቁ ነው',
    },
    'secondaryApprovalsAwaiting': {
      AppLanguage.en: 'Secondary Admin Action(s) Awaiting Approval',
      AppLanguage.om: 'Gochaa Adminii Lammaffaa Mirkaneessa Eegu',
      AppLanguage.am: 'ማረጋገጫ የሚጠብቁ የሁለተኛ አስተዳዳሪ ተግባራት',
    },
    'submittedForSuperApproval': {
      AppLanguage.en: 'Action(s) Submitted for Super Admin Approval',
      AppLanguage.om: 'Gochaa Mirkaneessa Supper Adminiif Ergame',
      AppLanguage.am: 'ለዋና አስተዳዳሪ ማረጋገጫ የቀረቡ ተግባራት',
    },
    'approveAction': {
      AppLanguage.en: 'Approve',
      AppLanguage.om: 'Mirkaneessi',
      AppLanguage.am: 'አጽድቅ',
    },
    'rejectAction': {
      AppLanguage.en: 'Reject',
      AppLanguage.om: 'Kuffisi',
      AppLanguage.am: 'ውድቅ አድርግ',
    },
    'pendingReviewBadge': {
      AppLanguage.en: 'Pending Review',
      AppLanguage.om: 'Sakatta\'ama Eegaa Jira',
      AppLanguage.am: 'ግምገማ በመጠባበቅ ላይ',
    },
    'smsAndHotlineTitle': {
      AppLanguage.en: 'Customer Hotline & Cashier SMS',
      AppLanguage.om: 'Bilbila Maamilaafi SMS Kaasharii',
      AppLanguage.am: 'የደንበኞች ስልክ እና የገንዘብ ተቀባይ SMS',
    },
    'hotlineBookingLabel': {
      AppLanguage.en: 'Customer Hotline Booking Number',
      AppLanguage.om: 'Lakkoofsa Bilbila Ajaja Maamilaa',
      AppLanguage.am: 'የደንበኞች የስልክ ማዘዣ ቁጥር',
    },
    'cashierSmsPhoneLabel': {
      AppLanguage.en: 'Cashier SMS Phone Number',
      AppLanguage.om: 'Lakkoofsa Bilbila SMS Kaasharii',
      AppLanguage.am: 'የገንዘብ ተቀባይ SMS ስልክ ቁጥር',
    },
    'updateAction': {
      AppLanguage.en: 'Update',
      AppLanguage.om: 'Haaromsi',
      AppLanguage.am: 'አዘምን',
    },
    'tiktokReelsCardTitle': {
      AppLanguage.en: 'Welcome Screen TikTok Reels',
      AppLanguage.om: 'Viidiyoo TikTok Fuula Jalqabaa',
      AppLanguage.am: 'የመግቢያ ገጽ የTikTok ማስታወቂያዎች',
    },
    'manageReelsBtn': {
      AppLanguage.en: 'Manage Reels',
      AppLanguage.om: 'Viidiyoowwan Bulchi',
      AppLanguage.am: 'ቪዲዮዎችን ያስተዳድሩ',
    },
    'reelsActiveSuffix': {
      AppLanguage.en: 'reels active',
      AppLanguage.om: 'viidiyoowwan hojii irra',
      AppLanguage.am: 'ንቁ ቪዲዮዎች',
    },
    'cashierFilterOnlineBookers': {
      AppLanguage.en: 'Online Bookers',
      AppLanguage.om: 'Ajaja Intarneetaa',
      AppLanguage.am: 'በኦንላይን ያዘዙ',
    },
    'onlineBookingBadge': {
      AppLanguage.en: 'ONLINE BOOKER',
      AppLanguage.om: 'AJAJA INTARNEETAA',
      AppLanguage.am: 'የኦንላይን ትዕዛዝ',
    },
    'approveAndArrivedAction': {
      AppLanguage.en: 'Approve & Arrived at Station',
      AppLanguage.om: 'Mirkaneessiitii Buufata Gahe',
      AppLanguage.am: 'አጽድቅ እና ጣቢያ ደርሷል',
    },
    'postponeNextDayAction': {
      AppLanguage.en: 'Postpone to Next Day',
      AppLanguage.om: 'Guyyaa Itti Aanutti Dabarsi',
      AppLanguage.am: 'ለሚቀጥለው ቀን አዛውር',
    },
    'postponedCarryOverBadge': {
      AppLanguage.en: 'POSTPONED CARRY-OVER',
      AppLanguage.om: 'BORUUTTI DARBE',
      AppLanguage.am: 'ለነገ የተዛወረ',
    },
    'prepaidFinishWashBadge': {
      AppLanguage.en: 'PAID — FINISH & DELIVER',
      AppLanguage.om: 'KAFFALAMEERA — XUMURIITII KENNI',
      AppLanguage.am: 'ተከፍሏል — አጥበህ አስረክብ',
    },
    'postponeDialogTitle': {
      AppLanguage.en: 'Postpone Wash to Next Day',
      AppLanguage.om: 'Dhiqannaa Boruutti Dabarsi',
      AppLanguage.am: 'እጥበቱን ለሚቀጥለው ቀን አዛውር',
    },
    'postponeDialogDesc': {
      AppLanguage.en: 'Keep this arrived vehicle active for tomorrow\'s queue and log the reason for Accountant & Admin audit.',
      AppLanguage.om: 'Konkolaataan dhufe kun dabaree dhiqaa boruutiif akka turuu fi sababni isaa oodiitiif akka galmaa\'u godhi.',
      AppLanguage.am: 'የደረሰው ተሽከርካሪ ለነገው ተራ እንዲቆይ እና ምክንያቱ ለሂሳብና ለአስተዳዳሪ ኦዲት እንዲመዘገብ ያድርጉ።',
    },
    'postponeReasonHint': {
      AppLanguage.en: 'e.g. Customer pickup tomorrow morning',
      AppLanguage.om: 'fkn. Maamilli ganama boruu fudhata',
      AppLanguage.am: 'ለምሳሌ፡ ደንበኛው ነገ ጠዋት ይረከባል',
    },
    'postponedSuccessMsg': {
      AppLanguage.en: 'Vehicle carried over to next day queue & logged for audit.',
      AppLanguage.om: 'Konkolaataan gara boruutti dabarfamee oodiitidhaaf galmaa\'eera.',
      AppLanguage.am: 'ተሽከርካሪው ወደ ቀጣዩ ቀን ተዛውሮ ለኦዲት ተመዝግቧል።',
    },
    'openVehiclesHandoverTitle': {
      AppLanguage.en: 'Active Vehicles Continuing to Next Shift',
      AppLanguage.om: 'Konkolaattota Shiftii Itti Aanutti Darban',
      AppLanguage.am: 'ወደ ቀጣዩ ፈረቃ የሚቀጥሉ ተሽከርካሪዎች',
    },
    'openVehiclesHandoverDesc': {
      AppLanguage.en: 'Arrived vehicles still in bays or queue continue automatically to the next shift.',
      AppLanguage.om: 'Konkolaattonni buufata gahanii hin xumuramin gara shiftii itti aanuutti ofumaan itti fufu.',
      AppLanguage.am: 'ጣቢያ የደረሱና ያልተጠናቀቁ ተሽከርካሪዎች በራስ-ሰር ወደ ቀጣዩ ፈረቃ ይቀጥላሉ።',
    },
    'autoClearNoShowsNotice': {
      AppLanguage.en: 'Unarrived online booking(s) will be automatically removed from the queue upon closing.',
      AppLanguage.om: 'Ajajni intarneetaa hin dhufne yeroo cufiinsaa ofumaan hiriira keessaa ni haqamu.',
      AppLanguage.am: 'ያልመጡ የኦንላይን ትዕዛዞች ሲዘጋ በራስ-ሰር ከሰልፉ ይሰረዛሉ።',
    },
    'unarrivedNoShowsClearedLabel': {
      AppLanguage.en: 'Online no-shows cleared',
      AppLanguage.om: 'Ajaja hin dhufne haqaman',
      AppLanguage.am: 'ያልመጡ የተሰረዙ ትዕዛዞች',
    },
    'carryOverAuditTitle': {
      AppLanguage.en: 'Carry-Over & Postponed Vehicles Audit',
      AppLanguage.om: 'Oodiitii Konkolaattota Boruutti Darban',
      AppLanguage.am: 'ወደ ቀጣይ ቀን የተዛወሩ ተሽከርካሪዎች ኦዲት',
    },
    'carryOverAuditSub': {
      AppLanguage.en: 'Open, postponed & prepaid pending washes across shifts',
      AppLanguage.om: 'Dhiqannaa hin xumuramin ykn boruutti darban',
      AppLanguage.am: 'ያልተጠናቀቁ እና ለነገ የተዛወሩ እጥበቶች',
    },
    'noCarryOverVehicles': {
      AppLanguage.en: 'No postponed or overdue carry-over vehicles pending.',
      AppLanguage.om: 'Konkolaataan hin xumuramin ykn boruutti darbe hin jiru.',
      AppLanguage.am: 'ምንም ያልተጠናቀቀ ወይም የተዛወረ ተሽከርካሪ የለም።',
    },
    'stepApprovedDesc': {
      AppLanguage.en: 'Booking approved — drive in to the station when ready to start.',
      AppLanguage.om: 'Ajajni mirkanaa\'eera — yeroo dhuftan buufatatti mirkaneessaa.',
      AppLanguage.am: 'ቦታዎ ጸድቋል — ወደ ጣቢያው ሲመጡ መድረስዎን ያረጋግጡ።',
    },
    'stepArrivedDesc': {
      AppLanguage.en: 'Cashier confirmed your arrival at station.',
      AppLanguage.om: 'Qabaan qarshii buufata gahuu keessan mirkaneesseera.',
      AppLanguage.am: 'ገንዘብ ተቀባዩ ጣቢያ መድረስዎን አረጋግጧል።',
    },
    'handoverToOpManagerAction': {
      AppLanguage.en: 'Handover to Operational Manager',
      AppLanguage.om: 'Hogganaa Hojiitti Kenni',
      AppLanguage.am: 'ለኦፕሬሽን ማናጀር አስረክብ',
    },
    'handedOverToManagerBadge': {
      AppLanguage.en: 'HANDED TO OP. MANAGER',
      AppLanguage.om: 'HOGGANAA HOJIITTI KENNAME',
      AppLanguage.am: 'ለኦፕሬሽን ማናጀር የተረከበ',
    },
    'fromDayCashierBadge': {
      AppLanguage.en: 'FROM DAY CASHIER',
      AppLanguage.om: 'KAASHIYARA GUYAA IRRAA',
      AppLanguage.am: 'ከቀን ካሸር የመጣ',
    },
    'postponedByManagerBadge': {
      AppLanguage.en: 'POSTPONED BY OP. MANAGER',
      AppLanguage.om: 'HOGGANAA HOJIIN BORUUTTI DARBE',
      AppLanguage.am: 'በኦፕሬሽን ማናጀር ለነገ የተዛወረ',
    },
    'handoverDialogTitle': {
      AppLanguage.en: 'Handover to Operational Manager',
      AppLanguage.om: 'Hogganaa Hojiitti Dabarsi',
      AppLanguage.am: 'ለኦፕሬሽን ማናጀር ማስረከብ',
    },
    'handoverDialogDesc': {
      AppLanguage.en: 'Keep this vehicle active for Night Shift continuation under the Operational Manager. Current wash stage, bay & payment status stay preserved.',
      AppLanguage.om: 'Konkolaataan kun shiftii halkaniitti hogganaa hojiitiin akka itti fufu godhi. Sadarkaan dhiqannaa, booxinii fi haalli kaffaltii ni eegama.',
      AppLanguage.am: 'ይህ ተሽከርካሪ በምሽት ፈረቃ በኦፕሬሽን ማናጀር ስር እንዲቀጥል ያስረክቡ። የእጥበት ደረጃው፣ ቦታው እና የክፍያ ሁኔታው እንደተጠበቀ ይቆያል።',
    },
    'handoverNoteHint': {
      AppLanguage.en: 'Optional note (e.g. half-washed, prepaid)...',
      AppLanguage.om: 'Yaada dabalataa (fkn. walakkaan dhiqame, kaffalameera)...',
      AppLanguage.am: 'ተጨማሪ ማስታወሻ (ለምሳሌ፡ ግማሽ የታጠበ፣ የተከፈለ)...',
    },
    'handoverSuccessMsg': {
      AppLanguage.en: 'Vehicle handed over to Operational Manager for Night Shift.',
      AppLanguage.om: 'Konkolaataan shiftii halkaniif Hogganaa Hojiitti dabarfameera.',
      AppLanguage.am: 'ተሽከርካሪው ለምሽት ፈረቃ ለኦፕሬሽን ማናጀር ተሰጥቷል።',
    },
    'postponeReasonRequiredError': {
      AppLanguage.en: 'Operational Manager must enter a reason before postponing to next day.',
      AppLanguage.om: 'Hogganaan Hojii gara boruutti dabarsuun dura sababa barreessuu qaba.',
      AppLanguage.am: 'ኦፕሬሽን ማናጀር ለነገ ከማዘዋወሩ በፊት ምክንያት መጻፍ አለበት።',
    },
    'postponeReasonRequiredLabel': {
      AppLanguage.en: 'Reason required for Accountant & Admin audit *',
      AppLanguage.om: 'Sababa dirqama oodiitiif barreeffamu *',
      AppLanguage.am: 'ለሂሳብ እና ለአስተዳዳሪ ኦዲት የሚያስፈልግ የግድ ምክንያት *',
    },
    'handedOverVehiclesTitle': {
      AppLanguage.en: 'Active Vehicles from Day Shift',
      AppLanguage.om: 'Konkolaattota Shiftii Guyyaa',
      AppLanguage.am: 'ከቀን ፈረቃ የቀጠሉ ተሽከርካሪዎች',
    },
    'postponedByLabel': {
      AppLanguage.en: 'Postponed by',
      AppLanguage.om: 'Kan dabarse',
      AppLanguage.am: 'ያዘዋወረው',
    },
    'custodyChainLabel': {
      AppLanguage.en: 'Custody',
      AppLanguage.om: 'Wal-Harkaa Fuudhiinsa',
      AppLanguage.am: 'የርክክብ ሰንሰለት',
    },
    'handoffCustodyArrow': {
      AppLanguage.en: 'Day Cashier → Op. Manager',
      AppLanguage.om: 'Kaashiyara Guyyaa → Hogganaa Hojii',
      AppLanguage.am: 'ቀን ካሸር → ኦፕሬሽን ማናጀር',
    },
    'closingCloudSyncRlsWarning': {
      AppLanguage.en: 'Saved locally, but Supabase daily_closings UPDATE was blocked by RLS (42501). Run migration 20261111_fix_rls_closings_and_bookings.sql in Supabase SQL Editor.',
      AppLanguage.om: 'Naannotti olkaa\'ameera, garuu haaromsi daily_closings Supabase keessaa seera RLS (42501) tiin uggurame. Migration 20261111_fix_rls_closings_and_bookings.sql Supabase SQL Editor keessatti hojisiisaa.',
      AppLanguage.am: 'በመሣሪያው ላይ ተቀምጧል፣ ነገር ግን የSupabase daily_closings ማሻሻያ በRLS ፖሊሲ (42501) ታግዷል። እባክዎ 20261111_fix_rls_closings_and_bookings.sql በSupabase SQL Editor ያስኪዱ።',
    },
    'closingCloudSyncNetworkWarning': {
      AppLanguage.en: 'Saved locally, but cloud sync to Supabase daily_closings failed. Check connection or verify Supabase policies and refresh.',
      AppLanguage.om: 'Naannotti olkaa\'ameera, garuu erguun gara Supabase daily_closings hin milkoofne. Interneetii yookaan seera Supabase mirkaneeffadhaatii haaromsaa.',
      AppLanguage.am: 'በመሣሪያው ላይ ተቀምጧል፣ ነገር ግን ወደ Supabase daily_closings መላክ አልተቻለም። ኢንተርኔት ወይም የSupabase ፖሊሲዎችን አረጋግጠው ያድሱ።',
    },
    'exactHomePlaceLabel': {
      AppLanguage.en: 'Exact Customer Home / Place Address',
      AppLanguage.om: 'Teessoo Sirrii Manaa / Bakka Maamilaa',
      AppLanguage.am: 'የደንበኛው ቤት / ቦታ ትክክለኛ አድራሻ',
    },
    'exactHomePlaceHint': {
      AppLanguage.en: 'e.g. Kebele 04, Near Kuriftu Gate, Villa #12',
      AppLanguage.om: 'fkn. Ganda 04, Karra Kuriftu bira, Mana #12',
      AppLanguage.am: 'ለምሳሌ፡ ቀበሌ 04፣ ኩሪፍቱ በር አጠገብ፣ ቤት ቁጥር 12',
    },
    'liveGpsLocatorBtn': {
      AppLanguage.en: 'Live GPS',
      AppLanguage.om: 'GPS Ammaa',
      AppLanguage.am: 'ቀጥታ ጂፒኤስ',
    },
    'liveGpsFetching': {
      AppLanguage.en: 'Locating...',
      AppLanguage.om: 'Barbaadaa...',
      AppLanguage.am: 'በመፈለግ...',
    },
    'gpsCoordinatesLabel': {
      AppLanguage.en: 'Live GPS Coordinates (Lat, Lng)',
      AppLanguage.om: 'Koordinaatii GPS (Lat, Lng)',
      AppLanguage.am: 'የጂፒኤስ መጋጠሚያ (Lat, Lng)',
    },
    'gpsUnavailableMsg': {
      AppLanguage.en: 'Allow location access in browser or enter address / coordinates manually.',
      AppLanguage.om: 'Hayyama bakkaa banaa ykn teessoo/GPS harkaan galchaa.',
      AppLanguage.am: 'የአካባቢ ፈቃድ ይስጡ ወይም አድራሻውን በእጅ ያስገቡ።',
    },
    'phoneIntakeDeliverySub': {
      AppLanguage.en: 'Phone intake: At Station, At Home Van, or VIP Driver Pick-up & Return',
      AppLanguage.om: 'Ajaja bilbilaa: Buufata, Mana Maamilaa (Van), ykn Konkolaachisaa VIP',
      AppLanguage.am: 'የስልክ ትዕዛዝ፡ በጣቢያ፣ በቤት ቫን ወይም በቪአይፒ ሹፌር መውሰድና መመለስ',
    },
    'deliveryModeRequiredAddress': {
      AppLanguage.en: 'Please enter the exact home/place address or live GPS coordinates.',
      AppLanguage.om: 'Mee teessoo sirrii manaa ykn GPS galchaa.',
      AppLanguage.am: 'እባክዎ ትክክለኛ የቤት አድራሻ ወይም ጂፒኤስ ያስገቡ።',
    },
    'chooseDeliveryQuick': {
      AppLanguage.en: 'Car Wash Delivery Options',
      AppLanguage.om: 'Filannoo Tajaajila Dhiqannaa',
      AppLanguage.am: 'የመኪና እጥበት አገልግሎት አማራጮች',
    },
    'consolidatedDailyTitle': {
      AppLanguage.en: 'Consolidated Daily Financial Report',
      AppLanguage.om: 'Gabaasa Faayinaansii Guyyaa Walitti Qabame',
      AppLanguage.am: 'የተጠቃለለ ዕለታዊ የፋይናንስ ሪፖርት',
    },
    'consolidatedWeeklyTitle': {
      AppLanguage.en: 'Consolidated Weekly Financial Report',
      AppLanguage.om: 'Gabaasa Faayinaansii Torbanii Walitti Qabame',
      AppLanguage.am: 'የተጠቃለለ ሳምንታዊ የፋይናንስ ሪፖርት',
    },
    'consolidatedMonthlyTitle': {
      AppLanguage.en: 'Consolidated Monthly Financial Report',
      AppLanguage.om: 'Gabaasa Faayinaansii Ji\'aa Walitti Qabame',
      AppLanguage.am: 'የተጠቃለለ ወርሃዊ የፋይናንስ ሪፖርት',
    },
    'consolidatedCustomPrefix': {
      AppLanguage.en: 'Consolidated',
      AppLanguage.om: 'Walitti Qabama',
      AppLanguage.am: 'የተጠቃለለ',
    },
    'consolidatedCustomSuffix': {
      AppLanguage.en: 'Financial Report',
      AppLanguage.om: 'Gabaasa Faayinaansii',
      AppLanguage.am: 'የፋይናንስ ሪፖርት',
    },
    'divisionSummaryTableTitle': {
      AppLanguage.en: 'Service Division Revenue Summary',
      AppLanguage.om: 'Cuunfaa Galii Kutaa Tajaajilaa',
      AppLanguage.am: 'የአገልግሎት ክፍሎች የገቢ ማጠቃለያ',
    },
    'paymentSummaryTableTitle': {
      AppLanguage.en: 'Collections & Profit Ledger Table',
      AppLanguage.om: 'Gabatee Kaffaltii fi Bu\'aa',
      AppLanguage.am: 'የክፍያ እና ትርፍ መዝገብ ሰንጠረዥ',
    },
    'categoryColLabel': {
      AppLanguage.en: 'Category',
      AppLanguage.om: 'Gosa',
      AppLanguage.am: 'ምድብ',
    },
    'countColLabel': {
      AppLanguage.en: 'Count / Detail',
      AppLanguage.om: 'Lakkoofsa',
      AppLanguage.am: 'ብዛት / ዝርዝር',
    },
    'amountColLabel': {
      AppLanguage.en: 'Amount (ETB)',
      AppLanguage.om: 'Hanga (ETB)',
      AppLanguage.am: 'መጠን (ETB)',
    },
    'weeklyTotalLabel': {
      AppLanguage.en: 'Weekly Total',
      AppLanguage.om: 'Ida\'ama Torbanii',
      AppLanguage.am: 'ሳምንታዊ ድምር',
    },
    'reconcileAndCloseShift': {
      AppLanguage.en: 'Reconcile cash drawer & close shift',
      AppLanguage.om: 'Qarshii kaazinaa wal-simsiisii shiftii cufi',
      AppLanguage.am: 'የካዝናውን ሂሳብ አስታርቀህ ፈረቃውን ዝጋ',
    },
    'carpetDeliveryOptionsTitle': {
      AppLanguage.en: 'Carpet Cleaning Service Options',
      AppLanguage.om: 'Filannoo Tajaajila Dhiqannaa Firaashii',
      AppLanguage.am: 'የምንጣፍ እጥበት አገልግሎት አማራጮች',
    },
    'carpetTrustFooter': {
      AppLanguage.en: 'Professional Carpet Cleaning • Fast Drying & Delivery',
      AppLanguage.om: 'Dhiqannaa Firaashii Qulqullina Qabu • Gogsuu fi Geessuu Saffisaa',
      AppLanguage.am: 'ፕሮፌሽናል የምንጣፍ እጥበት • ፈጣን ማድረቅና ማድረስ',
    },
    'dayShiftClosingSubtitle': {
      AppLanguage.en: 'Reconcile day shift sales, commissions & cash drawer',
      AppLanguage.om: 'Gurgurtaa shiftii guyyaa, komishinii fi qarshii kaazinaa wal-simsiisi',
      AppLanguage.am: 'የቀን ፈረቃ ሽያጭን፣ ኮሚሽንን እና የካዝናውን ጥሬ ገንዘብ ያስታርቁ',
    },
    'remainingCashInDrawerLabel': {
      AppLanguage.en: 'Remaining Cash Balance in Drawer:',
      AppLanguage.om: 'Qarshii Kaazinaa Keessaa Hafe:',
      AppLanguage.am: 'በካዝና ውስጥ የቀረ ጥሬ ገንዘብ:',
    },
    'sendManagerOtpSub': {
      AppLanguage.en: 'Generates a 4-digit OTP request for Operational Manager to verify drawer cash.',
      AppLanguage.om: 'Koodii OTP dijitii 4 Hojii Geggeessaan qarshii akka mirkaneessuuf uuma.',
      AppLanguage.am: 'ስራ አስኪያጁ ጥሬ ገንዘቡን እንዲያረጋግጥ ባለ 4 አሃዝ OTP ጥያቄ ያመነጫል።',
    },
    'basePrice': {
      AppLanguage.en: 'Base Price',
      AppLanguage.om: 'Gatii Bu\'uuraa',
      AppLanguage.am: 'መሰረታዊ ዋጋ',
    },
    'deliveryAddonFeeLabel': {
      AppLanguage.en: 'Delivery / Service Add-on',
      AppLanguage.om: 'Kaffaltii Dabalataa Geessuu',
      AppLanguage.am: 'የማድረስ ተጨማሪ ክፍያ',
    },
    'deliveryAddonIncluded': {
      AppLanguage.en: 'Includes delivery add-on',
      AppLanguage.om: 'Kaffaltiin geessuu itti dabalameera',
      AppLanguage.am: 'የማድረስ ተጨማሪ ክፍያ ተካትቷል',
    },
    'carWashDeliveryFeesTitle': {
      AppLanguage.en: 'Car Wash Delivery Add-on Fees',
      AppLanguage.om: 'Kaffaltii Dabalataa Geessuu Konkolaataa',
      AppLanguage.am: 'የመኪና ማጠብ የማድረስ ተጨማሪ ክፍያዎች',
    },
    'carpetDeliveryFeesTitle': {
      AppLanguage.en: 'Carpet Delivery Add-on Fees (Once Per Order)',
      AppLanguage.om: 'Kaffaltii Dabalataa Geessuu Firaashii (Ajaja Tokkotti)',
      AppLanguage.am: 'የምንጣፍ ማድረስ ተጨማሪ ክፍያዎች (በአንድ ትዕዛዝ)',
    },
    'oncePerOrderTag': {
      AppLanguage.en: 'Once per order',
      AppLanguage.om: 'Ajaja tokkotti al tokko',
      AppLanguage.am: 'በአንድ ትዕዛዝ አንድ ጊዜ',
    },
    'baseStationRatePerSqm': {
      AppLanguage.en: 'Base At-Station Rate / m²',
      AppLanguage.om: 'Gatii Bu\'uuraa Buufataa / m²',
      AppLanguage.am: 'መሰረታዊ የጣቢያ ዋጋ / ካሬ ሜትር',
    },
    'negotiatedTotalPriceTitle': {
      AppLanguage.en: 'Negotiated Final Price (ETB)',
      AppLanguage.om: 'Gatii Xumuraa Waliigaltee (ETB)',
      AppLanguage.am: 'የተስማሙበት የመጨረሻ ዋጋ (ብር)',
    },
    'changeOrderTitle': {
      AppLanguage.en: 'Change order during wash',
      AppLanguage.om: 'Ajaja jijjiiruu yeroo dhiqaa',
      AppLanguage.am: 'በማጠብ ጊዜ ትዕዛዝ መቀየር',
    },
    'changeOrderHintChecklist': {
      AppLanguage.en: 'Tick the services the customer wants now. Unticked services are removed.',
      AppLanguage.om: 'Tajaajila maamilli amma barbaadu mallattoo godhi. Kanneen hin filatamne ni haqamu.',
      AppLanguage.am: 'ደንበኛው አሁን የሚፈልጋቸውን አገልግሎቶች ምልክት ያድርጉ። ያልተመረጡት ይወገዳሉ።',
    },
    'changeOrderHintPackage': {
      AppLanguage.en: 'You can change the package and tick extra services on top of it (e.g. Gold + Engine wash).',
      AppLanguage.om: 'Paakeejii jijjiiruu fi tajaajila dabalataa isa irratti mallattoo gochuu dandeessa (fkn. Gold + dhiqaa motoraa).',
      AppLanguage.am: 'ፓኬጁን መቀየር እና በላዩ ላይ ተጨማሪ አገልግሎቶችን መምረጥ ይችላሉ (ለምሳሌ Gold + የሞተር እጥበት)።',
    },
    'orderAdded': {
      AppLanguage.en: 'Added',
      AppLanguage.om: 'Dabalame',
      AppLanguage.am: 'ተጨምሯል',
    },
    'orderRemoved': {
      AppLanguage.en: 'Removed',
      AppLanguage.om: 'Haqame',
      AppLanguage.am: 'ተወግዷል',
    },
    'orderStandardDifference': {
      AppLanguage.en: 'Standard price difference',
      AppLanguage.om: 'Garaagarummaa gatii idilee',
      AppLanguage.am: 'የመደበኛ ዋጋ ልዩነት',
    },
    'orderChangePriceLabel': {
      AppLanguage.en: 'Price for this change (ETB, can be negotiated)',
      AppLanguage.om: 'Gatii jijjiirama kanaa (ETB, mari\'atamuu danda\'a)',
      AppLanguage.am: 'የዚህ ለውጥ ዋጋ (ብር፣ መደራደር ይቻላል)',
    },
    'orderNewTotal': {
      AppLanguage.en: 'New total',
      AppLanguage.om: 'Waliigala haaraa',
      AppLanguage.am: 'አዲስ ጠቅላላ',
    },
    'orderChangeNotAllowed': {
      AppLanguage.en: 'The order can only be changed while washing and before payment.',
      AppLanguage.om: 'Ajajni yeroo dhiqaa fi kaffaltii dura qofa jijjiiramuu danda\'a.',
      AppLanguage.am: 'ትዕዛዙ መቀየር የሚቻለው በማጠብ ጊዜ እና ከክፍያ በፊት ብቻ ነው።',
    },
    'orderChangesTitle': {
      AppLanguage.en: 'Changed during wash',
      AppLanguage.om: 'Yeroo dhiqaa jijjiirame',
      AppLanguage.am: 'በማጠብ ጊዜ የተቀየረ',
    },
    'finalPriceLocked': {
      AppLanguage.en: 'Final price (agreed at booking, cannot be changed here)',
      AppLanguage.om: 'Gatii xumuraa (yeroo galmee walii galame, asitti hin jijjiiramu)',
      AppLanguage.am: 'የመጨረሻ ዋጋ (በምዝገባ ጊዜ የተስማማ፣ እዚህ አይቀየርም)',
    },
    'standardPriceLabel': {
      AppLanguage.en: 'Standard price',
      AppLanguage.om: 'Gatii idilee',
      AppLanguage.am: 'መደበኛ ዋጋ',
    },
    'negotiatedPriceLabel': {
      AppLanguage.en: 'Negotiated price',
      AppLanguage.om: 'Gatii mari\'atamee',
      AppLanguage.am: 'የተደራደረ ዋጋ',
    },
    'priceLockedAfterWashStart': {
      AppLanguage.en: 'Price locked after washing started (Admin only)',
      AppLanguage.om: 'Gatiin erga dhiqaan jalqabee cufameera (Admin qofa)',
      AppLanguage.am: 'ማጠብ ከጀመረ በኋላ ዋጋው ተቆልፏል (አድሚን ብቻ)',
    },
    'commissionAutoRecorded': {
      AppLanguage.en: 'Commission recorded automatically at each payment',
      AppLanguage.om: 'Komishiniin kaffaltii hunda irratti ofumaan galmaa\'a',
      AppLanguage.am: 'ኮሚሽን በእያንዳንዱ ክፍያ ላይ በራስ-ሰር ይመዘገባል',
    },
    'washersTodayReadOnly': {
      AppLanguage.en: 'Washers today (attendance is marked in the booking screen)',
      AppLanguage.om: 'Dhiqattoota har\'aa (argamni fuula galmee irratti mallattaa\'a)',
      AppLanguage.am: 'የዛሬ አጣቢዎች (መገኘት በምዝገባ ገጽ ላይ ይመዘገባል)',
    },
    'absentTickLabel': {
      AppLanguage.en: 'Absent',
      AppLanguage.om: 'Hin jiru',
      AppLanguage.am: 'የለም',
    },
    'washerPickerAttendanceHint': {
      AppLanguage.en: 'Left box: washers for this car (tip shared equally). Right box: tick if the washer is absent today.',
      AppLanguage.om: 'Saanduqa bitaa: dhiqattoota konkolaataa kanaa (tippiin walqixa qoodama). Saanduqa mirgaa: dhiqattoonni har\'a yoo hin jirre mallattoo godhi.',
      AppLanguage.am: 'የግራ ሳጥን: ለዚህ መኪና አጣቢዎች (ቲፕ በእኩል ይከፈላል)። የቀኝ ሳጥን: አጣቢው ዛሬ ከሌለ ምልክት ያድርጉ።',
    },
    'assignWasherDuringBooking': {
      AppLanguage.en: 'Assign Washers (tick one or more; tips are shared equally)',
      AppLanguage.om: 'Dhiqaa Ramadi (tokko ykn isaa ol filadhu; tippiin walqixa qoodama)',
      AppLanguage.am: 'አጣቢዎችን ይመድቡ (አንድ ወይም ከዚያ በላይ ይምረጡ፤ ቲፕ በእኩል ይከፈላል)',
    },
    'noWasherAssignedOption': {
      AppLanguage.en: 'No washer yet: assign at least one before payment',
      AppLanguage.om: 'Ammaaf dhiqaan hin jiru: kaffaltii dura yoo xiqqaate tokko ramadi',
      AppLanguage.am: 'እስካሁን አጣቢ የለም፡ ከክፍያ በፊት ቢያንስ አንድ ይመድቡ',
    },
    'vatDeduction15Label': {
      AppLanguage.en: 'VAT (15% of money into Brighten)',
      AppLanguage.om: 'VAT (maallaqa Brightenitti gale irraa 15%)',
      AppLanguage.am: 'ቫት (ወደ ብራይተን ከገባ ገንዘብ 15%)',
    },
    'netTaxableWashRevenue': {
      AppLanguage.en: 'Revenue after VAT',
      AppLanguage.om: 'Galii VAT booda',
      AppLanguage.am: 'ከቫት በኋላ ገቢ',
    },
    'directAssignedTip': {
      AppLanguage.en: 'Direct Tip',
      AppLanguage.om: 'Tippii Kallattii',
      AppLanguage.am: 'ቀጥተኛ ቲፕ',
    },
    'newOnlineBookingAlertTitle': {
      AppLanguage.en: 'New Online Booking Received!',
      AppLanguage.om: 'Ajajni Toora Interneetii Haaraan Dhufeera!',
      AppLanguage.am: 'አዲስ የኦንላይን ትዕዛዝ ደርሷል!',
    },
    'acknowledgeAlert': {
      AppLanguage.en: 'Dismiss',
      AppLanguage.om: 'Cufi',
      AppLanguage.am: 'አጥፋ',
    },
    'deliveryModeLabel': {
      AppLanguage.en: 'Service Delivery Mode',
      AppLanguage.om: 'Haala Kenniinsa Tajaajilaa',
      AppLanguage.am: 'የአገልግሎት አሰጣጥ ሁኔታ',
    },
    'loadOlderBookings': {
      AppLanguage.en: 'Load Older Bookings',
      AppLanguage.om: 'Galmee Dursa Dhufe Fe\'i',
      AppLanguage.am: 'የቀደሙ መዝገቦችን ጫን',
    },
    'loadedOlderBookingsPrefix': {
      AppLanguage.en: 'Loaded',
      AppLanguage.om: 'Fe\'ameera',
      AppLanguage.am: 'ተጭነዋል',
    },
    'loadedOlderBookingsSuffix': {
      AppLanguage.en: 'older bookings',
      AppLanguage.om: 'galmeewwan dursa',
      AppLanguage.am: 'የቀደሙ መዝገቦች',
    },
    'noMoreOlderBookings': {
      AppLanguage.en: 'All historical bookings loaded',
      AppLanguage.om: 'Galmeen seenaa hundi fe\'ameera',
      AppLanguage.am: 'ሁሉም ታሪካዊ መዝገቦች ተጭነዋል',
    },
    'aiExecutiveTitle': {
      AppLanguage.en: 'BISHE AI Executive',
      AppLanguage.om: 'Hogganaa AI BISHE',
      AppLanguage.am: 'የቢሼ AI ስራ አስፈፃሚ',
    },
    'aiExecutiveSub': {
      AppLanguage.en: 'Real-time operational Q&A, chemical yields, and P&L analytics',
      AppLanguage.om: 'Gaaffilee hojii battalaa, ittifayyadama saamunaa fi gabaasa bu\'aa/kisaaraa',
      AppLanguage.am: 'የእውነተኛ ጊዜ ስራዎች፣ የኬሚካል ፍጆታ እና የትርፍ/ኪሳራ ትንተና',
    },
    'askAiHint': {
      AppLanguage.en: 'Ask anything (e.g. "Today\'s P&L", "Cars washed", "Shampoo yield")...',
      AppLanguage.om: 'Waan fedhe gaafadhaa (fkn "Bu\'aa har\'aa", "Konkolaattota dhiqaman")...',
      AppLanguage.am: 'ማንኛውንም ይጠይቁ (ምሳሌ "የዛሬው ትርፍና ኪሳራ"፣ "የታጠቡ መኪኖች")...',
    },
    'aiPromptPnL': {
      AppLanguage.en: '📊 Today\'s P&L & Profit',
      AppLanguage.om: '📊 Bu\'aa & Kisaaraa Har\'aa',
      AppLanguage.am: '📊 የዛሬው ትርፍና ኪሳራ',
    },
    'aiPromptCars': {
      AppLanguage.en: '🚗 Cars Washed Today',
      AppLanguage.om: '🚗 Konkolaattota Har\'a Dhiqaman',
      AppLanguage.am: '🚗 ዛሬ የታጠቡ መኪኖች',
    },
    'aiPromptWashers': {
      AppLanguage.en: '👥 Active Washers & Commissions',
      AppLanguage.om: '👥 Hojjettoota Hojjataaniifi Komishinii',
      AppLanguage.am: '👥 ስራ ላይ ያሉ አጣቢዎችና ኮሚሽን',
    },
    'aiPromptYield': {
      AppLanguage.en: '🧼 Chemical Yield & Averages',
      AppLanguage.om: '🧼 Ittifayyadama Saamunaafi Qorichaa',
      AppLanguage.am: '🧼 የኬሚካልና ሳሙና ፍጆታ አማካይ',
    },
    'aiPromptAlerts': {
      AppLanguage.en: '⚠️ Stock & Anomaly Alerts',
      AppLanguage.om: '⚠️ Akeekkachiisa Meeshaafi Hir\'inaa',
      AppLanguage.am: '⚠️ የአላቂ ዕቃዎችና የስጋት ማሳወቂያ',
    },
    'configureApiKey': {
      AppLanguage.en: 'Configure Gemini API Key',
      AppLanguage.om: 'Furtuu Gemini API Qindeessi',
      AppLanguage.am: 'የGemini API ቁልፍ ያዘጋጁ',
    },
    'apiKeyNotice': {
      AppLanguage.en: 'Free Gemini API Key from Google AI Studio (optional for deep chat)',
      AppLanguage.om: 'Furtuu Gemini API tolaa Google AI Studio irraa',
      AppLanguage.am: 'ነጻ የGemini API ቁልፍ ከ Google AI Studio',
    },
    'getFreeKeyBtn': {
      AppLanguage.en: 'Get Free Key',
      AppLanguage.om: 'Furtuu Tolaa Fudhadhu',
      AppLanguage.am: 'ነጻ ቁልፍ ይውሰዱ',
    },
    'aiServerKeyTitle': {
      AppLanguage.en: 'Gemini AI Cloud (server)',
      AppLanguage.om: 'Gemini AI Duumessa (sarvara)',
      AppLanguage.am: 'የGemini AI ደመና (ሰርቨር)',
    },
    'aiServerKeyOn': {
      AppLanguage.en: 'Deep chat runs on the BISHE server. The Gemini key is kept there only and never reaches this device. The owner changes it in Supabase under Edge Functions > Secrets (GEMINI_API_KEY).',
      AppLanguage.om: 'Haasaan gadi fagoo sarvara BISHE irratti hojjeta. Furtuun Gemini achuma qofa jira, meeshaa kana hin geessu. Abbaan qabeenyaa Supabase keessatti Edge Functions > Secrets (GEMINI_API_KEY) jijjiira.',
      AppLanguage.am: 'ጥልቅ ውይይቱ በBISHE ሰርቨር ላይ ይሰራል። የGemini ቁልፉ እዚያው ብቻ ይቀመጣል፤ ወደዚህ መሳሪያ አይመጣም። ባለቤቱ በSupabase ውስጥ Edge Functions > Secrets (GEMINI_API_KEY) ይቀይረዋል።',
    },
    'aiServerKeyOff': {
      AppLanguage.en: 'Sign in as staff to use Gemini AI Cloud. Until then the Local Station Analytics engine answers.',
      AppLanguage.om: 'Gemini AI Duumessa fayyadamuuf akka hojjetaatti seeni. Hanga sanaatti Xiinxalli Iddoo Dhiqaa deebisa.',
      AppLanguage.am: 'የGemini AI ደመናን ለመጠቀም እንደ ሰራተኛ ይግቡ። እስከዚያው የማዕከሉ የቀጥታ ትንተና ይመልሳል።',
    },
    'aiLocalEngineBadge': {
      AppLanguage.en: 'Local Station Analytics',
      AppLanguage.om: 'Xiinxala Iddoo Dhiqa',
      AppLanguage.am: 'የማዕከሉ የቀጥታ ትንተና',
    },
    'aiCloudEngineBadge': {
      AppLanguage.en: 'Gemini AI Cloud',
      AppLanguage.om: 'Gemini AI Duumessa',
      AppLanguage.am: 'የGemini AI ደመና',
    },
    'aiThinking': {
      AppLanguage.en: 'Analyzing station data...',
      AppLanguage.om: 'Ragaa iddoo dhiqa xiinxalaa jira...',
      AppLanguage.am: 'የማዕከሉን መረጃ በመተንተን ላይ...',
    },
    'clearChat': {
      AppLanguage.en: 'Clear Chat',
      AppLanguage.om: 'Haquu',
      AppLanguage.am: 'ውይይት አጽዳ',
    },
    'aiWelcomeMessage': {
      AppLanguage.en: '👋 Hello! I am your BISHE AI Operations Executive. Ask me anything about today\'s cars, washer commissions, chemical yields (shampoo & perfume averages), or station P&L.',
      AppLanguage.om: '👋 Akkam! Ani Gargaaraa Hojii AI BISHE ti. Waa\'ee konkolaattota har\'aa, komishinii dhiqxootaa, ittifayyadama saamunaafi qorichaa ykn bu\'aafi kisaaraa na gaafachuu dandeessu.',
      AppLanguage.am: '👋 ጤና ይስጥልኝ! እኔ የቢሼ AI ስራ አስፈፃሚ ነኝ። ስለ ዛሬ የታጠቡ መኪኖች፣ የአጣቢዎች ኮሚሽን፣ የኬሚካል ፍጆታ (የሻምፑና የሽቶ አማካይ) ወይም ስለ ትርፍና ኪሳራ ማንኛውንም ይጠይቁኝ።',
    },
    'aiListen': {
      AppLanguage.en: 'Listen',
      AppLanguage.om: 'Dhaggeeffadhu',
      AppLanguage.am: 'አዳምጥ',
    },
    'aiStopAudio': {
      AppLanguage.en: 'Stop Audio',
      AppLanguage.om: 'Sagalee Dhaabi',
      AppLanguage.am: 'ድምፅ አቁም',
    },
    'aiVoiceMode': {
      AppLanguage.en: 'Voice Narration',
      AppLanguage.om: 'Ibsa Sagalee',
      AppLanguage.am: 'የድምፅ ንባብ',
    },
    'aiMicListening': {
      AppLanguage.en: 'Listening...',
      AppLanguage.om: 'Dhaggeeffachaa jira...',
      AppLanguage.am: 'እያዳመጠ ነው...',
    },
    'aiMicTooltip': {
      AppLanguage.en: 'Speak with microphone',
      AppLanguage.om: 'Maayikiroofooniin dubbadhu',
      AppLanguage.am: 'በማይክሮፎን ተናገር',
    },
    'aiExportCsv': {
      AppLanguage.en: 'Export CSV',
      AppLanguage.om: 'CSV Baasi',
      AppLanguage.am: 'CSV ላክ',
    },
    'aiCopyTable': {
      AppLanguage.en: 'Copy Table',
      AppLanguage.om: 'Gabatee Waraabi',
      AppLanguage.am: 'ሰንጠረዥ ቅዳ',
    },
    'aiCopyAll': {
      AppLanguage.en: 'Copy Text',
      AppLanguage.om: 'Barreeffama Waraabi',
      AppLanguage.am: 'ጽሁፍ ቅዳ',
    },
    'aiCopiedToast': {
      AppLanguage.en: 'Copied to clipboard!',
      AppLanguage.om: 'Gara gabatee waraabbiitti kophameera!',
      AppLanguage.am: 'ወደ ቅንጥብ ሰሌዳ ተቀድቷል!',
    },
    'aiExportSuccess': {
      AppLanguage.en: 'CSV exported & copied to clipboard!',
      AppLanguage.om: 'Galmeen CSV kophamee baafameera!',
      AppLanguage.am: 'CSV በተሳካ ሁኔታ ተዘጋጅቷል ወደ ቅንጥብ ሰሌዳ ተቀድቷል!',
    },
    'aiTableHint': {
      AppLanguage.en: 'Swipe ↔ to view table',
      AppLanguage.om: 'Gabatee arguuf gara cinaatti dhiibi ↔',
      AppLanguage.am: 'ሰንጠረዥ ለማየት ወደ ጎን ያንሸራትቱ ↔',
    },
    'aiConciergeTitle': {
      AppLanguage.en: 'BISHE AI Concierge',
      AppLanguage.om: 'Tajaajila AI BISHE',
      AppLanguage.am: 'የቢሼ AI እንግዳ ተቀባይ',
    },
    'aiConciergeSub': {
      AppLanguage.en: 'Instant price estimates, package guidance, EV care, and live queue status',
      AppLanguage.om: 'Tilmaama gatii battalaa, qajeelfama paakeejii fi dabaree dhiqa',
      AppLanguage.am: 'የዋጋ ግምት፣ የፓኬጅ ማብራሪያ፣ የኤሌክትሪክ መኪና እንክብካቤ እና የተራ ሁኔታ',
    },
    'aiCustomerWelcomeMessage': {
      AppLanguage.en: '👋 Welcome to BISHE Car Wash! I am your AI Concierge. Ask me about our wash packages, prices, EV safety, carpet cleaning, or current bay wait times.',
      AppLanguage.om: '👋 Baga nagaan dhuftan gara Dhiqa Konkolaataa BISHE! Ani gargaaraa AI keessani. Waa\'ee paakeejii dhiqa, gatii, eegumsa konkolaataa elektiriikii ykn dabaree na gaafadhaa.',
      AppLanguage.am: '👋 ወደ ቢሼ መኪና ማጠቢያ እንኳን ደህና መጡ! እኔ የ AI እንግዳ ተቀባይ ነኝ። ስለ ማጠቢያ ፓኬጆቻችን፣ ዋጋዎች፣ የኤሌክትሪክ መኪናዎች ደህንነት፣ ምንጣፍ እጥበት ወይም የተራ ጊዜ ማንኛውንም ይጠይቁኝ።',
    },
    'askAiCustomerHint': {
      AppLanguage.en: 'Ask anything (e.g. "SUV wash price?", "Silver vs Gold?", "Wait time right now?")...',
      AppLanguage.om: 'Waan fedhe gaafadhaa (fkn "Gatiin SUV meeqa?", "Silver moo Gold?", "Yeroon eegumsaa meeqa?")...',
      AppLanguage.am: 'ማንኛውንም ይጠይቁ (ምሳሌ "የSUV እጥበት ስንት ነው?"፣ "ሲልቨር ወይስ ጎልድ?"፣ "አሁን ያለው ተራ ስንት ነው?")...',
    },
    'askBisheAiConcierge': {
      AppLanguage.en: 'Ask BISHE AI Concierge',
      AppLanguage.om: 'AI BISHE Gaafadhaa',
      AppLanguage.am: 'የቢሼ AI እንግዳ ተቀባይን ይጠይቁ',
    },
    'aiConciergeBannerSub': {
      AppLanguage.en: 'Need price estimates, wait times, or service advice? Chat now',
      AppLanguage.om: 'Tilmaama gatii, yeroo eegumsaa ykn gorsa barbaaddu? Amma haasa\'aa',
      AppLanguage.am: 'የዋጋ ግምት፣ የተራ ጊዜ ወይም የማጠቢያ ምክር ይፈልጋሉ? አሁን ይጠይቁ',
    },
    'aiPromptCustomerPackages': {
      AppLanguage.en: '✨ Packages & Pricing',
      AppLanguage.om: '✨ Paakeejii & Gatii',
      AppLanguage.am: '✨ የፓኬጅ ዓይነቶችና ዋጋ',
    },
    'aiPromptCustomerWaitTime': {
      AppLanguage.en: '⏱️ Live Queue & Wait Time',
      AppLanguage.om: '⏱️ Dabaree & Yeroo Eegumsaa',
      AppLanguage.am: '⏱️ የቀጥታ ተራና የጥበቃ ጊዜ',
    },
    'aiPromptCustomerEvSafety': {
      AppLanguage.en: '⚡ EV & High-Pressure Safety',
      AppLanguage.om: '⚡ Eegumsa Konkolaataa Elektiriikii',
      AppLanguage.am: '⚡ የኤሌክትሪክ መኪና ደህንነት',
    },
    'aiPromptCustomerCarpet': {
      AppLanguage.en: '🏠 Carpet Wash & Delivery',
      AppLanguage.om: '🏠 Dhiqa Afataafi Geessuu',
      AppLanguage.am: '🏠 የምንጣፍ እጥበትና ትራንስፖርት',
    },
    'aiPromptCustomerShower': {
      AppLanguage.en: '🚿 Clean Hot Showers',
      AppLanguage.om: '🚿 Dhiqannaa Qaamaa Qulqulluu',
      AppLanguage.am: '🚿 ዘመናዊ የሙቅ ውሃ ሻወር',
    },
    'aiPromptBaySpeed': {
      AppLanguage.en: '⚡ Bay Turnaround & Queue',
      AppLanguage.om: '⚡ Saffisa Dabaree & Iddoo Dhiqa',
      AppLanguage.am: '⚡ የማጠቢያ ቦታዎች ፍጥነትና ተራ',
    },
    'aiPromptOtpStatus': {
      AppLanguage.en: '🔐 OTP Shift Handover Status',
      AppLanguage.om: '🔐 Haala OTP Wal-Harkaa Fuudhiinsa Shiftii',
      AppLanguage.am: '🔐 የፈረቃ ርክክብ OTP ሁኔታ',
    },
    'aiPromptWasherPairs': {
      AppLanguage.en: '👥 Washer Pairs & Bay Roster',
      AppLanguage.om: '👥 Ramaddii Cimdii Hojjettootaa',
      AppLanguage.am: '👥 የአጣቢ ጥንዶችና የስራ ድልድል',
    },
    'aiPromptUnsettled': {
      AppLanguage.en: '⏳ Unsettled & Pending Tickets',
      AppLanguage.om: '⏳ Tikkeettii Hin Kaffalamne',
      AppLanguage.am: '⏳ ያልተከፈሉና በመጠባበቅ ያሉ ቲኬቶች',
    },
    'aiPromptShowersCount': {
      AppLanguage.en: '🚿 Today\'s Shower Revenue',
      AppLanguage.om: '🚿 Galii Dhiqannaa Har\'aa',
      AppLanguage.am: '🚿 የዛሬው የሻወር ገቢ',
    },
    'aiPromptCashDrawer': {
      AppLanguage.en: '💵 Drawer Cash & Handover',
      AppLanguage.om: '💵 Qarshii Kaazinaafi Wal-Harkaa Fuudhiinsa',
      AppLanguage.am: '💵 የካዝና ጥሬ ገንዘብና ርክክብ',
    },
    'aiPromptEmptyExchange': {
      AppLanguage.en: '🔄 Empty Return (ዕቃ በዕቃ)',
      AppLanguage.om: '🔄 Qodaa Duudaa Deebisuu',
      AppLanguage.am: '🔄 ዕቃ በዕቃ ቅያሪ',
    },
    'aiPromptAssetHealth': {
      AppLanguage.en: '🛠️ Machinery & Asset Health',
      AppLanguage.om: '🛠️ Fayyummaa Maashinootaa',
      AppLanguage.am: '🛠️ የማሽኖችና ቋሚ ዕቃዎች ጤንነት',
    },
    'aiPromptConsumableReorder': {
      AppLanguage.en: '📦 Low Stock & Re-Order',
      AppLanguage.om: '📦 Hir\'ina Meeshaafi Ajajuu',
      AppLanguage.am: '📦 የአላቂ ዕቃዎች እጥረትና ማዘዣ',
    },
    'aiPromptBankReconciliation': {
      AppLanguage.en: '🏦 Bank Deposit Slips Audit',
      AppLanguage.om: '🏦 Qorannoo Nagahee Baankii',
      AppLanguage.am: '🏦 የባንክ ተቀማጭ ደረሰኞች ማረጋገጫ',
    },
    'aiPromptVatSummary': {
      AppLanguage.en: '📑 15% VAT vs 0% Exempt Shower',
      AppLanguage.om: '📑 VAT 15% fi Dhiqannaa 0%',
      AppLanguage.am: '📑 15% ቫት እና ከቫት ነጻ ሻወር',
    },
    'aiQueryCustomerPackages': {
      AppLanguage.en: 'What wash packages do you offer and what are the prices?',
      AppLanguage.om: 'Paakeejiiwwan dhiqaafi gatii isaanii natti himaa',
      AppLanguage.am: 'የማጠቢያ ፓኬጆችንና ዋጋቸውን ንገሩኝ',
    },
    'aiQueryCustomerWaitTime': {
      AppLanguage.en: 'How busy are the bays right now and what is the wait time?',
      AppLanguage.om: 'Amma dabareefi yeroon eegumsaa akkam jira?',
      AppLanguage.am: 'አሁን ያለው ተራ እና የጥበቃ ጊዜ ስንት ነው?',
    },
    'aiQueryCustomerEvSafety': {
      AppLanguage.en: 'Is high-pressure and steam wash safe for electric vehicles (EV)?',
      AppLanguage.om: 'Konkolaataa elektiriikii dhiquun amansiisaadhaa?',
      AppLanguage.am: 'የኤሌክትሪክ መኪና ማጠብ ደህንነቱ የተጠበቀ ነው?',
    },
    'aiQueryCustomerCarpet': {
      AppLanguage.en: 'How much is carpet washing per square meter and delivery turnaround?',
      AppLanguage.om: 'Dhiqi afataa meetira isquweeriin meeqa?',
      AppLanguage.am: 'የምንጣፍ እጥበት በካሬ ሜትር ዋጋው ስንት ነው?',
    },
    'aiQueryCustomerShower': {
      AppLanguage.en: 'Where are your clean hot showers located and what is the fee?',
      AppLanguage.om: 'Tajaajilli dhiqannaa eessatti argama kaffaltiin meeqa?',
      AppLanguage.am: 'የሻወር አገልግሎት የት ይገኛል ክፍያው ስንት ነው?',
    },
    'aiQueryPnL': {
      AppLanguage.en: 'Today\'s P&L and net profit summary',
      AppLanguage.om: 'Gabaasa bu\'aa fi kisaaraa har\'aa',
      AppLanguage.am: 'የዛሬው ትርፍና ኪሳራ ማጠቃለያ',
    },
    'aiQueryCars': {
      AppLanguage.en: 'List cars washed today and vehicle types',
      AppLanguage.om: 'Tarree konkolaattota har\'a dhiqamanii fi akaakuu isaanii',
      AppLanguage.am: 'ዛሬ የታጠቡ መኪኖች ዝርዝርና ዓይነታቸው',
    },
    'aiQueryWashers': {
      AppLanguage.en: 'Active washers on duty and their commissions',
      AppLanguage.om: 'Hojjettoota hojii irra jiranii fi komishinii isaanii',
      AppLanguage.am: 'ስራ ላይ ያሉ አጣቢዎችና ኮሚሽናቸው',
    },
    'aiQueryYield': {
      AppLanguage.en: 'Chemical yield and average shampoo and perfume used per car',
      AppLanguage.om: 'Ittifayyadama qorichaa fi giddu galeessa shaampuu fayyadamaa',
      AppLanguage.am: 'የኬሚካል ፍጆታና የሻምፑ እንዲሁም የሽቶ አማካይ',
    },
    'aiQueryAlerts': {
      AppLanguage.en: 'Check for low inventory stock and station discrepancies',
      AppLanguage.om: 'Akeekkachiisa meeshaalee fi hir\'ina iddoo dhiqa',
      AppLanguage.am: 'የአላቂ ዕቃዎች እጥረትና የስጋት ማሳወቂያዎች',
    },
    'aiQueryBaySpeed': {
      AppLanguage.en: 'Bay turnaround speed, active queue, and washer dispatch',
      AppLanguage.om: 'Saffisa dabaree, iddoowwan dhiqaafi ramaddii hojjettootaa',
      AppLanguage.am: 'የማጠቢያ ቦታዎች ፍጥነት፣ ተራና የስራ ድልድል',
    },
    'aiQueryOtpStatus': {
      AppLanguage.en: 'Status of Cashier 15:30 OTP handover and night closing',
      AppLanguage.om: 'Haala OTP dabarsa shiftii fi cufiinsa halkan',
      AppLanguage.am: 'የ15:30 ፈረቃ ርክክብ OTP እና የማታ መዝጊያ ሁኔታ',
    },
    'aiQueryWasherPairs': {
      AppLanguage.en: 'Active washer pairs distribution and commission balance',
      AppLanguage.om: 'Ramaddii cimdii hojjettootaa fi madaallii komishinii',
      AppLanguage.am: 'የአጣቢ ጥንዶች ድልድልና የኮሚሽን ሚዛን',
    },
    'aiQueryUnsettled': {
      AppLanguage.en: 'List cars in queue and unsettled vehicle tickets',
      AppLanguage.om: 'Tarree tikkeettiiwwan hin kaffalamneefi dabaree keessa jiranii',
      AppLanguage.am: 'ያልተከፈሉ ቲኬቶችና በተራ ላይ ያሉ መኪኖች',
    },
    'aiQueryShowersCount': {
      AppLanguage.en: 'Today\'s shower ticket count, cash and digital totals',
      AppLanguage.om: 'Baay\'ina tikkeettii dhiqannaa fi galii har\'aa',
      AppLanguage.am: 'የዛሬው የሻወር ቲኬት ብዛትና ጠቅላላ ገቢ',
    },
    'aiQueryCashDrawer': {
      AppLanguage.en: 'Cash drawer balance and 15:30 OTP handover preparation',
      AppLanguage.om: 'Hambaa qarshii sanduuqaa fi qophii OTP',
      AppLanguage.am: 'የካዝና ጥሬ ገንዘብና የ15:30 OTP ዝግጅት',
    },
    'aiQueryEmptyExchange': {
      AppLanguage.en: 'Empty-for-full container exchange balance and missing cans',
      AppLanguage.om: 'Qodaa duudaa deebisuu fi qorannoo qodaa',
      AppLanguage.am: 'ዕቃ በዕቃ ቅያሪ ሚዛንና የጎደሉ ዕቃዎች',
    },
    'aiQueryAssetHealth': {
      AppLanguage.en: 'Fixed asset equipment health, service due, and repairs',
      AppLanguage.om: 'Fayyummaa maashinootaa fi suphaa',
      AppLanguage.am: 'የማሽኖችና ቋሚ ዕቃዎች ጤንነት እንዲሁም ጥገና',
    },
    'aiQueryConsumableReorder': {
      AppLanguage.en: 'Consumables stock levels and low-stock re-order alerts',
      AppLanguage.om: 'Sadarkaa meeshaalee dhumoo fi ajaja haaromsaa',
      AppLanguage.am: 'የአላቂ ዕቃዎች ክምችትና የዳግም ማዘዣ ማሳወቂያ',
    },
    'aiQueryBankReconciliation': {
      AppLanguage.en: 'Bank deposit slips vs cashier drawer settlements audit',
      AppLanguage.om: 'Qorannoo nagahee baankii fi herrega kaashiyaraa',
      AppLanguage.am: 'የባንክ ተቀማጭ ደረሰኞችና የካሺየር ሂሳብ ማረጋገጫ',
    },
    'aiPromptCustomerLoyalty': {
      AppLanguage.en: '🎁 Loyalty Pass & Rewards',
      AppLanguage.om: '🎁 Paasii Maamilummaa & Badhaasa',
      AppLanguage.am: '🎁 የታማኝ ደንበኛ ፓስና ሽልማት',
    },
    'aiQueryCustomerLoyalty': {
      AppLanguage.en: 'Check my loyalty pass status and free wash eligibility',
      AppLanguage.om: 'Sadarkaa paasii maamilummaafi dhiqa tolaa naaf ilaali',
      AppLanguage.am: 'የታማኝ ደንበኛ ደረጃዬንና የነጻ እጥበት እድሌን አሳየኝ',
    },
    'aiPromptCustomerScratch': {
      AppLanguage.en: '📷 Pre-Wash Inspection',
      AppLanguage.om: '📷 Qorannoo Suuraa',
      AppLanguage.am: '📷 ከእጥበት በፊት ፍተሻ',
    },
    'aiQueryCustomerScratch': {
      AppLanguage.en: 'How does pre-wash scratch and dent photo inspection work?',
      AppLanguage.om: 'Qorannoon suuraa miidhaa duraa akkamitti hojjeta?',
      AppLanguage.am: 'ከእጥበት በፊት የጭረትና ጉዳት ፎቶ ፍተሻ እንዴት ይሰራል?',
    },
    'aiWatchdogAlertsActive': {
      AppLanguage.en: '⚠️ Station Watchdog: {count} Operational Alerts',
      AppLanguage.om: '⚠️ Hordoffii Buufataa: Akeekkachiisa Hojii {count}',
      AppLanguage.am: '⚠️ የማዕከሉ ንቁ ጠባቂ፡ {count} የስራ ማስጠንቀቂያዎች አሉ',
    },
    'aiWatchdogBannerAction': {
      AppLanguage.en: 'Explain & Fix',
      AppLanguage.om: 'Ibsi & Furi',
      AppLanguage.am: 'አብራራና መፍትሔ ስጥ',
    },
    'aiPromptWatchdog': {
      AppLanguage.en: '⚠️ Watchdog Health Audit',
      AppLanguage.om: '⚠️ Qorannoo Eegumsa Buufataa',
      AppLanguage.am: '⚠️ የማዕከሉ ንቁ የደህንነት ፍተሻ',
    },
    'aiQueryWatchdog': {
      AppLanguage.en: 'Run Station Watchdog audit for bottlenecks, low stock, and shift handovers',
      AppLanguage.om: 'Akeekkachiisa dhiphina iddoo dhiqa, hir\'ina meeshaalee fi dabarsa shiftii qoradhu',
      AppLanguage.am: 'የቦታዎች መዘግየት፣ የአላቂ ዕቃዎች እጥረትና የፈረቃ ርክክብ የስጋት ፍተሻ አድርግ',
    },

    'editBooking': {
      AppLanguage.en: 'Edit Booking',
      AppLanguage.om: 'Qabiyyee Fooyyessi',
      AppLanguage.am: 'ቦታ ማስያዣውን አስተካክል',
    },
    'cancelBooking': {
      AppLanguage.en: 'Cancel Booking',
      AppLanguage.om: 'Qabiyyee Haqii',
      AppLanguage.am: 'ቦታ ማስያዣውን ሰርዝ',
    },
    'confirmCancelBookingMsg': {
      AppLanguage.en: 'Are you sure you want to cancel and remove this booking from the queue? Any assigned bay will be released immediately.',
      AppLanguage.om: 'Qabiyyee kana sarara irraa haquu fi bakka dhiqannaa bilisa gochuu barbaadduu?',
      AppLanguage.am: 'እርግጠኛ ነዎት ይህንን ቦታ ማስያዣ ከሰልፉ መሰረዝ እና የተመደበውን የውሃ ማጠቢያ ክፍል መልቀቅ ይፈልጋሉ?',
    },
    'bookingCancelledToast': {
      AppLanguage.en: 'Booking cancelled and bay released.',
      AppLanguage.om: 'Qabiyyeen haqameera, bakki dhiqannaa bilisa ta\'eera.',
      AppLanguage.am: 'ቦታ ማስያዣው ተሰርዟል፣ የውሃ ማጠቢያ ክፍሉም ነፃ ሆኗል።',
    },
    'bookingUpdatedToast': {
      AppLanguage.en: 'Booking details updated successfully.',
      AppLanguage.om: 'Odeeffannoon qabiyyee milkaa\'inaan haaromfameera.',
      AppLanguage.am: 'የቦታ ማስያዣ መረጃ በተሳካ ሁኔታ ተስተካክሏል።',
    },
    'recordDeletedToast': {
      AppLanguage.en: 'Record deleted successfully.',
      AppLanguage.om: 'Galmeen milkaa\'inaan haqameera.',
      AppLanguage.am: 'መዝገቡ በተሳካ ሁኔታ ተሰርዟል።',
    },
    'takePhoto': {
      AppLanguage.en: 'Take a Photo',
      AppLanguage.om: 'Suuraa Kaasi',
      AppLanguage.am: 'ፎቶ አንሳ',
    },
    'uploadPhoto': {
      AppLanguage.en: 'Upload Photo',
      AppLanguage.om: 'Suuraa Olfe\'i',
      AppLanguage.am: 'ፎቶ ስቀል',
    },
    'optional': {
      AppLanguage.en: 'Optional',
      AppLanguage.om: 'Dirqama Miti',
      AppLanguage.am: 'አማራጭ',
    },
    'recentShowerEntries': {
      AppLanguage.en: 'Recent Shower Entries',
      AppLanguage.om: 'Galmee Dhiqannaa Qaamaa Dhihoo',
      AppLanguage.am: 'የቅርብ ጊዜ የሻወር መዝገቦች',
    },
    'editRecord': {
      AppLanguage.en: 'Edit Record',
      AppLanguage.om: 'Galmee Fooyyessi',
      AppLanguage.am: 'መዝገብ አስተካክል',
    },
    'deleteRecord': {
      AppLanguage.en: 'Delete Record',
      AppLanguage.om: 'Galmee Haqii',
      AppLanguage.am: 'መዝገብ ሰርዝ',
    },
    'saveChanges': {
      AppLanguage.en: 'Save Changes',
      AppLanguage.om: 'Jijjiirama Galmeessi',
      AppLanguage.am: 'ለውጦችን መዝግብ',
    },
    'rapidRefillTab': {
      AppLanguage.en: 'Rapid Refill (ዕቃ በዕቃ)',
      AppLanguage.om: 'Bakka Buusa Saffisaa (ዕቃ በዕቃ)',
      AppLanguage.am: 'ፈጣን ዕቃ በዕቃ መመዝገቢያ',
    },
    'storeroomStockTab': {
      AppLanguage.en: 'Storeroom Stock (ክምችት)',
      AppLanguage.om: 'Kuusaa Meeshaalee',
      AppLanguage.am: 'አጠቃላይ የመጋዘን ክምችት',
    },
    'fixedAssetsTab': {
      AppLanguage.en: 'Fixed Assets (ቋሚ እቃዎች)',
      AppLanguage.om: 'Qabeenya Dhaabbataa',
      AppLanguage.am: 'ቋሚ ንብረቶችና ማሽኖች',
    },
    'fastTurnoverItems': {
      AppLanguage.en: 'Fast-Turnover Items (Rapid Exchanges)',
      AppLanguage.om: 'Meeshaalee Saffisaan Dhumatan',
      AppLanguage.am: 'ፈጣን አላቂ እቃዎች (ዕለታዊ ቅያሬ)',
    },
    'slowTurnoverItems': {
      AppLanguage.en: 'Slow-Moving / Detailing Items',
      AppLanguage.om: 'Meeshaalee Suuta Dhumatan',
      AppLanguage.am: 'ዝግተኛ አላቂ / የዲቴይሊንግ እቃዎች',
    },
    'confirmExchangeBtn': {
      AppLanguage.en: 'Confirm Exchange (Received Empty & Issued Full)',
      AppLanguage.om: 'Jijjiirraa Mirkaneessi (Qullaa Fudhadhee Guutuu Kennuu)',
      AppLanguage.am: 'ቅያሬ አረጋግጥ (ዕቃ ተረክቤ ሰጥቻለሁ)',
    },
    'receiverLabel': {
      AppLanguage.en: 'Receiver / Head Washer',
      AppLanguage.om: 'Fudhataa / Hojjetaa Dhiqa',
      AppLanguage.am: 'ተረካቢ / የዋሸሮች ኃላፊ',
    },
    'todayExchangesTitle': {
      AppLanguage.en: "Today's Returned Empties & Exchanges",
      AppLanguage.om: 'Jijjiirraa fi Qullaa Har\'aa Deebi\'an',
      AppLanguage.am: 'የዛሬ የተመለሱ ባዶዎችና የዕቃ ቅያሬ መዝገብ',
    },
    'receiveDeliveryBtn': {
      AppLanguage.en: 'Receive Delivery',
      AppLanguage.om: 'Meeshaa Haaraa Fudhadhu',
      AppLanguage.am: 'ዕቃ መረከቢያ',
    },
    'undoExchange': {
      AppLanguage.en: 'Undo Exchange',
      AppLanguage.om: 'Jijjiirraa Basi',
      AppLanguage.am: 'ቅያሬ ሰርዝ (Undo)',
    },
    'undoExchangeConfirm': {
      AppLanguage.en: 'Undo this exchange and restore stock to warehouse?',
      AppLanguage.om: 'Jijjiirraa kana haquun kuusaatti deebisuu barbaaddaa?',
      AppLanguage.am: 'ይህን የዕቃ ቅያሬ ሰርዘው ክምችቱን ወደ መጋዘን መመለስ ይፈልጋሉ?',
    },
    'itemOperational': {
      AppLanguage.en: 'Operational',
      AppLanguage.om: 'Hojii irra jira',
      AppLanguage.am: 'ሰላም ነው (በስራ ላይ)',
    },
    'itemNeedsRepair': {
      AppLanguage.en: 'Needs Repair',
      AppLanguage.om: 'Suphaa barbaada',
      AppLanguage.am: 'ጥገና ያስፈልገዋል',
    },
    'markNeedsRepair': {
      AppLanguage.en: 'Flag Needs Repair',
      AppLanguage.om: 'Suphaa Barbaada Jedhi',
      AppLanguage.am: 'ብልሽት መዝግብ',
    },
    'markOperational': {
      AppLanguage.en: 'Mark Operational',
      AppLanguage.om: 'Hojii Irra Jira Jedhi',
      AppLanguage.am: 'ተጠግኗል / ሰላም ነው በል',
    },
    'quantityExchanged': {
      AppLanguage.en: 'Quantity',
      AppLanguage.om: 'Baay\'ina',
      AppLanguage.am: 'ብዛት',
    },
    'searchInventoryHint': {
      AppLanguage.en: 'Search items by name or code...',
      AppLanguage.om: 'Maqaa ykn koodiin barbaadi...',
      AppLanguage.am: 'በስም ወይም በኮድ ፈልግ...',
    },
    'healthyStock': {
      AppLanguage.en: 'Healthy Stock',
      AppLanguage.om: 'Sadarkaa Gaarii',
      AppLanguage.am: 'በቂ ክምችት',
    },
    'reorderAlert': {
      AppLanguage.en: 'Reorder Alert',
      AppLanguage.om: 'Akeekkachiisa Dhumachuu',
      AppLanguage.am: 'የማዘዣ ማስጠንቀቂያ',
    },
    'exchangeSuccessMsg': {
      AppLanguage.en: 'Successfully recorded exchange! Stock updated.',
      AppLanguage.om: 'Jijjiirraan milkaa\'inaan galmaa\'eera!',
      AppLanguage.am: 'የዕቃ በዕቃ ቅያሬው በተሳካ ሁኔታ ተመዝግቧል!',
    },
    'undoSuccessMsg': {
      AppLanguage.en: 'Exchange successfully undone. Stock restored.',
      AppLanguage.om: 'Jijjiirraan haqamee kuusaan deebi\'eera.',
      AppLanguage.am: 'ቅያሬው ተሰርዞ ክምችቱ ወደ መጋዘን ተመልሷል።',
    },
    'issueInitialFloat': {
      AppLanguage.en: 'Issue Initial Working Float / Supplies',
      AppLanguage.om: 'Meeshaalee Jalqabaa Hojii Kenni',
      AppLanguage.am: 'የመጀመሪያ የሥራ ዕቃ ማውጫ',
    },
    'allFixedAssetsCount': {
      AppLanguage.en: 'All Machinery & Equipment',
      AppLanguage.om: 'Maashinoota fi Meeshaalee Hunda',
      AppLanguage.am: 'ሁሉም ማሽኖችና መሳሪያዎች',
    },
    'fastRefillSubtitle': {
      AppLanguage.en: 'Quick empty-for-full container exchange with Head Washer',
      AppLanguage.om: 'Jijjiirraa saffisaa qullaa-guutuutti hojjetaa dhiqa wajjin',
      AppLanguage.am: 'ከዋሸሮች ኃላፊ ጋር የሚደረግ ፈጣን የባዶና ሙሉ ዕቃ ቅያሬ',
    },
    'inStoreStock': {
      AppLanguage.en: 'in store',
      AppLanguage.om: 'kuusaa keessa',
      AppLanguage.am: 'በመጋዘን',
    },
    'outOfStock': {
      AppLanguage.en: 'Out of Stock',
      AppLanguage.om: 'Kuusaan dhumatee',
      AppLanguage.am: 'ክምችት አልቋል',
    },
    'editAssetDetails': {
      AppLanguage.en: 'Edit Details / Location',
      AppLanguage.om: 'Ibsa / Bakka Fooyyessi',
      AppLanguage.am: 'ዝርዝር መረጃ / ቦታ አስተካክል',
    },
    'stepperDone': {
      AppLanguage.en: 'DONE',
      AppLanguage.om: 'XUMURAMEERA',
      AppLanguage.am: 'ተጠናቋል',
    },
    'stepperCurrent': {
      AppLanguage.en: 'CURRENT',
      AppLanguage.om: 'HOJJETAMAA JIRA',
      AppLanguage.am: 'በሂደት ላይ',
    },
    'stepperStep': {
      AppLanguage.en: 'STEP',
      AppLanguage.om: 'SADARKAA',
      AppLanguage.am: 'ደረጃ',
    },
    'phaseCounter': {
      AppLanguage.en: 'Phase',
      AppLanguage.om: 'Marsaa',
      AppLanguage.am: 'ምዕራፍ',
    },
    'ofTotal': {
      AppLanguage.en: 'of',
      AppLanguage.om: 'keessaa',
      AppLanguage.am: 'ከ',
    },
    'liveBadge': {
      AppLanguage.en: 'LIVE',
      AppLanguage.om: 'KALLATTII',
      AppLanguage.am: 'ቀጥታ',
    },
    'pendingStep': {
      AppLanguage.en: 'Pending Step',
      AppLanguage.om: 'Sadarkaa Eeggatu',
      AppLanguage.am: 'ተራ የሚጠብቅ ደረጃ',
    },
    'stationHoursDaily': {
      AppLanguage.en: 'Open daily 7:00 AM - 8:00 PM',
      AppLanguage.om: "Guyyaa hundumaa sa'aatii 1:00 - 2:00 banaadha",
      AppLanguage.am: 'በየቀኑ ከጠዋቱ 1:00 - ማታ 2:00 ክፍት ነው',
    },
    'viewDigitalReceipt': {
      AppLanguage.en: 'View Digital Receipt',
      AppLanguage.om: 'Nagahee Dijitaalaa Ilaali',
      AppLanguage.am: 'ዲጂታል ደረሰኝ ይመልከቱ',
    },
    'digitalReceiptTitle': {
      AppLanguage.en: 'Digital Receipt & Payment Voucher',
      AppLanguage.om: 'Nagahee Dijitaalaa fi Ragaa Kaffaltii',
      AppLanguage.am: 'ዲጂታል ደረሰኝ እና የክፍያ ማረጋገጫ',
    },
    'paymentVerifiedBadge': {
      AppLanguage.en: 'Verified Paid',
      AppLanguage.om: "Kaffaltiin Mirkanaa'e",
      AppLanguage.am: 'ክፍያው ተረጋግጧል',
    },
    'offlineNotice': {
      AppLanguage.en: 'Connection Unavailable',
      AppLanguage.om: 'Koonneekshiniin Hin Jiru',
      AppLanguage.am: 'የኔትወርክ ግንኙነት የለም',
    },
    'callStationDirect': {
      AppLanguage.en: 'Call Bishoftu Station directly at 0910046553 to book your wash',
      AppLanguage.om: 'Dhiqannaa keessan qabachuuf kallattiin Buufata Bishooftuu 0910046553 irratti bilbilaa',
      AppLanguage.am: 'እጥበትዎን ለማስያዝ በቀጥታ ወደ ቢሾፍቱ ጣቢያ በ 0910046553 ይደውሉ',
    },
    'offlineCachedStatus': {
      AppLanguage.en: 'Offline (showing latest cached status)',
      AppLanguage.om: "Koonneekshinii malee (haala qabame mul'isa)",
      AppLanguage.am: 'ከመስመር ውጭ (የመጨረሻውን መረጃ እያሳየ ነው)',
    },
    'offlineOrderHelp': {
      AppLanguage.en: 'Network offline. Would you like to call the Bishoftu Station desk directly?',
      AppLanguage.om: 'Koonneekshiniin addaan citeera. Kallattiin minjaala Buufata Bishooftuu bilbiluu barbaadduu?',
      AppLanguage.am: 'የኔትወርክ መስመር ተቋርጧል። በቀጥታ ወደ ቢሾፍቱ ጣቢያ ቢሮ መደወል ይፈልጋሉ?',
    },
    'callStationNow': {
      AppLanguage.en: 'Call Station Desk',
      AppLanguage.om: 'Minjaala Buufataa Bilbili',
      AppLanguage.am: 'ወደ ጣቢያው ቢሮ ይደውሉ',
    },
    // ==========================================
    // Prototype Sandbox & Dual-Gateway Strings
    // ==========================================
    'bookingConfirmedTitle': {
      AppLanguage.en: 'Booking Confirmed!',
      AppLanguage.om: 'Dhiqannaan Mirkanaa\'eera!',
      AppLanguage.am: 'ትዕዛዝዎ ተረጋግጧል!',
    },
    'backBtn': {
      AppLanguage.en: 'Back',
      AppLanguage.om: 'Deebi\'i',
      AppLanguage.am: 'ተመለስ',
    },
    'selectVehicle': {
      AppLanguage.en: '1. Select Vehicle',
      AppLanguage.om: '1. Gosa Konkolaataa Filadhaa',
      AppLanguage.am: '1. የመኪና አይነት ይምረጡ',
    },
    'selectPackage': {
      AppLanguage.en: '2. Select Service Package',
      AppLanguage.om: '2. Paakeejii Dhiqannaa Filadhaa',
      AppLanguage.am: '2. የእጥበት ፓኬጅ ይምረጡ',
    },
    'ticketRef': {
      AppLanguage.en: 'Ticket Ref',
      AppLanguage.om: 'Koodii Tikkeettii',
      AppLanguage.am: 'የቲኬት ቁጥር',
    },
    'washProgressStepperTitle': {
      AppLanguage.en: 'Live Wash Progress',
      AppLanguage.om: 'Adeemsa Dhiqannaa Kallattii',
      AppLanguage.am: 'የቀጥታ እጥበት ሂደት',
    },
    'exploreStationLoungeBtn': {
      AppLanguage.en: 'Waiting for your wash? Explore Station Lounge & Reels',
      AppLanguage.om: 'Eegaa jirtuu? Boqonnaa Laawunjii & Viidiyoo Daawwadhaa',
      AppLanguage.am: 'እየጠበቁ ነው? ላውንጅ እና አጫጭር ቪዲዮዎችን ይመልከቱ',
    },
    'bookAnotherVehicleBtn': {
      AppLanguage.en: 'Book Another Vehicle',
      AppLanguage.om: 'Konkolaataa Biraa Galmeessi',
      AppLanguage.am: 'ሌላ መኪና ያስመዝግቡ',
    },
    'step1ChooseVehicle': {
      AppLanguage.en: 'Step 1: Choose Vehicle',
      AppLanguage.om: 'Tarkaanfii 1: Konkolaataa Filadhaa',
      AppLanguage.am: 'ደረጃ 1፡ የመኪና አይነት ይምረጡ',
    },
    'step1ChooseVehicleSub': {
      AppLanguage.en: 'Select your vehicle category to preview pricing.',
      AppLanguage.om: 'Gosa konkolaataa keessanii filachuun gatii ilaalaa.',
      AppLanguage.am: 'ዋጋውን ለማየት የተሽከርካሪዎን አይነት ይምረጡ።',
    },
    'nextChoosePackageBtn': {
      AppLanguage.en: 'Next: Choose Package',
      AppLanguage.om: 'Itti Fufi: Paakeejii Filadhaa',
      AppLanguage.am: 'ቀጣይ፡ ፓኬጅ ይምረጡ',
    },
    'step2ChoosePackage': {
      AppLanguage.en: 'Step 2: Wash Package',
      AppLanguage.om: 'Tarkaanfii 2: Paakeejii Dhiqannaa',
      AppLanguage.am: 'ደረጃ 2፡ የእጥበት ፓኬጅ',
    },
    'step2ChoosePackageSub': {
      AppLanguage.en: 'Select the optimal cleaning tier for your car.',
      AppLanguage.om: 'Paakeejii qulqullinaa mijataa ta\'e filadhaa.',
      AppLanguage.am: 'ለመኪናዎ ተስማሚ የሆነውን የእጥበት ደረጃ ይምረጡ።',
    },
    'nextContactDetailsBtn': {
      AppLanguage.en: 'Next: Contact Details',
      AppLanguage.om: 'Itti Fufi: Odeeffannoo Quunnamtii',
      AppLanguage.am: 'ቀጣይ፡ የእውቂያ መረጃ',
    },
    'step3ContactDetails': {
      AppLanguage.en: 'Step 3: Contact Details',
      AppLanguage.om: 'Tarkaanfii 3: Odeeffannoo Quunnamtii',
      AppLanguage.am: 'ደረጃ 3፡ የእውቂያ መረጃ',
    },
    'step3ContactDetailsSub': {
      AppLanguage.en: 'Enter your license plate and phone number.',
      AppLanguage.om: 'Lakk. Gabatee fi bilbila keessan galchaa.',
      AppLanguage.am: 'የሰሌዳ ቁጥርዎን እና ስልክዎን ያስገቡ።',
    },
    'confirmAndDriveInBtn': {
      AppLanguage.en: 'Confirm & Drive In',
      AppLanguage.om: 'Mirkaneessi & Ol Seenaa',
      AppLanguage.am: 'ያረጋግጡ እና ወደ ውስጥ ይግቡ',
    },
    'liveStationTelemetry': {
      AppLanguage.en: 'Live Station Pulse',
      AppLanguage.om: 'Haala Buufataa Kallattii',
      AppLanguage.am: 'የጣቢያው የቀጥታ ሁኔታ',
    },
    'bayAvailability': {
      AppLanguage.en: 'Bay Status',
      AppLanguage.om: 'Haala Kilaasii',
      AppLanguage.am: 'የክፍል ሁኔታ',
    },
    'estWaitTime': {
      AppLanguage.en: 'Est. Wait Time',
      AppLanguage.om: 'Turtii Tilmaamaa',
      AppLanguage.am: 'የሚገመት የጥበቃ ጊዜ',
    },
    'activeQueue': {
      AppLanguage.en: 'Active Queue',
      AppLanguage.om: 'Dabareerra Kan Jiran',
      AppLanguage.am: 'በተራ ላይ ያሉ',
    },
    'staffOnDuty': {
      AppLanguage.en: 'Washers on Duty',
      AppLanguage.om: 'Dhiqxoota Hojiirra Jiran',
      AppLanguage.am: 'በስራ ላይ ያሉ አጣቢዎች',
    },
    'expressBookingPortal': {
      AppLanguage.en: 'Express Booking Portal',
      AppLanguage.om: 'Fuula Galmee Ariifachiisaa',
      AppLanguage.am: 'ፈጣን የማስመዝገቢያ ገጽ',
    },
    'vehicleCategory': {
      AppLanguage.en: 'Vehicle Category',
      AppLanguage.om: 'Gosa Konkolaataa',
      AppLanguage.am: 'የተሽከርካሪ ምድብ',
    },
    'servicePackage': {
      AppLanguage.en: 'Service Package',
      AppLanguage.om: 'Paakeejii Tajaajilaa',
      AppLanguage.am: 'የአገልግሎት ፓኬጅ',
    },
    'calculatedTotal': {
      AppLanguage.en: 'Total Price',
      AppLanguage.om: 'Gatii Waliigalaa',
      AppLanguage.am: 'ጠቅላላ ዋጋ',
    },
    'confirmBookingBtn': {
      AppLanguage.en: 'Confirm Wash Booking',
      AppLanguage.om: 'Galmee Dhiqannaa Mirkaneessi',
      AppLanguage.am: 'የእጥበት ምዝገባውን ያረጋግጡ',
    },
    'expressWashIntakeTitle': {
      AppLanguage.en: 'Express Wash Intake',
      AppLanguage.om: 'Simannaa Dhiqannaa Saffisaa',
      AppLanguage.am: 'ፈጣን የመኪና እጥበት መግቢያ',
    },
    'instantBookAndDriveInBtn': {
      AppLanguage.en: 'Instant Book & Drive In',
      AppLanguage.om: 'Saffisaan Galmeessi & Seenaa',
      AppLanguage.am: 'አሁኑኑ ያስመዝግቡና ይግቡ',
    },
    'stationLoungeTitle': {
      AppLanguage.en: 'Station Lounge & Media',
      AppLanguage.om: 'Laawunjii Buufataa & Miidiyaa',
      AppLanguage.am: 'የጣቢያው ላውንጅ እና ሚዲያ',
    },
    'stationLoungeHeader': {
      AppLanguage.en: 'Bishe Station Lounge & Ad Hub',
      AppLanguage.om: 'Laawunjii Buufata Biishee & Beeksisa',
      AppLanguage.am: 'የቢሼ ጣቢያ ላውንጅ እና የማስታወቂያ ማዕከል',
    },
    'stationLoungeHeaderSub': {
      AppLanguage.en: 'Relax while your vehicle undergoes premier auto care',
      AppLanguage.om: 'Konkolaataan keessan qulqullaa\'aa jiruutti boqodhaa',
      AppLanguage.am: 'መኪናዎ እየታጠበ ባለበት ወቅት ዘና ይበሉ',
    },
    'carCareReelsTitle': {
      AppLanguage.en: 'Car Care & Detailing Reels',
      AppLanguage.om: 'Viidiyoowwan Eegumsa Konkolaataa',
      AppLanguage.am: 'የመኪና እንክብካቤ እና ዲቴይሊንግ ቪዲዮዎች',
    },
    'carCareReelsSub': {
      AppLanguage.en: 'Watch our active foam cannons and ceramic treatment highlights',
      AppLanguage.om: 'Hojii saamuunaa foamii fi poolishii keenya daawwadhaa',
      AppLanguage.am: 'የፎም እና የፖሊሽ ስራዎቻችንን በቪዲዮ ይመልከቱ',
    },
    'stationAmenitiesTitle': {
      AppLanguage.en: 'Station Amenities',
      AppLanguage.om: 'Tajaajiloota Dabalataa Buufataa',
      AppLanguage.am: 'የጣቢያው ተጨማሪ አገልግሎቶች',
    },
    'stationAmenitiesSub': {
      AppLanguage.en: 'Comfortable waiting area, fast Wi-Fi, and fresh drinks',
      AppLanguage.om: 'Bakka boqonnaa qabbanaawaa, Wi-Fi saffisaa fi dhugaatii',
      AppLanguage.am: 'ምቹ የማረፊያ ቦታ፣ ፈጣን ዋይፋይ እና ቀዝቃዛ መጠጦች',
    },
    'amenitiesWifiCoffee': {
      AppLanguage.en: 'Complimentary High-Speed Wi-Fi & Lounge Area',
      AppLanguage.om: 'Wi-Fi Saffisaa Bilaashaa & Iddoo Boqonnaa',
      AppLanguage.am: 'ነጻ ፈጣን ዋይፋይ እና ምቹ ማረፊያ',
    },
    'amenitiesWifiCoffeeSub': {
      AppLanguage.en: 'Ask our reception desk for the guest Wi-Fi code',
      AppLanguage.om: 'Koodii Wi-Fi keessummaa kashiyara gaafadhaa',
      AppLanguage.am: 'የእንግዳ ዋይፋይ ኮድ ከካሺየሩ ይጠይቁ',
    },
    'linkNotConfigured': {
      AppLanguage.en: 'Video link is not configured yet',
      AppLanguage.om: 'Liankiin viidiyoo ammayyuu hin qophoofne',
      AppLanguage.am: 'የቪዲዮ ማያያዣ ገና አልተዘጋጀም',
    },
    'retailSalesTitle': {
      AppLanguage.en: 'Retail Item Sales',
      AppLanguage.om: 'Gurgurtaa Meeshaalee',
      AppLanguage.am: 'የዕቃዎች ሽያጭ (POS)',
    },
    'retailSalesSub': {
      AppLanguage.en: 'Car care products, perfumes & microfiber towels',
      AppLanguage.om: 'Meeshaalee kunuunsa konkolaataa fi foothaawwan',
      AppLanguage.am: 'የመኪና መዋቢያ፣ ሽቶ እና ማይክሮፋይበር ፎጣዎች',
    },
    'retailSalesSubtotal': {
      AppLanguage.en: 'Retail Sales Subtotal',
      AppLanguage.om: 'Ida\'ama Gurgurtaa Meeshaalee',
      AppLanguage.am: 'የዕቃዎች ሽያጭ ድምር',
    },
    'retailUnitsLabel': {
      AppLanguage.en: 'items sold',
      AppLanguage.om: 'meeshaalee gurguraman',
      AppLanguage.am: 'የተሸጡ ዕቃዎች',
    },
    'recordRetailSale': {
      AppLanguage.en: 'Record Sale',
      AppLanguage.om: 'Gurgurtaa Galmeessi',
      AppLanguage.am: 'ሽያጭ መዝግብ',
    },
    'retailSaleRecordedToast': {
      AppLanguage.en: 'Retail item sale recorded!',
      AppLanguage.om: 'Gurgurtaan meeshaa galmaa\'eera!',
      AppLanguage.am: 'የዕቃ ሽያጭ ተመዝግቧል!',
    },
    'recentRetailSales': {
      AppLanguage.en: 'Recent Item Sales',
      AppLanguage.om: 'Gurgurtaa Dhihoo',
      AppLanguage.am: 'የቅርብ ጊዜ ሽያጮች',
    },
    'retailSalesTab': {
      AppLanguage.en: 'Retail Sales',
      AppLanguage.om: 'Gurgurtaa',
      AppLanguage.am: 'ሽያጮች',
    },
    'addRetailItem': {
      AppLanguage.en: 'Add Retail Item',
      AppLanguage.om: 'Meeshaa Haaraa Dabali',
      AppLanguage.am: 'አዲስ የሚሸጥ ዕቃ ጨምር',
    },
    'retailStockSection': {
      AppLanguage.en: 'Retail Shop Stock',
      AppLanguage.om: 'Kuusaa Meeshaalee Gurgurtaa',
      AppLanguage.am: 'የሚሸጡ ዕቃዎች ክምችት',
    },
    'restockRetailItem': {
      AppLanguage.en: 'Restock',
      AppLanguage.om: 'Kuusaa Guuti',
      AppLanguage.am: 'ክምችት ጨምር',
    },
    'sellingPriceLabel': {
      AppLanguage.en: 'Selling Price (ETB)',
      AppLanguage.om: 'Gatii Gurgurtaa (ETB)',
      AppLanguage.am: 'የመሸጫ ዋጋ (ብር)',
    },
    'stationShopTitle': {
      AppLanguage.en: 'Station Care & Accessories Shop',
      AppLanguage.om: 'Suuqii Meeshaalee Buufataa',
      AppLanguage.am: 'በማዕከሉ የሚሸጡ ዕቃዎች',
    },
    'availableAtCashierDesk': {
      AppLanguage.en: 'Available for purchase at Cashier Desk',
      AppLanguage.om: 'Kaasharii biratti argama',
      AppLanguage.am: 'በካሸር ዴስክ መግዛት ይችላሉ',
    },
    'buyerOptionalHint': {
      AppLanguage.en: 'Customer / Plate (optional)',
      AppLanguage.om: 'Maqaa / Gabatee (dirqama miti)',
      AppLanguage.am: 'ደንበኛ / ሰሌዳ (አማራጭ)',
    },
    'qtyLabel': {
      AppLanguage.en: 'Qty',
      AppLanguage.om: 'Baay\'ina',
      AppLanguage.am: 'ብዛት',
    },
    'inStockLabel': {
      AppLanguage.en: 'In Stock',
      AppLanguage.om: 'Kuusaa Keessa',
      AppLanguage.am: 'በመጋዘን',
    },
    'retailTxRefHint': {
      AppLanguage.en: 'Transaction Ref (optional)',
      AppLanguage.om: 'Lakkoofsa Ragaa (dirqama miti)',
      AppLanguage.am: 'የግብይት ቁጥር (አማራጭ)',
    },
    'noRetailItemsAvailable': {
      AppLanguage.en: 'No retail items configured yet',
      AppLanguage.om: 'Meeshaan gurgurtaa hin qophoofne',
      AppLanguage.am: 'የሚሸጡ ዕቃዎች ገና አልተጨመሩም',
    },
    'lowStockLabel': {
      AppLanguage.en: 'Low Stock',
      AppLanguage.om: 'Kuusaa Xiqqaa',
      AppLanguage.am: 'ዝቅተኛ ክምችት',
    },
    'retailValueLabel': {
      AppLanguage.en: 'Retail Value',
      AppLanguage.om: 'Gatii Kuusaa',
      AppLanguage.am: 'ጠቅላላ የዕቃ ዋጋ',
    },
    'unitCostEtbLabel': {
      AppLanguage.en: 'Unit Cost (ETB)',
      AppLanguage.om: 'Gatii Bittaa (ETB)',
      AppLanguage.am: 'የግዢ ዋጋ (ብር)',
    },
    'unitPriceLabel': {
      AppLanguage.en: 'Unit Price',
      AppLanguage.om: 'Gatii Tokkoo',
      AppLanguage.am: 'የአንዱ ዋጋ',
    },
    'costShortLabel': {
      AppLanguage.en: 'Cost',
      AppLanguage.om: 'Baasii',
      AppLanguage.am: 'ወጪ',
    },
    'itemNameEnLabel': {
      AppLanguage.en: 'Item Name (English)',
      AppLanguage.om: 'Maqaa Meeshaa (Ingiliffa)',
      AppLanguage.am: 'የዕቃው ስም (በእንግሊዝኛ)',
    },
    'itemNameAmLabel': {
      AppLanguage.en: 'Item Name (Amharic)',
      AppLanguage.om: 'Maqaa Meeshaa (Amaariffa)',
      AppLanguage.am: 'የዕቃው ስም (በአማርኛ)',
    },
    'itemNameOmLabel': {
      AppLanguage.en: 'Item Name (Afaan Oromoo)',
      AppLanguage.om: 'Maqaa Meeshaa (Afaan Oromoo)',
      AppLanguage.am: 'የዕቃው ስም (በኦሮምኛ)',
    },
    'minThresholdLabel': {
      AppLanguage.en: 'Min Stock Alert Threshold',
      AppLanguage.om: 'Sadarkaa Akeekkachiisaa Kuusaa Gad-aanaa',
      AppLanguage.am: 'አነስተኛ የክምችት ማስጠንቀቂያ መጠን',
    },
    'editRetailItem': {
      AppLanguage.en: 'Edit Item',
      AppLanguage.om: 'Meeshaa Gulaali',
      AppLanguage.am: 'ዕቃውን አስተካክል',
    },
    'activeForSaleLabel': {
      AppLanguage.en: 'Active for Sale',
      AppLanguage.om: 'Gurgurtaaf Qophii',
      AppLanguage.am: 'ለሽያጭ ዝግጁ',
    },
    'deleteRetailItemTitle': {
      AppLanguage.en: 'Delete Retail Item',
      AppLanguage.om: 'Meeshaa Gurgurtaa Haqii',
      AppLanguage.am: 'የሚሸጥ ዕቃ ሰርዝ',
    },
    'manageRetailItemsCard': {
      AppLanguage.en: 'Retail Items & Prices',
      AppLanguage.om: 'Meeshaalee & Gatiiwwan',
      AppLanguage.am: 'የሚሸጡ ዕቃዎች እና ዋጋ',
    },
    'manageRetailItemsSub': {
      AppLanguage.en: 'Add new items, edit unit prices & delete products',
      AppLanguage.om: 'Meeshaa haaraa dabali, gatii sirreessi, haqii',
      AppLanguage.am: 'አዲስ ዕቃ ይጨምሩ፣ ዋጋ ያስተካክሉ ወይም ይሰርዙ',
    },
    'phoneCarpetIntakeSub': {
      AppLanguage.en: 'Phone intake for carpet cleaning (Station / Valet / Home)',
      AppLanguage.om: 'Galmee bilbilaa dhiqa karpeetii (Buufata / Fudhachuu / Mana)',
      AppLanguage.am: 'የምንጣፍ እጥበት የስልክ ምዝገባ (ጣቢያ / ማመላለሻ / ቤት)',
    },
    'duplicateReceiptNotice': {
      AppLanguage.en: 'Duplicate receipt blocked — already used for',
      AppLanguage.om: 'Nagaheen irra deddeebi\'eera — kanaan dura kan itti fayyadame',
      AppLanguage.am: 'ይህ የደረሰኝ ቁጥር ቀደም ብሎ ጥቅም ላይ ውሏል፦',
    },
    'strictSentinelRequiredNotice': {
      AppLanguage.en: 'Bank credit SMS must be received by Sentinel before completing.',
      AppLanguage.om: 'Xumuruuf ergaan SMS baankii Sentinel bira gahuu qaba.',
      AppLanguage.am: 'ክፍያውን ለማጠናቀቅ የባንክ ኤስኤምኤስ መድረሱ መረጋገጥ አለበት።',
    },
    'tapItemToSellHint': {
      AppLanguage.en: 'Tap any item below to view unit price & checkout',
      AppLanguage.om: 'Gatii tokkoo fi kaffaltiif meeshaa tuqi',
      AppLanguage.am: 'ዋጋ ለማየት እና ሽያጭ ለመፈጸም ዕቃውን ይንኩ',
    },
    'cancelRetailPurchase': {
      AppLanguage.en: 'Cancel Purchase',
      AppLanguage.om: 'Bittaa Haqi',
      AppLanguage.am: 'ግዢ ሰርዝ',
    },
    'cancelRetailPurchaseTitle': {
      AppLanguage.en: 'Cancel Retail Purchase',
      AppLanguage.om: 'Bittaa Meeshaa Haquu',
      AppLanguage.am: 'የችርቻሮ ሽያጭ መሰረዝ',
    },
    'cancelRetailPurchaseSubtitle': {
      AppLanguage.en: 'Provide a reason for refunding the customer. The item will be returned to store inventory and the accountant and admin will be notified.',
      AppLanguage.om: 'Sababa maamilichaaf maallaqa deebisuuf ibsi. Meeshaan gara kuusaatti deebi\'a akkasumas oodiitariin fi adminiin ni beeksifama.',
      AppLanguage.am: 'ለደንበኛው ተመላሽ የተደረገበትን ምክንያት ያስገቡ። እቃው ወደ መጋዘን ክምችት ይመለሳል እንዲሁም አካውንታንትና አድሚን ይገለጻል።',
    },
    'cancellationReason': {
      AppLanguage.en: 'Cancellation Reason',
      AppLanguage.om: 'Sababa Haqumsaa',
      AppLanguage.am: 'የስረዛ ምክንያት',
    },
    'cancellationReasonHint': {
      AppLanguage.en: 'e.g., Customer changed mind, wrong item selected',
      AppLanguage.om: 'Fkn: Maamilichi yaada jijjiire, meeshaa dogoggoraa filatame',
      AppLanguage.am: 'ለምሳሌ፡ ደንበኛ ሃሳብ ቀየረ፣ የተሳሳተ እቃ ተመርጦ ነበር',
    },
    'enterCancellationReason': {
      AppLanguage.en: 'Please enter a cancellation reason',
      AppLanguage.om: 'Moo sababa haqumsaa galchaa',
      AppLanguage.am: 'እባክዎ የስረዛ ምክንያት ያስገቡ',
    },
    'confirmCancellation': {
      AppLanguage.en: 'Confirm Cancellation & Restock',
      AppLanguage.om: 'Haquumsa Mirkaneessi & Deebisi',
      AppLanguage.am: 'ስረዛውን አረጋግጥና እቃውን መልስ',
    },
    'retailSaleCancelledToast': {
      AppLanguage.en: 'Retail purchase cancelled and stock restored to inventory.',
      AppLanguage.om: 'Bittiin meeshaa haqamee gara kuusaatti deebi\'eera.',
      AppLanguage.am: 'የችርቻሮ ሽያጭ ተሰርዟል፤ እቃውም ወደ ክምችት ተመልሷል።',
    },
    'cancelBookingCustomerLeft': {
      AppLanguage.en: 'Customer Left (Delete)',
      AppLanguage.om: 'Maamilichi Dhaqe (Haqi)',
      AppLanguage.am: 'ደንበኛ ሳይታጠብ ሄዷል (ሰርዝ)',
    },
    'cancelBookingConfirmTitle': {
      AppLanguage.en: 'Cancel Booking & Release Bay?',
      AppLanguage.om: 'Boosisa Haqanii Beeyii Bilisa Gochuu?',
      AppLanguage.am: 'ቦኪንግ ሰርዘው ቤዩን ነጻ ያድርጉ?',
    },
    'cancelBookingConfirmDesc': {
      AppLanguage.en: 'Are you sure the customer left without washing? The assigned bay will be freed immediately and this vehicle will be removed from the queue.',
      AppLanguage.om: 'Dhuguma maamilichi utuu hin dhiqatin deemee? Beeyiin yeruma sana bilisa ta\'a akkasumas konkolaataan sarara keessaa ni haqama.',
      AppLanguage.am: 'ደንበኛው መኪናውን ሳያጥብ መሄዱ እርግጠኛ ነዎት? የተመደበው ቤይ ወዲያውኑ ነጻ ይሆናል፤ መኪናውም ከተራ ዝርዝር ይሰረዛል።',
    },
    'retailLowStockAlertTitle': {
      AppLanguage.en: 'Retail Shop Low Stock Alert',
      AppLanguage.om: 'Akeekkachiisa Meeshaalee Dukaanaa Dhumachaa Jiran',
      AppLanguage.am: 'የሱቅ ችርቻሮ እቃዎች ዝቅተኛ ክምችት ማስጠንቀቂያ',
    },
  };

  static const Map<String, Map<AppLanguage, List<String>>> _packageFeatures = {
    'pkg_silver': {
      AppLanguage.en: [
        'High-pressure undercarriage & wheel arch pre-rinse',
        'Touchless snow foam body soak',
        'Hand wash with microfiber mitts',
        'Rims & tire surface cleaning',
        'Spot-free rinse & streak-free microfiber hand dry',
      ],
      AppLanguage.om: [
        'Jala makiinaafi naannoo gommaa dhiibbaa bishaaniin dhiqquu',
        'Hoomaa bishaaniitiin qaama makiinaa jiisuu',
        'Huccuu maayikiroofaayiberiin harkaan dhiqquu',
        'Qulqullina riimiifi fuula gommaa',
        'Bishaaniin dhiqanii haxaa\'uun gogsuu',
      ],
      AppLanguage.am: [
        'ከፍተኛ የውሃ ግፊት የመኪና ስር እና የጎማ ክልል ቅድመ-እጥበት',
        'የመኪና አካል በሳሙና አረፋ ማራስ',
        'በማይክሮፋይበር ስፖንጅ በእጅ በጥንቃቄ ማጠብ',
        'የሪምና የጎማ ውጫዊ ገጽታ ማጽዳት',
        'ውሃውን በሚገባ አውርዶ በማይክሮፋይበር ፎጣ ማድረቅ',
      ],
    },
    'pkg_gold': {
      AppLanguage.en: [
        'Complete Basic / Silver Wash included',
        'Machine high-gloss body polish application',
        'Long-lasting silicone tire dressing & shine',
        'Exterior glass polish & door jamb wipe-down',
      ],
      AppLanguage.om: [
        'Dhiqannaa Bu\'uuraa / Meetaa guutuun dabalameera',
        'Qaama makiinaa maashiniin pooliishii gochuun calaqqisiisuu',
        'Gommaa siilikooniin kuulee bareechuu',
        'Daawwitii alaa fi kutaalee balbalaa haxaa\'uu',
      ],
      AppLanguage.am: [
        'ሙሉ የቤሲክ / ሲልቨር እጥበት ተካቷል',
        'በማሽን የሚሰራ የቦዲ ፖሊሽ ማብሪያ',
        'ለረጅም ጊዜ የሚቆይ የጎማ ሲሊኮን ማብሪያ',
        'የውጭ መስታወት ፖሊሽ እና የበር ክፈፎች ጽዳት',
      ],
    },
    'pkg_plat_interior': {
      AppLanguage.en: [
        'All passenger seats removed for extraction',
        'Floor carpets shampooed & pressure washed',
        'Roof lining high-heat steam sanitization',
        'Dashboard, vents, glove box & console detailing',
        'Air conditioning duct deodorization',
        'Leather conditioning / upholstery UV shield',
      ],
      AppLanguage.om: [
        'Barcumti hundinuu keessaa baafamee dhiqama',
        'Karpeetiin lafaa shaampuudhaan dhiqamee miicawa',
        'Baaxiin makiinaa hurka bishaaniitiin (istiimii) qulqullaa\'a',
        'Daashboordii, ujummoo qilleensaa fi saanduqa qulqulleessuu',
        'Fooyya\'iinsa qilleensa koondeeshinara keessoo',
        'Gogaa barcumaa eeguufi qulqulleessuu',
      ],
      AppLanguage.am: [
        'ሁሉም የመኪናው ወንበሮች ወጥተው በጥልቅ ይታጠባሉ',
        'የወለል ምንጣፎች በሻምፑ እና በውሃ ግፊት ይታጠባሉ',
        'የመኪናው ጣሪያ በከፍተኛ የእንፋሎት ሙቀት ማጽዳት',
        'ዳሽቦርድ፣ የአየር ማስገቢያዎችና የጓንት ሳጥን ዝርዝር ጽዳት',
        'የአየር ማቀዝቀዣ ቱቦዎች ጀርም ማጥፋትና ሽታ ማስወገድ',
        'የቆዳ ወንበሮች እንክብካቤ እና የፀሐይ መከላከያ ቅባት',
      ],
    },
    'pkg_plat_ext_a': {
      AppLanguage.en: [
        'Full exterior hand wash & clay bar decontamination',
        'Machine paint correction & gloss enhancement',
        'Chemical removal of Bishoftu lake water spots',
        'Hydrophobic paint sealant protection',
      ],
      AppLanguage.om: [
        'Dhiqannaa alaa guutuu fi xurii dhabamsiisuu',
        'Halluu makiinaa maashiniin haaromsuu fi calaqqisiisuu',
        'Mallattoo bishaan haroo Bishooftuu keemikaalaan balleessuu',
        'Eegumsa halluu makiinaa bishaan ittisu',
      ],
      AppLanguage.am: [
        'ሙሉ የውጭ እጥበት እና የቆሻሻ ማጽጃ ህክምና',
        'በማሽን የቀለም ማስተካከል እና የማብራት ስራ',
        'የቢሾፍቱ ሀይቅ ውሃ ምልክቶችን በኬሚካል ማስወገድ',
        'ውሃ የማያሲዝ የቀለም መከላከያ ሽፋን',
      ],
    },
    'pkg_plat_ext_b': {
      AppLanguage.en: [
        'All Platinum Exterior Level A services included',
        'Brake dust removal & wheel well acid wash',
        'Ceramic rim protective gloss coating',
        'Exterior plastic trim & bumper restoration',
      ],
      AppLanguage.om: [
        'Tajaajilli Pulaatiiniyemii Alaa Paakeejii A hundi dabalameera',
        'Xurii biriikii fi naannoo gommaa asidiin qulqulleessuu',
        'Riimii makiinaa pooliishiidhaan eeguu',
        'Pilaastikoota alaa fi baamperii haaromsuu',
      ],
      AppLanguage.am: [
        'ሁሉም የፕላቲነም ውጭ ፓኬጅ ኤ አገልግሎቶች ተካተዋል',
        'የፍሬን አቧራ እና የጎማ ስር በልዩ አሲድ ማጠብ',
        'የሴራሚክ ሪም መከላከያ እና ማብሪያ ሽፋን',
        'የውጭ ፕላስቲኮች እና ባምፐር ማደስ',
      ],
    },
    'pkg_plat_ext_c': {
      AppLanguage.en: [
        'All Platinum Exterior Level A & B services included',
        'Dual-stage headlight wet-sanding & UV yellowing removal',
        'Chrome & metal trim brightening polish',
        'Hydrophobic rain-repellent windshield treatment',
      ],
      AppLanguage.om: [
        'Tajaajilli Pulaatiiniyemii Alaa Paakeejii A fi B hundi dabalameera',
        'Ifa fuulduraa (foolii) qulqulleessuu fi keelloo balleessuu',
        'Sibilaafi kiroomii makiinaa calaqqisiisuu',
        'Daawwitii fuulduraa bishaan ittisuun yaaluu',
      ],
      AppLanguage.am: [
        'ሁሉም የፕላቲነም ውጭ ፓኬጅ ኤ እና ቢ አገልግሎቶች ተካተዋል',
        'የፊት መብራት ማጽዳት፣ ማከክ እና ቢጫነትን ማስወገድ',
        'የክሮም እና የብረት ክፍሎችን የማብራት ፖሊሽ',
        'ለፊት መስታወት የዝናብ ውሃ መከላከያ ህክምና',
      ],
    },
    'pkg_diamond_a': {
      AppLanguage.en: [
        'Full Platinum Interior Detailing (seats & carpets out)',
        'Machine body polish & paint correction',
        'Mineral hard water spot removal',
        'Cabin antibacterial steam sanitization',
      ],
      AppLanguage.om: [
        'Pulaatiiniyemii Keessoo Guutuu (barcumtiifi karpeetiin baafamee)',
        'Qaama makiinaa maashiniin pooliishii gochuufi halluu haaromsuu',
        'Mallattoo bishaanii keemikaalaan balleessuu',
        'Keessa makiinaa hurka bishaaniin baakteeriyaa balleessuu',
      ],
      AppLanguage.am: [
        'ሙሉ የፕላቲነም የውስጥ ዲቴይሊንግ (ወንበርና ምንጣፍ ወጥቶ)',
        'በማሽን የቦዲ ፖሊሽ እና የቀለም ማስተካከል',
        'የውሃ እና የጨው ምልክቶችን በኬሚካል ማጥፋት',
        'የመኪናውን ውስጠኛ ክፍል በእንፋሎት ጀርም ማጽዳት',
      ],
    },
    'pkg_diamond_b': {
      AppLanguage.en: [
        'Full Platinum Interior Detailing (seats & carpets out)',
        'Machine body polish & water spot removal',
        'Deep wheel arch, rim & tire detailing',
        'Engine compartment dress & UV interior balm',
      ],
      AppLanguage.om: [
        'Pulaatiiniyemii Keessoo Guutuu (barcumtiifi karpeetiin baafamee)',
        'Qaama makiinaa pooliishii gochuufi bishaan balleessuu',
        'Naannoo gommaa, riimiifi gommaa gadi-fageenyaan qulqulleessuu',
        'Kutaa motoraa bareechuu fi keessoo eeguu',
      ],
      AppLanguage.am: [
        'ሙሉ የፕላቲነም የውስጥ ዲቴይሊንግ (ወንበርና ምንጣፍ ወጥቶ)',
        'በማሽን የቦዲ ፖሊሽ እና የውሃ ምልክት ማጥፋት',
        'የጎማ ስር፣ የሪምና የጎማ ጥልቅ ዲቴይሊንግ',
        'የሞተር ክፍል ማጽዳትና የውስጥ ፕላስቲክ መከላከያ ቅባት',
      ],
    },
    'pkg_diamond_full': {
      AppLanguage.en: [
        'Complete Platinum Interior Detailing (seats & carpets out)',
        'Complete Platinum Exterior Level C Suite',
        'Dual-stage headlight restoration & ceramic seal',
        'Complete air conditioning deodorization & engine wipe',
      ],
      AppLanguage.om: [
        'Pulaatiiniyemii Keessoo Guutuu (barcumtiifi karpeetiin baafamee)',
        'Pulaatiiniyemii Alaa Sadarkaa C guutummaatti',
        'Ifa fuulduraa haaromsuu fi eegumsa seeraamikii',
        'Koondeeshinara qulqulleessuu fi motora haxaa\'uu',
      ],
      AppLanguage.am: [
        'የተሟላ የፕላቲነም የውስጥ ዲቴይሊንግ (ወንበርና ምንጣፍ ወጥቶ)',
        'የተሟላ የፕላቲነም የውጭ ደረጃ ሲ አገልግሎት',
        'የፊት መብራትን ሙሉ በሙሉ ማደስና ሴራሚክ ማበብ',
        'ሙሉ የአየር ማቀዝቀዣ ሽታ ማስወገድና የሞተር ጽዳት',
      ],
    },
    'pkg_engine_chem': {
      AppLanguage.en: [
        'Basic / Silver exterior body wash included',
        'Safe chemical degreaser on engine block & firewall',
        'Low-pressure controlled grime rinse',
        'Silicone hose & rubber component conditioning',
      ],
      AppLanguage.om: [
        'Dhiqannaa alaa Bu\'uuraa / Meetaa dabalameera',
        'Motoora keemikaalaan dhiqquu fi zayita dhabamsiisuu',
        'Bishaaniin to\'atamee gogsuu',
        'Ujummoolee gommaa fi qodaa motooraa haaromsuu',
      ],
      AppLanguage.am: [
        'የቤሲክ / ሲልቨር የውጭ እጥበት ተካቷል',
        'የሞተር ብሎክን ደህንነቱ በተጠበቀ ኬሚካል ማጠብና ቅባት ማስወገድ',
        'በቁጥጥር ስር ባለ ዝቅተኛ የውሃ ግፊት ማጠብ',
        'የሞተር ቱቦዎችን እና የጎማ ክፍሎችን በሲሊኮን ማደስ',
      ],
    },

  };

  static String get(String key, AppLanguage lang) {
    return _strings[key]?[lang] ?? _strings[key]?[AppLanguage.en] ?? key;
  }

  static List<String> getPackageFeatures(String pkgKey, AppLanguage lang) {
    final pkgMap = _packageFeatures[pkgKey];
    if (pkgMap != null) {
      return pkgMap[lang] ?? pkgMap[AppLanguage.en] ?? const [];
    }
    return const [];
  }

  /// Maps any car wash service name (or ID) into the exact Master Table translation for AM/OM.
  static String translateServiceName(String name, dynamic lang) {
    AppLanguage targetLang = AppLanguage.en;
    if (lang is AppLanguage) {
      targetLang = lang;
    } else if (lang != null) {
      targetLang = AppLanguage.fromCode(lang.toString());
    }
    if (targetLang == AppLanguage.en) return name;

    // Check if key is already an exact service ID
    if (_strings.containsKey(name)) {
      return get(name, targetLang);
    }

    final lower = name.toLowerCase().trim();

    // 1.1 Body Hand Wash
    if (lower.contains('body hand wash') || lower.contains('body wash')) {
      return get('srv_body_wash', targetLang);
    }
    // 1.2 Tire Cleaning
    if (lower.contains('tire clean') || lower.contains('tire black')) {
      return get('srv_tire_clean', targetLang);
    }
    // 1.3 Window Polish & Cleaning
    if (lower.contains('window polish') || lower.contains('exterior glass') || lower.contains('window')) {
      return get('srv_window_polish', targetLang);
    }
    // 2.1 Machine Body Polish
    if (lower.contains('machine body polish') || lower.contains('machine polish')) {
      return get('srv_machine_polish', targetLang);
    }
    // 2.2 Scratch Removal
    if (lower.contains('scratch') || lower.contains('scuff')) {
      return get('srv_scratch_removal', targetLang);
    }
    // 2.3 Water Spot
    if (lower.contains('water spot')) {
      return get('srv_water_spot', targetLang);
    }
    // 3.1 Interior Vacuum
    if (lower.contains('interior vacuum') || lower.contains('vacuum floor') || (lower.contains('vacuum') && lower.contains('seat'))) {
      return get('srv_int_vacuum', targetLang);
    }
    // 3.2 Seat & Floor Carpet
    if ((lower.contains('seat') && lower.contains('carpet')) || lower.contains('seats out') || lower.contains('unbolted seat')) {
      return get('srv_seats_out', targetLang);
    }
    // 3.3 Roof Headliner
    if (lower.contains('roof') || lower.contains('headliner')) {
      return get('srv_roof_cleaning', targetLang);
    }
    // 3.4 Dashboard Detailing
    if (lower.contains('dashboard')) {
      return get('srv_dashboard_detailing', targetLang);
    }
    // 3.5 Door Panel
    if (lower.contains('door panel')) {
      return get('srv_door_panel', targetLang);
    }
    // 4.1 Engine Shampoo
    if (lower.contains('engine') && lower.contains('shampoo')) {
      return get('srv_engine_shampoo', targetLang);
    }
    // 4.2 Engine Degreasing / Chemical
    if (lower.contains('engine') && (lower.contains('chemical') || lower.contains('degreas') || lower.contains('rinse'))) {
      return get('srv_engine_chemical', targetLang);
    }
    // 4.3 Headlight Restoration
    if (lower.contains('headlight')) {
      return get('srv_headlight_restoration', targetLang);
    }
    // Plastic trim
    if (lower.contains('plastic trim')) {
      return get('srv_plastic_trim', targetLang);
    }
    // Diamond Detailing
    if (lower.contains('diamond')) {
      return get('srv_diamond_detailing', targetLang);
    }

    return name;
  }

  /// Maps category keywords into the exact Master Table translation for AM/OM.
  static String translateCategoryName(String category, dynamic lang) {
    AppLanguage targetLang = AppLanguage.en;
    if (lang is AppLanguage) {
      targetLang = lang;
    } else if (lang != null) {
      targetLang = AppLanguage.fromCode(lang.toString());
    }
    final lower = category.toLowerCase().trim();
    if (lower == 'exterior' || lower.contains('exterior')) {
      return get('cat_exterior', targetLang);
    }
    if (lower == 'polish' || lower.contains('polish') || lower.contains('paint')) {
      return get('cat_polish', targetLang);
    }
    if (lower == 'interior' || lower.contains('interior')) {
      return get('cat_interior', targetLang);
    }
    if (lower == 'engine' || lower.contains('engine') || lower == 'specialty' || lower.contains('specialty')) {
      return get('cat_engine', targetLang);
    }
    return category;
  }
}
