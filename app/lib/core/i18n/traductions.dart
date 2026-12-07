// FICHIER PARTAGÉ — traductions : 'texte français': ('English', 'العربية').
// Ajouter ici chaque nouveau texte écrit dans tr('…') (test/i18n_test.dart le vérifie).
// Garder les {valeurs} identiques dans les trois langues.

const Map<String, (String, String)> traductions = {
  // ---------- Général
  'Langue': ('Language', 'اللغة'),
  "Choisissez la langue de l'application.": (
    'Choose the app language.',
    'اختر لغة التطبيق.',
  ),
  'Retour': ('Back', 'رجوع'),
  'Chargement': ('Loading', 'جارٍ التحميل'),
  'Réessayer': ('Try again', 'إعادة المحاولة'),
  'Modifier': ('Edit', 'تعديل'),
  'Effacer': ('Clear', 'مسح'),
  'Plus tard': ('Later', 'لاحقًا'),
  'DT': ('TND', 'د.ت'),
  'Une erreur est survenue. Réessayez.': (
    'Something went wrong. Please try again.',
    'حدث خطأ. أعد المحاولة.',
  ),
  'Une erreur est survenue ({code}).': (
    'Something went wrong ({code}).',
    'حدث خطأ ({code}).',
  ),
  'À développer par : {dev}': ('To be built by: {dev}', 'يطوّرها: {dev}'),

  // ---------- Onglets
  'Accueil': ('Home', 'الرئيسية'),
  'Offres': ('Rides', 'العروض'),
  'Demandes': ('Requests', 'الطلبات'),
  'Profil': ('Profile', 'الملف الشخصي'),

  // ---------- Connexion / inscription (Dev A)
  'Covoiturez en toute confiance.': (
    'Carpool with confidence.',
    'تنقّل مع الآخرين بكل ثقة.',
  ),
  'Numéro de téléphone': ('Phone number', 'رقم الهاتف'),
  'Mot de passe': ('Password', 'كلمة المرور'),
  'Entrez votre mot de passe.': ('Enter your password.', 'أدخل كلمة المرور.'),
  'Mot de passe oublié ?': ('Forgot password?', 'نسيت كلمة المرور؟'),
  'Se connecter': ('Log in', 'تسجيل الدخول'),
  'Créer un compte': ('Create an account', 'إنشاء حساب'),
  "En continuant, vous acceptez les conditions d'utilisation de CarGo.": (
    "By continuing, you accept CarGo's terms of use.",
    'بالمتابعة، فإنك توافق على شروط استخدام CarGo.',
  ),
  'Un seul compte pour voyager comme passager et proposer vos trajets comme conducteur.':
      (
        'One account to ride as a passenger and offer your trips as a driver.',
        'حساب واحد للسفر كراكب ولعرض رحلاتك كسائق.',
      ),
  'Prénom': ('First name', 'الاسم'),
  'Nom': ('Last name', 'اللقب'),
  'prénom': ('first name', 'الاسم'),
  'nom': ('last name', 'اللقب'),
  '6 caractères minimum': ('At least 6 characters', '6 أحرف على الأقل'),
  '6 caractères minimum.': ('At least 6 characters.', '6 أحرف على الأقل.'),
  'Confirmer le mot de passe': ('Confirm password', 'تأكيد كلمة المرور'),
  'Les mots de passe ne correspondent pas.': (
    'Passwords do not match.',
    'كلمتا المرور غير متطابقتين.',
  ),
  'Créer mon compte': ('Create my account', 'إنشاء حسابي'),
  'Déjà inscrit ?': ('Already registered?', 'لديك حساب بالفعل؟'),
  'Bienvenue {prenom} !': ('Welcome {prenom}!', 'مرحبًا {prenom}!'),
  // Connexion par numéro ou e-mail, mot de passe oublié (Dev A)
  'Numéro ou e-mail': ('Phone or email', 'الرقم أو البريد الإلكتروني'),
  '22 345 678 ou nom@exemple.tn': (
    '22 345 678 or name@example.com',
    '22 345 678 أو name@example.com',
  ),
  'Adresse e-mail': ('Email address', 'البريد الإلكتروني'),
  'Entrez votre adresse e-mail.': (
    'Enter your email address.',
    'أدخل بريدك الإلكتروني.',
  ),
  'Adresse e-mail invalide.': (
    'Invalid email address.',
    'بريد إلكتروني غير صالح.',
  ),
  'Entrez votre numéro ou votre e-mail.': (
    'Enter your phone number or email.',
    'أدخل رقمك أو بريدك الإلكتروني.',
  ),
  'Numéro à 8 chiffres ou adresse e-mail valide.': (
    '8-digit number or valid email address.',
    'رقم من 8 أرقام أو بريد إلكتروني صالح.',
  ),
  'Numéro, e-mail ou mot de passe incorrect.': (
    'Incorrect phone, email or password.',
    'الرقم أو البريد الإلكتروني أو كلمة المرور غير صحيحة.',
  ),
  'Un compte existe déjà avec cet e-mail.': (
    'An account already exists with this email.',
    'يوجد حساب بهذا البريد الإلكتروني بالفعل.',
  ),
  'Aucun compte avec ce numéro ou cet e-mail.': (
    'No account with this phone number or email.',
    'لا يوجد حساب بهذا الرقم أو البريد الإلكتروني.',
  ),
  "Aucun e-mail n'est lié à ce compte.": (
    'No email is linked to this account.',
    'لا يوجد بريد إلكتروني مرتبط بهذا الحساب.',
  ),
  'Mot de passe oublié': ('Forgot password', 'نسيت كلمة المرور'),
  "Entrez le numéro ou l'e-mail de votre compte. Nous enverrons à votre e-mail un lien pour choisir un nouveau mot de passe.":
      (
        'Enter the phone number or email of your account. We will send a link to your email to choose a new password.',
        'أدخل رقم حسابك أو بريده الإلكتروني. سنرسل إلى بريدك رابطًا لاختيار كلمة مرور جديدة.',
      ),
  'Envoyer le lien': ('Send the link', 'إرسال الرابط'),
  'Lien envoyé !': ('Link sent!', 'تم إرسال الرابط!'),
  'Un lien a été envoyé à {email}. Ouvrez-le pour choisir un nouveau mot de passe, puis reconnectez-vous.':
      (
        'A link was sent to {email}. Open it to choose a new password, then log in again.',
        'أُرسل رابط إلى {email}. افتحه لاختيار كلمة مرور جديدة، ثم سجّل الدخول من جديد.',
      ),
  'Rien reçu ? Regardez dans les courriers indésirables.': (
    'Nothing received? Check your spam folder.',
    'لم يصلك شيء؟ تحقّق من مجلد الرسائل غير المرغوب فيها.',
  ),
  'Retour à la connexion': ('Back to login', 'العودة إلى تسجيل الدخول'),
  'Renvoyer le lien': ('Resend the link', 'إعادة إرسال الرابط'),
  'Afficher le mot de passe': ('Show password', 'إظهار كلمة المرور'),
  'Masquer le mot de passe': ('Hide password', 'إخفاء كلمة المرور'),
  'Entrez votre numéro de téléphone.': (
    'Enter your phone number.',
    'أدخل رقم هاتفك.',
  ),
  'Numéro tunisien à 8 chiffres (ex. 22 345 678).': (
    '8-digit Tunisian number (e.g. 22 345 678).',
    'رقم تونسي من 8 أرقام (مثال: 22 345 678).',
  ),
  'Entrez votre {champ}.': ('Enter your {champ}.', 'أدخل {champ}.'),
  'Le {champ} est trop court.': (
    'The {champ} is too short.',
    '{champ} قصير جدًا.',
  ),
  'Choisissez un mot de passe.': ('Choose a password.', 'اختر كلمة مرور.'),
  'Un compte existe déjà avec ce numéro.': (
    'An account already exists with this number.',
    'يوجد حساب بهذا الرقم بالفعل.',
  ),
  'Mot de passe trop faible (6 caractères minimum).': (
    'Password too weak (at least 6 characters).',
    'كلمة المرور ضعيفة جدًا (6 أحرف على الأقل).',
  ),
  'Trop de tentatives. Réessayez dans quelques minutes.': (
    'Too many attempts. Try again in a few minutes.',
    'محاولات كثيرة جدًا. أعد المحاولة بعد بضع دقائق.',
  ),
  'Pas de connexion internet.': (
    'No internet connection.',
    'لا يوجد اتصال بالإنترنت.',
  ),
  'Ce compte a été désactivé.': (
    'This account has been disabled.',
    'تم تعطيل هذا الحساب.',
  ),
  'Le serveur ne répond pas. Vérifiez votre connexion et réessayez.': (
    'The server is not responding. Check your connection and try again.',
    'الخادم لا يستجيب. تحقق من اتصالك وأعد المحاولة.',
  ),
  "Serveur indisponible : Firebase n'est pas configuré.": (
    'Server unavailable: Firebase is not configured.',
    'الخادم غير متاح: لم يتم إعداد Firebase.',
  ),
  'Numéro de téléphone invalide.': (
    'Invalid phone number.',
    'رقم الهاتف غير صالح.',
  ),
  "Compte créé, mais le profil n'a pas pu être enregistré. Réessayez.": (
    'Account created, but the profile could not be saved. Try again.',
    'تم إنشاء الحساب، لكن تعذّر حفظ الملف الشخصي. أعد المحاولة.',
  ),

  // ---------- Profil et vérification (Dev A)
  'Se déconnecter': ('Log out', 'تسجيل الخروج'),
  'Pour publier un trajet': ('To publish a ride', 'لنشر رحلة'),
  'Ajoutez votre CIN et votre permis (recto et verso). Les passagers verront que votre identité est vérifiée.':
      (
        'Add your ID card and driving licence (front and back). Passengers will see that your identity is verified.',
        'أضف بطاقة التعريف ورخصة السياقة (الوجه والظهر). سيرى الركاب أن هويتك موثّقة.',
      ),
  'Vérifier mon identité': ('Verify my identity', 'توثيق هويتي'),
  'Vérifiez votre identité': ('Verify your identity', 'وثّق هويتك'),
  "Avant votre premier trajet publié, ajoutez votre CIN et votre permis. Cette étape n'est demandée qu'une seule fois.":
      (
        'Before publishing your first ride, add your ID card and driving licence. This is only asked once.',
        'قبل نشر رحلتك الأولى، أضف بطاقة التعريف ورخصة السياقة. تُطلب هذه الخطوة مرة واحدة فقط.',
      ),
  'Impossible de vérifier votre compte. Vérifiez votre connexion et réessayez.':
      (
        'Unable to check your account. Check your connection and try again.',
        'تعذّر التحقق من حسابك. تحقق من اتصالك وأعد المحاولة.',
      ),
  "Le profil n'a pas pu être chargé. Vérifiez votre connexion.": (
    'The profile could not be loaded. Check your connection.',
    'تعذّر تحميل الملف الشخصي. تحقق من اتصالك.',
  ),
  'Conducteur depuis {annee}': ('Driver since {annee}', 'سائق منذ {annee}'),
  'Membre depuis {annee}': ('Member since {annee}', 'عضو منذ {annee}'),
  'Photo de profil de {nom}': (
    'Profile photo of {nom}',
    'صورة الملف الشخصي لـ {nom}',
  ),
  'Note moyenne': ('Average rating', 'متوسط التقييم'),
  'Avis': ('Reviews', 'التقييمات'),
  'Trajets': ('Rides', 'الرحلات'),
  'Avis reçus': ('Reviews received', 'التقييمات المستلمة'),
  "Pas encore d'avis. Les passagers peuvent noter un trajet une fois arrivés.":
      (
        'No reviews yet. Passengers can rate a ride once they arrive.',
        'لا توجد تقييمات بعد. يمكن للركاب تقييم الرحلة بعد الوصول.',
      ),
  'Identité vérifiée': ('Verified identity', 'هوية موثّقة'),
  '{n} étoiles sur 5': ('{n} stars out of 5', '{n} نجوم من 5'),
  'Vérification conducteur': ('Driver verification', 'توثيق السائق'),
  'Pour la sécurité des passagers, ajoutez votre ': (
    'For passenger safety, add your ',
    'من أجل سلامة الركاب، أضف ',
  ),
  'CIN': ('ID card', 'بطاقة التعريف'),
  ' et votre ': (' and your ', ' و'),
  'permis de conduire': ('driving licence', 'رخصة السياقة'),
  ". Cette étape n'est demandée qu'une seule fois.": (
    '. This is only asked once.',
    '. تُطلب هذه الخطوة مرة واحدة فقط.',
  ),
  "Carte d'identité (CIN)": ('ID card (CIN)', 'بطاقة التعريف الوطنية'),
  'Permis de conduire': ('Driving licence', 'رخصة السياقة'),
  'de la CIN': ('of the ID card', 'لبطاقة التعريف'),
  'du permis': ('of the licence', 'للرخصة'),
  'Recto': ('Front', 'الوجه'),
  'Verso': ('Back', 'الظهر'),
  'Photo du recto': ('Front photo', 'صورة الوجه'),
  'Photo du verso': ('Back photo', 'صورة الظهر'),
  'Photo du recto {doc}': ('Front photo {doc}', 'صورة الوجه {doc}'),
  'Photo du verso {doc}': ('Back photo {doc}', 'صورة الظهر {doc}'),
  'Ajoutée': ('Added', 'مُضافة'),
  'ajoutée': ('added', 'مُضافة'),
  'à ajouter': ('to add', 'للإضافة'),
  'Vos documents restent privés et ne sont jamais visibles par les autres utilisateurs.':
      (
        'Your documents stay private and are never visible to other users.',
        'تبقى وثائقك خاصة ولا يراها المستخدمون الآخرون أبدًا.',
      ),
  'Valider mes documents': ('Submit my documents', 'تأكيد وثائقي'),
  'Prendre une photo': ('Take a photo', 'التقاط صورة'),
  'Choisir dans la galerie': ('Choose from gallery', 'الاختيار من المعرض'),
  'Documents envoyés : votre identité est vérifiée.': (
    'Documents sent: your identity is verified.',
    'تم إرسال الوثائق: هويتك موثّقة.',
  ),
  'Envoi impossible. Réessayez.': (
    'Sending failed. Try again.',
    'تعذّر الإرسال. أعد المحاولة.',
  ),
  'Ajoutez les 4 photos (recto et verso).': (
    'Add the 4 photos (front and back).',
    'أضف الصور الأربع (الوجه والظهر).',
  ),
  'Connectez-vous pour envoyer vos documents.': (
    'Log in to send your documents.',
    'سجّل الدخول لإرسال وثائقك.',
  ),
  'Envoi impossible. Vérifiez votre connexion et réessayez.': (
    'Sending failed. Check your connection and try again.',
    'تعذّر الإرسال. تحقق من اتصالك وأعد المحاولة.',
  ),

  // ---------- Trajets : accueil, carte, offres (Dev B)
  'Où allez-vous ?': ('Where are you going?', 'إلى أين تذهب؟'),
  'Proposez un trajet': ('Offer a ride', 'اقترح رحلة'),
  'Chercher': ('Search', 'بحث'),
  'Publier': ('Publish', 'نشر'),
  'Départ': ('From', 'الانطلاق'),
  'Arrivée': ('To', 'الوصول'),
  'Départ le': ('Leaving on', 'الانطلاق يوم'),
  'Partir vers': ('Leave around', 'الانطلاق حوالي'),
  'Prix / place': ('Price / seat', 'السعر / مقعد'),
  'Publier le trajet': ('Publish the ride', 'نشر الرحلة'),
  'Chercher un trajet': ('Find a ride', 'ابحث عن رحلة'),
  'Moins de places': ('Fewer seats', 'مقاعد أقل'),
  'Plus de places': ('More seats', 'مقاعد أكثر'),
  '{n} place': ('{n} seat', '{n} مقعد'),
  '{n} places': ('{n} seats', '{n} مقاعد'),
  "Aujourd'hui": ('Today', 'اليوم'),
  'Demain': ('Tomorrow', 'غدًا'),
  'Choisissez un départ et une arrivée.': (
    'Choose a departure and an arrival.',
    'اختر نقطة الانطلاق والوصول.',
  ),
  'Indiquez un prix valide.': ('Enter a valid price.', 'أدخل سعرًا صالحًا.'),
  'Trajet publié : {depart} → {arrivee}': (
    'Ride published: {depart} → {arrivee}',
    'تم نشر الرحلة: {depart} ← {arrivee}',
  ),
  'Session expirée. Reconnectez-vous.': (
    'Session expired. Please log in again.',
    'انتهت الجلسة. سجّل الدخول مجددًا.',
  ),
  'Vérifiez votre identité avant de publier un trajet.': (
    'Verify your identity before publishing a ride.',
    'تحقق من هويتك قبل نشر رحلة.',
  ),
  'Informations du trajet incomplètes.': (
    'Ride details are incomplete.',
    'معلومات الرحلة غير مكتملة.',
  ),
  "L'heure de départ est déjà passée. Choisissez une heure à venir.": (
    'The departure time has already passed. Choose a later time.',
    'وقت الانطلاق قد مضى. اختر وقتًا لاحقًا.',
  ),
  'Le départ doit avoir lieu dans les 60 prochains jours.': (
    'The departure must be within the next 60 days.',
    'يجب أن يكون الانطلاق خلال الـ 60 يومًا القادمة.',
  ),
  "L'heure de départ n'est pas valide.": (
    'The departure time is not valid.',
    'وقت الانطلاق غير صالح.',
  ),
  'Le nombre de places doit être entre 1 et 8.': (
    'The number of seats must be between 1 and 8.',
    'يجب أن يكون عدد المقاعد بين 1 و8.',
  ),
  'Le prix par place doit être entre 0 et 200 DT.': (
    'The price per seat must be between 0 and 200 TND.',
    'يجب أن يكون سعر المقعد بين 0 و200 د.ت.',
  ),
  'Départ ou arrivée invalide. Choisissez-les à nouveau.': (
    'Invalid departure or arrival. Please choose them again.',
    'نقطة الانطلاق أو الوصول غير صالحة. اخترهما من جديد.',
  ),
  "Le départ et l'arrivée sont trop proches.": (
    'The departure and arrival are too close.',
    'نقطة الانطلاق والوصول قريبتان جدًا.',
  ),
  "Calcul de l'itinéraire…": ('Calculating route…', 'جارٍ حساب المسار…'),
  "Itinéraire routier indisponible — tracé à vol d'oiseau": (
    'Road route unavailable — showing a straight line',
    'مسار الطريق غير متاح — خط مستقيم',
  ),
  'par la route': ('by road', 'عبر الطريق'),
  'Choisir sur la carte': ('Choose on the map', 'اختر على الخريطة'),
  'Lieux proposés': ('Suggested places', 'أماكن مقترحة'),
  'Crédits de la carte': ('Map credits', 'حقوق الخريطة'),
  'Recherche sur OpenStreetMap…': (
    'Searching OpenStreetMap…',
    'جارٍ البحث في OpenStreetMap…',
  ),
  "Aucun lieu trouvé — touchez l'icône carte pour le placer vous-même.": (
    'No place found — tap the map icon to place it yourself.',
    'لم يتم العثور على أي مكان — المس أيقونة الخريطة لتحديده بنفسك.',
  ),
  "Choisir l'arrivée": ('Choose the arrival', 'اختر نقطة الوصول'),
  'Choisir le départ': ('Choose the departure', 'اختر نقطة الانطلاق'),
  'Touchez la carte pour placer le repère.': (
    'Tap the map to place the pin.',
    'المس الخريطة لوضع العلامة.',
  ),
  "Recherche de l'adresse…": (
    'Looking up the address…',
    'جارٍ البحث عن العنوان…',
  ),
  'Valider ce point': ('Confirm this point', 'تأكيد هذه النقطة'),
  'Ma position': ('My location', 'موقعي'),
  'Localisation en cours…': ('Locating…', 'جارٍ تحديد الموقع…'),
  'Partir de là où vous êtes': (
    'Start from where you are',
    'انطلق من مكانك الحالي',
  ),
  'Réglages': ('Settings', 'الإعدادات'),
  'Activez la localisation de votre téléphone pour utiliser votre position.': (
    "Turn on your phone's location to use your position.",
    'فعّل خدمة الموقع في هاتفك لاستخدام موقعك.',
  ),
  "CarGo n'a pas accès à votre position. Autorisez-la pour l'utiliser comme départ.":
      (
        "CarGo can't access your location. Allow it to use it as your departure.",
        'لا يمكن لـ CarGo الوصول إلى موقعك. اسمح بذلك لاستخدامه كنقطة انطلاق.',
      ),
  "L'accès à votre position est bloqué. Autorisez-le dans les réglages de l'appli.":
      (
        "Location access is blocked. Allow it in the app's settings.",
        'الوصول إلى موقعك محظور. اسمح به من إعدادات التطبيق.',
      ),
  'Position introuvable pour le moment. Réessayez dans un instant.': (
    "Can't find your location right now. Try again in a moment.",
    'تعذّر تحديد موقعك حاليًا. أعد المحاولة بعد لحظة.',
  ),
  'Offres de trajet': ('Ride offers', 'عروض الرحلات'),
  'Toutes': ('All', 'الكل'),
  'Pour mon trajet': ('For my trip', 'لرحلتي'),
  '{n} offre': ('{n} offer', '{n} عرض'),
  '{n} offres': ('{n} offers', '{n} عروض'),
  'Aucune offre pour votre trajet': (
    'No offers for your trip',
    'لا توجد عروض لرحلتك',
  ),
  'Aucune offre pour le moment': ('No offers yet', 'لا توجد عروض حاليًا'),
  'Essayez une autre heure ou un autre point de départ.': (
    'Try another time or another departure point.',
    'جرّب وقتًا آخر أو نقطة انطلاق أخرى.',
  ),
  'Modifier la recherche': ('Edit search', 'تعديل البحث'),
  'Choisissez votre trajet': ('Choose your trip', 'اختر رحلتك'),
  "Indiquez votre départ et votre arrivée dans l'Accueil pour voir les offres qui vous conviennent.":
      (
        'Enter your departure and arrival on the Home screen to see offers that suit you.',
        'حدّد نقطة الانطلاق والوصول في الصفحة الرئيسية لرؤية العروض المناسبة لك.',
      ),
  'Choisir mon trajet': ('Choose my trip', 'اختيار رحلتي'),
  'Offres indisponibles': ('Offers unavailable', 'العروض غير متاحة'),
  'Votre offre': ('Your offer', 'عرضك'),
  '★ {note} · {n} avis': ('★ {note} · {n} reviews', '★ {note} · {n} تقييم'),
  '{places} places · {prix} DT': (
    '{places} seats · {prix} TND',
    '{places} مقاعد · {prix} د.ت',
  ),
  '{places} place · {prix} DT': (
    '{places} seat · {prix} TND',
    '{places} مقعد · {prix} د.ت',
  ),

  // ---------- Aperçu d'une offre (Dev B, PR #40)
  "Fermer l'aperçu": ('Close preview', 'إغلاق المعاينة'),
  '{n} place libre': ('{n} seat left', '{n} مقعد شاغر'),
  '{n} places libres': ('{n} seats left', '{n} مقاعد شاغرة'),
  '{prix} DT / place': ('{prix} TND / seat', '{prix} د.ت / مقعد'),
  'Demander une place': ('Request a seat', 'اطلب مقعدًا'),
  'Nouveau conducteur': ('New driver', 'سائق جديد'),
  'Voir le profil': ('View profile', 'عرض الملف الشخصي'),

  // ---------- Demandes et paiement (Dev C)
  'Mode de paiement': ('Payment method', 'طريقة الدفع'),
  'Espèces': ('Cash', 'نقدًا'),
  'Payer le conducteur à bord': (
    'Pay the driver on board',
    'ادفع للسائق داخل السيارة',
  ),
  'Carte bancaire': ('Bank card', 'بطاقة بنكية'),
  "Paiement sécurisé dans l'appli": (
    'Secure in-app payment',
    'دفع آمن داخل التطبيق',
  ),
  'Envoyer la demande': ('Send request', 'إرسال الطلب'),
  'Demande envoyée à {nom} ({mode}).': (
    'Request sent to {nom} ({mode}).',
    'تم إرسال الطلب إلى {nom} ({mode}).',
  ),
  'Nouvelle demande': ('New request', 'طلب جديد'),
  'Acceptée': ('Accepted', 'مقبول'),
  'Refusée': ('Declined', 'مرفوض'),
  'Passager': ('Passenger', 'راكب'),
  'Trajet': ('Ride', 'الرحلة'),
  'Heure': ('Time', 'الساعة'),
  'Paiement': ('Payment', 'الدفع'),
  'Refuser': ('Decline', 'رفض'),
  'Accepter': ('Accept', 'قبول'),
  'Place réservée pour {nom}. Il est prévenu.': (
    'Seat booked for {nom}. They have been notified.',
    'تم حجز مقعد لـ {nom}. تم إعلامه.',
  ),
  'Demande de {nom} refusée.': (
    'Request from {nom} declined.',
    'تم رفض طلب {nom}.',
  ),
  'Si vous acceptez, la place est réservée et le passager est prévenu.': (
    'If you accept, the seat is booked and the passenger is notified.',
    'إذا قبلت، يُحجز المقعد ويتم إعلام الراكب.',
  ),
  'Aucune demande pour le moment': ('No requests yet', 'لا توجد طلبات حاليًا'),
  'Les passagers intéressés par vos trajets apparaîtront ici.': (
    'Passengers interested in your rides will appear here.',
    'سيظهر هنا الركاب المهتمون برحلاتك.',
  ),
  "à l'instant": ('just now', 'الآن'),
  'il y a {n} min': ('{n} min ago', 'منذ {n} د'),
  'il y a {n} h': ('{n} h ago', 'منذ {n} س'),

  // ---------- Avis (Dev C)
  'Trajet terminé': ('Ride completed', 'انتهت الرحلة'),
  'Notez votre trajet': ('Rate your ride', 'قيّم رحلتك'),
  'Touchez une étoile pour noter': ('Tap a star to rate', 'المس نجمة للتقييم'),
  'Mauvais': ('Bad', 'سيئ'),
  'Passable': ('Fair', 'مقبول'),
  'Bien': ('Good', 'جيد'),
  'Très bien': ('Very good', 'جيد جدًا'),
  'Excellent': ('Excellent', 'ممتاز'),
  '{libelle} · {n} sur 5': ('{libelle} · {n} out of 5', '{libelle} · {n} من 5'),
  '{n} sur 5': ('{n} out of 5', '{n} من 5'),
  'Ajouter un commentaire (facultatif)': (
    'Add a comment (optional)',
    'أضف تعليقًا (اختياري)',
  ),
  'Envoyer mon avis': ('Send my review', 'إرسال تقييمي'),
  'Merci, votre avis a été envoyé.': (
    'Thank you, your review has been sent.',
    'شكرًا، تم إرسال تقييمك.',
  ),
  'Merci !': ('Thank you!', 'شكرًا!'),
  'Vous avez donné {n} sur 5. Votre avis aide les autres passagers.': (
    'You gave {n} out of 5. Your review helps other passengers.',
    'لقد منحت {n} من 5. تقييمك يساعد الركاب الآخرين.',
  ),
};
