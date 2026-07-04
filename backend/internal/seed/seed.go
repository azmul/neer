// Package seed holds the initial dataset: global catalog content (seeded once)
// and per-user templates used to provision a new account's records.
package seed

import "neer-backend/internal/models"

func strptr(s string) *string { return &s }

// ── Global catalog ────────────────────────────────────────────────

var Doctors = []models.Doctor{
	{ID: "farhana", Name: "ডা. ফারহানা আনাম", Specialty: "ফার্টিলিটি ও গাইনোকোলজি", Rating: 4.9, ExperienceYears: 12, BmdcReg: "BMDC রেজি · A-XXXXX", Emoji: "👩‍⚕️", SortOrder: 0},
	{ID: "mushtaq", Name: "ডা. মুস্তাক আহমেদ", Specialty: "পুরুষ ফার্টিলিটি বিশেষজ্ঞ", Rating: 4.8, ExperienceYears: 15, BmdcReg: "BMDC রেজি · A-XXXXX", Emoji: "👨‍⚕️", SortOrder: 1},
}

var TimeSlots = []models.TimeSlot{
	{ID: "s1", Label: "১১:০০", Available: false, SortOrder: 0},
	{ID: "s2", Label: "৪:৩০", Available: true, SortOrder: 1},
	{ID: "s3", Label: "৬:০০", Available: true, SortOrder: 2},
	{ID: "s4", Label: "৭:৩০", Available: true, SortOrder: 3},
	{ID: "s5", Label: "৮:১৫", Available: true, SortOrder: 4},
}

var Packages = []models.Package{
	{
		ID: "single", Name: "একক পরামর্শ", Price: 600, Period: "/ কনসালটেশন",
		Description: "শুধু একবার ডাক্তারের সঙ্গে কথা বলতে চাইলে।",
		Features:    []string{"একটি অডিও/ভিডিও কনসালটেশন", "ডিজিটাল প্রেসক্রিপশন", "রিপোর্ট আপলোড"},
		Featured:    false, SortOrder: 0,
	},
	{
		ID: "journey", Name: "জার্নি প্যাকেজ", Price: 2500, Period: "/ ৩ মাস",
		Description: "পুরো যাত্রায় হাত ধরে এগিয়ে নেওয়া।",
		Featured:    true, Badge: strptr("সবচেয়ে জনপ্রিয়"),
		Features: []string{
			"৩টি কনসালটেশন (যেকোনো বিশেষজ্ঞ)",
			"একজন ডেডিকেটেড কেয়ার কোঅর্ডিনেটর",
			"চলমান কাউন্সেলিং সেশন",
			"রিপোর্ট ব্যাখ্যা ও পরিকল্পনা",
			"অসীম চ্যাট সাপোর্ট",
		},
		SortOrder: 1,
	},
}

var JourneySteps = []models.JourneyStep{
	{ID: "screening", Title: "স্ক্রিনিং সম্পন্ন", Description: "আপনার প্রাথমিক তথ্য আমরা পেয়েছি।", Status: "done", Tag: strptr("শেষ হয়েছে"), Route: nil, SortOrder: 0},
	{ID: "consult", Title: "প্রথম কনসালটেশন", Description: "একজন বিশেষজ্ঞের সঙ্গে অডিও/ভিডিও কল।", Status: "now", Tag: strptr("এখন এই ধাপে"), Route: strptr("/book"), SortOrder: 1},
	{ID: "tests", Title: "প্রয়োজনীয় টেস্ট", Description: "ডাক্তার বলে দেবেন কোন টেস্ট লাগবে — হোম স্যাম্পল সম্ভব।", Status: "todo", Route: strptr("/home/tests"), SortOrder: 2},
	{ID: "report", Title: "রিপোর্ট ও পরিকল্পনা", Description: "রিপোর্ট বুঝিয়ে পরবর্তী পথ ঠিক করা হবে।", Status: "todo", Route: strptr("/home/prescription"), SortOrder: 3},
	{ID: "referral", Title: "রেফারেল (যদি লাগে)", Description: "দরকার হলে যাচাই করা ক্লিনিকে — অনেকেরই লাগে না।", Status: "todo", Route: strptr("/home/referral"), SortOrder: 4},
	{ID: "counseling", Title: "চলমান কাউন্সেলিং", Description: "পুরো পথজুড়ে মানসিক সাপোর্ট, সবসময়।", Status: "todo", Route: nil, SortOrder: 5},
}

var Articles = []models.Article{
	{
		ID: "start", Tag: "শুরুর গাইড", Title: "প্রথমে যা জানা জরুরি",
		BannerHook: "১ বছর চেষ্টা করেও হচ্ছে না?",
		Excerpt:    "কখন ডাক্তার দেখাবেন, কী আশা করবেন — সহজ ভাষায়।",
		Gradient:   []string{"#1F4D42", "#3A7A66"},
		Blocks: []models.ArticleBlock{
			{Text: "সন্তানের জন্য চেষ্টা করছেন কিন্তু হচ্ছে না — এই অপেক্ষা কঠিন, আর প্রশ্নগুলো আরও কঠিন। প্রথম কথা: এটা খুব সাধারণ একটা ব্যাপার। বাংলাদেশে প্রতি ১০ দম্পতির মধ্যে অন্তত একজনের এমন অভিজ্ঞতা হয়। আপনি একা নন।"},
			{Text: "কখন ডাক্তার দেখাবেন?", IsHeading: true},
			{Text: "যদি আপনার বয়স ৩৫-এর নিচে হয় এবং এক বছর নিয়মিত চেষ্টা করেও সফল না হন, তাহলে একজন বিশেষজ্ঞের সঙ্গে কথা বলার সময় হয়েছে। বয়স ৩৫-এর বেশি হলে ছয় মাস পরেই পরামর্শ নেওয়া ভালো।"},
			{Text: "প্রথমে কী হয়?", IsHeading: true},
			{Text: "ভয় পাবেন না — শুরুতে কেউ সরাসরি বড় চিকিৎসায় যায় না। সাধারণত কিছু সহজ টেস্ট দিয়ে শুরু হয়, কারণ কোথায় সমস্যা তা না জেনে সমাধান হয় না। অনেক সময় ছোট পরিবর্তন বা সাধারণ ওষুধেই কাজ হয়ে যায়।"},
		},
		SortOrder: 0,
	},
	{
		ID: "male", Tag: "পুরুষ স্বাস্থ্য", Title: "বন্ধ্যাত্বে পুরুষের ভূমিকা",
		BannerHook: "এটা শুধু নারীর সমস্যা নয়",
		Excerpt:    "প্রায় অর্ধেক ক্ষেত্রেই কারণ পুরুষের — লজ্জার কিছু নেই।",
		Gradient:   []string{"#C9743F", "#EE9F6F"},
		Blocks: []models.ArticleBlock{
			{Text: "আমাদের সমাজে বন্ধ্যাত্বকে প্রায় সবসময় নারীর সমস্যা ধরা হয়। এটা শুধু অন্যায়ই নয়, ভুলও।"},
			{Text: "প্রায় অর্ধেক ক্ষেত্রেই কারণ পুরুষ", IsHeading: true},
			{Text: "গবেষণা বলছে, বন্ধ্যাত্বের প্রায় ৪০–৫০% ক্ষেত্রে কারণ পুরুষের দিকে থাকে — কখনো এককভাবে, কখনো দুজনের মিলিত কারণে। তাই শুধু নারীর পরীক্ষা করে সমস্যা খোঁজা অর্থহীন।"},
			{Text: "পরীক্ষা সহজ ও গোপন", IsHeading: true},
			{Text: "পুরুষের প্রাথমিক পরীক্ষা (সিমেন অ্যানালাইসিস) সহজ, ব্যথাহীন, এবং সম্পূর্ণ গোপনে করা যায়। লজ্জার কিছু নেই — এটা ঠিক রক্ত পরীক্ষার মতোই একটা সাধারণ ধাপ।"},
		},
		SortOrder: 1,
	},
	{
		ID: "mind", Tag: "মানসিক সাপোর্ট", Title: "অপেক্ষার চাপ সামলানো",
		BannerHook: "মন ভালো রাখা",
		Excerpt:    "উদ্বেগ-বিষণ্নতা স্বাভাবিক। আপনি একা নন।",
		Gradient:   []string{"#5A8A76", "#7BA693"},
		Blocks: []models.ArticleBlock{
			{Text: "সন্তানের জন্য অপেক্ষা শুধু শারীরিক নয় — এটা মনের ওপরও ভারী বোঝা। চারপাশের প্রশ্ন, নিজের ভেতরের উদ্বেগ, প্রতি মাসের আশা-নিরাশা — এসব সত্যিই ক্লান্তিকর।"},
			{Text: "আপনার অনুভূতি স্বাভাবিক", IsHeading: true},
			{Text: "ঢাকার এক গবেষণায় দেখা গেছে, বন্ধ্যাত্বে ভোগা নারীদের একটা বড় অংশ উদ্বেগ ও বিষণ্নতার মধ্য দিয়ে যান। আপনি যা অনুভব করছেন, তা দুর্বলতা নয় — এটা মানুষ হওয়ার অংশ।"},
			{Text: "সাহায্য চাওয়া শক্তির লক্ষণ", IsHeading: true},
			{Text: "মন হালকা রাখা চিকিৎসারই একটা অংশ। একজন কাউন্সেলরের সঙ্গে খোলাখুলি কথা বলা, সঙ্গীর সঙ্গে ভাগ করে নেওয়া — এসব সত্যিই সাহায্য করে। আপনাকে একা সব বইতে হবে না।"},
		},
		SortOrder: 2,
	},
}

var LabTests = []models.LabTest{
	{ID: "hormone_f", Title: "হরমোন প্যানেল (নারী)", Description: "FSH, LH, AMH — ডিম্বাণুর অবস্থা বোঝার জন্য", Price: 1800, DefaultSelected: true, SortOrder: 0},
	{ID: "semen_m", Title: "সিমেন অ্যানালাইসিস (পুরুষ)", Description: "সম্পূর্ণ গোপন · আলাদা প্যাকেজিং", Price: 1200, DefaultSelected: true, SortOrder: 1},
	{ID: "pelvic_us", Title: "পেলভিক আলট্রাসাউন্ড", Description: "নিকটস্থ পার্টনার সেন্টারে", Price: 1500, DefaultSelected: false, SortOrder: 2},
}

var Clinics = []models.Clinic{
	{
		ID: "harvest", Name: "হারভেস্ট ফার্টিলিটি কেয়ার", Location: "বনশ্রী, ঢাকা",
		Facts: []models.ClinicFact{
			{Label: "সফলতা", Value: strptr("৪০–৪৫%")},
			{Label: "IVF · IUI · ICSI"},
			{Label: "⭐ ৪.৮"},
		},
		Verified: true, Emoji: "🏥", SortOrder: 0,
	},
	{
		ID: "bacc", Name: "BACC ওমেন্স হাসপাতাল", Location: "পান্থপথ, ঢাকা",
		Facts: []models.ClinicFact{
			{Label: "২০০৮ থেকে"},
			{Label: "পূর্ণ ফার্টিলিটি কেয়ার"},
			{Label: "⭐ ৪.৭"},
		},
		Verified: true, Emoji: "🏥", SortOrder: 1,
	},
}

var QuizQuestions = []models.QuizQuestion{
	{ID: 1, SortOrder: 0, Question: "আপনি কে এই যাত্রায়?", Subtitle: "দুজনের তথ্যই আমাদের সাহায্য করে — বন্ধ্যাত্ব দুজনেরই বিষয়।", Reassure: "কোনো উত্তরই লজ্জার নয়। সবটুকু গোপন।", Options: []string{"আমি স্ত্রী", "আমি স্বামী", "আমরা একসঙ্গে দিচ্ছি"}},
	{ID: 2, SortOrder: 1, Question: "আপনাদের বয়স কত?", Subtitle: "বয়স পরবর্তী পরামর্শে গুরুত্বপূর্ণ ভূমিকা রাখে।", Reassure: "এই তথ্য শুধু আপনার ডাক্তার দেখবেন।", Options: []string{"২৫ বছরের নিচে", "২৬ – ৩২", "৩৩ – ৩৮", "৩৮ বছরের বেশি"}},
	{ID: 3, SortOrder: 2, Question: "কতদিন ধরে সন্তানের জন্য চেষ্টা করছেন?", Subtitle: "এটি বুঝতে সাহায্য করে পরবর্তী ধাপ কী হওয়া উচিত।", Reassure: "আপনার উত্তর পরিবার বা অন্য কেউ জানবে না।", Options: []string{"৬ মাসের কম", "৬ মাস – ১ বছর", "১ – ২ বছর", "২ বছরের বেশি"}},
	{ID: 4, SortOrder: 3, Question: "আগে কি কোনো ডাক্তার দেখিয়েছেন?", Subtitle: "আগের পরীক্ষা থাকলে আমরা সেখান থেকেই এগোতে পারি।", Reassure: "না দেখিয়ে থাকলেও সম্পূর্ণ ঠিক আছে — শুরু এখান থেকেই।", Options: []string{"না, এই প্রথম", "হ্যাঁ, কিছু টেস্ট হয়েছে", "হ্যাঁ, চিকিৎসা চলছিল"}},
	{ID: 5, SortOrder: 4, Question: "এই মুহূর্তে মানসিকভাবে কেমন আছেন?", Subtitle: "আপনার মন ভালো রাখাও আমাদের যত্নের অংশ।", Reassure: "যা-ই অনুভব করুন, সেটা স্বাভাবিক। আপনি একা নন।", Options: []string{"মোটামুটি ঠিক আছি", "একটু চিন্তিত", "বেশ চাপে আছি", "জানি না কোথা থেকে শুরু করব"}},
	{ID: 6, SortOrder: 5, Question: "আপনি এখন কী চান?", Subtitle: "আপনার লক্ষ্য বুঝে আমরা পথ সাজাব।", Reassure: "আমরা আপনার গতিতেই এগোব — কোনো তাড়া নেই।", Options: []string{"শুধু বুঝতে চাই সমস্যা কী", "একটা স্পষ্ট পরিকল্পনা চাই", "দ্রুত চিকিৎসা শুরু করতে চাই"}},
}

var ChatReplies = []models.ChatReply{
	{ID: 1, SortOrder: 0, Text: "বুঝেছি 🤍 আমি দেখছি বিষয়টা।"},
	{ID: 2, SortOrder: 1, Text: "একদম ঠিক আছে — কোনো তাড়া নেই, আপনার সময়মতো এগোব।"},
	{ID: 3, SortOrder: 2, Text: "ভালো প্রশ্ন। ডা. ফারহানার সঙ্গে কথা বলে আপনাকে জানাচ্ছি।"},
	{ID: 4, SortOrder: 3, Text: "আপনি একা নন, আমরা পুরো পথে পাশে আছি।"},
}

var AppTexts = []models.AppText{
	{Key: "report_note", Value: "হরমোন রিপোর্ট স্বাভাবিকের কাছাকাছি। কল-এ বিস্তারিত আলোচনা করব — চিন্তার তেমন কিছু নেই।"},
	{Key: "referral_transparency", Value: "আমরা নিরপেক্ষ। আপনাকে শুধু তখনই রেফার করি যখন সত্যিই দরকার — অনেক দম্পতির IVF লাগেই না। আমরা কোনো ক্লিনিককে প্রাধান্য দিই না।"},
	{Key: "coordinator_name", Value: "রিমা — কেয়ার কোঅর্ডিনেটর"},
	{Key: "coordinator_status", Value: "এখন অনলাইন"},
}

// ── Per-user templates ────────────────────────────────────────────

// ProfileFor builds the starter profile for a new user.
func ProfileFor(userID string) models.UserProfile {
	return models.UserProfile{
		ID: userID, UserID: userID,
		AnonID: "গোপন আইডি · নীড়-৪৮২১৯", GreetingName: "আপনার যাত্রা",
		ActivePackage: "জার্নি প্যাকেজ — সক্রিয়", DaysLeft: 68,
		PackagePrice: "৳২,৫০০/৩ মাস", InviteCode: "N-৪৮২১৯",
	}
}

// ReportsFor builds the starter uploaded-report list for a new user.
func ReportsFor(userID string) []models.ReportFile {
	return []models.ReportFile{
		{ID: userID + ":hormone", UserID: userID, Title: "হরমোন প্যানেল", Date: "২২ জুন", Pages: 3, Status: "interpreted", Emoji: "🧪", SortOrder: 0},
		{ID: userID + ":semen", UserID: userID, Title: "সিমেন অ্যানালাইসিস", Date: "২০ জুন", Pages: 1, Status: "reviewing", Emoji: "📄", SortOrder: 1},
		{ID: userID + ":ultrasound", UserID: userID, Title: "আলট্রাসাউন্ড", Date: "১৮ জুন", Pages: 2, Status: "interpreted", Emoji: "🩻", SortOrder: 2},
	}
}

// PrescriptionFor builds the starter e-prescription for a new user.
func PrescriptionFor(userID string) models.Prescription {
	return models.Prescription{
		ID: userID, UserID: userID, Title: "নীড় · ই-প্রেসক্রিপশন", Date: "২৪ জুন ২০২৬",
		ConsultationNo: "#১০৪", DoctorName: "ডা. ফারহানা আনাম",
		DoctorCredentials: "MBBS, FCPS (গাইনি) · ফার্টিলিটি বিশেষজ্ঞ",
		BmdcReg:           "BMDC রেজি · A-XXXXX", Signature: "ফারহানা", NextCall: "১৪ দিন পর",
		Medications: []models.Medication{
			{Name: "ফলিক অ্যাসিড ৫ মি.গ্রা.", Instructions: "প্রতিদিন ১টি, সকালে খাবার পর · ৩ মাস", Emoji: "💊"},
			{Name: "ভিটামিন D3", Instructions: "সপ্তাহে ১টি · ৮ সপ্তাহ", Emoji: "💊"},
			{Name: "পরামর্শ", Instructions: "নিয়মিত হাঁটা, ঘুম ঠিক রাখা, দুশ্চিন্তা কমানো", Emoji: "📋"},
		},
	}
}

// MedicationRemindersFor derives reminders from the prescribed medicines,
// skipping non-medicine advice lines (📋). Each gets a default morning time.
func MedicationRemindersFor(userID string, meds []models.Medication) []models.MedicationReminder {
	var out []models.MedicationReminder
	order := 0
	for i, m := range meds {
		if m.Emoji == "📋" { // advice, not a dose
			continue
		}
		out = append(out, models.MedicationReminder{
			ID:           userID + ":med" + itoa(i),
			UserID:       userID,
			Name:         m.Name,
			Instructions: m.Instructions,
			Emoji:        m.Emoji,
			Times:        []string{"08:00"},
			Active:       true,
			SortOrder:    order,
		})
		order++
	}
	return out
}

func itoa(i int) string {
	if i == 0 {
		return "0"
	}
	var b []byte
	for i > 0 {
		b = append([]byte{byte('0' + i%10)}, b...)
		i /= 10
	}
	return string(b)
}

// ChatMessagesFor builds the starter care-coordinator thread for a new user.
func ChatMessagesFor(userID string) []models.ChatMessage {
	return []models.ChatMessage{
		{ID: userID + ":m1", UserID: userID, SortOrder: 0, FromMe: false, Time: "৫:৪০ PM", Text: "আসসালামু আলাইকুম 🤍 আমি রিমা, পুরো যাত্রায় আপনার পাশে থাকব। কোনো প্রশ্ন থাকলে নির্দ্বিধায় লিখবেন।"},
		{ID: userID + ":m2", UserID: userID, SortOrder: 1, FromMe: false, Time: "৬:১৫ PM", Text: "কল কেমন হলো? ডা. ফারহানা যা যা বলেছেন, সব আপনার যাত্রা স্ক্রিনে যোগ করে দিয়েছি ✓"},
		{ID: userID + ":m3", UserID: userID, SortOrder: 2, FromMe: true, Time: "৬:১৮ PM", Text: "ভালো হয়েছে, অনেকটা হালকা লাগছে এখন।"},
		{ID: userID + ":m4", UserID: userID, SortOrder: 3, FromMe: false, Time: "৬:১৯ PM", Text: "এটা শুনে ভালো লাগল। টেস্টের জন্য হোম স্যাম্পল কালেকশন বুক করে দিই?"},
	}
}
