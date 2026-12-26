# 3D Iraqi House — GitHub Actions

هذا المشروع يولّد نموذج منزل ريفي عراقي ثلاثي الأبعاد باستخدام Blender Python، ويحفظ ملف Blender قابل للتحرير وصورة رندر.

## الملفات
- `HOUSE_PROMPT.md`: وصف التصميم.
- `house_generator.py`: يبني المشهد ثلاثي الأبعاد.
- `.github/workflows/generate-house.yml`: يشغّل Blender تلقائياً على GitHub Actions ويرفع الناتج كـ Artifact.

## التشغيل
1. افتح تبويب **Actions** في المستودع.
2. اختر **Generate 3D House from Description**.
3. اضغط **Run workflow** ثم Run.
4. عند انتهاء التشغيل بنجاح، افتح صفحة التشغيل ونزّل Artifact باسم **Iraqi-House-3D-Render**.
5. داخل الملف المضغوط ستجد `iraqi_house_render.png` (لقطة الرندر) و`iraqi_house.blend` (المجسم القابل للتحرير).

التشغيل أيضاً تلقائي عند Push إلى main.

## ملاحظة مهمة
هذا تنفيذ توليد هندسي إجرائي مبني على وصف ثابت داخل الملف، وليس مولّد AI حرّاً يفسّر أي وصف جديد. إذا أردت أن يحوّل أي prompt متغيّر إلى تصميم معماري جديد تلقائياً، يلزم توصيل نموذج لغوي عبر API secret. لا نضع مفاتيح API داخل الكود.
