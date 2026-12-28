using System;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;

namespace MyApplication01.Classes
{
    public class Recipient
    {
        private static string ConnStr
        {
            get { return ConfigurationManager.ConnectionStrings["Rekcon"].ConnectionString; }
        }

        public int RecipientId { get; set; }
        public int CreatedByUserId { get; set; }
        public string RecipientType { get; set; }
        public string Currency { get; set; }
        public string FirstName { get; set; }
        public string LastName { get; set; }
        public string JointFirstName { get; set; }
        public string JointLastName { get; set; }
        public string PhoneCode { get; set; }
        public string Phone { get; set; }
        public string Address { get; set; }
        public string City { get; set; }
        public string State { get; set; }
        public string PostCode { get; set; }
        public DateTime? DateOfBirth { get; set; }
        public string BusinessName { get; set; }
        public int? OwnersCount { get; set; }
        public string OwnerNames { get; set; }
        public string Relation { get; set; }
        public string AccountName { get; set; }
        public string AccountNumber { get; set; }
        public string BankName { get; set; }
        public string IfscCode { get; set; }
        public string BranchName { get; set; }

        public int Insert()
        {
            using (SqlConnection conn = new SqlConnection(ConnStr))
            using (SqlCommand cmd = new SqlCommand("dbo.sp_InsertRecipient", conn))
            {
                cmd.CommandType = CommandType.StoredProcedure;
                cmd.Parameters.AddWithValue("@CreatedByUserId", CreatedByUserId);
                cmd.Parameters.AddWithValue("@RecipientType", RecipientType ?? string.Empty);
                cmd.Parameters.AddWithValue("@Currency", Currency ?? string.Empty);
                cmd.Parameters.AddWithValue("@FirstName", FirstName ?? string.Empty);
                cmd.Parameters.AddWithValue("@LastName", LastName ?? string.Empty);
                cmd.Parameters.AddWithValue("@JointFirstName", DbVal(JointFirstName));
                cmd.Parameters.AddWithValue("@JointLastName", DbVal(JointLastName));
                cmd.Parameters.AddWithValue("@PhoneCode", PhoneCode ?? string.Empty);
                cmd.Parameters.AddWithValue("@Phone", Phone ?? string.Empty);
                cmd.Parameters.AddWithValue("@Address", Address ?? string.Empty);
                cmd.Parameters.AddWithValue("@City", City ?? string.Empty);
                cmd.Parameters.AddWithValue("@State", State ?? string.Empty);
                cmd.Parameters.AddWithValue("@PostCode", PostCode ?? string.Empty);
                cmd.Parameters.AddWithValue("@DateOfBirth", DateOfBirth.HasValue ? (object)DateOfBirth.Value.Date : DBNull.Value);
                cmd.Parameters.AddWithValue("@BusinessName", DbVal(BusinessName));
                cmd.Parameters.AddWithValue("@OwnersCount", OwnersCount.HasValue ? (object)OwnersCount.Value : DBNull.Value);
                cmd.Parameters.AddWithValue("@OwnerNames", DbVal(OwnerNames));
                cmd.Parameters.AddWithValue("@Relation", Relation ?? string.Empty);
                cmd.Parameters.AddWithValue("@AccountName", AccountName ?? string.Empty);
                cmd.Parameters.AddWithValue("@AccountNumber", AccountNumber ?? string.Empty);
                cmd.Parameters.AddWithValue("@BankName", DbVal(BankName));
                cmd.Parameters.AddWithValue("@IfscCode", DbVal(IfscCode));
                cmd.Parameters.AddWithValue("@BranchName", DbVal(BranchName));

                conn.Open();
                object scalar = cmd.ExecuteScalar();
                return scalar == null || scalar == DBNull.Value ? 0 : Convert.ToInt32(scalar);
            }
        }

        public static DataTable GetByUser(int createdByUserId)
        {
            DataTable dt = new DataTable();
            using (SqlConnection conn = new SqlConnection(ConnStr))
            using (SqlCommand cmd = new SqlCommand("dbo.sp_GetRecipientsByUser", conn))
            {
                cmd.CommandType = CommandType.StoredProcedure;
                cmd.Parameters.AddWithValue("@CreatedByUserId", createdByUserId);

                using (SqlDataAdapter da = new SqlDataAdapter(cmd))
                {
                    da.Fill(dt);
                }
            }
            return dt;
        }

        private static object DbVal(string val)
        {
            return string.IsNullOrEmpty(val) ? (object)DBNull.Value : val;
        }
    }
}