using System;
using System.Collections;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;

namespace MyApplication01.Classes
{
    public class PortalData
    {
        private const string Filename = "PortalData.cs";

        private static string ConnStr
        {
            get { return ConfigurationManager.ConnectionStrings["Rekcon"].ConnectionString; }
        }

        public DataTable GetUserBookings(int userId)
        {
            try
            {
                clsData db = new clsData();
                Hashtable ht = new Hashtable
                {
                    { "CustomerUserId", userId }
                };
                return db.GetDataFromStoredProcedure("dbo.sp_GetCustomerBookings", ht);
            }
            catch (Exception ex)
            {
                new ClsException(Filename, "GetUserBookings", ex);
                return new DataTable();
            }
        }

        public DataTable GetUserCart(int userId)
        {
            try
            {
                clsData db = new clsData();
                Hashtable ht = new Hashtable
                {
                    { "UserId", userId }
                };
                return db.GetDataFromStoredProcedure("dbo.sp_GetCart", ht);
            }
            catch (Exception ex)
            {
                new ClsException(Filename, "GetUserCart", ex);
                return new DataTable();
            }
        }

        public DataTable GetProjectCategories()
        {
            DataTable dt = new DataTable();
            try
            {
                using (SqlConnection con = new SqlConnection(ConnStr))
                using (SqlCommand cmd = new SqlCommand("dbo.sp_GetProjectCategories", con))
                {
                    cmd.CommandType = CommandType.StoredProcedure;
                    using (SqlDataAdapter da = new SqlDataAdapter(cmd))
                    {
                        da.Fill(dt);
                    }
                }
            }
            catch (Exception ex)
            {
                new ClsException(Filename, "GetProjectCategories", ex);
            }
            return dt;
        }

        public DataTable GetArchitectureProjects(int categoryId = 0, string searchTerm = null)
        {
            try
            {
                clsData db = new clsData();
                Hashtable ht = new Hashtable
                {
                    { "CategoryId", categoryId > 0 ? (object)categoryId : DBNull.Value },
                    { "SearchTerm", string.IsNullOrWhiteSpace(searchTerm) ? (object)DBNull.Value : searchTerm.Trim() }
                };
                return db.GetDataFromStoredProcedure("dbo.sp_GetArchitectureProjects", ht);
            }
            catch (Exception ex)
            {
                new ClsException(Filename, "GetArchitectureProjects", ex);
                return new DataTable();
            }
        }

        public DataTable UpdateBookingDecision(int bookingId, int customerUserId, string action)
        {
            DataTable dt = new DataTable();
            using (SqlConnection con = new SqlConnection(ConnStr))
            using (SqlCommand cmd = new SqlCommand("dbo.sp_UpdateBookingDecision", con))
            {
                cmd.CommandType = CommandType.StoredProcedure;
                cmd.Parameters.Add("@BookingId", SqlDbType.Int).Value = bookingId;
                cmd.Parameters.Add("@CustomerUserId", SqlDbType.Int).Value = customerUserId;
                cmd.Parameters.Add("@Action", SqlDbType.NVarChar, 20).Value = action;

                using (SqlDataAdapter da = new SqlDataAdapter(cmd))
                {
                    da.Fill(dt);
                }
            }
            return dt;
        }
    }
}