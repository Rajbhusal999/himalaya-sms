-- ==============================================================================
-- Supabase Schema, Table Definitions, and Row Level Security (RLS) Policies Backup
-- Project Name : HimalayaSMS
-- Project ID   : hfmjqklagcuplujtwfqr
-- Supabase URL : https://hfmjqklagcuplujtwfqr.supabase.co
-- Backup Date  : 2026-10-29
-- Mode         : Read-Only Backup
-- ==============================================================================

-- -----------------------------------------------------------------------------
-- 1. EXTENSIONS
-- -----------------------------------------------------------------------------
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";
CREATE EXTENSION IF NOT EXISTS "pgcrypto";

-- -----------------------------------------------------------------------------
-- 2. TABLE DEFINITIONS (PUBLIC SCHEMA)
-- -----------------------------------------------------------------------------

-- 2.1 Students
CREATE TABLE IF NOT EXISTS public.students (
    id uuid DEFAULT extensions.uuid_generate_v4() PRIMARY KEY,
    name text NOT NULL,
    roll_no integer NOT NULL,
    class text NOT NULL,
    created_at timestamp with time zone DEFAULT timezone('utc'::text, now()) NOT NULL,
    iemis_code text,
    student_id_string text,
    gender text,
    father_name text,
    mother_name text,
    section text,
    year text,
    permanent_address text,
    temporary_address text,
    dob text,
    mother_tongue text,
    disability_type text,
    guardian_name text,
    guardian_contact_number text,
    caste text
);

-- 2.2 Subjects
CREATE TABLE IF NOT EXISTS public.subjects (
    id uuid DEFAULT extensions.uuid_generate_v4() PRIMARY KEY,
    subject_name text NOT NULL,
    subject_code text NOT NULL,
    class text,
    credit_hour numeric,
    has_written boolean DEFAULT true,
    has_oral boolean DEFAULT true
);

-- 2.3 Teachers
CREATE TABLE IF NOT EXISTS public.teachers (
    id uuid DEFAULT extensions.uuid_generate_v4() PRIMARY KEY,
    first_name text NOT NULL,
    middle_name text,
    last_name text NOT NULL,
    gender text,
    post text,
    teacher_category text,
    subject_teach text,
    permanent_address text,
    temporary_address text,
    dob text,
    joining_date text,
    phone_number text,
    account_number text,
    username text,
    password text,
    pan_no text,
    created_at timestamp with time zone DEFAULT timezone('utc'::text, now()) NOT NULL,
    sort_order integer DEFAULT 999,
    role text
);

-- 2.4 Attendance
CREATE TABLE IF NOT EXISTS public.attendance (
    id uuid DEFAULT extensions.uuid_generate_v4() PRIMARY KEY,
    student_id uuid NOT NULL REFERENCES public.students(id) ON DELETE CASCADE,
    exam_term text NOT NULL,
    attendance_days text,
    created_at timestamp with time zone DEFAULT timezone('utc'::text, now()) NOT NULL,
    CONSTRAINT attendance_student_id_exam_term_key UNIQUE (student_id, exam_term)
);

-- 2.5 Exam Routines
CREATE TABLE IF NOT EXISTS public.exam_routines (
    id uuid DEFAULT extensions.uuid_generate_v4() PRIMARY KEY,
    class text NOT NULL,
    exam_term text NOT NULL,
    subject text NOT NULL,
    exam_date text NOT NULL,
    shift text,
    exam_time text,
    created_at timestamp with time zone DEFAULT timezone('utc'::text, now()) NOT NULL,
    CONSTRAINT exam_routines_class_exam_term_subject_key UNIQUE (class, exam_term, subject)
);

-- 2.6 Marks
CREATE TABLE IF NOT EXISTS public.marks (
    id uuid DEFAULT extensions.uuid_generate_v4() PRIMARY KEY,
    student_id uuid NOT NULL REFERENCES public.students(id) ON DELETE CASCADE,
    subject_id uuid NOT NULL REFERENCES public.subjects(id) ON DELETE CASCADE,
    marks_obtained numeric DEFAULT NULL::numeric,
    entered_by uuid REFERENCES auth.users(id) ON DELETE SET NULL,
    created_at timestamp with time zone DEFAULT timezone('utc'::text, now()) NOT NULL,
    term text,
    academic_year text,
    written numeric,
    oral numeric,
    cu numeric,
    total numeric,
    attendance numeric,
    activity numeric,
    project16 numeric,
    project20 numeric,
    term_exam numeric,
    first_term numeric,
    second_term numeric,
    written_final numeric,
    teacher_id uuid REFERENCES public.teachers(id) ON DELETE SET NULL,
    updated_at timestamp with time zone,
    CONSTRAINT marks_unique_per_term UNIQUE (student_id, subject_id, term, academic_year)
);

-- 2.7 Number Ledger Marks
CREATE TABLE IF NOT EXISTS public.number_ledger_marks (
    id uuid DEFAULT gen_random_uuid() PRIMARY KEY,
    student_id uuid NOT NULL REFERENCES public.students(id) ON DELETE CASCADE,
    subject_id uuid NOT NULL REFERENCES public.subjects(id) ON DELETE CASCADE,
    term text NOT NULL,
    academic_year text NOT NULL,
    mark numeric,
    teacher_id uuid,
    created_at timestamp with time zone DEFAULT now(),
    updated_at timestamp with time zone DEFAULT now(),
    CONSTRAINT number_ledger_marks_unique UNIQUE (student_id, subject_id, term, academic_year)
);

-- 2.8 Teacher Attendance
CREATE TABLE IF NOT EXISTS public.teacher_attendance (
    id uuid DEFAULT extensions.uuid_generate_v4() PRIMARY KEY,
    teacher_id uuid NOT NULL REFERENCES public.teachers(id) ON DELETE CASCADE,
    date text NOT NULL,
    status text NOT NULL,
    remarks text,
    created_at timestamp with time zone DEFAULT timezone('utc'::text, now()) NOT NULL,
    CONSTRAINT teacher_attendance_teacher_id_date_key UNIQUE (teacher_id, date)
);

-- 2.9 Proxy Classes
CREATE TABLE IF NOT EXISTS public.proxy_classes (
    id text PRIMARY KEY,
    date text NOT NULL,
    class_name text NOT NULL,
    section text,
    period text NOT NULL,
    absent_teacher_id text,
    absent_teacher_name text NOT NULL,
    proxy_teacher_id text,
    proxy_teacher_name text NOT NULL,
    subject_name text NOT NULL,
    reason text,
    status text DEFAULT 'Assigned'::text,
    approved_by text,
    created_at timestamp with time zone DEFAULT timezone('utc'::text, now()) NOT NULL
);

-- 2.10 Accountant Credentials
CREATE TABLE IF NOT EXISTS public.accountant_credentials (
    id text PRIMARY KEY,
    username text NOT NULL,
    password text NOT NULL,
    updated_at timestamp with time zone DEFAULT timezone('utc'::text, now()) NOT NULL
);

-- 2.11 Accounting Topics
CREATE TABLE IF NOT EXISTS public.accounting_topics (
    id uuid DEFAULT extensions.uuid_generate_v4() PRIMARY KEY,
    name text NOT NULL,
    type text NOT NULL,
    created_at timestamp with time zone DEFAULT timezone('utc'::text, now()) NOT NULL,
    source_type text DEFAULT 'आन्तरिक स्रोत'::text
);

-- 2.12 Accounting Subtopics
CREATE TABLE IF NOT EXISTS public.accounting_subtopics (
    id uuid DEFAULT extensions.uuid_generate_v4() PRIMARY KEY,
    topic_id uuid NOT NULL REFERENCES public.accounting_topics(id) ON DELETE CASCADE,
    name text NOT NULL,
    created_at timestamp with time zone DEFAULT timezone('utc'::text, now()) NOT NULL
);

-- 2.13 Accounting Vouchers
CREATE TABLE IF NOT EXISTS public.accounting_vouchers (
    id uuid DEFAULT extensions.uuid_generate_v4() PRIMARY KEY,
    topic_id uuid REFERENCES public.accounting_topics(id) ON DELETE RESTRICT,
    subtopic_id uuid REFERENCES public.accounting_subtopics(id) ON DELETE SET NULL,
    date text NOT NULL,
    voucher_number text NOT NULL,
    description text,
    cash_debit numeric DEFAULT 0,
    cash_credit numeric DEFAULT 0,
    bank_debit numeric DEFAULT 0,
    bank_credit numeric DEFAULT 0,
    kharcha_debit numeric DEFAULT 0,
    kharcha_credit numeric DEFAULT 0,
    bibidh_debit numeric DEFAULT 0,
    bibidh_credit numeric DEFAULT 0,
    created_at timestamp with time zone DEFAULT timezone('utc'::text, now()) NOT NULL,
    source_type text,
    details jsonb,
    fiscal_year text DEFAULT '2083/2084'::text,
    topic_type text DEFAULT 'Income'::text
);

-- 2.14 Active Sessions
CREATE TABLE IF NOT EXISTS public.active_sessions (
    id uuid DEFAULT extensions.uuid_generate_v4() PRIMARY KEY,
    user_id uuid REFERENCES public.teachers(id) ON DELETE SET NULL,
    role text NOT NULL CHECK (role = ANY (ARRAY['admin'::text, 'teacher'::text, 'accountant'::text])),
    created_at timestamp with time zone DEFAULT timezone('utc'::text, now()) NOT NULL,
    expires_at timestamp with time zone NOT NULL,
    user_agent text,
    ip_address text,
    city text,
    country text
);

-- 2.15 Admissions
CREATE TABLE IF NOT EXISTS public.admissions (
    id uuid DEFAULT extensions.uuid_generate_v4() PRIMARY KEY,
    student_name text NOT NULL,
    dob text NOT NULL,
    gender text NOT NULL,
    father_name text,
    mother_name text,
    guardian_name text NOT NULL,
    guardian_contact text NOT NULL,
    address text NOT NULL,
    previous_school text,
    applied_class text NOT NULL,
    status text DEFAULT 'Pending'::text,
    created_at timestamp with time zone DEFAULT timezone('utc'::text, now()) NOT NULL
);

-- 2.16 Messages
CREATE TABLE IF NOT EXISTS public.messages (
    id uuid DEFAULT gen_random_uuid() PRIMARY KEY,
    sender_name text NOT NULL,
    sender_role text NOT NULL CHECK (sender_role = ANY (ARRAY['admin'::text, 'teacher'::text])),
    content text NOT NULL,
    created_at timestamp with time zone DEFAULT now()
);

-- 2.17 News
CREATE TABLE IF NOT EXISTS public.news (
    id uuid DEFAULT extensions.uuid_generate_v4() PRIMARY KEY,
    content text NOT NULL,
    created_at timestamp with time zone DEFAULT timezone('utc'::text, now()) NOT NULL,
    file_url text
);

-- 2.18 Ratings
CREATE TABLE IF NOT EXISTS public.ratings (
    id uuid DEFAULT gen_random_uuid() PRIMARY KEY,
    name text NOT NULL,
    rating integer NOT NULL CHECK (rating >= 1 AND rating <= 5),
    comment text,
    created_at timestamp with time zone DEFAULT now() NOT NULL
);

-- 2.19 Admin Profile (RLS is currently DISABLED)
CREATE TABLE IF NOT EXISTS public.admin_profile (
    id text DEFAULT 'default_admin'::text PRIMARY KEY,
    first_name text DEFAULT 'Himalaya Basic'::text NOT NULL,
    last_name text DEFAULT 'School'::text NOT NULL,
    email text DEFAULT 'himalayabasicschool01@gmail.com'::text NOT NULL,
    updated_at timestamp with time zone DEFAULT now()
);

-- 2.20 Admin Credentials (RLS is currently DISABLED)
CREATE TABLE IF NOT EXISTS public.admin_credentials (
    id text DEFAULT 'admin_account'::text PRIMARY KEY,
    password_hash text NOT NULL,
    updated_at timestamp with time zone DEFAULT now(),
    totp_secret text,
    totp_enabled boolean DEFAULT false NOT NULL
);

-- 2.21 School Settings (RLS is currently DISABLED)
CREATE TABLE IF NOT EXISTS public.school_settings (
    id text DEFAULT 'default'::text PRIMARY KEY,
    maintenance_mode boolean DEFAULT false NOT NULL,
    school_name text DEFAULT 'Shree Himalaya Basic School'::text NOT NULL,
    active_academic_year text DEFAULT '2026/2027'::text NOT NULL,
    updated_at timestamp with time zone DEFAULT now()
);

-- 2.22 Admin Notification Settings (RLS is currently DISABLED)
CREATE TABLE IF NOT EXISTS public.admin_notification_settings (
    id text DEFAULT 'default_admin'::text PRIMARY KEY,
    email_notifications boolean DEFAULT true NOT NULL,
    push_notifications boolean DEFAULT true NOT NULL,
    sms_alerts boolean DEFAULT false NOT NULL,
    updated_at timestamp with time zone DEFAULT now()
);


-- -----------------------------------------------------------------------------
-- 3. ROW LEVEL SECURITY (RLS) STATUS
-- -----------------------------------------------------------------------------

-- The following 18 tables currently have Row Level Security ENABLED:
ALTER TABLE public.accountant_credentials ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.accounting_subtopics ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.accounting_topics ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.accounting_vouchers ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.active_sessions ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.admissions ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.attendance ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.exam_routines ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.marks ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.messages ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.news ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.number_ledger_marks ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.proxy_classes ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.ratings ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.students ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.subjects ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.teacher_attendance ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.teachers ENABLE ROW LEVEL SECURITY;

-- The following 4 tables currently have Row Level Security DISABLED:
-- NOTE: In production, leaving RLS disabled exposes these tables to the anon key.
-- ALTER TABLE public.admin_profile ENABLE ROW LEVEL SECURITY;
-- ALTER TABLE public.admin_credentials ENABLE ROW LEVEL SECURITY;
-- ALTER TABLE public.school_settings ENABLE ROW LEVEL SECURITY;
-- ALTER TABLE public.admin_notification_settings ENABLE ROW LEVEL SECURITY;


-- -----------------------------------------------------------------------------
-- 4. CURRENT ROW LEVEL SECURITY POLICIES (pg_policies)
-- -----------------------------------------------------------------------------

-- 4.1 accountant_credentials policies
CREATE POLICY "Enable read/write for anon users" ON public.accountant_credentials
    AS PERMISSIVE FOR ALL TO anon
    USING (true)
    WITH CHECK (true);

-- 4.2 accounting_subtopics policies
CREATE POLICY "Enable full access for anon users" ON public.accounting_subtopics
    AS PERMISSIVE FOR ALL TO anon
    USING (true)
    WITH CHECK (true);

-- 4.3 accounting_topics policies
CREATE POLICY "Enable full access for anon users" ON public.accounting_topics
    AS PERMISSIVE FOR ALL TO anon
    USING (true)
    WITH CHECK (true);

-- 4.4 accounting_vouchers policies
CREATE POLICY "Enable full access for anon users" ON public.accounting_vouchers
    AS PERMISSIVE FOR ALL TO anon
    USING (true)
    WITH CHECK (true);

-- 4.5 active_sessions policies
CREATE POLICY "Enable all for anon users" ON public.active_sessions
    AS PERMISSIVE FOR ALL TO public
    USING (true)
    WITH CHECK (true);

-- 4.6 admissions policies
CREATE POLICY "Enable delete for anon users" ON public.admissions
    AS PERMISSIVE FOR DELETE TO anon
    USING (true);

CREATE POLICY "Enable insert for anon users" ON public.admissions
    AS PERMISSIVE FOR INSERT TO anon
    WITH CHECK (true);

CREATE POLICY "Enable read access for anon users" ON public.admissions
    AS PERMISSIVE FOR SELECT TO anon
    USING (true);

CREATE POLICY "Enable update for anon users" ON public.admissions
    AS PERMISSIVE FOR UPDATE TO anon
    USING (true);

-- 4.7 attendance policies
CREATE POLICY "Enable delete for anon users" ON public.attendance
    AS PERMISSIVE FOR DELETE TO anon
    USING (true);

CREATE POLICY "Enable insert for anon users" ON public.attendance
    AS PERMISSIVE FOR INSERT TO anon
    WITH CHECK (true);

CREATE POLICY "Enable read access for anon users" ON public.attendance
    AS PERMISSIVE FOR SELECT TO anon
    USING (true);

CREATE POLICY "Enable update for anon users" ON public.attendance
    AS PERMISSIVE FOR UPDATE TO anon
    USING (true);

-- 4.8 exam_routines policies
CREATE POLICY "Enable delete for anon users" ON public.exam_routines
    AS PERMISSIVE FOR DELETE TO anon
    USING (true);

CREATE POLICY "Enable insert for anon users" ON public.exam_routines
    AS PERMISSIVE FOR INSERT TO anon
    WITH CHECK (true);

CREATE POLICY "Enable read access for anon users" ON public.exam_routines
    AS PERMISSIVE FOR SELECT TO anon
    USING (true);

CREATE POLICY "Enable update for anon users" ON public.exam_routines
    AS PERMISSIVE FOR UPDATE TO anon
    USING (true);

-- 4.9 marks policies
CREATE POLICY "Enable delete for anon users" ON public.marks
    AS PERMISSIVE FOR DELETE TO anon
    USING (true);

CREATE POLICY "Enable delete for authenticated users" ON public.marks
    AS PERMISSIVE FOR DELETE TO authenticated
    USING (true);

CREATE POLICY "Enable insert for anon users" ON public.marks
    AS PERMISSIVE FOR INSERT TO anon
    WITH CHECK (true);

CREATE POLICY "Enable insert for authenticated users" ON public.marks
    AS PERMISSIVE FOR INSERT TO authenticated
    WITH CHECK (true);

CREATE POLICY "Enable read access for anon users" ON public.marks
    AS PERMISSIVE FOR SELECT TO anon
    USING (true);

CREATE POLICY "Enable read access for authenticated users" ON public.marks
    AS PERMISSIVE FOR SELECT TO authenticated
    USING (true);

CREATE POLICY "Enable update for anon users" ON public.marks
    AS PERMISSIVE FOR UPDATE TO anon
    USING (true);

CREATE POLICY "Enable update for authenticated users" ON public.marks
    AS PERMISSIVE FOR UPDATE TO authenticated
    USING (true);

-- 4.10 messages policies
CREATE POLICY "Allow all inserts" ON public.messages
    AS PERMISSIVE FOR INSERT TO public
    WITH CHECK (true);

CREATE POLICY "Allow all reads" ON public.messages
    AS PERMISSIVE FOR SELECT TO public
    USING (true);

-- 4.11 news policies
CREATE POLICY "Enable delete for anon users" ON public.news
    AS PERMISSIVE FOR DELETE TO anon
    USING (true);

CREATE POLICY "Enable insert for anon users" ON public.news
    AS PERMISSIVE FOR INSERT TO anon
    WITH CHECK (true);

CREATE POLICY "Enable read access for anon users" ON public.news
    AS PERMISSIVE FOR SELECT TO anon
    USING (true);

-- 4.12 number_ledger_marks policies
CREATE POLICY "Allow public all number_ledger_marks" ON public.number_ledger_marks
    AS PERMISSIVE FOR ALL TO public
    USING (true);

CREATE POLICY "Allow public select number_ledger_marks" ON public.number_ledger_marks
    AS PERMISSIVE FOR SELECT TO public
    USING (true);

-- 4.13 proxy_classes policies
CREATE POLICY "Enable delete for anon users" ON public.proxy_classes
    AS PERMISSIVE FOR DELETE TO anon
    USING (true);

CREATE POLICY "Enable insert for anon users" ON public.proxy_classes
    AS PERMISSIVE FOR INSERT TO anon
    WITH CHECK (true);

CREATE POLICY "Enable read access for anon users" ON public.proxy_classes
    AS PERMISSIVE FOR SELECT TO anon
    USING (true);

CREATE POLICY "Enable update for anon users" ON public.proxy_classes
    AS PERMISSIVE FOR UPDATE TO anon
    USING (true);

-- 4.14 ratings policies
CREATE POLICY "Enable delete for everyone" ON public.ratings
    AS PERMISSIVE FOR DELETE TO public
    USING (true);

CREATE POLICY "Enable insert for everyone" ON public.ratings
    AS PERMISSIVE FOR INSERT TO public
    WITH CHECK (true);

CREATE POLICY "Enable read for everyone" ON public.ratings
    AS PERMISSIVE FOR SELECT TO public
    USING (true);

-- 4.15 students policies
CREATE POLICY "Enable delete for anon users" ON public.students
    AS PERMISSIVE FOR DELETE TO anon
    USING (true);

CREATE POLICY "Enable delete for authenticated users" ON public.students
    AS PERMISSIVE FOR DELETE TO authenticated
    USING (true);

CREATE POLICY "Enable insert for anon users" ON public.students
    AS PERMISSIVE FOR INSERT TO anon
    WITH CHECK (true);

CREATE POLICY "Enable insert for authenticated users" ON public.students
    AS PERMISSIVE FOR INSERT TO authenticated
    WITH CHECK (true);

CREATE POLICY "Enable read access for anon users" ON public.students
    AS PERMISSIVE FOR SELECT TO anon
    USING (true);

CREATE POLICY "Enable read access for authenticated users" ON public.students
    AS PERMISSIVE FOR SELECT TO authenticated
    USING (true);

CREATE POLICY "Enable update for anon users" ON public.students
    AS PERMISSIVE FOR UPDATE TO anon
    USING (true);

CREATE POLICY "Enable update for authenticated users" ON public.students
    AS PERMISSIVE FOR UPDATE TO authenticated
    USING (true);

-- 4.16 subjects policies
CREATE POLICY "Enable delete for anon users" ON public.subjects
    AS PERMISSIVE FOR DELETE TO anon
    USING (true);

CREATE POLICY "Enable delete for authenticated users" ON public.subjects
    AS PERMISSIVE FOR DELETE TO authenticated
    USING (true);

CREATE POLICY "Enable insert for anon users" ON public.subjects
    AS PERMISSIVE FOR INSERT TO anon
    WITH CHECK (true);

CREATE POLICY "Enable insert for authenticated users" ON public.subjects
    AS PERMISSIVE FOR INSERT TO authenticated
    WITH CHECK (true);

CREATE POLICY "Enable read access for anon users" ON public.subjects
    AS PERMISSIVE FOR SELECT TO anon
    USING (true);

CREATE POLICY "Enable read access for authenticated users" ON public.subjects
    AS PERMISSIVE FOR SELECT TO authenticated
    USING (true);

CREATE POLICY "Enable update for anon users" ON public.subjects
    AS PERMISSIVE FOR UPDATE TO anon
    USING (true);

CREATE POLICY "Enable update for authenticated users" ON public.subjects
    AS PERMISSIVE FOR UPDATE TO authenticated
    USING (true);

-- 4.17 teacher_attendance policies
CREATE POLICY "Enable delete for anon users" ON public.teacher_attendance
    AS PERMISSIVE FOR DELETE TO anon
    USING (true);

CREATE POLICY "Enable insert for anon users" ON public.teacher_attendance
    AS PERMISSIVE FOR INSERT TO anon
    WITH CHECK (true);

CREATE POLICY "Enable read access for anon users" ON public.teacher_attendance
    AS PERMISSIVE FOR SELECT TO anon
    USING (true);

CREATE POLICY "Enable update for anon users" ON public.teacher_attendance
    AS PERMISSIVE FOR UPDATE TO anon
    USING (true);

-- 4.18 teachers policies
CREATE POLICY "Enable delete for anon users" ON public.teachers
    AS PERMISSIVE FOR DELETE TO anon
    USING (true);

CREATE POLICY "Enable insert for anon users" ON public.teachers
    AS PERMISSIVE FOR INSERT TO anon
    WITH CHECK (true);

CREATE POLICY "Enable read access for anon users" ON public.teachers
    AS PERMISSIVE FOR SELECT TO anon
    USING (true);

CREATE POLICY "Enable update for anon users" ON public.teachers
    AS PERMISSIVE FOR UPDATE TO anon
    USING (true);

-- -----------------------------------------------------------------------------
-- 5. STORAGE POLICIES (FOR REFERENCE)
-- -----------------------------------------------------------------------------
-- CREATE POLICY "Anon Upload" ON storage.objects FOR INSERT TO public WITH CHECK ((bucket_id = 'news_attachments'::text));
-- CREATE POLICY "Public Access" ON storage.objects FOR SELECT TO public USING ((bucket_id = 'news_attachments'::text));

-- ==============================================================================
-- End of Schema & Policies Backup
-- ==============================================================================
