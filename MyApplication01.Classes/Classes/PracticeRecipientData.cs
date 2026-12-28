using System;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;

namespace MyApplication01.Classes
{
    public class PracticeRecipientData
    {
        private static string ConnStr
        {
            get { return ConfigurationManager.ConnectionStrings["Rekcon"].ConnectionString; }
        }

        public int InsertPracticeRecipient(
            int userId,
            string recipientType,
            string currency,
            string firstName,
            string lastName,
            string jointFirstName,
            string jointLastName,
            string phoneCode,
            string phone,
            string address,
            string city,
            string state,
            string postCode,
            DateTime? dobDate,
            string businessName,
            int ownersCount,
            string ownerNames,
            string relation,
            string accountName,
            string accountNumber,
            string bankName,
            string ifscCode,
            string branchName)
        {
            using (SqlConnection con = new SqlConnection(ConnStr))
            using (SqlCommand cmd = new SqlCommand("dbo.sp_InsertPracticeRecipient", con))
            {
                cmd.CommandType = CommandType.StoredProcedure;

                cmd.Parameters.Add("@UserId", SqlDbType.Int).Value = userId;
                cmd.Parameters.Add("@RecipientType", SqlDbType.VarChar, 20).Value = recipientType;
                cmd.Parameters.Add("@Currency", SqlDbType.Char, 3).Value = currency;
                cmd.Parameters.Add("@FirstName", SqlDbType.NVarChar, 100).Value = firstName;
                cmd.Parameters.Add("@LastName", SqlDbType.NVarChar, 80).Value = lastName;
                cmd.Parameters.Add("@JointFirstName", SqlDbType.NVarChar, 100).Value = DbNullable(jointFirstName);
                cmd.Parameters.Add("@JointLastName", SqlDbType.NVarChar, 80).Value = DbNullable(jointLastName);
                cmd.Parameters.Add("@PhoneCode", SqlDbType.VarChar, 10).Value = phoneCode;
                cmd.Parameters.Add("@Phone", SqlDbType.VarChar, 20).Value = phone;
                cmd.Parameters.Add("@Address", SqlDbType.NVarChar, 200).Value = address;
                cmd.Parameters.Add("@City", SqlDbType.NVarChar, 80).Value = city;
                cmd.Parameters.Add("@State", SqlDbType.NVarChar, 80).Value = state;
                cmd.Parameters.Add("@PostCode", SqlDbType.VarChar, 20).Value = postCode;
                cmd.Parameters.Add("@DobDate", SqlDbType.Date).Value = dobDate.HasValue ? (object)dobDate.Value.Date : DBNull.Value;
                cmd.Parameters.Add("@BusinessName", SqlDbType.NVarChar, 150).Value = DbNullable(businessName);
                cmd.Parameters.Add("@OwnersCount", SqlDbType.Int).Value = ownersCount;
                cmd.Parameters.Add("@OwnerNames", SqlDbType.NVarChar, 600).Value = DbNullable(ownerNames);
                cmd.Parameters.Add("@Relation", SqlDbType.NVarChar, 80).Value = relation;
                cmd.Parameters.Add("@AccountName", SqlDbType.NVarChar, 400).Value = accountName;
                cmd.Parameters.Add("@AccountNumber", SqlDbType.VarChar, 40).Value = accountNumber;
                cmd.Parameters.Add("@BankName", SqlDbType.NVarChar, 100).Value = DbNullable(bankName);
                cmd.Parameters.Add("@IfscCode", SqlDbType.VarChar, 11).Value = DbNullable(ifscCode);
                cmd.Parameters.Add("@BranchName", SqlDbType.NVarChar, 120).Value = DbNullable(branchName);

                con.Open();
                object scalar = cmd.ExecuteScalar();
                return scalar == null || scalar == DBNull.Value ? 0 : Convert.ToInt32(scalar);
            }
        }

        public DataTable GetPracticeRecipientsByUser(int userId)
        {
            DataTable dt = new DataTable();
            using (SqlConnection con = new SqlConnection(ConnStr))
            using (SqlCommand cmd = new SqlCommand("dbo.sp_GetPracticeRecipientsByUser", con))
            {
                cmd.CommandType = CommandType.StoredProcedure;
                cmd.Parameters.Add("@UserId", SqlDbType.Int).Value = userId;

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