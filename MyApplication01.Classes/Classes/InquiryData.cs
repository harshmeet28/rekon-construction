using System;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;

namespace MyApplication01.Classes
{
    public class InquiryData
    {
        private static string ConnStr
        {
            get { return ConfigurationManager.ConnectionStrings["Rekcon"].ConnectionString; }
        }

        public int InsertProjectInquiry(
            string referenceCode,
            string fullName,
            string company,
            string email,
            string phone,
            string projectType,
            string projectLocation,
            string message)
        {
            using (SqlConnection con = new SqlConnection(ConnStr))
            using (SqlCommand cmd = new SqlCommand("dbo.sp_InsertProjectInquiry", con))
            {
                cmd.CommandType = CommandType.StoredProcedure;
                cmd.Parameters.Add("@ReferenceCode", SqlDbType.NVarChar, 40).Value = referenceCode;
                cmd.Parameters.Add("@FullName", SqlDbType.NVarChar, 120).Value = fullName;
                cmd.Parameters.Add("@Company", SqlDbType.NVarChar, 150).Value = DbNullable(company);
                cmd.Parameters.Add("@Email", SqlDbType.NVarChar, 150).Value = email;
                cmd.Parameters.Add("@Phone", SqlDbType.NVarChar, 20).Value = phone;
                cmd.Parameters.Add("@ProjectType", SqlDbType.NVarChar, 100).Value = projectType;
                cmd.Parameters.Add("@ProjectLocation", SqlDbType.NVarChar, 120).Value = projectLocation;
                cmd.Parameters.Add("@Message", SqlDbType.NVarChar, 2000).Value = message;

                con.Open();
                object scalar = cmd.ExecuteScalar();
                return scalar == null || scalar == DBNull.Value ? 0 : Convert.ToInt32(scalar);
            }
        }

        public int InsertCareerApplication(
            string referenceCode,
            string fullName,
            string email,
            string phone,
            string position,
            string experience,
            string summaryNote,
            string resumeFileName,
            string originalFileName)
        {
            using (SqlConnection con = new SqlConnection(ConnStr))
            using (SqlCommand cmd = new SqlCommand("dbo.sp_InsertCareerApplication", con))
            {
                cmd.CommandType = CommandType.StoredProcedure;
                cmd.Parameters.Add("@ReferenceCode", SqlDbType.NVarChar, 40).Value = referenceCode;
                cmd.Parameters.Add("@FullName", SqlDbType.NVarChar, 120).Value = fullName;
                cmd.Parameters.Add("@Email", SqlDbType.NVarChar, 150).Value = email;
                cmd.Parameters.Add("@Phone", SqlDbType.NVarChar, 20).Value = phone;
                cmd.Parameters.Add("@Position", SqlDbType.NVarChar, 120).Value = position;
                cmd.Parameters.Add("@Experience", SqlDbType.NVarChar, 50).Value = experience;
                cmd.Parameters.Add("@SummaryNote", SqlDbType.NVarChar, 1000).Value = DbNullable(summaryNote);
                cmd.Parameters.Add("@ResumeFileName", SqlDbType.NVarChar, 260).Value = resumeFileName;
                cmd.Parameters.Add("@OriginalFileName", SqlDbType.NVarChar, 260).Value = DbNullable(originalFileName);

                con.Open();
                object scalar = cmd.ExecuteScalar();
                return scalar == null || scalar == DBNull.Value ? 0 : Convert.ToInt32(scalar);
            }
        }

        public DataTable GetStats()
        {
            return ExecManageTable("STATS", null, "All", null, string.Empty);
        }

        public DataTable GetInquiries(string status, string search)
        {
            return ExecManageTable("INQUIRY_LIST", null, status, null, search);
        }

        public DataTable GetApplications(string status, string search)
        {
            return ExecManageTable("APPLICATION_LIST", null, status, null, search);
        }

        public int UpdateInquiryStatus(int inquiryId, string status, string adminNotes)
        {
            DataTable dt = ExecManageTable("UPDATE_INQUIRY", inquiryId, status, adminNotes, string.Empty);
            if (dt != null && dt.Rows.Count > 0 && dt.Rows[0]["Affected"] != DBNull.Value)
                return Convert.ToInt32(dt.Rows[0]["Affected"]);
            return 0;
        }

        public int UpdateApplicationStatus(int applicationId, string status, string adminNotes)
        {
            DataTable dt = ExecManageTable("UPDATE_APPLICATION", applicationId, status, adminNotes, string.Empty);
            if (dt != null && dt.Rows.Count > 0 && dt.Rows[0]["Affected"] != DBNull.Value)
                return Convert.ToInt32(dt.Rows[0]["Affected"]);
            return 0;
        }

        public DataTable GetResumeInfo(int applicationId)
        {
            return ExecManageTable("GET_RESUME", applicationId, "All", null, string.Empty);
        }

        private static DataTable ExecManageTable(string action, int? recordId, string status, string notes, string search)
        {
            DataTable dt = new DataTable();
            using (SqlConnection con = new SqlConnection(ConnStr))
            using (SqlCommand cmd = new SqlCommand("dbo.sp_ManageInquiries", con))
            {
                cmd.CommandType = CommandType.StoredProcedure;
                cmd.Parameters.Add("@Action", SqlDbType.NVarChar, 30).Value = action;
                cmd.Parameters.Add("@RecordId", SqlDbType.Int).Value = recordId.HasValue ? (object)recordId.Value : DBNull.Value;
                cmd.Parameters.Add("@Status", SqlDbType.NVarChar, 30).Value = string.IsNullOrWhiteSpace(status) ? "All" : status.Trim();
                cmd.Parameters.Add("@AdminNotes", SqlDbType.NVarChar, 500).Value = DbNullable(notes);
                cmd.Parameters.Add("@Search", SqlDbType.NVarChar, 150).Value = (search ?? string.Empty).Trim();

                using (SqlDataAdapter da = new SqlDataAdapter(cmd))
                {
                    da.Fill(dt);
                }
            }
            return dt;
        }

        private static object DbNullable(string val)
        {
            return string.IsNullOrWhiteSpace(val) ? (object)DBNull.Value : val.Trim();
        }
    }
}