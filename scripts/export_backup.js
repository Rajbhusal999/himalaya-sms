const { createClient } = require('@supabase/supabase-js');
const fs = require('fs');
const path = require('path');

// 1. Read environment variables
const envPath = path.resolve(__dirname, '..', '.env.local');
const envFile = fs.readFileSync(envPath, 'utf8');
let supabaseUrl, supabaseAnonKey;
envFile.split('\n').forEach(line => {
  if (line.startsWith('NEXT_PUBLIC_SUPABASE_URL=')) supabaseUrl = line.split('=')[1].trim();
  if (line.startsWith('NEXT_PUBLIC_SUPABASE_ANON_KEY=')) supabaseAnonKey = line.split('=')[1].trim();
});

if (!supabaseUrl || !supabaseAnonKey) {
  console.error('Could not find Supabase credentials in .env.local');
  process.exit(1);
}

const supabase = createClient(supabaseUrl, supabaseAnonKey);

// 2. Setup backup directory
const today = new Date().toISOString().split('T')[0]; // 2026-10-29
const backupDir = path.resolve(__dirname, '..', 'backups', today);
if (!fs.existsSync(backupDir)) {
  fs.mkdirSync(backupDir, { recursive: true });
}

// 3. Complete table and column definitions
const tableDefinitions = {
  accountant_credentials: ['id', 'username', 'password', 'updated_at'],
  accounting_subtopics: ['id', 'topic_id', 'name', 'created_at'],
  accounting_topics: ['id', 'name', 'type', 'created_at', 'source_type'],
  accounting_vouchers: [
    'id', 'topic_id', 'subtopic_id', 'date', 'voucher_number', 'description',
    'cash_debit', 'cash_credit', 'bank_debit', 'bank_credit',
    'kharcha_debit', 'kharcha_credit', 'bibidh_debit', 'bibidh_credit',
    'created_at', 'source_type', 'details', 'fiscal_year', 'topic_type'
  ],
  active_sessions: [
    'id', 'user_id', 'role', 'created_at', 'expires_at',
    'user_agent', 'ip_address', 'city', 'country'
  ],
  admin_credentials: ['id', 'password_hash', 'updated_at', 'totp_secret', 'totp_enabled'],
  admin_notification_settings: ['id', 'email_notifications', 'push_notifications', 'sms_alerts', 'updated_at'],
  admin_profile: ['id', 'first_name', 'last_name', 'email', 'updated_at'],
  admissions: [
    'id', 'student_name', 'dob', 'gender', 'father_name', 'mother_name',
    'guardian_name', 'guardian_contact', 'address', 'previous_school',
    'applied_class', 'status', 'created_at'
  ],
  attendance: ['id', 'student_id', 'exam_term', 'attendance_days', 'created_at'],
  exam_routines: ['id', 'class', 'exam_term', 'subject', 'exam_date', 'shift', 'exam_time', 'created_at'],
  marks: [
    'id', 'student_id', 'subject_id', 'marks_obtained', 'entered_by', 'created_at',
    'term', 'academic_year', 'written', 'oral', 'cu', 'total', 'attendance',
    'activity', 'project16', 'project20', 'term_exam', 'first_term',
    'second_term', 'written_final', 'teacher_id', 'updated_at'
  ],
  messages: ['id', 'sender_name', 'sender_role', 'content', 'created_at'],
  news: ['id', 'content', 'created_at', 'file_url'],
  number_ledger_marks: [
    'id', 'student_id', 'subject_id', 'term', 'academic_year',
    'mark', 'teacher_id', 'created_at', 'updated_at'
  ],
  proxy_classes: [
    'id', 'date', 'class_name', 'section', 'period',
    'absent_teacher_id', 'absent_teacher_name', 'proxy_teacher_id',
    'proxy_teacher_name', 'subject_name', 'reason', 'status',
    'approved_by', 'created_at'
  ],
  ratings: ['id', 'name', 'rating', 'comment', 'created_at'],
  school_settings: ['id', 'maintenance_mode', 'school_name', 'active_academic_year', 'updated_at'],
  students: [
    'id', 'name', 'roll_no', 'class', 'created_at', 'iemis_code',
    'student_id_string', 'gender', 'father_name', 'mother_name',
    'section', 'year', 'permanent_address', 'temporary_address',
    'dob', 'mother_tongue', 'disability_type', 'guardian_name',
    'guardian_contact_number', 'caste'
  ],
  subjects: ['id', 'subject_name', 'subject_code', 'class', 'credit_hour', 'has_written', 'has_oral'],
  teacher_attendance: ['id', 'teacher_id', 'date', 'status', 'remarks', 'created_at'],
  teachers: [
    'id', 'first_name', 'middle_name', 'last_name', 'gender', 'post',
    'teacher_category', 'subject_teach', 'permanent_address', 'temporary_address',
    'dob', 'joining_date', 'phone_number', 'account_number', 'username',
    'password', 'pan_no', 'created_at', 'sort_order', 'role'
  ]
};

// RFC 4180 CSV value escaping
function escapeCsvValue(val) {
  if (val === null || val === undefined) {
    return '';
  }
  if (typeof val === 'object') {
    val = JSON.stringify(val);
  } else {
    val = String(val);
  }
  if (val.includes('"') || val.includes(',') || val.includes('\n') || val.includes('\r')) {
    return '"' + val.replace(/"/g, '""') + '"';
  }
  return val;
}

async function exportTableToCsv(tableName, columns) {
  let allRows = [];
  let from = 0;
  const pageSize = 1000;

  while (true) {
    const { data, error } = await supabase
      .from(tableName)
      .select('*')
      .range(from, from + pageSize - 1);

    if (error) {
      throw new Error(`Failed to fetch table ${tableName}: ${error.message}`);
    }

    if (data && data.length > 0) {
      allRows = allRows.concat(data);
    }

    if (!data || data.length < pageSize) {
      break;
    }
    from += pageSize;
  }

  // Header line
  const csvLines = [columns.join(',')];

  // Data lines
  for (const row of allRows) {
    const line = columns.map(col => escapeCsvValue(row[col])).join(',');
    csvLines.push(line);
  }

  const csvContent = csvLines.join('\r\n') + '\r\n';
  const filePath = path.join(backupDir, `${tableName}.csv`);
  fs.writeFileSync(filePath, csvContent, 'utf8');

  return { table: tableName, rows: allRows.length, filePath };
}

async function runBackup() {
  console.log(`Starting Supabase backup for project "HimalayaSMS"...`);
  console.log(`Backup destination: ${backupDir}\n`);

  const results = [];
  const tables = Object.keys(tableDefinitions);

  for (const tableName of tables) {
    try {
      const result = await exportTableToCsv(tableName, tableDefinitions[tableName]);
      console.log(`[SUCCESS] ${tableName.padEnd(30)} -> ${result.rows} rows exported`);
      results.push(result);
    } catch (err) {
      console.error(`[ERROR]   ${tableName.padEnd(30)} -> ${err.message}`);
      process.exit(1);
    }
  }

  console.log('\nAll tables exported successfully to CSV!\n');
  return results;
}

runBackup();
