# فكّرها | Fakkarha

لعبة ألغاز عربية خفيفة: خمن الفيلم أو الأكلة أو المثل أو الحيوان من مجموعة إيموجي.

## المميزات
- 100 مرحلة عربية موزعة على خمسة تصنيفات.
- تعمل دون إنترنت بعد التثبيت.
- حفظ المرحلة والنقاط والعملات تلقائيًا.
- تلميحات وتخطي المراحل باستخدام العملات.
- واجهة عربية RTL وتصميم داكن.

## المتطلبات
- Flutter SDK (Dart 3.3 أو أحدث)
- Android SDK عند بناء نسخة أندرويد

## التشغيل محليًا
```bash
flutter pub get
flutter run
```

## إنشاء أيقونة أندرويد
الأيقونة الأصلية موجودة في `assets/app_icon.png` (1024×1024). بعد تثبيت الحزم نفّذ:
```bash
dart run flutter_launcher_icons
```
سيتم توليد أيقونات التطبيق داخل مجلد Android.

## بناء APK
```bash
flutter build apk --release
```
الناتج: `build/app/outputs/flutter-apk/app-release.apk`

## بناء Android App Bundle (AAB)
```bash
flutter build appbundle --release
```
الناتج: `build/app/outputs/bundle/release/app-release.aab`

## الرفع إلى GitHub
1. أنشئ مستودعًا جديدًا باسم `fakkarha`.
2. ارفع محتويات هذا المجلد إلى المستودع.
3. لا ترفع مجلدات `build/` أو `.dart_tool/`؛ يتجاهلها ملف `.gitignore`.

## تعديل الأسئلة
عدّل `assets/levels.json`. كل مرحلة تحتوي على:
- `id`: رقم المرحلة
- `category`: التصنيف
- `emoji`: الرموز التعبيرية
- `answer`: الإجابة المقبولة
- `hint`: التلميح

## ملاحظة
هذا مشروع Flutter قابل للتطوير. يلزم تثبيت Flutter وAndroid SDK لبناء APK/AAB؛ ملفات المصدر وحدها ليست ملف تثبيت جاهزًا.
