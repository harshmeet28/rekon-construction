using System;
using System.Collections;
using System.Data;

namespace MyApplication01.Classes
{
    public class AuditLog
    {
        private const string Filename = "AuditLog.cs";
        private const string ProcName = "dbo.sp_ManageAuditLogs";

        public int? UserId { get; set; }
        public string UserRole { get; set; }
        public string ActionType { get; set; }
        public string Module { get; set; }
        public string EntityId { get; set; }
        public string Description { get; set; }
        public string OldValue { get; set; }
        public string NewValue { get; set; }
        public string IpAddress { get; set; }

        public int Add()
        {
            try
            {
                clsData db = new clsData();
                string ip = string.IsNullOrWhiteSpace(IpAddress) ? db.GetUserIP() : IpAddress.Trim();

                Hashtable ht = new Hashtable
                {
                    { "Action", "INSERT" },
                    { "UserId", UserId.HasValue ? (object)UserId.Value : DBNull.Value },
                    { "UserRole", DbNullable(UserRole) },
                    { "ActionType", Clip(ActionType, 60) },
                    { "Module", Clip(Module, 50) },
                    { "EntityId", DbNullable(Clip(EntityId, 50)) },
                    { "Description", Clip(Description, 500) },
                    { "OldValue", DbNullable(Clip(OldValue, 500)) },
                    { "NewValue", DbNullable(Clip(NewValue, 500)) },
                    { "IpAddress", DbNullable(Clip(ip, 60)) }
                };

                string raw = db.ExecuteProcedureGetReturnValue(ProcName, ht);
                int id;
                return int.TryParse(raw, out id) ? id : 0;
            }
            catch (Exception ex)
            {
                new ClsException(Filename, "Add", ex);
                return 0;
            }
        }

        public static DataTable GetStats()
        {
            try
            {
                clsData db = new clsData();
                return db.GetDataFromStoredProcedure(ProcName, new Hashtable { { "Action", "STATS" } });
            }
            catch (Exception ex)
            {
                new ClsException(Filename, "GetStats", ex);
                return new DataTable();
            }
        }

        public static int GetCount(string module, string search)
        {
            try
            {
                clsData db = new clsData();
                Hashtable ht = new Hashtable
                {
                    { "Action", "COUNT" },
                    { "Module", string.IsNullOrWhiteSpace(module) ? "All" : module.Trim() },
                    { "Search", (search ?? string.Empty).Trim() }
                };

                DataTable dt = db.GetDataFromStoredProcedure(ProcName, ht);
                if (dt != null && dt.Rows.Count > 0 && dt.Rows[0][0] != DBNull.Value)
                    return Convert.ToInt32(dt.Rows[0][0]);

                return 0;
            }
            catch (Exception ex)
            {
                new ClsException(Filename, "GetCount", ex);
                return 0;
            }
        }

        public static DataTable GetList(string module, string search, int page, int pageSize)
        {
            try
            {
                clsData db = new clsData();
                Hashtable ht = new Hashtable
                {
                    { "Action", "LIST" },
                    { "Module", string.IsNullOrWhiteSpace(module) ? "All" : module.Trim() },
                    { "Search", (search ?? string.Empty).Trim() },
                    { "Page", page < 1 ? 1 : page },
                    { "PageSize", pageSize < 1 ? 15 : pageSize }
                };
                return db.GetDataFromStoredProcedure(ProcName, ht);
            }
            catch (Exception ex)
            {
                new ClsException(Filename, "GetList", ex);
                return new DataTable();
            }
        }

        public static DataTable GetRecentWebhooks()
        {
            try
            {
                clsData db = new clsData();
                return db.GetDataFromStoredProcedure(ProcName, new Hashtable { { "Action", "WEBHOOK_LIST" } });
            }
            catch (Exception ex)
            {
                new ClsException(Filename, "GetRecentWebhooks", ex);
                return new DataTable();
            }
        }

        private static object DbNullable(string val)
        {
            return string.IsNullOrWhiteSpace(val) ? (object)DBNull.Value : val.Trim();
        }

        private static string Clip(string val, int maxLen)
        {
            string s = (val ?? string.Empty).Trim();
            return s.Length > maxLen ? s.Substring(0, maxLen) : s;
        }
    }
}