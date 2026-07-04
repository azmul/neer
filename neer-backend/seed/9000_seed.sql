-- Development seed — ported verbatim from the Flutter mock data
-- (lib/data/mock/*.dart). Bengali content kept exactly as the app expects.
--
-- Idempotent: ON CONFLICT DO NOTHING so re-runs are safe. Long Bengali
-- paragraphs use dollar-quoting ($txt$ … $txt$) to avoid escaping.

BEGIN;

-- ── Doctors ──────────────────────────────────────────────────────────────────
INSERT INTO doctors (id, name, specialty, rating, experience_years, bmdc_reg, emoji, sort_order) VALUES
  ('farhana', 'ডা. ফারহানা আনাম', 'ফার্টিলিটি ও গাইনোকোলজি', 4.9, 12, 'BMDC রেজি · A-XXXXX', '👩‍⚕️', 1),
  ('mushtaq', 'ডা. মুস্তাক আহমেদ', 'পুরুষ ফার্টিলিটি বিশেষজ্ঞ', 4.8, 15, 'BMDC রেজি · A-XXXXX', '👨‍⚕️', 2)
ON CONFLICT (id) DO NOTHING;

-- ── Time slots (11:00 is taken) ──────────────────────────────────────────────
INSERT INTO time_slots (id, label, available, sort_order) VALUES
  ('s1', '১১:০০', FALSE, 1),
  ('s2', '৪:৩০',  TRUE, 2),
  ('s3', '৬:০০',  TRUE, 3),
  ('s4', '৭:৩০',  TRUE, 4),
  ('s5', '৮:১৫',  TRUE, 5)
ON CONFLICT (id) DO NOTHING;

-- ── Packages ─────────────────────────────────────────────────────────────────
INSERT INTO packages (id, name, price, period, description, features, featured, badge, sort_order) VALUES
  ('single', 'একক পরামর্শ', 600, '/ কনসালটেশন',
    'শুধু একবার ডাক্তারের সঙ্গে কথা বলতে চাইলে।',
    ARRAY['একটি অডিও/ভিডিও কনসালটেশন','ডিজিটাল প্রেসক্রিপশন','রিপোর্ট আপলোড'],
    FALSE, NULL, 1),
  ('journey', 'জার্নি প্যাকেজ', 2500, '/ ৩ মাস',
    'পুরো যাত্রায় হাত ধরে এগিয়ে নেওয়া।',
    ARRAY['৩টি কনসালটেশন (যেকোনো বিশেষজ্ঞ)','একজন ডেডিকেটেড কেয়ার কোঅর্ডিনেটর','চলমান কাউন্সেলিং সেশন','রিপোর্ট ব্যাখ্যা ও পরিকল্পনা','অসীম চ্যাট সাপোর্ট'],
    TRUE, 'সবচেয়ে জনপ্রিয়', 2)
ON CONFLICT (id) DO NOTHING;

-- ── Lab tests ────────────────────────────────────────────────────────────────
INSERT INTO lab_tests (id, title, description, price, default_selected, sort_order) VALUES
  ('hormone_f', 'হরমোন প্যানেল (নারী)', 'FSH, LH, AMH — ডিম্বাণুর অবস্থা বোঝার জন্য', 1800, TRUE, 1),
  ('semen_m', 'সিমেন অ্যানালাইসিস (পুরুষ)', 'সম্পূর্ণ গোপন · আলাদা প্যাকেজিং', 1200, TRUE, 2),
  ('pelvic_us', 'পেলভিক আলট্রাসাউন্ড', 'নিকটস্থ পার্টনার সেন্টারে', 1500, FALSE, 3)
ON CONFLICT (id) DO NOTHING;

-- ── Clinics + facts ──────────────────────────────────────────────────────────
INSERT INTO clinics (id, name, location, emoji, verified, sort_order) VALUES
  ('harvest', 'হারভেস্ট ফার্টিলিটি কেয়ার', 'বনশ্রী, ঢাকা', '🏥', TRUE, 1),
  ('bacc', 'BACC ওমেন্স হাসপাতাল', 'পান্থপথ, ঢাকা', '🏥', TRUE, 2)
ON CONFLICT (id) DO NOTHING;

INSERT INTO clinic_facts (clinic_id, position, label, value) VALUES
  ('harvest', 1, 'সফলতা', '৪০–৪৫%'),
  ('harvest', 2, 'IVF · IUI · ICSI', NULL),
  ('harvest', 3, '⭐ ৪.৮', NULL),
  ('bacc', 1, '২০০৮ থেকে', NULL),
  ('bacc', 2, 'পূর্ণ ফার্টিলিটি কেয়ার', NULL),
  ('bacc', 3, '⭐ ৪.৭', NULL)
ON CONFLICT (clinic_id, position) DO NOTHING;

-- ── Articles + blocks ────────────────────────────────────────────────────────
INSERT INTO articles (id, tag, title, banner_hook, excerpt, gradient_from, gradient_to, sort_order) VALUES
  ('start', 'শুরুর গাইড', 'প্রথমে যা জানা জরুরি', '১ বছর চেষ্টা করেও হচ্ছে না?',
    'কখন ডাক্তার দেখাবেন, কী আশা করবেন — সহজ ভাষায়।', '#1F4D42', '#3A7A66', 1),
  ('male', 'পুরুষ স্বাস্থ্য', 'বন্ধ্যাত্বে পুরুষের ভূমিকা', 'এটা শুধু নারীর সমস্যা নয়',
    'প্রায় অর্ধেক ক্ষেত্রেই কারণ পুরুষের — লজ্জার কিছু নেই।', '#C9743F', '#EE9F6F', 2),
  ('mind', 'মানসিক সাপোর্ট', 'অপেক্ষার চাপ সামলানো', 'মন ভালো রাখা',
    'উদ্বেগ-বিষণ্নতা স্বাভাবিক। আপনি একা নন।', '#5A8A76', '#7BA693', 3)
ON CONFLICT (id) DO NOTHING;

INSERT INTO article_blocks (article_id, position, kind, text) VALUES
  ('start', 1, 'paragraph', $txt$সন্তানের জন্য চেষ্টা করছেন কিন্তু হচ্ছে না — এই অপেক্ষা কঠিন, আর প্রশ্নগুলো আরও কঠিন। প্রথম কথা: এটা খুব সাধারণ একটা ব্যাপার। বাংলাদেশে প্রতি ১০ দম্পতির মধ্যে অন্তত একজনের এমন অভিজ্ঞতা হয়। আপনি একা নন।$txt$),
  ('start', 2, 'heading',   $txt$কখন ডাক্তার দেখাবেন?$txt$),
  ('start', 3, 'paragraph', $txt$যদি আপনার বয়স ৩৫-এর নিচে হয় এবং এক বছর নিয়মিত চেষ্টা করেও সফল না হন, তাহলে একজন বিশেষজ্ঞের সঙ্গে কথা বলার সময় হয়েছে। বয়স ৩৫-এর বেশি হলে ছয় মাস পরেই পরামর্শ নেওয়া ভালো।$txt$),
  ('start', 4, 'heading',   $txt$প্রথমে কী হয়?$txt$),
  ('start', 5, 'paragraph', $txt$ভয় পাবেন না — শুরুতে কেউ সরাসরি বড় চিকিৎসায় যায় না। সাধারণত কিছু সহজ টেস্ট দিয়ে শুরু হয়, কারণ কোথায় সমস্যা তা না জেনে সমাধান হয় না। অনেক সময় ছোট পরিবর্তন বা সাধারণ ওষুধেই কাজ হয়ে যায়।$txt$),
  ('male', 1, 'paragraph',  $txt$আমাদের সমাজে বন্ধ্যাত্বকে প্রায় সবসময় নারীর সমস্যা ধরা হয়। এটা শুধু অন্যায়ই নয়, ভুলও।$txt$),
  ('male', 2, 'heading',    $txt$প্রায় অর্ধেক ক্ষেত্রেই কারণ পুরুষ$txt$),
  ('male', 3, 'paragraph',  $txt$গবেষণা বলছে, বন্ধ্যাত্বের প্রায় ৪০–৫০% ক্ষেত্রে কারণ পুরুষের দিকে থাকে — কখনো এককভাবে, কখনো দুজনের মিলিত কারণে। তাই শুধু নারীর পরীক্ষা করে সমস্যা খোঁজা অর্থহীন।$txt$),
  ('male', 4, 'heading',    $txt$পরীক্ষা সহজ ও গোপন$txt$),
  ('male', 5, 'paragraph',  $txt$পুরুষের প্রাথমিক পরীক্ষা (সিমেন অ্যানালাইসিস) সহজ, ব্যথাহীন, এবং সম্পূর্ণ গোপনে করা যায়। লজ্জার কিছু নেই — এটা ঠিক রক্ত পরীক্ষার মতোই একটা সাধারণ ধাপ।$txt$),
  ('mind', 1, 'paragraph',  $txt$সন্তানের জন্য অপেক্ষা শুধু শারীরিক নয় — এটা মনের ওপরও ভারী বোঝা। চারপাশের প্রশ্ন, নিজের ভেতরের উদ্বেগ, প্রতি মাসের আশা-নিরাশা — এসব সত্যিই ক্লান্তিকর।$txt$),
  ('mind', 2, 'heading',    $txt$আপনার অনুভূতি স্বাভাবিক$txt$),
  ('mind', 3, 'paragraph',  $txt$ঢাকার এক গবেষণায় দেখা গেছে, বন্ধ্যাত্বে ভোগা নারীদের একটা বড় অংশ উদ্বেগ ও বিষণ্নতার মধ্য দিয়ে যান। আপনি যা অনুভব করছেন, তা দুর্বলতা নয় — এটা মানুষ হওয়ার অংশ।$txt$),
  ('mind', 4, 'heading',    $txt$সাহায্য চাওয়া শক্তির লক্ষণ$txt$),
  ('mind', 5, 'paragraph',  $txt$মন হালকা রাখা চিকিৎসারই একটা অংশ। একজন কাউন্সেলরের সঙ্গে খোলাখুলি কথা বলা, সঙ্গীর সঙ্গে ভাগ করে নেওয়া — এসব সত্যিই সাহায্য করে। আপনাকে একা সব বইতে হবে না।$txt$)
ON CONFLICT (article_id, position) DO NOTHING;

-- ── Journey steps (fixed sequence) ───────────────────────────────────────────
INSERT INTO journey_steps (id, position, title, description, status, tag, route) VALUES
  ('screening', 1, 'স্ক্রিনিং সম্পন্ন', 'আপনার প্রাথমিক তথ্য আমরা পেয়েছি।', 'done', 'শেষ হয়েছে', NULL),
  ('consult', 2, 'প্রথম কনসালটেশন', 'একজন বিশেষজ্ঞের সঙ্গে অডিও/ভিডিও কল।', 'now', 'এখন এই ধাপে', '/book'),
  ('tests', 3, 'প্রয়োজনীয় টেস্ট', 'ডাক্তার বলে দেবেন কোন টেস্ট লাগবে — হোম স্যাম্পল সম্ভব।', 'todo', NULL, '/home/tests'),
  ('report', 4, 'রিপোর্ট ও পরিকল্পনা', 'রিপোর্ট বুঝিয়ে পরবর্তী পথ ঠিক করা হবে।', 'todo', NULL, '/home/prescription'),
  ('referral', 5, 'রেফারেল (যদি লাগে)', 'দরকার হলে যাচাই করা ক্লিনিকে — অনেকেরই লাগে না।', 'todo', NULL, '/home/referral'),
  ('counsel', 6, 'চলমান কাউন্সেলিং', 'পুরো পথজুড়ে মানসিক সাপোর্ট, সবসময়।', 'todo', NULL, NULL)
ON CONFLICT (id) DO NOTHING;

COMMIT;
