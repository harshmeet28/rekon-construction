using System;
using System.Collections;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;

namespace MyApplication01.Classes
{
    public class UserAccount
    {
        private static string ConnectionString =>
            ConfigurationManager.ConnectionStrings["Rekcon"].ConnectionString;

        public int UserId { get; set; }
        public string FullName { get; set; }
        public string Email { get; set; }
        public string PhoneNumber { get; set; }
        public byte[] PasswordHash { get; set; }
        public byte[] PasswordSalt { get; set; }
        public string Role { get; set; }
        public bool IsActive { get; set; }
        public DateTime DateOfBirth { get; set; }
        public string Gender { get; set; }
        public bool OffersAccepted { get; set; }
        public bool TermsAccepted { get; set; }
        public string ErrorMessage { get; set; }

        public bool GetByIdentifier(string identifier)
        {
            using (SqlConnection con = new SqlConnection(ConnectionString))
            using (SqlCommand cmd = new SqlCommand(@"
                SELECT TOP 1
                    UserId,
                    FullName,
                    Email,
                    PhoneNumber,
                    PasswordHash,
                    PasswordSalt,
                    Role,
                    IsActive
                FROM dbo.Users
                WHERE Email = @Identifier
                   OR PhoneNumber = @Identifier;", con))
            {
                cmd.Parameters.Add("@Identifier", SqlDbType.NVarChar, 300).Value = identifier;
                con.Open();

                using (SqlDataReader r = cmd.ExecuteReader())
                {
                    if (!r.Read())
                        return false;

                    UserId = Convert.ToInt32(r["UserId"]);
                    FullName = r["FullName"] == DBNull.Value ? "" : r["FullName"].ToString();
                    Email = r["Email"] == DBNull.Value ? "" : r["Email"].ToString();
                    PhoneNumber = r["PhoneNumber"] == DBNull.Value ? "" : r["PhoneNumber"].ToString();
                    PasswordHash = r["PasswordHash"] == DBNull.Value ? null : (byte[])r["PasswordHash"];
                    PasswordSalt = r["PasswordSalt"] == DBNull.Value ? null : (byte[])r["PasswordSalt"];
                    Role = r["Role"] == DBNull.Value ? "" : r["Role"].ToString();
                    IsActive = r["IsActive"] != DBNull.Value && Convert.ToBoolean(r["IsActive"]);
                    return true;
                }
            }
        }

        public static bool PhoneNumberExists(string phoneNumber)
        {
            using (SqlConnection con = new SqlConnection(ConnectionString))
            using (SqlCommand cmd = new SqlCommand(
                "SELECT COUNT(1) FROM dbo.Users WHERE PhoneNumber = @PhoneNumber;", con))
            {
                cmd.Parameters.Add("@PhoneNumber", SqlDbType.VarChar, 10).Value = phoneNumber;
                con.Open();
                return Convert.ToInt32(cmd.ExecuteScalar()) > 0;
            }
        }

        public static void CheckUserExists(string phone, string email, out bool phoneExists, out bool emailExists)
        {
            phoneExists = false;
            emailExists = false;

            using (SqlConnection con = new SqlConnection(ConnectionString))
            using (SqlCommand cmd = new SqlCommand("dbo.sp_CheckUserExists", con))
            {
                cmd.CommandType = CommandType.StoredProcedure;
                cmd.Parameters.Add("@PhoneNumber", SqlDbType.VarChar, 10).Value = phone;
                cmd.Parameters.Add("@Email", SqlDbType.NVarChar, 300).Value = email;

                using (SqlDataAdapter da = new SqlDataAdapter(cmd))
                {
                    DataTable dt = new DataTable();
                    da.Fill(dt);

                    if (dt.Rows.Count > 0)
                    {
                        phoneExists = Convert.ToInt32(dt.Rows[0]["PhoneExists"]) == 1;
                        emailExists = Convert.ToInt32(dt.Rows[0]["EmailExists"]) == 1;
                    }
                }
            }
        }
        
        public int Register()
        {
            using (SqlConnection con = new SqlConnection(ConnectionString))
            using (SqlCommand cmd = new SqlCommand("dbo.sp_RegisterUser", con))
            {
                cmd.CommandType = CommandType.StoredProcedure;
                cmd.Parameters.Add("@FullName", SqlDbType.NVarChar, 200).Value = FullName;
                cmd.Parameters.Add("@PhoneNumber", SqlDbType.VarChar, 10).Value = PhoneNumber;
                cmd.Parameters.Add("@Email", SqlDbType.NVarChar, 300).Value = Email;
                cmd.Parameters.Add("@PasswordHash", SqlDbType.VarBinary, 32).Value = PasswordHash;
                cmd.Parameters.Add("@PasswordSalt", SqlDbType.VarBinary, 16).Value = PasswordSalt;
                cmd.Parameters.Add("@DateOfBirth", SqlDbType.Date).Value = DateOfBirth.Date;
                cmd.Parameters.Add("@Gender", SqlDbType.VarChar, 20).Value = Gender;
                cmd.Parameters.Add("@OffersAccepted", SqlDbType.Bit).Value = OffersAccepted;
                cmd.Parameters.Add("@TermsAccepted", SqlDbType.Bit).Value = TermsAccepted;

                con.Open();
                return Convert.ToInt32(cmd.ExecuteScalar());
            }
        }

        public static bool UpdatePassword(int userId, byte[] newHash, byte[] newSalt)
        {
            using (SqlConnection con = new SqlConnection(ConnectionString))
            using (SqlCommand cmd = new SqlCommand(@"
                UPDATE dbo.Users
                SET PasswordHash = @PasswordHash,
                    PasswordSalt = @PasswordSalt,
                    UpdatedAt = SYSUTCDATETIME()
                WHERE UserId = @UserId
                  AND IsActive = 1;", con))
            {
                cmd.Parameters.Add("@PasswordHash", SqlDbType.VarBinary, 32).Value = newHash;
                cmd.Parameters.Add("@PasswordSalt", SqlDbType.VarBinary, 16).Value = newSalt;
                cmd.Parameters.Add("@UserId", SqlDbType.Int).Value = userId;
                con.Open();
                return cmd.ExecuteNonQuery() == 1;
            }
        }
        public static DataTable GetAllUsers()
        {
            clsData db = new clsData();
            Hashtable ht = new Hashtable
    {
        { "Action", "SELECT" }
    };
            return db.GetDataFromStoredProcedure("dbo.sp_ManageUsers", ht);
        }

        public bool GetById(int userId)
        {
            clsData db = new clsData();
            Hashtable ht = new Hashtable
    {
        { "Action", "GETBYID" },
        { "UserId", userId }
    };

            DataTable dt = db.GetDataFromStoredProcedure("dbo.sp_ManageUsers", ht);
            if (dt == null || dt.Rows.Count == 0)
                return false;

            DataRow r = dt.Rows[0];
            UserId = Convert.ToInt32(r["UserId"]);
            FullName = r["FullName"] == DBNull.Value ? "" : Convert.ToString(r["FullName"]);
            PhoneNumber = r["PhoneNumber"] == DBNull.Value ? "" : Convert.ToString(r["PhoneNumber"]);
            Email = r["Email"] == DBNull.Value ? "" : Convert.ToString(r["Email"]);
            Role = r["Role"] == DBNull.Value ? "" : Convert.ToString(r["Role"]);
            IsActive = r["IsActive"] != DBNull.Value && Convert.ToBoolean(r["IsActive"]);
            return true;
        }

        public bool InsertManagedUser()
        {
            using (SqlConnection con = new SqlConnection(ConnectionString))
            using (SqlCommand cmd = new SqlCommand("dbo.sp_ManageUsers", con))
            {
                cmd.CommandType = CommandType.StoredProcedure;
                cmd.Parameters.Add("@Action", SqlDbType.NVarChar, 20).Value = "INSERT";
                cmd.Parameters.Add("@FullName", SqlDbType.NVarChar, 150).Value = FullName;
                cmd.Parameters.Add("@PhoneNumber", SqlDbType.NVarChar, 20).Value = PhoneNumber;
                cmd.Parameters.Add("@Email", SqlDbType.NVarChar, 150).Value = Email;
                cmd.Parameters.Add("@Role", SqlDbType.NVarChar, 30).Value = Role;
                cmd.Parameters.Add("@IsActive", SqlDbType.Bit).Value = IsActive;
                cmd.Parameters.Add("@PasswordHash", SqlDbType.VarBinary, 32).Value = PasswordHash;
                cmd.Parameters.Add("@PasswordSalt", SqlDbType.VarBinary, 16).Value = PasswordSalt;

                con.Open();
                return cmd.ExecuteNonQuery() > 0;
            }
        }

        public bool UpdateManagedUser()
        {
            using (SqlConnection con = new SqlConnection(ConnectionString))
            using (SqlCommand cmd = new SqlCommand("dbo.sp_ManageUsers", con))
            {
                cmd.CommandType = CommandType.StoredProcedure;
                cmd.Parameters.Add("@Action", SqlDbType.NVarChar, 20).Value = "UPDATE";
                cmd.Parameters.Add("@UserId", SqlDbType.Int).Value = UserId;
                cmd.Parameters.Add("@FullName", SqlDbType.NVarChar, 150).Value = FullName;
                cmd.Parameters.Add("@PhoneNumber", SqlDbType.NVarChar, 20).Value = PhoneNumber;
                cmd.Parameters.Add("@Email", SqlDbType.NVarChar, 150).Value = Email;
                cmd.Parameters.Add("@Role", SqlDbType.NVarChar, 30).Value = Role;
                cmd.Parameters.Add("@IsActive", SqlDbType.Bit).Value = IsActive;

                con.Open();
                return cmd.ExecuteNonQuery() > 0;
            }
        }

        public static bool Deactivate(int userId)
        {
            using (SqlConnection con = new SqlConnection(ConnectionString))
            using (SqlCommand cmd = new SqlCommand("dbo.sp_ManageUsers", con))
            {
                cmd.CommandType = CommandType.StoredProcedure;
                cmd.Parameters.Add("@Action", SqlDbType.NVarChar, 20).Value = "DELETE";
                cmd.Parameters.Add("@UserId", SqlDbType.Int).Value = userId;

                con.Open();
                return cmd.ExecuteNonQuery() > 0;
            }
        }
    }
}