using System;
using System.Collections;
using System.Data;

namespace MyApplication01.Classes
{
    public class AdminAnalytics
    {
        private const string Filename = "AdminAnalytics.cs";
        private const string ProcName = "dbo.sp_AdminDashboard_Analytics";

        public DataTable GetRoleCounts()
        {
            try
            {
                clsData db = new clsData();
                Hashtable ht = new Hashtable
                {
                    { "Action", "ROLE_COUNTS" }
                };
                return db.GetDataFromStoredProcedure(ProcName, ht);
            }
            catch (Exception ex)
            {
                new ClsException(Filename, "GetRoleCounts", ex);
                return new DataTable();
            }
        }

        public DataTable GetRegistrationTrend()
        {
            try
            {
                clsData db = new clsData();
                Hashtable ht = new Hashtable
                {
                    { "Action", "REG_TREND" }
                };
                return db.GetDataFromStoredProcedure(ProcName, ht);
            }
            catch (Exception ex)
            {
                new ClsException(Filename, "GetRegistrationTrend", ex);
                return new DataTable();
            }
        }

        public int GetFilteredUserCount(string search, string role, int status)
        {
            try
            {
                clsData db = new clsData();
                Hashtable ht = new Hashtable
                {
                    { "Action", "USER_COUNT" },
                    { "Search", (search ?? string.Empty).Trim() },
                    { "Role", string.IsNullOrWhiteSpace(role) ? "All" : role.Trim() },
                    { "Status", status }
                };

                DataTable dt = db.GetDataFromStoredProcedure(ProcName, ht);
                if (dt != null && dt.Rows.Count > 0 && dt.Rows[0][0] != DBNull.Value)
                    return Convert.ToInt32(dt.Rows[0][0]);

                return 0;
            }
            catch (Exception ex)
            {
                new ClsException(Filename, "GetFilteredUserCount", ex);
                return 0;
            }
        }

        public DataTable GetFilteredUsers(string search, string role, int status, int page, int pageSize)
        {
            try
            {
                clsData db = new clsData();
                Hashtable ht = new Hashtable
                {
                    { "Action", "USER_LIST" },
                    { "Search", (search ?? string.Empty).Trim() },
                    { "Role", string.IsNullOrWhiteSpace(role) ? "All" : role.Trim() },
                    { "Status", status },
                    { "Page", page },
                    { "PageSize", pageSize }
                };
                return db.GetDataFromStoredProcedure(ProcName, ht);
            }
            catch (Exception ex)
            {
                new ClsException(Filename, "GetFilteredUsers", ex);
                return new DataTable();
            }
        }
    }
}