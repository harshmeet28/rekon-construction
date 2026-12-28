using System;
using System.Collections;
using System.Data;

namespace MyApplication01.Classes
{
    public class Contractor
    {
        private const string Filename = "Contractor.cs";
        private const string ProcName = "dbo.sp_ManageContractors";

        public int ContractorId { get; set; }
        public string CompanyName { get; set; }
        public string ContactPerson { get; set; }
        public string Category { get; set; }
        public string Phone { get; set; }
        public string Email { get; set; }
        public string GSTIN { get; set; }
        public string PANNumber { get; set; }
        public string City { get; set; }
        public string State { get; set; }
        public string Address { get; set; }
        public decimal Rating { get; set; } = 4.00m;
        public string LogoPath { get; set; }
        public string LicenseDocPath { get; set; }
        public string Notes { get; set; }
        public bool IsActive { get; set; } = true;
        public int? CreatedByUserId { get; set; }
        public DateTime CreatedAt { get; set; }
        public DateTime? UpdatedAt { get; set; }

        public static DataTable GetStats()
        {
            try
            {
                clsData db = new clsData();
                Hashtable ht = new Hashtable
                {
                    { "Action", "STATS" }
                };
                return db.GetDataFromStoredProcedure(ProcName, ht);
            }
            catch (Exception ex)
            {
                new ClsException(Filename, "GetStats", ex);
                return new DataTable();
            }
        }

        public static int GetFilteredCount(string search, string category, int status)
        {
            try
            {
                clsData db = new clsData();
                Hashtable ht = new Hashtable
                {
                    { "Action", "COUNT" },
                    { "Search", (search ?? string.Empty).Trim() },
                    { "Category", string.IsNullOrWhiteSpace(category) ? "All" : category.Trim() },
                    { "Status", status }
                };

                DataTable dt = db.GetDataFromStoredProcedure(ProcName, ht);
                if (dt != null && dt.Rows.Count > 0 && dt.Rows[0][0] != DBNull.Value)
                    return Convert.ToInt32(dt.Rows[0][0]);

                return 0;
            }
            catch (Exception ex)
            {
                new ClsException(Filename, "GetFilteredCount", ex);
                return 0;
            }
        }

        public static DataTable GetList(string search, string category, int status, int page, int pageSize)
        {
            try
            {
                clsData db = new clsData();
                Hashtable ht = new Hashtable
                {
                    { "Action", "LIST" },
                    { "Search", (search ?? string.Empty).Trim() },
                    { "Category", string.IsNullOrWhiteSpace(category) ? "All" : category.Trim() },
                    { "Status", status },
                    { "Page", page < 1 ? 1 : page },
                    { "PageSize", pageSize < 1 ? 10 : pageSize }
                };
                return db.GetDataFromStoredProcedure(ProcName, ht);
            }
            catch (Exception ex)
            {
                new ClsException(Filename, "GetList", ex);
                return new DataTable();
            }
        }

        public bool GetById(int contractorId)
        {
            try
            {
                clsData db = new clsData();
                Hashtable ht = new Hashtable
                {
                    { "Action", "GETBYID" },
                    { "ContractorId", contractorId }
                };

                DataTable dt = db.GetDataFromStoredProcedure(ProcName, ht);
                if (dt == null || dt.Rows.Count == 0)
                    return false;

                DataRow r = dt.Rows[0];
                ContractorId = Convert.ToInt32(r["ContractorId"]);
                CompanyName = ReadString(r, "CompanyName");
                ContactPerson = ReadString(r, "ContactPerson");
                Category = ReadString(r, "Category");
                Phone = ReadString(r, "Phone");
                Email = ReadString(r, "Email");
                GSTIN = ReadString(r, "GSTIN");
                PANNumber = ReadString(r, "PANNumber");
                City = ReadString(r, "City");
                State = ReadString(r, "State");
                Address = ReadString(r, "Address");
                Rating = r["Rating"] == DBNull.Value ? 0m : Convert.ToDecimal(r["Rating"]);
                LogoPath = ReadString(r, "LogoPath");
                LicenseDocPath = ReadString(r, "LicenseDocPath");
                Notes = ReadString(r, "Notes");
                IsActive = r["IsActive"] != DBNull.Value && Convert.ToBoolean(r["IsActive"]);
                CreatedAt = r["CreatedAt"] == DBNull.Value ? DateTime.MinValue : Convert.ToDateTime(r["CreatedAt"]);
                UpdatedAt = r["UpdatedAt"] == DBNull.Value ? (DateTime?)null : Convert.ToDateTime(r["UpdatedAt"]);
                return true;
            }
            catch (Exception ex)
            {
                new ClsException(Filename, "GetById", ex);
                return false;
            }
        }

        /// <summary>Returns new ContractorId (>0), -1 for duplicate email, or 0 on error.</summary>
        public int Add()
        {
            try
            {
                clsData db = new clsData();
                Hashtable ht = BuildWriteHashtable("INSERT");
                ht["CreatedByUserId"] = CreatedByUserId.HasValue ? (object)CreatedByUserId.Value : DBNull.Value;

                string raw = db.ExecuteProcedureGetReturnValue(ProcName, ht);
                int code;
                return int.TryParse(raw, out code) ? code : 0;
            }
            catch (Exception ex)
            {
                new ClsException(Filename, "Add", ex);
                return 0;
            }
        }

        /// <summary>Returns ContractorId (>0), -1 for duplicate email, or 0 if not found/error.</summary>
        public int Update()
        {
            try
            {
                clsData db = new clsData();
                Hashtable ht = BuildWriteHashtable("UPDATE");
                ht["ContractorId"] = ContractorId;

                string raw = db.ExecuteProcedureGetReturnValue(ProcName, ht);
                int code;
                return int.TryParse(raw, out code) ? code : 0;
            }
            catch (Exception ex)
            {
                new ClsException(Filename, "Update", ex);
                return 0;
            }
        }

        public static bool ToggleActive(int contractorId)
        {
            try
            {
                clsData db = new clsData();
                Hashtable ht = new Hashtable
                {
                    { "Action", "TOGGLE_ACTIVE" },
                    { "ContractorId", contractorId }
                };

                string raw = db.ExecuteProcedureGetReturnValue(ProcName, ht);
                int rows;
                return int.TryParse(raw, out rows) && rows > 0;
            }
            catch (Exception ex)
            {
                new ClsException(Filename, "ToggleActive", ex);
                return false;
            }
        }

        public static bool Delete(int contractorId)
        {
            try
            {
                clsData db = new clsData();
                Hashtable ht = new Hashtable
                {
                    { "Action", "DELETE" },
                    { "ContractorId", contractorId }
                };

                string raw = db.ExecuteProcedureGetReturnValue(ProcName, ht);
                int rows;
                return int.TryParse(raw, out rows) && rows > 0;
            }
            catch (Exception ex)
            {
                new ClsException(Filename, "Delete", ex);
                return false;
            }
        }

        private Hashtable BuildWriteHashtable(string action)
        {
            return new Hashtable
            {
                { "Action", action },
                { "CompanyName", DbString(CompanyName) },
                { "ContactPerson", DbString(ContactPerson) },
                { "Category", DbString(Category) },
                { "Phone", DbString(Phone) },
                { "Email", DbString(Email) },
                { "GSTIN", DbNullable(GSTIN) },
                { "PANNumber", DbNullable(PANNumber) },
                { "City", DbString(City) },
                { "State", DbString(State) },
                { "Address", DbNullable(Address) },
                { "Rating", Rating },
                { "LogoPath", DbNullable(LogoPath) },
                { "LicenseDocPath", DbNullable(LicenseDocPath) },
                { "Notes", DbNullable(Notes) },
                { "IsActive", IsActive }
            };
        }

        private static object DbNullable(string val)
        {
            return string.IsNullOrWhiteSpace(val) ? (object)DBNull.Value : val.Trim();
        }

        private static string DbString(string val)
        {
            return (val ?? string.Empty).Trim();
        }

        private static string ReadString(DataRow r, string col)
        {
            return r[col] == DBNull.Value ? string.Empty : Convert.ToString(r[col]);
        }
    }
}