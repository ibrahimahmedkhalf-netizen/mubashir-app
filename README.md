# مباشر أبوخليفة — تطبيق أندرويد

تطبيق أندرويد لموقع **مباشر من أبوخليفة** (https://ibrahimahmedkhalf-netizen.github.io/mubashir-abukhalifa/).
التطبيق غلاف WebView خفيف بيفتح الموقع جوه التطبيق من غير شريط عناوين، وبإحساس تطبيق أصلي.

- اسم التطبيق: مباشر أبوخليفة
- معرّف الحزمة: `eg.mubashir.abukhalifa`
- الإصدار: 1.0.0 (versionCode 1)
- أقل نسخة أندرويد: 7.0 (API 24) — بيشتغل على كل الموبايلات الحديثة
- الحجم: حوالي 580 كيلوبايت

## إيه اللي جوه التطبيق

- شاشة بداية بشعار المشروع على الخلفية الكحلي، واسم «مباشر أبوخليفة».
- الموقع بيفتح جوه التطبيق: JavaScript وDOM Storage شغالين، فالبيانات المحفوظة (زي مفتاح المساعد) بتفضل موجودة.
- زرار الرجوع بيرجع خطوة جوه الموقع، ولما يوصل لأول صفحة بيقفل التطبيق.
- اللينكات الخارجية (فيسبوك، واتساب `wa.me`، `tel:`، `mailto:`) بتفتح في تطبيقها الصح بره التطبيق.
- شاشة **«لا يوجد اتصال»** بزرار «حاول تاني» بدل صفحة خطأ المتصفح.
- تنزيل الملفات جوه التطبيق: زرار «تنزيل المنشور صورة» في استوديو التصميم بيحفظ الصورة في مجلد التنزيلات وبيطلّع رسالة تأكيد.
- اختيار صورة من الموبايل بيشتغل في صفحات النشر والتعديل.
- الأيقونة مأخوذة من أيقونات الموقع نفسه (`assets/icons/`).

## بناء الـ APK

### بالـ Gradle

محتاج JDK 17 و Android SDK (compileSdk 34) و Gradle 8.9 أو أحدث. الريبو مش فيه Gradle wrapper،
فاستخدم `gradle` المثبّت عندك (أو `gradle wrapper` مرة واحدة لتوليده):

```bash
gradle :app:assembleRelease
```

التوقيع بيقرأ من `keystore.properties` (شوف `keystore.properties.example`) — والملف ده والـ keystore مش موجودين في الريبو عن قصد.

### من غير Gradle

```bash
ANDROID_HOME=$HOME/android-sdk \
KEYSTORE=keystore/mubashir-release.jks \
KEYSTORE_ALIAS=mubashir \
KEYSTORE_PASS_FILE=/path/to/pass.txt \
./build-apk.sh
```

السكربت بيعمل: `aapt2 compile` → `aapt2 link` → `javac` → `d8` → `zipalign` → `apksigner`،
وبيطلع الملف في `build/apk/mubashir-app-1.0.0.apk`.

## التوقيع

- الـ keystore: `mubashir-release.jks` (alias `mubashir`) — **مش في الريبو**.
- بصمة شهادة التوقيع (SHA-256):
  `1f050647fe99fa9cdb985c0b5e1185cd4d3ee987c96f6a156b38899fef808d24`
- لازم نفس الـ keystore لتحديث التطبيق على موبايل المستخدمين؛ لو اتغيّر، لازم يمسحوا النسخة القديمة وينزّلوا من جديد.

## الإصدارات

كل نسخة جاهزة بتتنشر في صفحة Releases مع ملف الـ APK.
