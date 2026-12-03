-- Qimmah: trails seed data (13 trails + added ones) - Stage 3 database design
-- Run inside the db container so Arabic text is kept:
--   docker compose cp backend/seed/trails.sql db:/tmp/trails.sql
--   docker compose exec db sh -c "mysql -uroot -p<password> --default-character-set=utf8mb4 qimmah < /tmp/trails.sql"
SET NAMES utf8mb4;

DELETE FROM trails;

INSERT INTO trails
  (id, name, description, region, difficulty, distance, estimatedDuration, images, safetyTips)
VALUES
  (1, 'مسار الغاط التاريخي', 'يقع مسار الغاط التاريخي في الغاط بمنطقة الرياض. مسار سهل بطول 2.83 كم، ويبلغ مجموع الصعود فيه نحو 93 م، ويستغرق قطعه قرابة ساعة ونصف.', 'الغاط', 'easy', 2.83, 'ساعة ونصف', '["https://climbing.sa/wp-content/uploads/2026/09/IMG_0436-1024x768.jpg"]', '• احرص على ارتداء أحذية مناسبة للمشي الجبلي.
• احمل كمية كافية من الماء.
• تجنب المسارات خلال سوء الأحوال الجوية.
• اتبع اللوحات الإرشادية ولا تترك النفايات خلفك.
• احترم البيئة والنباتات ولا تقطف أو تعبث بالحياة الفطرية.
• استخدم وسائل الحماية من الشمس (قبعة، واقي شمسي).'),
  (2, 'مسار حوطة سدير', 'يقع مسار حوطة سدير في حوطة سدير بمنطقة الرياض. مسار سهل بطول 5.55 كم، ويبلغ مجموع الصعود فيه نحو 125 م، ويستغرق قطعه قرابة ساعتين.', 'حوطة سدير', 'easy', 5.55, 'ساعتان', '["https://climbing.sa/wp-content/uploads/2026/09/IMG_0485-1024x768.jpg"]', '• احرص على ارتداء أحذية مناسبة للمشي الجبلي.
• احمل كمية كافية من الماء.
• تجنب المسارات خلال سوء الأحوال الجوية.
• اتبع اللوحات الإرشادية ولا تترك النفايات خلفك.
• احترم البيئة والنباتات ولا تقطف أو تعبث بالحياة الفطرية.
• استخدم وسائل الحماية من الشمس (قبعة، واقي شمسي).'),
  (3, 'مسار جبل ثهلان', 'يقع مسار جبل ثهلان في الدوادمي بمنطقة الرياض. مسار متوسط الصعوبة بطول 5.47 كم، ويبلغ مجموع الصعود فيه نحو 566 م، ويستغرق قطعه قرابة 3 ساعات.', 'الدوادمي', 'moderate', 5.47, '3 ساعات', '["https://climbing.sa/wp-content/uploads/2026/09/IMG_0683-1024x768.jpg"]', '• احرص على ارتداء أحذية مناسبة للمشي الجبلي.
• احمل كمية كافية من الماء.
• تجنب المسارات خلال سوء الأحوال الجوية.
• اتبع اللوحات الإرشادية ولا تترك النفايات خلفك.
• احترم البيئة والنباتات ولا تقطف أو تعبث بالحياة الفطرية.
• استخدم وسائل الحماية من الشمس (قبعة، واقي شمسي).'),
  (4, 'مسارات الغاط التاريخية – مسار الحوطه', 'يقع مسار الحوطة، أحد مسارات الغاط التاريخية، في الغاط بمنطقة الرياض. مسار متوسط الصعوبة بطول 7.46 كم، ويبلغ مجموع الصعود فيه نحو 91 م، ويستغرق قطعه قرابة ساعتين ونصف.', 'الغاط', 'moderate', 7.46, 'ساعتان ونصف', '["https://climbing.sa/wp-content/uploads/2026/09/IMG_0586-1024x768.jpg"]', '• احرص على ارتداء أحذية مناسبة للمشي الجبلي.
• احمل كمية كافية من الماء.
• تجنب المسارات خلال سوء الأحوال الجوية.
• اتبع اللوحات الإرشادية ولا تترك النفايات خلفك.
• احترم البيئة والنباتات ولا تقطف أو تعبث بالحياة الفطرية.
• استخدم وسائل الحماية من الشمس (قبعة، واقي شمسي).'),
  (5, 'مسار مصيقرة', 'يقع مسار مصيقرة في القويعية بمنطقة الرياض. مسار سهل بطول 8.33 كم، ويبلغ مجموع الصعود فيه نحو 144 م، ويستغرق قطعه قرابة 4 ساعات.', 'القويعية', 'easy', 8.33, '4 ساعات', '["https://climbing.sa/wp-content/uploads/2026/09/IMG_0293-1024x768.jpg"]', '• احرص على ارتداء أحذية مناسبة للمشي الجبلي.
• احمل كمية كافية من الماء.
• تجنب المسارات خلال سوء الأحوال الجوية.
• اتبع اللوحات الإرشادية ولا تترك النفايات خلفك.
• احترم البيئة والنباتات ولا تقطف أو تعبث بالحياة الفطرية.
• استخدم وسائل الحماية من الشمس (قبعة، واقي شمسي).'),
  (6, 'مسار مزعل جبل الشقراء', 'يقع مسار مزعل جبل الشقراء في القويعية بمنطقة الرياض. مسار سهل بطول 5.45 كم، ويبلغ مجموع الصعود فيه نحو 141 م، ويستغرق قطعه قرابة 3 ساعات.', 'القويعية', 'easy', 5.45, '3 ساعات', '["https://climbing.sa/wp-content/uploads/2026/09/IMG_0325-1024x768.jpg"]', '• احرص على ارتداء أحذية مناسبة للمشي الجبلي.
• احمل كمية كافية من الماء.
• تجنب المسارات خلال سوء الأحوال الجوية.
• اتبع اللوحات الإرشادية ولا تترك النفايات خلفك.
• احترم البيئة والنباتات ولا تقطف أو تعبث بالحياة الفطرية.
• استخدم وسائل الحماية من الشمس (قبعة، واقي شمسي).'),
  (7, 'مسار زبنه', 'يقع مسار زبنه في الدوادمي بمنطقة الرياض. مسار متوسط الصعوبة بطول 8 كم، ويبلغ مجموع الصعود فيه نحو 288 م، ويستغرق قطعه قرابة 3 ساعات.', 'الدوادمي', 'moderate', 8.0, '3 ساعات', '["https://climbing.sa/wp-content/uploads/2026/09/IMG_0750-1024x768.jpg"]', '• احرص على ارتداء أحذية مناسبة للمشي الجبلي.
• احمل كمية كافية من الماء.
• تجنب المسارات خلال سوء الأحوال الجوية.
• اتبع اللوحات الإرشادية ولا تترك النفايات خلفك.
• احترم البيئة والنباتات ولا تقطف أو تعبث بالحياة الفطرية.
• استخدم وسائل الحماية من الشمس (قبعة، واقي شمسي).'),
  (8, 'مسار القويعية', 'يقع مسار القويعية في القويعية بمنطقة الرياض. مسار سهل بطول 6.13 كم، ويبلغ مجموع الصعود فيه نحو 228 م، ويستغرق قطعه قرابة 3 ساعات.', 'القويعية', 'easy', 6.13, '3 ساعات', '["https://climbing.sa/wp-content/uploads/2026/09/IMG_0045-1024x768.jpg"]', '• احرص على ارتداء أحذية مناسبة للمشي الجبلي.
• احمل كمية كافية من الماء.
• تجنب المسارات خلال سوء الأحوال الجوية.
• اتبع اللوحات الإرشادية ولا تترك النفايات خلفك.
• احترم البيئة والنباتات ولا تقطف أو تعبث بالحياة الفطرية.
• استخدم وسائل الحماية من الشمس (قبعة، واقي شمسي).'),
  (9, 'مسار قارح – الماردية', 'يقع مسار قارح – الماردية في منطقة حائل. مسار صعب بطول 7.59 كم، ويبلغ مجموع الصعود فيه نحو 661 م، ويستغرق قطعه قرابة 6 ساعات.', 'حائل', 'hard', 7.59, '6 ساعات', '["https://climbing.sa/wp-content/uploads/2026/09/IMG_0537-1024x768.jpg"]', '• احرص على ارتداء أحذية مناسبة للمشي الجبلي.
• احمل كمية كافية من الماء.
• تجنب المسارات خلال سوء الأحوال الجوية.
• اتبع اللوحات الإرشادية ولا تترك النفايات خلفك.
• احترم البيئة والنباتات ولا تقطف أو تعبث بالحياة الفطرية.
• استخدم وسائل الحماية من الشمس (قبعة، واقي شمسي).'),
  (10, 'مسار كرا الاثري', 'يقع مسار كرا الاثري في الطائف بمنطقة مكة المكرمة. مسار متوسط الصعوبة بطول 5.84 كم، ويبلغ مجموع الصعود فيه نحو 515 م، ويستغرق قطعه قرابة 4 ساعات.', 'الطائف', 'moderate', 5.84, '4 ساعات', '["https://climbing.sa/wp-content/uploads/2026/09/IMG_2368-1024x768.jpg"]', '• احرص على ارتداء أحذية مناسبة للمشي الجبلي.
• احمل كمية كافية من الماء.
• تجنب المسارات خلال سوء الأحوال الجوية.
• اتبع اللوحات الإرشادية ولا تترك النفايات خلفك.
• احترم البيئة والنباتات ولا تقطف أو تعبث بالحياة الفطرية.
• استخدم وسائل الحماية من الشمس (قبعة، واقي شمسي).'),
  (11, 'مسار موقدة حاتم', 'يقع مسار موقدة حاتم في منطقة حائل. مسار متوسط الصعوبة بطول 4.34 كم، ويبلغ مجموع الصعود فيه نحو 182 م، ويستغرق قطعه قرابة ساعة ونصف.', 'حائل', 'moderate', 4.34, 'ساعة ونصف', '["https://climbing.sa/wp-content/uploads/2026/09/IMG_0503-1024x768.jpg"]', '• احرص على ارتداء أحذية مناسبة للمشي الجبلي.
• احمل كمية كافية من الماء.
• تجنب المسارات خلال سوء الأحوال الجوية.
• اتبع اللوحات الإرشادية ولا تترك النفايات خلفك.
• احترم البيئة والنباتات ولا تقطف أو تعبث بالحياة الفطرية.
• استخدم وسائل الحماية من الشمس (قبعة، واقي شمسي).'),
  (12, 'مسار عقدة – لامة', 'يقع مسار عقدة – لامة في منطقة حائل. مسار متوسط الصعوبة بطول 11.8 كم، ويبلغ مجموع الصعود فيه نحو 279 م، ويستغرق قطعه قرابة 4 ساعات.', 'حائل', 'moderate', 11.8, '4 ساعات', '["https://climbing.sa/wp-content/uploads/2026/08/CDA83CFD-6F4D-4A84-A9D4-7C865625BECF-1024x768.jpg"]', '• احرص على ارتداء أحذية مناسبة للمشي الجبلي.
• احمل كمية كافية من الماء.
• تجنب المسارات خلال سوء الأحوال الجوية.
• اتبع اللوحات الإرشادية ولا تترك النفايات خلفك.
• احترم البيئة والنباتات ولا تقطف أو تعبث بالحياة الفطرية.
• استخدم وسائل الحماية من الشمس (قبعة، واقي شمسي).'),
  (13, 'مسار المخاضة', 'يقع مسار المخاضة في الطائف بمنطقة مكة المكرمة. مسار سهل بطول 5.11 كم، ويبلغ مجموع الصعود فيه نحو 94 م، ويستغرق قطعه قرابة ساعتين.', 'الطائف', 'easy', 5.11, 'ساعتان', '["https://climbing.sa/wp-content/uploads/2026/07/20260329_140214_large-scaled-e1784788149750-1024x1024.jpg"]', '• احرص على ارتداء أحذية مناسبة للمشي الجبلي.
• احمل كمية كافية من الماء.
• تجنب المسارات خلال سوء الأحوال الجوية.
• اتبع اللوحات الإرشادية ولا تترك النفايات خلفك.
• احترم البيئة والنباتات ولا تقطف أو تعبث بالحياة الفطرية.
• استخدم وسائل الحماية من الشمس (قبعة، واقي شمسي).');

ALTER TABLE trails AUTO_INCREMENT = 29;

-- Trail images on Cloudinary (first image in each list = cover image)

-- 1. Al Ghat Historical Trail
UPDATE trails
SET images = '["https://res.cloudinary.com/ptn3plua/image/upload/v1792485898/%D9%85%D8%B3%D8%A7%D8%B1_%D8%A7%D9%84%D8%BA%D8%A7%D8%B7_%D8%A7%D9%84%D8%AA%D8%A7%D8%B1%D9%8A%D8%AE%D9%8A_10.jpg", "https://res.cloudinary.com/ptn3plua/image/upload/v1792485902/%D9%85%D8%B3%D8%A7%D8%B1_%D8%A7%D9%84%D8%BA%D8%A7%D8%B7_%D8%A7%D9%84%D8%AA%D8%A7%D8%B1%D9%8A%D8%AE%D9%8A_8.jpg", "https://res.cloudinary.com/ptn3plua/image/upload/v1792485904/%D9%85%D8%B3%D8%A7%D8%B1_%D8%A7%D9%84%D8%BA%D8%A7%D8%B7_%D8%A7%D9%84%D8%AA%D8%A7%D8%B1%D9%8A%D8%AE%D9%8A_6.jpg", "https://res.cloudinary.com/ptn3plua/image/upload/v1792485908/%D9%85%D8%B3%D8%A7%D8%B1_%D8%A7%D9%84%D8%BA%D8%A7%D8%B7_%D8%A7%D9%84%D8%AA%D8%A7%D8%B1%D9%8A%D8%AE%D9%8A_5.jpg", "https://res.cloudinary.com/ptn3plua/image/upload/v1792485913/%D9%85%D8%B3%D8%A7%D8%B1_%D8%A7%D9%84%D8%BA%D8%A7%D8%B7_%D8%A7%D9%84%D8%AA%D8%A7%D8%B1%D9%8A%D8%AE%D9%8A_3.jpg", "https://res.cloudinary.com/ptn3plua/image/upload/v1792485926/%D9%85%D8%B3%D8%A7%D8%B1_%D8%A7%D9%84%D8%BA%D8%A7%D8%B7_%D8%A7%D9%84%D8%AA%D8%A7%D8%B1%D9%8A%D8%AE%D9%8A_9.jpg"]'
WHERE id = 1;

-- 2. Hautat Sudair Trail
UPDATE trails
SET images = '["https://res.cloudinary.com/ptn3plua/image/upload/v1792486869/Hautat_Sudair_Trail_1.jpg", "https://res.cloudinary.com/ptn3plua/image/upload/v1792486866/Hautat_Sudair_Trail_3.jpg", "https://res.cloudinary.com/ptn3plua/image/upload/v1792486863/Hautat_Sudair_Trail_4.jpg", "https://res.cloudinary.com/ptn3plua/image/upload/v1792486857/Hautat_Sudair_Trail_7.jpg", "https://res.cloudinary.com/ptn3plua/image/upload/v1792486853/Hautat_Sudair_Trail_8.jpg", "https://res.cloudinary.com/ptn3plua/image/upload/v1792486851/Hautat_Sudair_Trail_5.jpg"]'
WHERE id = 2;

-- 3. Mount Thahlan Trail
UPDATE trails
SET images = '["https://res.cloudinary.com/ptn3plua/image/upload/v1792487995/Mount_Thahlan_Trail_1.jpg", "https://res.cloudinary.com/ptn3plua/image/upload/v1792487989/Mount_Thahlan_Trail_3.jpg", "https://res.cloudinary.com/ptn3plua/image/upload/v1792487984/Mount_Thahlan_Trail_4.jpg", "https://res.cloudinary.com/ptn3plua/image/upload/v1792487979/Mount_Thahlan_Trail_5.jpg", "https://res.cloudinary.com/ptn3plua/image/upload/v1792487969/Mount_Thahlan_Trail_6.jpg"]'
WHERE id = 3;

-- 4. Al Ghat Trail - Al Huttah Trail
UPDATE trails
SET images = '["https://res.cloudinary.com/ptn3plua/image/upload/v1792491415/Al_Ghat_Trail_Al_Huttah_Trail_1.jpg", "https://res.cloudinary.com/ptn3plua/image/upload/v1792491420/Al_Ghat_Trail_Al_Huttah_Trail_2.jpg", "https://res.cloudinary.com/ptn3plua/image/upload/v1792491426/Al_Ghat_Trail_Al_Huttah_Trail_3.jpg", "https://res.cloudinary.com/ptn3plua/image/upload/v1792491437/Al_Ghat_Trail_Al_Huttah_Trail_4.jpg", "https://res.cloudinary.com/ptn3plua/image/upload/v1792491443/Al_Ghat_Trail_Al_Huttah_Trail_6.jpg"]'
WHERE id = 4;

-- 5. Musaigrah Trail
UPDATE trails
SET images = '["https://res.cloudinary.com/ptn3plua/image/upload/v1792502041/Musaigrah_Trail_1.jpg", "https://res.cloudinary.com/ptn3plua/image/upload/v1792502034/Musaigrah_Trail_2.jpg", "https://res.cloudinary.com/ptn3plua/image/upload/v1792502028/Musaigrah_Trail_3.jpg", "https://res.cloudinary.com/ptn3plua/image/upload/v1792502022/Musaigrah_Trail_4.jpg", "https://res.cloudinary.com/ptn3plua/image/upload/v1792502017/Musaigrah_Trail_5.jpg"]'
WHERE id = 5;

-- 6. Mizil Jabal Al-Shaqraa Trail
UPDATE trails
SET images = '["https://res.cloudinary.com/ptn3plua/image/upload/v1792508701/Mizil_Jabal_Al-Shaqraa_Trail_1.jpg", "https://res.cloudinary.com/ptn3plua/image/upload/v1792502557/Mizil_Jabal_Al-Shaqraa_Trail_3.jpg", "https://res.cloudinary.com/ptn3plua/image/upload/v1792502549/Mizil_Jabal_Al-Shaqraa_Trail_4.jpg", "https://res.cloudinary.com/ptn3plua/image/upload/v1792502540/Mizil_Jabal_Al-Shaqraa_Trail_5.jpg", "https://res.cloudinary.com/ptn3plua/image/upload/v1792502531/Mizil_Jabal_Al-Shaqraa_Trail_6.jpg"]'
WHERE id = 6;

-- 7. Zabnah Trail
UPDATE trails
SET images = '["https://res.cloudinary.com/ptn3plua/image/upload/v1792502891/Zabnah_Trail_1.jpg", "https://res.cloudinary.com/ptn3plua/image/upload/v1792502892/Zabnah_Trail_2.jpg", "https://res.cloudinary.com/ptn3plua/image/upload/v1792502892/Zabnah_Trail_3.jpg", "https://res.cloudinary.com/ptn3plua/image/upload/v1792502892/Zabnah_Trail_4.jpg", "https://res.cloudinary.com/ptn3plua/image/upload/v1792502890/Zabnah_Trail_5.jpg"]'
WHERE id = 7;

-- 8. Al-Quwayiyah Trail
UPDATE trails
SET images = '["https://res.cloudinary.com/ptn3plua/image/upload/v1792503734/Al-Quwayiyah_Trail_1.jpg", "https://res.cloudinary.com/ptn3plua/image/upload/v1792503734/Al-Quwayiyah_Trail_3.jpg", "https://res.cloudinary.com/ptn3plua/image/upload/v1792503735/Al-Quwayiyah_Trail_4.jpg", "https://res.cloudinary.com/ptn3plua/image/upload/v1792503732/Al-Quwayiyah_Trail_5.jpg", "https://res.cloudinary.com/ptn3plua/image/upload/v1792503732/Al-Quwayiyah_Trail_6.jpg"]'
WHERE id = 8;

-- 9. Qarh - Al Mardiyah Trail
UPDATE trails
SET images = '["https://res.cloudinary.com/ptn3plua/image/upload/v1792517880/Al-Mardiyah-Qarh_Trail_1.jpg", "https://res.cloudinary.com/ptn3plua/image/upload/v1792517882/Al-Mardiyah-Qarh_Trail_2.jpg", "https://res.cloudinary.com/ptn3plua/image/upload/v1792517882/Al-Mardiyah-Qarh_Trail_3.jpg", "https://res.cloudinary.com/ptn3plua/image/upload/v1792517881/Al-Mardiyah-Qarh_Trail_4.jpg", "https://res.cloudinary.com/ptn3plua/image/upload/v1792517879/Al-Mardiyah-Qarh_Trail_5.jpg", "https://res.cloudinary.com/ptn3plua/image/upload/v1792517878/Al-Mardiyah-Qarh_Trail_6.jpg"]'
WHERE id = 9;

-- 10. Kara Heritage Trail
UPDATE trails
SET images = '["https://res.cloudinary.com/ptn3plua/image/upload/v1792504241/Kara_Heritage_Trail_1.jpg", "https://res.cloudinary.com/ptn3plua/image/upload/v1792504240/Kara_Heritage_Trail_2.jpg", "https://res.cloudinary.com/ptn3plua/image/upload/v1792504238/Kara_Heritage_Trail_3.jpg", "https://res.cloudinary.com/ptn3plua/image/upload/v1792504236/Kara_Heritage_Trail_4.jpg", "https://res.cloudinary.com/ptn3plua/image/upload/v1792504236/Kara_Heritage_Trail_5.jpg", "https://res.cloudinary.com/ptn3plua/image/upload/v1792504234/Kara_Heritage_Trail_6.jpg"]'
WHERE id = 10;

-- 11. Hatem Fire Lighthouse Trail
UPDATE trails
SET images = '["https://res.cloudinary.com/ptn3plua/image/upload/v1792504942/Hatem_Firen_Lighthouse_Trail_1.jpg", "https://res.cloudinary.com/ptn3plua/image/upload/v1792504940/Hatem_Firen_Lighthouse_Trail_2.jpg", "https://res.cloudinary.com/ptn3plua/image/upload/v1792504940/Hatem_Firen_Lighthouse_Trail_3.jpg", "https://res.cloudinary.com/ptn3plua/image/upload/v1792504938/Hatem_Firen_Lighthouse_Trail_4.jpg", "https://res.cloudinary.com/ptn3plua/image/upload/v1792504682/Hatem_Firen_Lighthouse_Trail_5.jpg", "https://res.cloudinary.com/ptn3plua/image/upload/v1792504675/Hatem_Firen_Lighthouse_Trail_6.jpg"]'
WHERE id = 11;

-- 12. Egdah - Lamah Trail
UPDATE trails
SET images = '["https://res.cloudinary.com/ptn3plua/image/upload/v1792518506/Egdah_Lamah_Trail_1.jpg", "https://res.cloudinary.com/ptn3plua/image/upload/v1792518504/Egdah_Lamah_Trail_2.jpg", "https://res.cloudinary.com/ptn3plua/image/upload/v1792518503/Egdah_Lamah_Trail_3.jpg", "https://res.cloudinary.com/ptn3plua/image/upload/v1792518501/Egdah_Lamah_Trail_4.jpg", "https://res.cloudinary.com/ptn3plua/image/upload/v1792518501/Egdah_Lamah_Trail_5.jpg", "https://res.cloudinary.com/ptn3plua/image/upload/v1792518500/Egdah_Lamah_Trail_6.jpg"]'
WHERE id = 12;

INSERT INTO trails (id, name, description, region, difficulty, distance, estimatedDuration, images, safetyTips) VALUES (14, 'مسار الماردية', 'يقع مسار الماردية في منطقة حائل. مسار صعب بطول 3.43 كم، ويبلغ مجموع الصعود فيه نحو 167 م، ويستغرق قطعه قرابة ساعتين ونصف.', 'حائل', 'hard', 3.43, 'ساعتان ونصف', '["https://res.cloudinary.com/ptn3plua/image/upload/v1794819382/El_Mardiah_Trail_1.jpg","https://res.cloudinary.com/ptn3plua/image/upload/v1794819378/El_Mardiah_Trail_2.jpg","https://res.cloudinary.com/ptn3plua/image/upload/v1794819376/El_Mardiah_Trail_3.jpg","https://res.cloudinary.com/ptn3plua/image/upload/v1794819376/El_Mardiah_Trail_4.jpg","https://res.cloudinary.com/ptn3plua/image/upload/v1794819375/El_Mardiah_Trail_5.jpg","https://res.cloudinary.com/ptn3plua/image/upload/v1794819517/El_Mardiah_Trail_6.jpg"]', '• احرص على ارتداء أحذية مناسبة للمشي الجبلي.
• احمل كمية كافية من الماء.
• تجنب المسارات خلال سوء الأحوال الجوية.
• اتبع اللوحات الإرشادية ولا تترك النفايات خلفك.
• احترم البيئة والنباتات ولا تقطف أو تعبث بالحياة الفطرية.
• استخدم وسائل الحماية من الشمس (قبعة، واقي شمسي).');
INSERT INTO trails (id, name, description, region, difficulty, distance, estimatedDuration, images, safetyTips) VALUES (15, 'مسار جبل الشعبة', 'يقع مسار جبل الشعبة في الأحساء بالمنطقة الشرقية. مسار سهل بطول 2.35 كم، ويبلغ مجموع الصعود فيه نحو 240 م، ويستغرق قطعه قرابة ساعة.', 'الأحساء', 'easy', 2.35, 'ساعة', '["https://res.cloudinary.com/ptn3plua/image/upload/v1794820007/Al_Shubah_Mont_Trail_1.jpg","https://res.cloudinary.com/ptn3plua/image/upload/v1794820005/Al_Shubah_Mont_Trail_2.jpg","https://res.cloudinary.com/ptn3plua/image/upload/v1794820003/Al_Shubah_Mont_Trail_3.jpg","https://res.cloudinary.com/ptn3plua/image/upload/v1794820000/Al_Shubah_Mont_Trail_4.jpg","https://res.cloudinary.com/ptn3plua/image/upload/v1794819999/Al_Shubah_Mont_Trail_5.jpg","https://res.cloudinary.com/ptn3plua/image/upload/v1794819998/Al_Shubah_Mont_Trail_6.jpg"]', '• احرص على ارتداء أحذية مناسبة للمشي الجبلي.
• احمل كمية كافية من الماء.
• تجنب المسارات خلال سوء الأحوال الجوية.
• اتبع اللوحات الإرشادية ولا تترك النفايات خلفك.
• احترم البيئة والنباتات ولا تقطف أو تعبث بالحياة الفطرية.
• استخدم وسائل الحماية من الشمس (قبعة، واقي شمسي).');
INSERT INTO trails (id, name, description, region, difficulty, distance, estimatedDuration, images, safetyTips) VALUES (16, 'مسار القليبة', 'يقع مسار القليبة في منطقة تبوك. مسار سهل بطول 5.2 كم، ويبلغ مجموع الصعود فيه نحو 20 م، ويستغرق قطعه قرابة ساعتين.', 'تبوك', 'easy', 5.20, 'ساعتان', '["https://res.cloudinary.com/ptn3plua/image/upload/v1794820308/Al_Qulaybah_Trail_1.jpg","https://res.cloudinary.com/ptn3plua/image/upload/v1794820306/Al_Qulaybah_Trail_2.jpg","https://res.cloudinary.com/ptn3plua/image/upload/v1794820304/Al_Qulaybah_Trail_3.jpg","https://res.cloudinary.com/ptn3plua/image/upload/v1794820301/Al_Qulaybah_Trail_4.jpg","https://res.cloudinary.com/ptn3plua/image/upload/v1794820299/Al_Qulaybah_Trail_5.jpg","https://res.cloudinary.com/ptn3plua/image/upload/v1794820298/Al_Qulaybah_Trail_6.jpg"]', '• احرص على ارتداء أحذية مناسبة للمشي الجبلي.
• احمل كمية كافية من الماء.
• تجنب المسارات خلال سوء الأحوال الجوية.
• اتبع اللوحات الإرشادية ولا تترك النفايات خلفك.
• احترم البيئة والنباتات ولا تقطف أو تعبث بالحياة الفطرية.
• استخدم وسائل الحماية من الشمس (قبعة، واقي شمسي).');
INSERT INTO trails (id, name, description, region, difficulty, distance, estimatedDuration, images, safetyTips) VALUES (17, 'مسار توارن', 'يقع مسار توارن في منطقة حائل. مسار متوسط الصعوبة بطول 2.95 كم، ويبلغ مجموع الصعود فيه نحو 50 م، ويستغرق قطعه قرابة ساعتين.', 'حائل', 'moderate', 2.95, 'ساعتان', '["https://res.cloudinary.com/ptn3plua/image/upload/v1794820670/tawaren-trail-01.jpg","https://res.cloudinary.com/ptn3plua/image/upload/v1794820667/tawaren-trail-02.jpg","https://res.cloudinary.com/ptn3plua/image/upload/v1794820664/tawaren-trail-03.jpg","https://res.cloudinary.com/ptn3plua/image/upload/v1794820662/tawaren-trail-04.jpg","https://res.cloudinary.com/ptn3plua/image/upload/v1794820659/tawaren-trail-05.jpg","https://res.cloudinary.com/ptn3plua/image/upload/v1794820658/tawaren-trail-06.jpg"]', '• احرص على ارتداء أحذية مناسبة للمشي الجبلي.
• احمل كمية كافية من الماء.
• تجنب المسارات خلال سوء الأحوال الجوية.
• اتبع اللوحات الإرشادية ولا تترك النفايات خلفك.
• احترم البيئة والنباتات ولا تقطف أو تعبث بالحياة الفطرية.
• استخدم وسائل الحماية من الشمس (قبعة، واقي شمسي).');
INSERT INTO trails (id, name, description, region, difficulty, distance, estimatedDuration, images, safetyTips) VALUES (18, 'مسار صيحان', 'يقع مسار صيحان في منطقة حائل. مسار سهل بطول 5.2 كم، ويبلغ مجموع الصعود فيه نحو 20 م، ويستغرق قطعه قرابة ساعتين.', 'حائل', 'easy', 5.20, 'ساعتان', '["https://res.cloudinary.com/ptn3plua/image/upload/v1794821287/saihan-trail-01.jpg","https://res.cloudinary.com/ptn3plua/image/upload/v1794821268/saihan-trail-02.jpg","https://res.cloudinary.com/ptn3plua/image/upload/v1794821158/saihan-trail-03.jpg","https://res.cloudinary.com/ptn3plua/image/upload/v1794821138/saihan-trail-04.jpg","https://res.cloudinary.com/ptn3plua/image/upload/v1794821135/saihan-trail-05.jpg","https://res.cloudinary.com/ptn3plua/image/upload/v1794821134/saihan-trail-06.jpg"]', '• احرص على ارتداء أحذية مناسبة للمشي الجبلي.
• احمل كمية كافية من الماء.
• تجنب المسارات خلال سوء الأحوال الجوية.
• اتبع اللوحات الإرشادية ولا تترك النفايات خلفك.
• احترم البيئة والنباتات ولا تقطف أو تعبث بالحياة الفطرية.
• استخدم وسائل الحماية من الشمس (قبعة، واقي شمسي).');
INSERT INTO trails (id, name, description, region, difficulty, distance, estimatedDuration, images, safetyTips) VALUES (19, 'مسار وادي الفجر', 'يقع مسار وادي الفجر في منطقة تبوك. مسار متوسط الصعوبة بطول 15.4 كم، ويبلغ مجموع الصعود فيه نحو 117 م، ويستغرق قطعه قرابة 5 ساعات.', 'تبوك', 'moderate', 15.40, '5 ساعات', '["https://res.cloudinary.com/ptn3plua/image/upload/v1794821622/fajr-trail-01.jpg","https://res.cloudinary.com/ptn3plua/image/upload/v1794821619/fajr-trail-02.jpg","https://res.cloudinary.com/ptn3plua/image/upload/v1794821613/fajr-trail-03.jpg","https://res.cloudinary.com/ptn3plua/image/upload/v1794821616/fajr-trail-04.jpg","https://res.cloudinary.com/ptn3plua/image/upload/v1794821609/fajr-trail-05.jpg","https://res.cloudinary.com/ptn3plua/image/upload/v1794821608/fajr-trail-06.jpg"]', '• احرص على ارتداء أحذية مناسبة للمشي الجبلي.
• احمل كمية كافية من الماء.
• تجنب المسارات خلال سوء الأحوال الجوية.
• اتبع اللوحات الإرشادية ولا تترك النفايات خلفك.
• احترم البيئة والنباتات ولا تقطف أو تعبث بالحياة الفطرية.
• استخدم وسائل الحماية من الشمس (قبعة، واقي شمسي).');
INSERT INTO trails (id, name, description, region, difficulty, distance, estimatedDuration, images, safetyTips) VALUES (20, 'مسار أبو الهول', 'يقع مسار أبو الهول في منطقة حائل. مسار متوسط الصعوبة بطول 5.12 كم، ويبلغ مجموع الصعود فيه نحو 75 م، ويستغرق قطعه قرابة 3 ساعات.', 'حائل', 'moderate', 5.12, '3 ساعات', '["https://res.cloudinary.com/ptn3plua/image/upload/v1794822214/abu-al-houl-trail-01.jpg","https://res.cloudinary.com/ptn3plua/image/upload/v1794822210/abu-al-houl-trail-02.jpg","https://res.cloudinary.com/ptn3plua/image/upload/v1794822206/abu-al-houl-trail-03.jpg","https://res.cloudinary.com/ptn3plua/image/upload/v1794822203/abu-al-houl-trail-04.jpg","https://res.cloudinary.com/ptn3plua/image/upload/v1794822157/abu-al-houl-trail-05.jpg","https://res.cloudinary.com/ptn3plua/image/upload/v1794822064/abu-al-houl-trail-06.jpg"]', '• احرص على ارتداء أحذية مناسبة للمشي الجبلي.
• احمل كمية كافية من الماء.
• تجنب المسارات خلال سوء الأحوال الجوية.
• اتبع اللوحات الإرشادية ولا تترك النفايات خلفك.
• احترم البيئة والنباتات ولا تقطف أو تعبث بالحياة الفطرية.
• استخدم وسائل الحماية من الشمس (قبعة، واقي شمسي).');
INSERT INTO trails (id, name, description, region, difficulty, distance, estimatedDuration, images, safetyTips) VALUES (21, 'مسار الضاحكية', 'يقع مسار الضاحكية في منطقة تبوك. مسار متوسط الصعوبة بطول 6.87 كم، ويبلغ مجموع الصعود فيه نحو 60 م، ويستغرق قطعه قرابة 5 ساعات.', 'تبوك', 'moderate', 6.87, '5 ساعات', '["https://res.cloudinary.com/ptn3plua/image/upload/v1794822494/al-dahakiyyah-trail-01.jpg","https://res.cloudinary.com/ptn3plua/image/upload/v1794822490/al-dahakiyyah-trail-02.jpg","https://res.cloudinary.com/ptn3plua/image/upload/v1794822403/al-dahakiyyah-trail-03.jpg","https://res.cloudinary.com/ptn3plua/image/upload/v1794822288/al-dahakiyyah-trail-04.jpg","https://res.cloudinary.com/ptn3plua/image/upload/v1794822285/al-dahakiyyah-trail-05.jpg","https://res.cloudinary.com/ptn3plua/image/upload/v1794822281/al-dahakiyyah-trail-06.jpg"]', '• احرص على ارتداء أحذية مناسبة للمشي الجبلي.
• احمل كمية كافية من الماء.
• تجنب المسارات خلال سوء الأحوال الجوية.
• اتبع اللوحات الإرشادية ولا تترك النفايات خلفك.
• احترم البيئة والنباتات ولا تقطف أو تعبث بالحياة الفطرية.
• استخدم وسائل الحماية من الشمس (قبعة، واقي شمسي).');
INSERT INTO trails (id, name, description, region, difficulty, distance, estimatedDuration, images, safetyTips) VALUES (22, 'مسار عقدة', 'يقع مسار عقدة في منطقة حائل. مسار متوسط الصعوبة بطول 5.34 كم، ويبلغ مجموع الصعود فيه نحو 289 م، ويستغرق قطعه قرابة 4 ساعات.', 'حائل', 'moderate', 5.34, '4 ساعات', '["https://res.cloudinary.com/ptn3plua/image/upload/v1794822561/uqda-trail-01.jpg","https://res.cloudinary.com/ptn3plua/image/upload/v1794822557/uqda-trail-02.jpg","https://res.cloudinary.com/ptn3plua/image/upload/v1794822553/uqda-trail-03.jpg","https://res.cloudinary.com/ptn3plua/image/upload/v1794822549/uqda-trail-04.jpg","https://res.cloudinary.com/ptn3plua/image/upload/v1794822546/uqda-trail-05.jpg","https://res.cloudinary.com/ptn3plua/image/upload/v1794822542/uqda-trail-06.jpg"]', '• احرص على ارتداء أحذية مناسبة للمشي الجبلي.
• احمل كمية كافية من الماء.
• تجنب المسارات خلال سوء الأحوال الجوية.
• اتبع اللوحات الإرشادية ولا تترك النفايات خلفك.
• احترم البيئة والنباتات ولا تقطف أو تعبث بالحياة الفطرية.
• استخدم وسائل الحماية من الشمس (قبعة، واقي شمسي).');
INSERT INTO trails (id, name, description, region, difficulty, distance, estimatedDuration, images, safetyTips, name_en, description_en, region_en, estimatedDuration_en, terrainType) VALUES (23, 'مسار جبل طريف', 'يقع جبل طريف (كتيفة طريف) في محافظة طريف بمنطقة الحدود الشمالية، ضمن نطاق حرة بركانية، ويتميز بتضاريس جبلية وصخرية متنوعة تتدرج بين المناطق المنبسطة والسبخات والمناطق المرتفعة، كما يوفر إطلالات طبيعية مميزة، مما يجعله موقعًا مناسبًا لممارسة رياضة الهايكنج والاستكشاف.', 'طريف', 'moderate', 2.53, 'ساعة', '[]', '• احرص على ارتداء أحذية مناسبة للمشي الجبلي.
• احمل كمية كافية من الماء.
• تجنب المسارات خلال سوء الأحوال الجوية.
• اتبع اللوحات الإرشادية ولا تترك النفايات خلفك.
• احترم البيئة والنباتات ولا تقطف أو تعبث بالحياة الفطرية.
• استخدم وسائل الحماية من الشمس (قبعة، واقي شمسي).', 'Jabal Turaif Trail', 'Jabal Turaif (Kutayfat Turaif) is located in Turaif Governorate, in the Northern Borders Region. It lies within a volcanic Harrat and is characterized by diverse mountainous and rocky terrain, ranging from flat areas and salt flats to elevated areas. The site also offers distinctive natural views, making it a suitable location for hiking and exploration.', 'Turaif', '1 Hour', 'Mountainous');
INSERT INTO trails (id, name, description, region, difficulty, distance, estimatedDuration, images, safetyTips, name_en, description_en, region_en, estimatedDuration_en, terrainType) VALUES (24, 'مسار جبل الحصان', 'يقع جبل الحصان بالقرب من محافظة دومة الجندل بمنطقة الجوف، ويمر مسار الهايكنج حول الجبل عبر أرض منبسطة نسبيًا، مما يجعله مناسبًا للمشي والاستكشاف دون الحاجة إلى صعود الجبل. ويتميز الموقع بوجود عدد من النقوش والرسومات الصخرية، حيث يمكن للزوار التوقف عندها والتعرف على القيمة التاريخية للموقع.', 'دومة الجندل', 'easy', 5.81, 'ساعتان', '[]', '• احرص على ارتداء أحذية مناسبة للمشي الجبلي.
• احمل كمية كافية من الماء.
• تجنب المسارات خلال سوء الأحوال الجوية.
• اتبع اللوحات الإرشادية ولا تترك النفايات خلفك.
• احترم البيئة والنباتات ولا تقطف أو تعبث بالحياة الفطرية.
• استخدم وسائل الحماية من الشمس (قبعة، واقي شمسي).', 'Jabal Al-Hissan Trail', 'Jabal Al-Hissan is located near Dumat Al-Jandal Governorate in Al-Jouf Region. The hiking trail runs around the mountain across relatively flat terrain, making it suitable for walking and exploration without requiring an ascent. The site features several rock inscriptions and drawings, allowing visitors to stop and explore these features and learn about the historical significance of the site.', 'Dumat Al-Jandal', '2 Hours', 'Mountainous');
INSERT INTO trails (id, name, description, region, difficulty, distance, estimatedDuration, images, safetyTips, name_en, description_en, region_en, estimatedDuration_en, terrainType) VALUES (25, 'مسار جبل ضبع', 'يمتد المسار في محيط محافظة تيماء بمنطقة تبوك عبر تضاريس جبلية وصخرية متنوعة، تتدرج بين المناطق المنبسطة والمرتفعات، ويتضمن صعودًا وانحدارًا متفاوتًا. كما يتميز بتكوينات صخرية وإطلالات طبيعية تشكل أبرز نقاط الاهتمام في المسار.', 'تيماء', 'moderate', 3.86, 'ساعتان ونصف', '[]', '• احرص على ارتداء أحذية مناسبة للمشي الجبلي.
• احمل كمية كافية من الماء.
• تجنب المسارات خلال سوء الأحوال الجوية.
• اتبع اللوحات الإرشادية ولا تترك النفايات خلفك.
• احترم البيئة والنباتات ولا تقطف أو تعبث بالحياة الفطرية.
• استخدم وسائل الحماية من الشمس (قبعة، واقي شمسي).', 'Jabal Dhabaa Trail', 'The trail is located around Tayma Governorate in Tabuk Region and passes through diverse mountainous and rocky terrain, ranging from flat areas to elevated sections, with varying ascents and descents. The trail also features rock formations and natural viewpoints that represent its main points of interest.', 'Tayma', '2.5 Hours', 'Mountainous');
INSERT INTO trails (id, name, description, region, difficulty, distance, estimatedDuration, images, safetyTips, name_en, description_en, region_en, estimatedDuration_en, terrainType) VALUES (26, 'مسار خشم الحصان', 'يتميز بطبيعة جبلية وتكوينات صخرية تمنح ممارسي الهايكنج تجربة استكشافية في بيئة طبيعية مفتوحة. يوفر المسار فرصة للاستمتاع بالإطلالات الجبلية والتضاريس المحلية، ويُعد وجهة مناسبة لمحبي المشي الجبلي والرحلات الخارجية، مع وجود صعود ونزول متفاوت بحسب أجزاء المسار. ويُصنف المسار ضمن المسارات متوسطة الصعوبة، ويُعد مناسبًا لمحبي الهايكنج ممن لديهم مستوى متوسط من اللياقة البدنية، مع ضرورة الالتزام بإرشادات السلامة أثناء ممارسة الهايكنج.', 'ثادق', 'moderate', 8.28, '4 ساعات', '[]', '• احرص على ارتداء أحذية مناسبة للمشي الجبلي.
• احمل كمية كافية من الماء.
• تجنب المسارات خلال سوء الأحوال الجوية.
• اتبع اللوحات الإرشادية ولا تترك النفايات خلفك.
• احترم البيئة والنباتات ولا تقطف أو تعبث بالحياة الفطرية.
• استخدم وسائل الحماية من الشمس (قبعة، واقي شمسي).', 'Khashm Al-Hossan Trail', 'The Trail is characterized by its mountainous terrain and unique rock formations, offering hikers an opportunity to explore an open natural environment with scenic mountain views and diverse landscapes. The trail features varying uphill and downhill sections, adding diversity to the hiking experience. It is classified as a moderate-difficulty trail, suitable for hikers with an intermediate level of physical fitness. Hikers are advised to follow all safety guidelines and precautions throughout the hike.', 'Thadiq', '4 Hours', 'Mountainous');
INSERT INTO trails (id, name, description, region, difficulty, distance, estimatedDuration, images, safetyTips, name_en, description_en, region_en, estimatedDuration_en, terrainType) VALUES (27, 'مسار جبل الغرابة', 'يتميز بطبيعة جبلية وتكوينات صخرية تمنح ممارسي الهايكنج تجربة استكشافية في بيئة طبيعية مفتوحة. يوفر المسار فرصة للاستمتاع بالإطلالات الجبلية والتضاريس المحلية، ويُعد وجهة مناسبة لمحبي المشي الجبلي والرحلات الخارجية، مع وجود صعود ونزول متفاوت بحسب أجزاء المسار. ويُصنف المسار ضمن المسارات متوسطة الصعوبة، ويُعد مناسبًا لمحبي الهايكنج ممن لديهم مستوى متوسط من اللياقة البدنية، مع ضرورة الالتزام بإرشادات السلامة أثناء ممارسة الهايكنج.', 'ثادق', 'moderate', 5.17, 'ساعتان', '[]', '• احرص على ارتداء أحذية مناسبة للمشي الجبلي.
• احمل كمية كافية من الماء.
• تجنب المسارات خلال سوء الأحوال الجوية.
• اتبع اللوحات الإرشادية ولا تترك النفايات خلفك.
• احترم البيئة والنباتات ولا تقطف أو تعبث بالحياة الفطرية.
• استخدم وسائل الحماية من الشمس (قبعة، واقي شمسي).', 'Al Gharabah Mountain Trail', 'The Trail is characterized by its mountainous terrain and unique rock formations, offering hikers an opportunity to explore an open natural environment with scenic mountain views and diverse landscapes. The trail features varying uphill and downhill sections, adding diversity to the hiking experience. It is classified as a moderate-difficulty trail, suitable for hikers with an intermediate level of physical fitness. Hikers are advised to follow all safety guidelines and precautions throughout the hike.', 'Thadiq', '2 Hours', 'Mountainous');
INSERT INTO trails (id, name, description, region, difficulty, distance, estimatedDuration, images, safetyTips, name_en, description_en, region_en, estimatedDuration_en, terrainType) VALUES (28, 'مسار درب المنجور', 'درب المنجور هو مسار تاريخي يقع ضمن نطاق جبال طويق في منطقة الرياض، ويمتد عبر تضاريس جبلية وصخرية متنوعة تتخللها الأودية والمنحدرات، مع إطلالات طبيعية على المناطق المحيطة. ويتميز المسار بقيمته التاريخية، حيث ارتبط قديمًا بالتنقل بين المناطق الواقعة على جانبي جبال طويق. ويجمع المسار بين الطبيعة الجبلية والاستكشاف التاريخي، مما يوفر تجربة مناسبة لمحبي الهايكنج واستكشاف المواقع الطبيعية والتاريخية.', 'ضرما', 'hard', 5.87, '3 ساعات', '[]', '• احرص على ارتداء أحذية مناسبة للمشي الجبلي.
• احمل كمية كافية من الماء.
• تجنب المسارات خلال سوء الأحوال الجوية.
• اتبع اللوحات الإرشادية ولا تترك النفايات خلفك.
• احترم البيئة والنباتات ولا تقطف أو تعبث بالحياة الفطرية.
• استخدم وسائل الحماية من الشمس (قبعة، واقي شمسي).', 'Al-Manjour Trail', 'Al-Manjour Trail is a historic trail located within the Tuwaiq Mountains in the Riyadh Region. The trail traverses diverse mountainous and rocky terrain, including valleys and slopes, with scenic views of the surrounding areas. The trail is distinguished by its historical significance, having historically served as a route for movement between areas located on either side of the Tuwaiq Mountains. It combines mountainous landscapes with historical exploration, offering a suitable experience for hikers interested in exploring natural and historical sites.', 'Dhurma', '3 Hours', 'Mountainous');
-- 13. Al Makhadah Trail
UPDATE trails
SET images = '["https://res.cloudinary.com/ptn3plua/image/upload/v1792505350/Al_Makhadah_Trail_1.jpg", "https://res.cloudinary.com/ptn3plua/image/upload/v1792505347/Al_Makhadah_Trail_2.jpg", "https://res.cloudinary.com/ptn3plua/image/upload/v1792505345/Al_Makhadah_Trail_3.jpg", "https://res.cloudinary.com/ptn3plua/image/upload/v1792505342/Al_Makhadah_Trail_4.jpg", "https://res.cloudinary.com/ptn3plua/image/upload/v1792505340/Al_Makhadah_Trail_5.jpg", "https://res.cloudinary.com/ptn3plua/image/upload/v1792505338/Al_Makhadah_Trail_6.jpg"]'
WHERE id = 13;

INSERT INTO trails (id, name, description, region, difficulty, distance, estimatedDuration, images, safetyTips) VALUES (14, 'مسار الماردية', 'يقع مسار الماردية في منطقة حائل. مسار صعب بطول 3.43 كم، ويبلغ مجموع الصعود فيه نحو 167 م، ويستغرق قطعه قرابة ساعتين ونصف.', 'حائل', 'hard', 3.43, 'ساعتان ونصف', '["https://res.cloudinary.com/ptn3plua/image/upload/v1794819382/El_Mardiah_Trail_1.jpg","https://res.cloudinary.com/ptn3plua/image/upload/v1794819378/El_Mardiah_Trail_2.jpg","https://res.cloudinary.com/ptn3plua/image/upload/v1794819376/El_Mardiah_Trail_3.jpg","https://res.cloudinary.com/ptn3plua/image/upload/v1794819376/El_Mardiah_Trail_4.jpg","https://res.cloudinary.com/ptn3plua/image/upload/v1794819375/El_Mardiah_Trail_5.jpg","https://res.cloudinary.com/ptn3plua/image/upload/v1794819517/El_Mardiah_Trail_6.jpg"]', '• احرص على ارتداء أحذية مناسبة للمشي الجبلي.
• احمل كمية كافية من الماء.
• تجنب المسارات خلال سوء الأحوال الجوية.
• اتبع اللوحات الإرشادية ولا تترك النفايات خلفك.
• احترم البيئة والنباتات ولا تقطف أو تعبث بالحياة الفطرية.
• استخدم وسائل الحماية من الشمس (قبعة، واقي شمسي).');
INSERT INTO trails (id, name, description, region, difficulty, distance, estimatedDuration, images, safetyTips) VALUES (15, 'مسار جبل الشعبة', 'يقع مسار جبل الشعبة في الأحساء بالمنطقة الشرقية. مسار سهل بطول 2.35 كم، ويبلغ مجموع الصعود فيه نحو 240 م، ويستغرق قطعه قرابة ساعة.', 'الأحساء', 'easy', 2.35, 'ساعة', '["https://res.cloudinary.com/ptn3plua/image/upload/v1794820007/Al_Shubah_Mont_Trail_1.jpg","https://res.cloudinary.com/ptn3plua/image/upload/v1794820005/Al_Shubah_Mont_Trail_2.jpg","https://res.cloudinary.com/ptn3plua/image/upload/v1794820003/Al_Shubah_Mont_Trail_3.jpg","https://res.cloudinary.com/ptn3plua/image/upload/v1794820000/Al_Shubah_Mont_Trail_4.jpg","https://res.cloudinary.com/ptn3plua/image/upload/v1794819999/Al_Shubah_Mont_Trail_5.jpg","https://res.cloudinary.com/ptn3plua/image/upload/v1794819998/Al_Shubah_Mont_Trail_6.jpg"]', '• احرص على ارتداء أحذية مناسبة للمشي الجبلي.
• احمل كمية كافية من الماء.
• تجنب المسارات خلال سوء الأحوال الجوية.
• اتبع اللوحات الإرشادية ولا تترك النفايات خلفك.
• احترم البيئة والنباتات ولا تقطف أو تعبث بالحياة الفطرية.
• استخدم وسائل الحماية من الشمس (قبعة، واقي شمسي).');
INSERT INTO trails (id, name, description, region, difficulty, distance, estimatedDuration, images, safetyTips) VALUES (16, 'مسار القليبة', 'يقع مسار القليبة في منطقة تبوك. مسار سهل بطول 5.2 كم، ويبلغ مجموع الصعود فيه نحو 20 م، ويستغرق قطعه قرابة ساعتين.', 'تبوك', 'easy', 5.20, 'ساعتان', '["https://res.cloudinary.com/ptn3plua/image/upload/v1794820308/Al_Qulaybah_Trail_1.jpg","https://res.cloudinary.com/ptn3plua/image/upload/v1794820306/Al_Qulaybah_Trail_2.jpg","https://res.cloudinary.com/ptn3plua/image/upload/v1794820304/Al_Qulaybah_Trail_3.jpg","https://res.cloudinary.com/ptn3plua/image/upload/v1794820301/Al_Qulaybah_Trail_4.jpg","https://res.cloudinary.com/ptn3plua/image/upload/v1794820299/Al_Qulaybah_Trail_5.jpg","https://res.cloudinary.com/ptn3plua/image/upload/v1794820298/Al_Qulaybah_Trail_6.jpg"]', '• احرص على ارتداء أحذية مناسبة للمشي الجبلي.
• احمل كمية كافية من الماء.
• تجنب المسارات خلال سوء الأحوال الجوية.
• اتبع اللوحات الإرشادية ولا تترك النفايات خلفك.
• احترم البيئة والنباتات ولا تقطف أو تعبث بالحياة الفطرية.
• استخدم وسائل الحماية من الشمس (قبعة، واقي شمسي).');
INSERT INTO trails (id, name, description, region, difficulty, distance, estimatedDuration, images, safetyTips) VALUES (17, 'مسار توارن', 'يقع مسار توارن في منطقة حائل. مسار متوسط الصعوبة بطول 2.95 كم، ويبلغ مجموع الصعود فيه نحو 50 م، ويستغرق قطعه قرابة ساعتين.', 'حائل', 'moderate', 2.95, 'ساعتان', '["https://res.cloudinary.com/ptn3plua/image/upload/v1794820670/tawaren-trail-01.jpg","https://res.cloudinary.com/ptn3plua/image/upload/v1794820667/tawaren-trail-02.jpg","https://res.cloudinary.com/ptn3plua/image/upload/v1794820664/tawaren-trail-03.jpg","https://res.cloudinary.com/ptn3plua/image/upload/v1794820662/tawaren-trail-04.jpg","https://res.cloudinary.com/ptn3plua/image/upload/v1794820659/tawaren-trail-05.jpg","https://res.cloudinary.com/ptn3plua/image/upload/v1794820658/tawaren-trail-06.jpg"]', '• احرص على ارتداء أحذية مناسبة للمشي الجبلي.
• احمل كمية كافية من الماء.
• تجنب المسارات خلال سوء الأحوال الجوية.
• اتبع اللوحات الإرشادية ولا تترك النفايات خلفك.
• احترم البيئة والنباتات ولا تقطف أو تعبث بالحياة الفطرية.
• استخدم وسائل الحماية من الشمس (قبعة، واقي شمسي).');
INSERT INTO trails (id, name, description, region, difficulty, distance, estimatedDuration, images, safetyTips) VALUES (18, 'مسار صيحان', 'يقع مسار صيحان في منطقة حائل. مسار سهل بطول 5.2 كم، ويبلغ مجموع الصعود فيه نحو 20 م، ويستغرق قطعه قرابة ساعتين.', 'حائل', 'easy', 5.20, 'ساعتان', '["https://res.cloudinary.com/ptn3plua/image/upload/v1794821287/saihan-trail-01.jpg","https://res.cloudinary.com/ptn3plua/image/upload/v1794821268/saihan-trail-02.jpg","https://res.cloudinary.com/ptn3plua/image/upload/v1794821158/saihan-trail-03.jpg","https://res.cloudinary.com/ptn3plua/image/upload/v1794821138/saihan-trail-04.jpg","https://res.cloudinary.com/ptn3plua/image/upload/v1794821135/saihan-trail-05.jpg","https://res.cloudinary.com/ptn3plua/image/upload/v1794821134/saihan-trail-06.jpg"]', '• احرص على ارتداء أحذية مناسبة للمشي الجبلي.
• احمل كمية كافية من الماء.
• تجنب المسارات خلال سوء الأحوال الجوية.
• اتبع اللوحات الإرشادية ولا تترك النفايات خلفك.
• احترم البيئة والنباتات ولا تقطف أو تعبث بالحياة الفطرية.
• استخدم وسائل الحماية من الشمس (قبعة، واقي شمسي).');
INSERT INTO trails (id, name, description, region, difficulty, distance, estimatedDuration, images, safetyTips) VALUES (19, 'مسار وادي الفجر', 'يقع مسار وادي الفجر في منطقة تبوك. مسار متوسط الصعوبة بطول 15.4 كم، ويبلغ مجموع الصعود فيه نحو 117 م، ويستغرق قطعه قرابة 5 ساعات.', 'تبوك', 'moderate', 15.40, '5 ساعات', '["https://res.cloudinary.com/ptn3plua/image/upload/v1794821622/fajr-trail-01.jpg","https://res.cloudinary.com/ptn3plua/image/upload/v1794821619/fajr-trail-02.jpg","https://res.cloudinary.com/ptn3plua/image/upload/v1794821613/fajr-trail-03.jpg","https://res.cloudinary.com/ptn3plua/image/upload/v1794821616/fajr-trail-04.jpg","https://res.cloudinary.com/ptn3plua/image/upload/v1794821609/fajr-trail-05.jpg","https://res.cloudinary.com/ptn3plua/image/upload/v1794821608/fajr-trail-06.jpg"]', '• احرص على ارتداء أحذية مناسبة للمشي الجبلي.
• احمل كمية كافية من الماء.
• تجنب المسارات خلال سوء الأحوال الجوية.
• اتبع اللوحات الإرشادية ولا تترك النفايات خلفك.
• احترم البيئة والنباتات ولا تقطف أو تعبث بالحياة الفطرية.
• استخدم وسائل الحماية من الشمس (قبعة، واقي شمسي).');
INSERT INTO trails (id, name, description, region, difficulty, distance, estimatedDuration, images, safetyTips) VALUES (20, 'مسار أبو الهول', 'يقع مسار أبو الهول في منطقة حائل. مسار متوسط الصعوبة بطول 5.12 كم، ويبلغ مجموع الصعود فيه نحو 75 م، ويستغرق قطعه قرابة 3 ساعات.', 'حائل', 'moderate', 5.12, '3 ساعات', '["https://res.cloudinary.com/ptn3plua/image/upload/v1794822214/abu-al-houl-trail-01.jpg","https://res.cloudinary.com/ptn3plua/image/upload/v1794822210/abu-al-houl-trail-02.jpg","https://res.cloudinary.com/ptn3plua/image/upload/v1794822206/abu-al-houl-trail-03.jpg","https://res.cloudinary.com/ptn3plua/image/upload/v1794822203/abu-al-houl-trail-04.jpg","https://res.cloudinary.com/ptn3plua/image/upload/v1794822157/abu-al-houl-trail-05.jpg","https://res.cloudinary.com/ptn3plua/image/upload/v1794822064/abu-al-houl-trail-06.jpg"]', '• احرص على ارتداء أحذية مناسبة للمشي الجبلي.
• احمل كمية كافية من الماء.
• تجنب المسارات خلال سوء الأحوال الجوية.
• اتبع اللوحات الإرشادية ولا تترك النفايات خلفك.
• احترم البيئة والنباتات ولا تقطف أو تعبث بالحياة الفطرية.
• استخدم وسائل الحماية من الشمس (قبعة، واقي شمسي).');
INSERT INTO trails (id, name, description, region, difficulty, distance, estimatedDuration, images, safetyTips) VALUES (21, 'مسار الضاحكية', 'يقع مسار الضاحكية في منطقة تبوك. مسار متوسط الصعوبة بطول 6.87 كم، ويبلغ مجموع الصعود فيه نحو 60 م، ويستغرق قطعه قرابة 5 ساعات.', 'تبوك', 'moderate', 6.87, '5 ساعات', '["https://res.cloudinary.com/ptn3plua/image/upload/v1794822494/al-dahakiyyah-trail-01.jpg","https://res.cloudinary.com/ptn3plua/image/upload/v1794822490/al-dahakiyyah-trail-02.jpg","https://res.cloudinary.com/ptn3plua/image/upload/v1794822403/al-dahakiyyah-trail-03.jpg","https://res.cloudinary.com/ptn3plua/image/upload/v1794822288/al-dahakiyyah-trail-04.jpg","https://res.cloudinary.com/ptn3plua/image/upload/v1794822285/al-dahakiyyah-trail-05.jpg","https://res.cloudinary.com/ptn3plua/image/upload/v1794822281/al-dahakiyyah-trail-06.jpg"]', '• احرص على ارتداء أحذية مناسبة للمشي الجبلي.
• احمل كمية كافية من الماء.
• تجنب المسارات خلال سوء الأحوال الجوية.
• اتبع اللوحات الإرشادية ولا تترك النفايات خلفك.
• احترم البيئة والنباتات ولا تقطف أو تعبث بالحياة الفطرية.
• استخدم وسائل الحماية من الشمس (قبعة، واقي شمسي).');
INSERT INTO trails (id, name, description, region, difficulty, distance, estimatedDuration, images, safetyTips) VALUES (22, 'مسار عقدة', 'يقع مسار عقدة في منطقة حائل. مسار متوسط الصعوبة بطول 5.34 كم، ويبلغ مجموع الصعود فيه نحو 289 م، ويستغرق قطعه قرابة 4 ساعات.', 'حائل', 'moderate', 5.34, '4 ساعات', '["https://res.cloudinary.com/ptn3plua/image/upload/v1794822561/uqda-trail-01.jpg","https://res.cloudinary.com/ptn3plua/image/upload/v1794822557/uqda-trail-02.jpg","https://res.cloudinary.com/ptn3plua/image/upload/v1794822553/uqda-trail-03.jpg","https://res.cloudinary.com/ptn3plua/image/upload/v1794822549/uqda-trail-04.jpg","https://res.cloudinary.com/ptn3plua/image/upload/v1794822546/uqda-trail-05.jpg","https://res.cloudinary.com/ptn3plua/image/upload/v1794822542/uqda-trail-06.jpg"]', '• احرص على ارتداء أحذية مناسبة للمشي الجبلي.
• احمل كمية كافية من الماء.
• تجنب المسارات خلال سوء الأحوال الجوية.
• اتبع اللوحات الإرشادية ولا تترك النفايات خلفك.
• احترم البيئة والنباتات ولا تقطف أو تعبث بالحياة الفطرية.
• استخدم وسائل الحماية من الشمس (قبعة، واقي شمسي).');
