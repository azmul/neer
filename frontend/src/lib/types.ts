/** Wire types — mirror backend/internal/dto (the /api/v1 contract). */

export type Doctor = {
  id: string;
  name: string;
  specialty: string;
  rating: number;
  experienceYears: number;
  bmdcReg: string;
  emoji: string;
};

export type TimeSlot = { id: string; label: string; available: boolean };

export type Package = {
  id: string;
  name: string;
  price: number;
  period: string;
  description: string;
  features: string[];
  featured: boolean;
  badge: string | null;
};

export type JourneyStep = {
  title: string;
  description: string;
  status: "done" | "now" | "todo";
  tag: string | null;
  route: string | null;
};

export type ArticleBlock = { text: string; isHeading: boolean };

export type Article = {
  id: string;
  tag: string;
  title: string;
  bannerHook: string;
  excerpt: string;
  gradient: string[]; // hex colors
  blocks: ArticleBlock[];
};

export type LabTest = {
  id: string;
  title: string;
  description: string;
  price: number;
  defaultSelected: boolean;
};

export type ClinicFact = { label: string; value: string | null };

export type Clinic = {
  id: string;
  name: string;
  location: string;
  facts: ClinicFact[];
  verified: boolean;
  emoji: string;
};

export type ClinicsResponse = { clinics: Clinic[]; transparency: string };

export type QuizQuestion = {
  question: string;
  subtitle: string;
  reassure: string;
  options: string[];
};

export type ReportFile = {
  id: string;
  title: string;
  date: string;
  pages: number;
  status: "interpreted" | "reviewing";
  emoji: string;
  fileUrl?: string;
};

export type ReportsResponse = { files: ReportFile[]; note: string };

export type Medication = { name: string; instructions: string; emoji: string };

export type Prescription = {
  title: string;
  date: string;
  consultationNo: string;
  doctorName: string;
  doctorCredentials: string;
  bmdcReg: string;
  medications: Medication[];
  signature: string;
  nextCall: string;
};

export type UserProfile = {
  anonId: string;
  greetingName: string;
  activePackage: string;
  daysLeft: number;
  packagePrice: string;
  inviteCode: string;
};

export type ChatMessage = {
  id: string;
  text: string;
  time: string;
  fromMe: boolean;
};

export type ChatResponse = {
  coordinatorName: string;
  coordinatorStatus: string;
  messages: ChatMessage[];
  replies: string[];
};

export type Appointment = {
  id: string;
  doctorId: string;
  doctorName: string;
  slotId: string;
  slotLabel: string;
  mode: "audio" | "video";
  status: "booked" | "cancelled" | "completed";
  fee: number;
};

export type CallSession = { roomUrl: string; token: string; live: boolean };

export type DailyLog = {
  id: string;
  date: string;
  mood: string;
  symptoms: string[];
  note: string;
};

export type MedicationReminder = {
  id: string;
  name: string;
  instructions: string;
  emoji: string;
  times: string[];
  takenToday: number;
};

export type MedicationsResponse = {
  items: MedicationReminder[];
  adherencePct: number;
};

export type Today = {
  checkedInToday: boolean;
  medsDue: number;
  medsTaken: number;
  nextAppointment: Appointment | null;
  journeyHint: string;
};

export type AuthUser = { id: string; phone: string; role: string };
export type AuthResponse = { token: string; user: AuthUser };
export type OTPResponse = { message: string; devCode?: string };
